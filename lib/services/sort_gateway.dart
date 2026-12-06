import 'package:sorty/models/sort_data.dart';
import 'package:sorty/services/sort_service.dart';

/// How a save of an item and its photos ended.
enum SaveResult {
  saved,
  /// The item's details saved, but at least one photo didn't upload.
  photosMissing,
  /// The save failed, or couldn't be confirmed in time.
  failed,
}

/// One item being sorted. It lasts until the Sort screen is reset, so going
/// back and scanning again updates the same record.
class SortSession {
  SortSession(this.id);
  final String id;
  /// True once a record for [id] has been written (or is being written).
  bool created = false;
}

/// The saving the result screen needs. Tests swap in a fake.
class SortGateway {
  const SortGateway();

  Future<SaveResult> saveSort(SortData data, {required bool firstSave}) =>
      SortService.storeSortData(data, firstSave: firstSave);

  Future<SaveResult> retryPhotos(SortData data) => SortService.retryPhotos(data);

  Future<bool> recordOutcome(String sortId, String status, Map<String, dynamic> extra) =>
      SortService.recordOutcome(sortId, status, extra);

  /// The participant's own name for the item; null clears it.
  Future<bool> rename(String sortId, String? name) => SortService.updateSortData(sortId, {'name': name});
}
