import 'package:file_picker/file_picker.dart';

/// Returns the chosen directory, or `null` when the user cancels.
Future<String?> selectFolder() async {
  final value = await FilePicker.platform.getDirectoryPath();
  if (value == null || value.trim().isEmpty) {
    return null;
  }
  return value;
}
