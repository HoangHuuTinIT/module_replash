
import 'package:flutter_resplash_module/app/models/photo.dart';
import 'package:flutter_resplash_module/app/models/user.dart';
import 'package:nylo_framework/nylo_framework.dart';

class Collection extends Model {
  String? id;
  String? title;
  String? description; // THÊM TRƯỜNG MỚI
  int? totalPhotos;
  Photo? coverPhoto;
  User? user;

  Collection(
      {this.id,
        this.title,
        this.description, // THÊM VÀO CONSTRUCTOR
        this.totalPhotos,
        this.coverPhoto,
        this.user});

  Collection.fromJson(dynamic data) {
    id = data['id'];
    title = data['title'];
    description = data['description']; // THÊM LOGIC PARSE
    totalPhotos = data['total_photos'];
    if (data['cover_photo'] != null) {
      coverPhoto = Photo.fromJson(data['cover_photo']);
    }
    if (data['user'] != null) {
      user = User.fromJson(data['user']);
    }
  }

  @override
  toJson() => {
    "id": id,
    "title": title,
    "description": description, // THÊM VÀO TOJSON
    "total_photos": totalPhotos,
    "cover_photo": coverPhoto?.toJson(),
    "user": user?.toJson(),
  };
}