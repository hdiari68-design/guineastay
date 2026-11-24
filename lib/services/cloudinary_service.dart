import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:image_picker/image_picker.dart';

import '../config.dart';

/// Envoie les photos sur Cloudinary (gratuit) et renvoie leur adresse web.
class CloudinaryService {
  CloudinaryService._();

  static Future<String> envoyer(XFile photo) async {
    final uri = Uri.parse(
        'https://api.cloudinary.com/v1_1/$cloudinaryCloudName/image/upload');

    final requete = http.MultipartRequest('POST', uri)
      ..fields['upload_preset'] = cloudinaryUploadPreset
      ..fields['folder'] = 'guineastay'
      ..files.add(http.MultipartFile.fromBytes(
        'file',
        await photo.readAsBytes(),
        filename: photo.name,
      ));

    final reponse = await http.Response.fromStream(await requete.send());
    if (reponse.statusCode != 200) {
      throw Exception(
          'Envoi de la photo impossible (${reponse.statusCode}) : ${reponse.body}');
    }
    final json = jsonDecode(reponse.body) as Map<String, dynamic>;
    return json['secure_url'] as String;
  }
}
