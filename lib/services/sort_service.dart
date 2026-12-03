import 'dart:io';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:image_picker/image_picker.dart';
import 'package:sorty/models/damage_marker.dart';
import 'package:sorty/models/manual_input_data.dart';
import 'package:sorty/models/sort_data.dart';
import 'package:sorty/models/sort_record.dart';
import 'package:sorty/models/survey_data.dart';
import 'package:sorty/services/sort_gateway.dart';
import 'package:sorty/services/storage_service.dart';
import 'package:uuid/uuid.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'dart:ui' as ui;
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:path_provider/path_provider.dart';

class SortService {
  static final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  static final FirebaseStorage _storage = FirebaseStorage.instance;
  static final CollectionReference _sortsCollection = _firestore.collection('sorts');
  
  // Store sort data in Firestore and images in Storage.
  // The document is written before the images upload, so status updates made
  // right after (accept / reject) are never overwritten.
  // [firstSave] is false when the same item is scanned again: the record is
  // updated and keeps its original creation time.
  static const Duration _writeTimeout = Duration(seconds: 15);
  static const Duration _uploadTimeout = Duration(seconds: 60);

  static Future<SaveResult> storeSortData(SortData sortData, {bool firstSave = true}) async {
    try {
      // Get current user ID
      final userId = FirebaseAuth.instance.currentUser?.uid;
      if (userId == null) {
        print('No authenticated user found');
        return SaveResult.failed;
      }
      
      // Generate a unique ID for this sort if not already set
      final String sortId = sortData.sid != 'fake_123' ? sortData.sid : const Uuid().v4();
      
      // Prepare damage markers for Firestore
      final List<Map<String, dynamic>> damageMarkersData = sortData.manualInputData.damageMarkers.map(
        (marker) => marker.toMap()
      ).toList();
      
      // Create survey data map
      final Map<String, dynamic> surveyDataMap = {
        'reason': sortData.surveyData.reason,
        'timeOwning': sortData.surveyData.timeOwning,
        'brand': sortData.surveyData.brand,
        'thrifted': sortData.surveyData.thrifted,
        'style': sortData.surveyData.style,
        'timesWorn': sortData.surveyData.timesWorn,
        'price': sortData.surveyData.price,
      };
      
      // Create manual input data map
      final Map<String, dynamic> manualInputDataMap = {
        'damage': sortData.manualInputData.damage,
        'damageType': sortData.manualInputData.damageType,
        'tearsMoreThan2': sortData.manualInputData.tearsMoreThan2,
        'tearsSizeMoreThan3': sortData.manualInputData.tearsSizeMoreThan3,
        'seamBreakageSizeMoreThan5': sortData.manualInputData.seamBreakageSizeMoreThan5,
        'damageMarkers': damageMarkersData,
      };
      
      // Create the sort data document
      final doc = _sortsCollection.doc(sortId);
      final write = doc.set({
        'userId': userId,
        'sortId': sortId,
        'surveyData': surveyDataMap,
        'manualInputData': manualInputDataMap,
        'decision': sortData.decision,
        'recommendedDecision': sortData.decision,
        'status': 'suggested',
        'conditionScore': sortData.conditionScore,
        'price': sortData.price,
        'resaleLow': sortData.resaleLow,
        'resaleHigh': sortData.resaleHigh,
        'recommendationReason': sortData.reason,
        'itemType': sortData.itemType,
        'size': sortData.size,
        'colour': sortData.colour,
        'materials': sortData.materials.map((m) => m.toMap()).toList(),
        if (firstSave) 'createdAt': FieldValue.serverTimestamp(),
        // A rescan clears the earlier handover choice.
        if (!firstSave) 'wishlistChoice': FieldValue.delete(),
        // Every scan is kept, so earlier advice isn't lost on a rescan.
        'recommendationHistory': FieldValue.arrayUnion([
          {
            'decision': sortData.decision,
            'conditionScore': sortData.conditionScore,
            'reason': sortData.reason,
            'itemType': sortData.itemType,
            'brand': sortData.surveyData.brand,
            'damageType': sortData.manualInputData.damageType,
            'at': Timestamp.now(),
          },
        ]),
      }, SetOptions(merge: true)).timeout(_writeTimeout);
      write.ignore(); // awaited below, after the uploads
      
      // Upload images to Firebase Storage
      final Map<String, String> imageUrls = await _uploadSortImages(
        sortId: sortId,
        userId: userId,
        front: sortData.front,
        back: sortData.back,
        tag: sortData.tag,
      );
      await write;
      if (imageUrls.isNotEmpty) {
        await doc.set({'imageUrls': imageUrls}, SetOptions(merge: true)).timeout(_writeTimeout);
      }
      
      return _photoResult(sortData, imageUrls);
    } catch (e) {
      print('Error storing sort data: $e');
      return SaveResult.failed;
    }
  }

