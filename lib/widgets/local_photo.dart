import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/painting.dart';
import 'package:image_picker/image_picker.dart';

/// Shows a photo the user just picked. On the web the picker returns a blob
/// URL instead of a file path, so it has to be loaded as a network image.
ImageProvider localPhoto(XFile photo) =>
    kIsWeb ? NetworkImage(photo.path) : FileImage(File(photo.path)) as ImageProvider;
