# Tổng quan kiến trúc

- Tầng UI (Flutter Widgets): màn hình, state đơn giản, nhận dữ liệu qua service.
- Tầng Service: xử lý business, truy cập dữ liệu (Firestore/Firebase Auth), stream dữ liệu.
- Tầng Model: dữ liệu thuần (Contact, ContactList, ...).
- Firebase: Auth, Firestore (lists + items_{listId}).

Sơ đồ luồng đơn giản:
UI ⇄ Service ⇄ Firestore/Auth
