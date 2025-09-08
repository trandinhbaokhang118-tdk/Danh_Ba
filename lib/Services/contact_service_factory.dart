import 'package:flutter/foundation.dart' show kIsWeb;
import 'contact_service.dart';
// import 'realtime_contact_service.dart';
import 'service_registry.dart';

ContactService getContactService() {
  // Tránh dùng dart:io trên Web. Mặc định trả Fake để dev nhanh.
  if (kIsWeb) {
    // Web đã có firebase_options và khởi tạo trong main.dart → dùng chung Firestore service
    return ServiceRegistry.contacts;
  }
  // Tất cả nền tảng dùng chung Firestore service để đồng bộ đa trang/đa thiết bị
  // Dùng Firestore collection 'contact' / doc 'listcontact' / subcollection 'items'
  // theo yêu cầu để hiển thị và thêm liên hệ về Firestore
  return ServiceRegistry.contacts;
}
