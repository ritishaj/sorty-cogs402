import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:share_plus/share_plus.dart';

/// Opens the share sheet. Some browsers don't support sharing (or sharing
/// photos), so on failure the text is copied to the clipboard instead.
Future<void> shareOrCopy(BuildContext context, {required String text, List<XFile>? files}) async {
  final box = context.findRenderObject() as RenderBox?;
  final messenger = ScaffoldMessenger.of(context);
  final origin = box != null && box.hasSize ? box.localToGlobal(Offset.zero) & box.size : null;
  try {
    var result = await SharePlus.instance.share(ShareParams(text: text, files: files, sharePositionOrigin: origin));
    if (result.status == ShareResultStatus.unavailable && files != null) {
      // Browser can share text but not photos: try once more without the photo.
      result = await SharePlus.instance.share(ShareParams(text: text, sharePositionOrigin: origin));
    }
    if (result.status != ShareResultStatus.unavailable) return;
  } catch (_) {
    // fall through to the clipboard
  }
  await Clipboard.setData(ClipboardData(text: text));
  messenger.showSnackBar(const SnackBar(content: Text('Copied! Paste it into Instagram or Facebook and tag @dreamstill.')));
}
