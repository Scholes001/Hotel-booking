import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';

class DatabaseMethods {
  Future AddUserInfo(Map<String, dynamic> userInfoMap, String id) async {
    return await FirebaseFirestore.instanceFor(
      app: Firebase.app(),
      databaseId: 'hotel-booking-db',
    ).collection("users").doc(id).set(userInfoMap);
  }

  Future AddHotel(Map<String, dynamic> hotelinfoMap, String id) async {
    return await FirebaseFirestore.instanceFor(
      app: Firebase.app(),
      databaseId: 'hotel-booking-db',
    ).collection("Hotel").doc(id).set(hotelinfoMap);
  }

  Future<Stream<QuerySnapshot>> getallHotels() async {
    return FirebaseFirestore.instanceFor(
      app: Firebase.app(),
      databaseId: 'hotel-booking-db',
    ).collection("Hotel").snapshots();
  }

  Future AddUserBooking(
    Map<String, dynamic> userInfoMap,
    String id,
    String bookid,
  ) async {
    return await FirebaseFirestore.instanceFor(
          app: Firebase.app(),
          databaseId: 'hotel-booking-db',
        )
        .collection("users")
        .doc(id)
        .collection("Booking")
        .doc(bookid)
        .set(userInfoMap);
  }

  Future AddHotelOwnerBooking(
    Map<String, dynamic> userInfoMap,
    String id,
    String bookid,
  ) async {
    return await FirebaseFirestore.instanceFor(
          app: Firebase.app(),
          databaseId: 'hotel-booking-db',
        )
        .collection("Hotel")
        .doc(id)
        .collection("Booking")
        .doc(bookid)
        .set(userInfoMap);
  }

  Future addUserTransaction(Map<String, dynamic> userInfoMap, String id) async {
    return await FirebaseFirestore.instanceFor(
      app: Firebase.app(),
      databaseId: 'hotel-booking-db',
    ).collection("users").doc(id).collection("Transaction").add(userInfoMap);
  }

  Future<Stream<QuerySnapshot>> getUserbookings(String id) async {
    return FirebaseFirestore.instanceFor(
      app: Firebase.app(),
      databaseId: 'hotel-booking-db',
    ).collection("users").doc(id).collection("Booking").snapshots();
  }

  Future<Stream<QuerySnapshot>> getUserTransactions(String id) async {
    return FirebaseFirestore.instanceFor(
      app: Firebase.app(),
      databaseId: 'hotel-booking-db',
    ).collection("users").doc(id).collection("Transaction").snapshots();
  }

  Future<Stream<QuerySnapshot>> getUserCityHotel(String city) async {
    return FirebaseFirestore.instanceFor(
          app: Firebase.app(),
          databaseId: 'hotel-booking-db',
        )
        .collection("Hotel")
        .where("HotelCity", isEqualTo: city.toLowerCase())
        .snapshots();
  }

  Future<Map<String, dynamic>?> getUserDetails(String id) async {
    DocumentSnapshot snap = await FirebaseFirestore.instanceFor(
      app: Firebase.app(),
      databaseId: 'hotel-booking-db',
    ).collection("users").doc(id).get();
    return snap.data() as Map<String, dynamic>?;
  }

  Future<Stream<QuerySnapshot>> getHotelBookings(String id) async {
    return FirebaseFirestore.instanceFor(
      app: Firebase.app(),
      databaseId: 'hotel-booking-db',
    ).collection("Hotel").doc(id).collection("Booking").snapshots();
  }

  Future<Stream<QuerySnapshot>> getAdminbookings(String id) async {
    return FirebaseFirestore.instanceFor(
      app: Firebase.app(),
      databaseId: 'hotel-booking-db',
    ).collection("Hotel").doc(id).collection("Booking").snapshots();
  }

  // Looks up the Hotel document whose "Id" field matches the owner's
  // user ID, and returns that document's actual Firestore doc ID
  // (the random one), or null if no matching hotel is found.
  Future<String?> getHotelDocIdForOwner(String ownerId) async {
    final snapshot = await FirebaseFirestore.instanceFor(
      app: Firebase.app(),
      databaseId: 'hotel-booking-db',
    ).collection("Hotel").where("Id", isEqualTo: ownerId).limit(1).get();

    if (snapshot.docs.isEmpty) return null;
    return snapshot.docs.first.id;
  }

  Future<QuerySnapshot> getUserbyemail(String email) async {
    return await FirebaseFirestore.instance
        .collection("users")
        .where("Email", isEqualTo: email)
        .get();
  }

  Future updateWallet(String id, String walletamount) async {
    return await FirebaseFirestore.instanceFor(
      app: Firebase.app(),
      databaseId: 'hotel-booking-db',
    ).collection("users").doc(id).update({"Wallet": walletamount});
  }
}