  /// Upload the photos again without touching the item's other fields.
  static Future<SaveResult> retryPhotos(SortData sortData) async {
    try {
      final userId = FirebaseAuth.instance.currentUser?.uid;
      if (userId == null) return SaveResult.photosMissing;
      final urls = await _uploadSortImages(
        sortId: sortData.sid,
        userId: userId,
        front: sortData.front,
        back: sortData.back,
        tag: sortData.tag,
      );
      if (urls.isNotEmpty) {
        await _sortsCollection.doc(sortData.sid).set({'imageUrls': urls}, SetOptions(merge: true)).timeout(_writeTimeout);
      }
      return _photoResult(sortData, urls);
    } catch (e) {
      print('Error uploading photos: $e');
      return SaveResult.photosMissing;
    }
  }

  static SaveResult _photoResult(SortData sortData, Map<String, String> urls) {
    final expected = [sortData.front, sortData.back, sortData.tag].whereType<XFile>().length;
    return urls.length < expected ? SaveResult.photosMissing : SaveResult.saved;
  }

  // Record what the user did with a recommendation: status is 'accepted' or
  // 'rejected'; extra holds e.g. rejectReasons or wishlistChoice.
  static Future<bool> recordOutcome(String sortId, String status, [Map<String, dynamic> extra = const {}]) async {
    try {
      await _sortsCollection.doc(sortId).set({
        'status': status,
        '${status}At': FieldValue.serverTimestamp(),
        ...extra,
      }, SetOptions(merge: true)).timeout(_writeTimeout);
      return true;
    } catch (e) {
      print('Error recording outcome: $e');
      return false;
    }
  }
  
  // Add rejection feedback to an existing sort record
  static Future<bool> addRejectionFeedback(String sortId, String feedback) async {
    try {
      await _sortsCollection.doc(sortId).update({
        'rejectionFeedback': feedback,
        'rejectedAt': FieldValue.serverTimestamp(),
      });
      return true;
    } catch (e) {
      print('Error adding rejection feedback: $e');
      return false;
    }
  }
  
  // Upload sort images to Firebase Storage with parallel processing
  static Future<Map<String, String>> _uploadSortImages({
    required String sortId,
    required String userId,
    required XFile? front,
    required XFile? back,
    required XFile? tag,
  }) async {
    final Map<String, String> imageUrls = {};
    
    // Helper function to upload a single image
    Future<String?> uploadImage(XFile? imageFile, String imageName) async {
      if (imageFile == null) return null;
      
      try {
        final ref = _storage.ref().child('sorts/$userId/$sortId/$imageName.jpg');

        // On the web there is no file path, so upload the bytes directly.
        if (kIsWeb) {
          await ref.putData(await imageFile.readAsBytes(), SettableMetadata(contentType: imageFile.mimeType ?? 'image/jpeg')).timeout(_uploadTimeout);
          return await ref.getDownloadURL().timeout(_writeTimeout);
        }

        // Convert XFile to File
        final File file = File(imageFile.path);
        
        // Compress the image before uploading (target ~100KB)
        final File compressedFile = await StorageService.compressImage(file);
        
        // Upload the compressed file
        await ref.putFile(compressedFile).timeout(_uploadTimeout);
        
        // Get the download URL
        final downloadUrl = await ref.getDownloadURL().timeout(_writeTimeout);
        
        return downloadUrl;
      } catch (e) {
        print('Error uploading $imageName image: $e');
        return null;
      }
    }
    
    // Start all uploads in parallel
    final frontUpload = uploadImage(front, 'front');
    final backUpload = uploadImage(back, 'back');
    final tagUpload = uploadImage(tag, 'tag');
    
    // Wait for all uploads to complete
    final results = await Future.wait([frontUpload, backUpload, tagUpload]);
    
    // Assign results to the map
    if (results[0] != null) imageUrls['front'] = results[0]!;
    if (results[1] != null) imageUrls['back'] = results[1]!;
    if (results[2] != null) imageUrls['tag'] = results[2]!;
    
    return imageUrls;
  }
  
