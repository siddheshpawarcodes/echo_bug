import 'dart:io';

import 'package:flutter/material.dart';
import 'package:share_plus/share_plus.dart';

/// True, after telling the user, when a saved file is no longer on disk.
bool reportMissingFile(BuildContext context, String path) {
  if (File(path).existsSync()) return false;
  ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
    content: Text('File missing. It may have been moved or deleted.'),
  ));
  return true;
}

void shareSavedFile(BuildContext context, String path) {
  if (reportMissingFile(context, path)) return;
  SharePlus.instance.share(ShareParams(files: [XFile(path)]));
}
