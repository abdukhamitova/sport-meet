import 'dart:io';
import 'package:image_picker/image_picker.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class UploadService {
  static final _client = Supabase.instance.client;
  static final _picker = ImagePicker();

  static Future<File?> pickImage() async {
    final picked = await _picker.pickImage(
      source: ImageSource.gallery,
      maxWidth: 1080,
      maxHeight: 1080,
      imageQuality: 85,
    );
    if (picked == null) return null;
    return File(picked.path);
  }

  static Future<String?> uploadFile(File file, String folder) async {
    final userId = _client.auth.currentUser!.id;
    final ext = file.path.split('.').last;
    final path = '$userId/$folder/${DateTime.now().millisecondsSinceEpoch}.$ext';

    await _client.storage.from('uploads').upload(path, file);

    final url = _client.storage.from('uploads').getPublicUrl(path);
    return url;
  }

  static Future<String?> pickAndUpload(String folder) async {
    final file = await pickImage();
    if (file == null) return null;
    return uploadFile(file, folder);
  }
}