  // Delete an item the participant made. Its photos are always removed.
  // Unfinished items are deleted outright; finished ones keep a bare record
  // (status, decision, check-in) so earned points and impact don't drop.
  static Future<bool> deleteSort(SortRecord r, {bool? completed}) async {
    try {
      final folder = await _storage.ref().child('sorts/${r.userId}/${r.id}').listAll();
      await Future.wait(folder.items.map((f) => f.delete()));
      final doc = _sortsCollection.doc(r.id);
      if (!(completed ?? r.isCompleted)) {
        await doc.delete();
        return true;
      }
      await doc.update({
        'deleted': true,
        'deletedAt': FieldValue.serverTimestamp(),
        'listed': false,
        for (final field in const ['imageUrls', 'markedImageUrls', 'surveyData', 'manualInputData', 'materials', 'brand', 'rejectionFeedback', 'name'])
          field: FieldValue.delete(),
      });
      return true;
    } catch (e) {
      print('Error deleting sort: $e');
      return false;
    }
  }

  // Live list of one user's sorts, newest first (sorted on the device, so no
  // composite index is needed).
  static Stream<List<SortRecord>> userSortRecords(String userId) {
    return _sortsCollection.where('userId', isEqualTo: userId).snapshots().map(_newestFirst);
  }

  // Save the drop-off day for every item in the clear-out bag.
  static Future<bool> planDropoff(Map<String, String> stopBySortId, DateTime day) async {
    try {
      final batch = _firestore.batch();
      stopBySortId.forEach((id, stop) {
        batch.set(_sortsCollection.doc(id), {
          'plannedDropoffAt': Timestamp.fromDate(day),
          'plannedStop': stop,
          'plannedAt': FieldValue.serverTimestamp(),
        }, SetOptions(merge: true));
      });
      await batch.commit();
      return true;
    } catch (e) {
      print('Error planning drop-off: $e');
      return false;
    }
  }

  // Mark items done. `via` is 'qr' (checked in at the location) or 'self-report'.
  static Future<bool> completeItems(List<String> sortIds, {required String via, String? location}) async {
    try {
      final batch = _firestore.batch();
      for (final id in sortIds) {
        batch.set(_sortsCollection.doc(id), {
          'status': 'completed',
          'completedAt': FieldValue.serverTimestamp(),
          'completedVia': via,
          if (location != null) 'checkInLocation': location,
        }, SetOptions(merge: true));
      }
      await batch.commit();
      return true;
    } catch (e) {
      print('Error completing items: $e');
      return false;
    }
  }

  // Live list of items posted to Community → Up for grabs.
  static Stream<List<SortRecord>> listedSortRecords() {
    return _sortsCollection.where('listed', isEqualTo: true).snapshots().map(_newestFirst);
  }

  static List<SortRecord> _newestFirst(QuerySnapshot snap) {
    final records = snap.docs.map(SortRecord.fromDoc).toList();
    records.sort((a, b) => (b.createdAt ?? DateTime.now()).compareTo(a.createdAt ?? DateTime.now()));
    return records;
  }

  // Post an item to (or remove it from) Up for grabs.
  static Future<bool> setListed(String sortId, bool listed) async {
    try {
      await _sortsCollection.doc(sortId).set({
        'listed': listed,
        if (listed) 'listedAt': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));
      return true;
    } catch (e) {
      print('Error updating listing: $e');
      return false;
    }
  }

