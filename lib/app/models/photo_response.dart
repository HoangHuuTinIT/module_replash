
import 'package:flutter_resplash_module/app/models/photo.dart';

class PhotoResponse {
  final List<Photo> photos;
  final String? nextPageUrl;

  PhotoResponse({required this.photos, this.nextPageUrl});
}