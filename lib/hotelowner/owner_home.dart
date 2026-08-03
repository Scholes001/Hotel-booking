import 'package:hotel_booking_application/services/widget_support.dart';
import 'package:hotel_booking_application/services/database.dart';
import 'package:hotel_booking_application/services/shared_pref.dart';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:intl/intl.dart';

class OwnerHome extends StatefulWidget {
  const OwnerHome({super.key});

  @override
  State<OwnerHome> createState() => _OwnerHomeState();
}

class _OwnerHomeState extends State<OwnerHome> {
  String? id, name;

  getonthesharedpref() async {
    id = await SharedpreferenceHelper().getUserId();
    name = await SharedpreferenceHelper().getUserName();
    bookingStream = await DatabaseMethods().getAdminbookings(id!);
    setState(() {});
  }

  @override
  void initState() {
    super.initState();
    getonthesharedpref();
    getontheload();
  }

  String? hotelId;
  Stream? bookingStream;
  String ownerName = "there";

  getontheload() async {
    final ownerId = await SharedpreferenceHelper().getUserId();
    final name = await SharedpreferenceHelper().getUserName();

    // The Hotel document's own ID is a random string, not the owner's
    // user ID. The owner's user ID is stored in the "Id" field on the
    // Hotel document itself, so we look it up first.
    hotelId = await DatabaseMethods().getHotelDocIdForOwner(ownerId!);

    if (hotelId != null) {
      bookingStream = await DatabaseMethods().getHotelBookings(hotelId!);
    }

    setState(() {
      if (name != null && name.isNotEmpty) {
        ownerName = name;
      }
    });
  }

  // Safely turn any Firestore value (String, int, double, null) into a display string.
  String asText(dynamic value, {String fallback = ""}) {
    if (value == null) return fallback;
    return value.toString();
  }

  // `incoming` decides which list this builds: true = today/future bookings,
  // false = bookings strictly before today. There's no separate "past" flag —
  // a booking is either incoming or it isn't.
  Widget allAdminBookings({required bool incoming}) {
    if (bookingStream == null) {
      return Center(
        child: Text(
          "No hotel found for this account yet",
          style: AppWidget.normaltextstyle(18.0),
        ),
      );
    }

    return StreamBuilder(
      stream: bookingStream,
      builder: (context, AsyncSnapshot snapshot) {
        if (!snapshot.hasData || snapshot.data.docs.isEmpty) {
          return Center(
            child: Text(
              "No Bookings Found",
              style: AppWidget.normaltextstyle(18.0),
            ),
          );
        }

        final format = DateFormat('dd, MMM yyyy');
        final now = DateTime.now();
        final today = DateTime(now.year, now.month, now.day);

        // Filter docs based on incoming/past + checkin date (date-only comparison)
        final filteredDocs = snapshot.data.docs.where((doc) {
          DocumentSnapshot ds = doc;
          DateTime checkInDate;
          try {
            checkInDate = format.parse(ds["CheckIn"]);
          } catch (e) {
            return false; // skip if date can't be parsed
          }

          final checkInDay = DateTime(
            checkInDate.year,
            checkInDate.month,
            checkInDate.day,
          );

          if (incoming) {
            return !checkInDay.isBefore(today); // today or future
          } else {
            return checkInDay.isBefore(today); // strictly before today
          }
        }).toList();

        if (filteredDocs.isEmpty) {
          return Center(
            child: Text(
              incoming ? "No Incoming Bookings" : "No Past Bookings",
              style: AppWidget.normaltextstyle(18.0),
            ),
          );
        }

        return ListView.builder(
          scrollDirection: Axis.vertical,
          shrinkWrap: true,
          itemCount: filteredDocs.length,
          itemBuilder: (context, index) {
            DocumentSnapshot ds = filteredDocs[index];
            return bookingCard(ds);
          },
        );
      },
    );
  }

  // Renders a single booking document as a card. Used by allAdminBookings().
  Widget bookingCard(DocumentSnapshot ds) {
    final data = ds.data() as Map<String, dynamic>;

    final username = asText(data["Username"], fallback: "Guest");
    final checkIn = asText(data["CheckIn"]);
    final checkOut = asText(data["CheckOut"]);
    final guests = asText(data["Guests"], fallback: "0");
    final total = asText(data["Total"], fallback: "0");

    return Padding(
      padding: const EdgeInsets.only(bottom: 12.0),
      child: Material(
        elevation: 2.0,
        borderRadius: BorderRadius.circular(15),
        child: Container(
          padding: EdgeInsets.all(15),
          width: double.infinity,
          decoration: BoxDecoration(
            color: Color(0xFFececf8),
            borderRadius: BorderRadius.circular(15),
          ),
          child: Row(
            children: [
              Icon(Icons.person, color: Colors.blue, size: 30.0),
              SizedBox(width: 8.0),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(username, style: AppWidget.headlinetextstyle(18.0)),
                    SizedBox(height: 4),
                    Text(
                      "$checkIn to $checkOut",
                      style: AppWidget.normaltextstyle(14.0),
                    ),
                    SizedBox(height: 4),
                    Row(
                      children: [
                        Icon(Icons.group, color: Colors.blue, size: 20.0),
                        SizedBox(width: 4),
                        Text(guests, style: AppWidget.normaltextstyle(16.0)),
                        SizedBox(width: 10),
                        Icon(
                          Icons.monetization_on,
                          color: Colors.blue,
                          size: 20.0,
                        ),
                        SizedBox(width: 4),
                        Text(
                          "\$$total",
                          style: AppWidget.normaltextstyle(16.0),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SingleChildScrollView(
        child: Container(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Stack(
                children: [
                  Container(
                    child: Image.asset(
                      "assets/images/home.jpg",
                      width: MediaQuery.of(context).size.width,
                      height: 280,
                      fit: BoxFit.cover,
                    ),
                  ),
                  Container(
                    width: MediaQuery.of(context).size.width,
                    height: 280,
                    decoration: BoxDecoration(
                      color: const Color.fromARGB(83, 0, 0, 0),
                    ),
                  ),
                  Container(
                    margin: EdgeInsets.only(top: 40.0, left: 20.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Image.asset(
                              "assets/images/wave.png",
                              height: 40,
                              width: 40,
                              fit: BoxFit.cover,
                            ),
                            SizedBox(width: 10.0),
                            Text(
                              "Hello, " + name!,
                              style: AppWidget.boldwhitetextstyle(22.0),
                            ),
                          ],
                        ),
                        Text(
                          "ready to welcome\nyour next guest?",
                          style: AppWidget.whitetextstyle(24.0),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              // Pulled up to overlap the bottom of the hero image.
              // Transform.translate is used instead of a negative margin,
              // since Flutter's Container rejects negative margins outright.
              Transform.translate(
                offset: const Offset(0, -30.0),
                child: Container(
                  width: MediaQuery.of(context).size.width,
                  padding: const EdgeInsets.fromLTRB(20.0, 30.0, 20.0, 20.0),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: const BorderRadius.only(
                      topLeft: Radius.circular(30.0),
                      topRight: Radius.circular(30.0),
                    ),
                  ),

                  child: Column(
                    children: [
                      SizedBox(height: 1),

                      Container(
                        height: MediaQuery.of(context).size.height / 1.68,
                        child: allAdminBookings(incoming: true),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