  // Claim someone else's listed item for pick-up at a partner hub.
  static Future<bool> claimListing(String sortId, String hub) async {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) return false;
    try {
      return await _firestore.runTransaction((tx) async {
        final ref = _sortsCollection.doc(sortId);
        final snap = await tx.get(ref);
        final data = snap.data() as Map<String, dynamic>?;
        if (data == null || data['claimedBy'] != null) return false; // first claim wins
        tx.update(ref, {'claimedBy': uid, 'claimHub': hub, 'claimedAt': FieldValue.serverTimestamp()});
        return true;
      });
    } catch (e) {
      print('Error claiming listing: $e');
      return false;
    }
  }

  // Give back a claim. Only the person who claimed it can cancel; the item
  // goes back up for grabs.
  static Future<bool> cancelClaim(String sortId) async {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) return false;
    try {
      return await _firestore.runTransaction((tx) async {
        final ref = _sortsCollection.doc(sortId);
        final snap = await tx.get(ref);
        final data = snap.data() as Map<String, dynamic>?;
        if (data == null || data['claimedBy'] != uid) return false;
        tx.update(ref, {
          'claimedBy': FieldValue.delete(),
          'claimHub': FieldValue.delete(),
          'claimedAt': FieldValue.delete(),
          'claimCancelledAt': FieldValue.serverTimestamp(),
        });
        return true;
      });
    } catch (e) {
      print('Error cancelling claim: $e');
      return false;
    }
  }

  // Get all sort records for a user
  static Stream<QuerySnapshot> getUserSorts(String userId) {
    return _sortsCollection
        .where('userId', isEqualTo: userId)
        .orderBy('createdAt', descending: true)
        .snapshots();
  }
  
  // Get a specific sort record
  static Future<DocumentSnapshot?> getSortById(String sortId) async {
    try {
      return await _sortsCollection.doc(sortId).get();
    } catch (e) {
      print('Error getting sort data: $e');
      return null;
    }
  }
  
  // Get all sort records for dataset analysis
  static Future<QuerySnapshot> getAllSorts({int limit = 100}) async {
    try {
      return await _sortsCollection
          .orderBy('createdAt', descending: true)
          .limit(limit)
          .get();
    } catch (e) {
      print('Error getting all sort data: $e');
      throw e;
    }
  }
  
  // Get sorts by decision type (for dataset analysis)
  static Future<QuerySnapshot> getSortsByDecision(String decision) async {
    try {
      return await _sortsCollection
          .where('decision', isEqualTo: decision)
          .orderBy('createdAt', descending: true)
          .get();
    } catch (e) {
      print('Error getting sorts by decision: $e');
      throw e;
    }
  }
  
  // Export dataset in a format useful for machine learning
  static Future<List<Map<String, dynamic>>> exportDatasetForML() async {
    try {
      final QuerySnapshot snapshot = await _sortsCollection.get();
      final List<Map<String, dynamic>> dataset = [];
      
      for (var doc in snapshot.docs) {
        final data = doc.data() as Map<String, dynamic>;
        
        // Create a simplified dataset entry with key information
        final entry = {
          'sortId': data['sortId'],
          'decision': data['decision'],
          'conditionScore': data['conditionScore'],
          'hasDamage': data['manualInputData']?['damage'] ?? false,
          'damageTypes': _extractDamageTypes(data),
          'brand': data['surveyData']?['brand'],
          'imageUrls': data['imageUrls'],
          'timeOwning': data['surveyData']?['timeOwning'],
          'timesWorn': data['surveyData']?['timesWorn'],
          'createdAt': data['createdAt'],
          'rejectionFeedback': data['rejectionFeedback'],
        };
        
        dataset.add(entry);
      }
      
      return dataset;
    } catch (e) {
      print('Error exporting dataset: $e');
      throw e;
    }
  }
  
  // Helper method to extract damage types from Firestore document
  static List<String>? _extractDamageTypes(Map<String, dynamic> data) {
    try {
      final damageMarkers = data['manualInputData']?['damageMarkers'] as List<dynamic>?;
      if (damageMarkers == null || damageMarkers.isEmpty) return null;
      
      // Extract unique damage types from all markers
      final damageTypes = damageMarkers
          .map((marker) => marker['damageType'] as String)
          .toSet()
          .toList();
          
      return damageTypes;
    } catch (e) {
      print('Error extracting damage types: $e');
      return null;
    }
  }
  
  // Upload images with visible damage markers for dataset purposes
  static Future<Map<String, String>> uploadMarkedImages({
    required String sortId,
    required String userId,
    required List<ui.Image?> markedImages,
    required List<String> imageTypes,
  }) async {
    final Map<String, String> markedImageUrls = {};
    
    for (int i = 0; i < markedImages.length; i++) {
      if (markedImages[i] != null) {
        try {
          final ui.Image image = markedImages[i]!;
          final String imageType = '${imageTypes[i]}_marked';
          
          // Convert ui.Image to bytes
          final data = await _imageToBytes(image);
          
          // Create a temporary file to store the image
          final tempDir = await getTemporaryDirectory();
          final tempFile = File('${tempDir.path}/$imageType.png');
          await tempFile.writeAsBytes(data);
          
          // Compress the image
          final compressedFile = await StorageService.compressImage(tempFile);
          
          // Upload to Firebase Storage
          final ref = _storage.ref().child('sorts/$userId/$sortId/$imageType.png');
          await ref.putFile(compressedFile);
          
          // Get download URL
          final url = await ref.getDownloadURL();
          markedImageUrls[imageType] = url;
        } catch (e) {
          print('Error uploading marked image ${imageTypes[i]}: $e');
        }
      }
    }
    
    // Update the sort document with marked image URLs if any were uploaded
    if (markedImageUrls.isNotEmpty) {
      try {
        await _sortsCollection.doc(sortId).update({
          'markedImageUrls': markedImageUrls,
        });
      } catch (e) {
        print('Error updating sort document with marked image URLs: $e');
      }
    }
    
    return markedImageUrls;
  }
  
  // Upload marked images in parallel
  static Future<Map<String, String>> uploadMarkedImagesParallel({
    required String sortId,
    required String userId,
    required List<ui.Image?> markedImages,
    required List<String> imageTypes,
  }) async {
    final Map<String, String> markedImageUrls = {};
    final List<Future<MapEntry<String, String>?>> uploadTasks = [];
    
    for (int i = 0; i < markedImages.length; i++) {
      if (markedImages[i] != null) {
        final upload = _uploadMarkedImage(
          sortId: sortId,
          userId: userId,
          image: markedImages[i]!,
          imageType: imageTypes[i],
        );
        uploadTasks.add(upload);
      }
    }
    
    // Wait for all uploads to complete
    final results = await Future.wait(uploadTasks);
    
    // Process results
    for (final entry in results) {
      if (entry != null) {
        markedImageUrls[entry.key] = entry.value;
      }
    }
    
    // Update the sort document with marked image URLs if any were uploaded
    if (markedImageUrls.isNotEmpty) {
      try {
        await _sortsCollection.doc(sortId).update({
          'markedImageUrls': markedImageUrls,
        });
      } catch (e) {
        print('Error updating sort document with marked image URLs: $e');
      }
    }
    
    return markedImageUrls;
  }
  
  // Helper method to upload a single marked image
  static Future<MapEntry<String, String>?> _uploadMarkedImage({
    required String sortId,
    required String userId,
    required ui.Image image,
    required String imageType,
  }) async {
    try {
      final String markedImageType = '${imageType}_marked';
      
      // Convert ui.Image to bytes
      final data = await _imageToBytes(image);
      
      // Create a temporary file to store the image
      final tempDir = await getTemporaryDirectory();
      final tempFile = File('${tempDir.path}/$markedImageType.png');
      await tempFile.writeAsBytes(data);
      
      // Compress the image
      final compressedFile = await StorageService.compressImage(tempFile);
      
      // Upload to Firebase Storage
      final ref = _storage.ref().child('sorts/$userId/$sortId/$markedImageType.png');
      await ref.putFile(compressedFile);
      
      // Get download URL
      final url = await ref.getDownloadURL();
      return MapEntry(markedImageType, url);
    } catch (e) {
      print('Error uploading marked image $imageType: $e');
      return null;
    }
  }
  
  // Helper method to convert ui.Image to bytes
  static Future<Uint8List> _imageToBytes(ui.Image image) async {
    final ByteData? byteData = await image.toByteData(format: ui.ImageByteFormat.png);
    return byteData!.buffer.asUint8List();
  }
  
  // Captures a screenshot of a widget containing damage markers
  static Future<ui.Image?> captureMarkedImage(GlobalKey widgetKey) async {
    try {
      final RenderRepaintBoundary boundary = 
          widgetKey.currentContext!.findRenderObject() as RenderRepaintBoundary;
      final ui.Image image = await boundary.toImage(pixelRatio: 3.0);
      return image;
    } catch (e) {
      print('Error capturing marked image: $e');
      return null;
    }
  }
  
  // Update specific fields in an existing sort document
  static Future<bool> updateSortData(String sortId, Map<String, dynamic> updateData) async {
    try {
      await _sortsCollection.doc(sortId).update(updateData);
      return true;
    } catch (e) {
      print('Error updating sort data: $e');
      return false;
    }
  }
} 