import 'package:cloud_firestore/cloud_firestore.dart'; // kêt nối clouad_firestore từ firebase
import '../Models/contact.dart'; // thêm liên hệ liên lạc đẩy lên firestore

class FirestoreService { // lớp thao tác CRUD với firestore
  final CollectionReference _contactsRef = 
  FirebaseFirestore.instance.collection('contacts'); // tạo tham chiều collection contacts, all thao tác thực hiện trên đây

//Thêm liên hệ mới vào firestore
  Future <void> addContact(Contact contact) async{
    await _contactsRef.add(contact.toMap()); // thêm liên hệ mới vào firestore dưới dạng MAP(Json) trên collection contacts
  } 

  // Lấy ds theo realtime
  Stream<List<Contact>> getContacts(){
    return _contactsRef.snapshots().map((snapshort){ // lấy luồng dữ liệu realtime từ firestore
      return snapshort.docs.map((doc){ // duyệt qua từng liên hệ
        return Contact.fromMap(doc.id, doc.data() as Map<String, dynamic>); // chuyển từ Map sang đối tượng Contact
      }).toList(); // chuyển đối tượng Contact sang danh sách
    });
  }   

  // xóa liên hệ
  Future<void> deleteContact(String id) async{
    await _contactsRef.doc(id).delete(); // xóa liên hệ theo id
  }

  // cập nhật yêu thích
  Future <void> updateFavorite(String id, bool isFavorite ) async {
    await _contactsRef.doc(id).update({'isFavorite': isFavorite}); // cập nhật trạng thái cho từng favorite tương ứng với id
  }

  // cập nhật liên hệ
  Future <void> updateContact(String id, Contact contact) async {
    await _contactsRef.doc(id).update(contact.toMap()); // cập nhật liên hệ tương ứng với id
  }

  // lấy liên hệ theo id
 Stream<List<Contact>> searchContacts(String keyword) {
    return _contactsRef.snapshots().map((snapshot) {
      return snapshot.docs
          .map((doc) {
            return Contact.fromMap(doc.id, doc.data() as Map<String, dynamic>);
          })
          .where(
            (contact) =>
                contact.name.toLowerCase().contains(keyword.toLowerCase()),
          )
          .toList();
    });
  }

}