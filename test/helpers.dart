// Shared setup for the screen tests. Nothing here reaches the live project.
// ignore_for_file: depend_on_referenced_packages
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image_picker_platform_interface/image_picker_platform_interface.dart';
import 'package:sorty/models/manual_input_data.dart';
import 'package:sorty/models/sort_data.dart';
import 'package:sorty/models/sort_record.dart';
import 'package:sorty/models/survey_data.dart';
import 'package:sorty/services/location_service.dart';
import 'package:sorty/services/community_posts.dart';
import 'package:sorty/services/sort_gateway.dart';

/// These flow tests use a wide phone and check behaviour, not layout, so
/// overflow errors are ignored here. Layout is checked separately (at 320px,
/// with the real bundled fonts) in layout_test.dart.
void flowTest(String name, Future<void> Function(WidgetTester) body) {
  testWidgets(name, (tester) async {
    phone(tester);
    final report = FlutterError.onError;
    FlutterError.onError = (details) {
      if (!details.exceptionAsString().contains('overflowed by')) report?.call(details);
    };
    try {
      await body(tester);
    } finally {
      FlutterError.onError = report;
    }
  });
}

/// A screen of this size, tall enough that lists build everything.
void phone(WidgetTester tester, {double width = 600, double height = 2600}) {
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = Size(width, height);
  addTearDown(tester.view.reset);
}

/// Saving that does what the test says, and remembers what it was asked.
class FakeGateway extends SortGateway {
  FakeGateway({List<SaveResult>? saves, List<bool>? outcomes, List<SaveResult>? photoRetries})
      : saveResults = saves ?? [],
        outcomeResults = outcomes ?? [],
        photoResults = photoRetries ?? [];

  /// Results to hand out in order; once used up, everything succeeds.
  final List<SaveResult> saveResults;
  final List<bool> outcomeResults;
  final List<SaveResult> photoResults;

  final List<({String id, bool firstSave, String decision})> saves = [];
  final List<({String id, String status, Map<String, dynamic> extra})> outcomes = [];
  int photoRetryCount = 0;

  @override
  Future<SaveResult> saveSort(SortData data, {required bool firstSave}) async {
    saves.add((id: data.sid, firstSave: firstSave, decision: data.decision));
    return saveResults.isEmpty ? SaveResult.saved : saveResults.removeAt(0);
  }

  @override
  Future<SaveResult> retryPhotos(SortData data) async {
    photoRetryCount++;
    return photoResults.isEmpty ? SaveResult.saved : photoResults.removeAt(0);
  }

  @override
  Future<bool> recordOutcome(String sortId, String status, Map<String, dynamic> extra) async {
    outcomes.add((id: sortId, status: status, extra: extra));
    return outcomeResults.isEmpty ? true : outcomeResults.removeAt(0);
  }
}

/// Every "pick a photo" returns a bundled picture.
class FakeImagePicker extends ImagePickerPlatform {
  @override
  Future<XFile?> getImageFromSource({required ImageSource source, ImagePickerOptions options = const ImagePickerOptions()}) async =>
      XFile('assets/img/person.png');
}

/// No device location in tests unless one is given.
void noLocation() => LocationService.current = () async => null;

SortData sampleSort({String decision = 'Donate', int score = 3, String itemType = 'Top / T-shirt'}) => SortData(
      sid: 'test-sort',
      front: null,
      back: null,
      tag: null,
      surveyData: SurveyData(reason: 'Not provided', timeOwning: 'Not provided', brand: 'Not provided', thrifted: false, style: 'Not provided', timesWorn: 'Not provided', price: 'Not provided'),
      manualInputData: ManualInputData(damage: false, damageType: const []),
      price: 20,
      decision: decision,
      conditionScore: score,
      itemType: itemType,
      materials: const [],
      resaleLow: 0,
      resaleHigh: 0,
      reason: 'It has some damage, but it is still wearable for someone else.',
    );

SortRecord record(String id, {String status = 'accepted', bool listed = false, String? claimedBy, String itemType = 'Sweater', String userId = 'someone', String? handoverHub}) => SortRecord(
      id: id,
      userId: userId,
      recommendation: 'Donate',
      status: status,
      conditionScore: 3,
      itemType: itemType,
      listed: listed,
      claimedBy: claimedBy,
      claimHub: claimedBy == null ? null : 'FabCycle drop-off bin',
      handoverHub: handoverHub,
    );

/// A stream that can be listened to again after a tab switch.
Stream<List<SortRecord>> records(List<SortRecord> list) => Stream.multi((c) => c.add(list));

/// Every piece of text on screen, for "this claim is gone" checks.
String screenText(WidgetTester tester) => tester
    .widgetList<RichText>(find.byType(RichText))
    .map((t) => t.text.toPlainText())
    .join('\n');

/// Tips and events held in memory, and what was posted or deleted.
class FakePosts extends CommunityPosts {
  FakePosts({List<Tip>? tips, List<CommunityEvent>? events, this.succeed = true})
      : tipList = tips ?? [],
        eventList = events ?? [];
  final List<Tip> tipList;
  final List<CommunityEvent> eventList;
  final bool succeed;
  final List<String> sharedTips = [];
  final List<String> submittedEvents = [];
  final List<String> deleted = [];

  @override
  Stream<List<Tip>> tips(String uid) => Stream.multi((c) => c.add(tipList));
  @override
  Stream<List<CommunityEvent>> events(String uid) => Stream.multi((c) => c.add(eventList));
  @override
  Future<bool> shareTip({required String uid, required String authorName, required String text}) async {
    sharedTips.add('$authorName: $text');
    return succeed;
  }

  final List<String> likes = [];
  @override
  Future<bool> setLike({required String tipId, required String uid, required bool liked}) async {
    likes.add('${liked ? '+' : '-'}$tipId');
    return succeed;
  }

  @override
  Future<bool> deleteTip(String id) async {
    deleted.add(id);
    return succeed;
  }

  @override
  Future<bool> submitEvent({required String uid, required String title, required String description, required String place, required DateTime startsAt, String? link}) async {
    submittedEvents.add(title);
    return succeed;
  }

  @override
  Future<bool> deleteEvent(String id) async {
    deleted.add(id);
    return succeed;
  }
}

Tip tip(String id, {String userId = 'someone', String status = 'approved', String text = 'Wash dark jeans inside out.', List<String> likedBy = const []}) =>
    Tip(id: id, userId: userId, authorName: userId == 'me' ? 'Sam' : 'Alex', text: text, status: status, createdAt: DateTime(2026, 11, 20), likedBy: likedBy);

/// A Resell result with a price range, item type and damage, so every part of the result card shows.
SortData resellSort() => SortData(
      sid: 'test-resell',
      front: null,
      back: null,
      tag: null,
      surveyData: SurveyData(reason: 'Not provided', timeOwning: 'Not provided', brand: 'Patagonia', thrifted: false, style: 'Not provided', timesWorn: 'Not provided', price: 'Not provided'),
      manualInputData: ManualInputData(damage: true, damageType: const ['Stain'], stainDamageLevel: 4),
      price: 90,
      decision: 'Resell',
      conditionScore: 4,
      itemType: 'Jacket / Coat',
      materials: const [],
      resaleLow: 30,
      resaleHigh: 45,
      reason: 'The stain is barely noticeable. Patagonia usually sells well secondhand.',
    );
