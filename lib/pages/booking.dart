import 'package:flutter/material.dart';
import 'package:hotel_booking_application/services/database.dart';
import 'package:hotel_booking_application/services/shared_pref.dart';
import 'package:hotel_booking_application/services/widget_support.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:intl/intl.dart';

class Booking extends StatefulWidget {
  const Booking({super.key});

  @override
  State<Booking> createState() => _BookingState();
}

class _BookingState extends State<Booking> {
  String? id;
  Stream? bookingStream;
  bool incoming = true, past = false;

  @override
  void initState() {
    super.initState();
    getontheload();
  }

  getontheload() async {
    id = await SharedpreferenceHelper().getUserId();
    bookingStream = await DatabaseMethods().getUserbookings(id!);
    setState(() {});
  }

  Widget bookingCard(DocumentSnapshot ds) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10.0),
      child: Material(
        elevation: 1.5,
        borderRadius: BorderRadius.circular(10),
        child: Container(
          padding: EdgeInsets.all(10),
          width: MediaQuery.of(context).size.width,
          decoration: BoxDecoration(
            color: Color(0xFFececf8),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(10),
                child: Image.asset(
                  "assets/images/hotel1.jpg",
                  height: 120,
                  width: 100,
                  fit: BoxFit.cover,
                ),
              ),
              SizedBox(width: 10.0),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(Icons.hotel, color: Colors.blue, size: 24.0),
                        SizedBox(width: 6.0),
                        Expanded(
                          child: Text(
                            ds["HotelName"] ?? "N/A",
                            style: AppWidget.normaltextstyle(16.0),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: 6),
                    Row(
                      children: [
                        Icon(
                          Icons.calendar_month,
                          color: Colors.blue,
                          size: 24.0,
                        ),
                        SizedBox(width: 6.0),
                        Expanded(
                          child: Text(
                            (ds["CheckIn"] ?? "") +
                                " to " +
                                (ds["CheckOut"] ?? ""),
                            style: AppWidget.normaltextstyle(14.0),
                            softWrap: true,
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: 6),
                    Row(
                      children: [
                        Icon(Icons.group, color: Colors.blue, size: 24.0),
                        SizedBox(width: 6.0),
                        Text(
                          ds["Guests"] ?? "0",
                          style: AppWidget.headlinetextstyle(16),
                        ),
                        SizedBox(width: 10),
                        Icon(
                          Icons.monetization_on,
                          color: Colors.blue,
                          size: 24.0,
                        ),
                        SizedBox(width: 6),
                        Text(
                          "\$" + (ds["Total"] ?? "0"),
                          style: AppWidget.headlinetextstyle(16),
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

  Widget allUserBookings() {
    return StreamBuilder(
      stream: bookingStream,
      builder: (context, AsyncSnapshot snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return Center(child: CircularProgressIndicator());
        }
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
          } else if (past) {
            return checkInDay.isBefore(today); // strictly before today
          }
          return false;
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("BOOKINGS", style: AppWidget.headlinetextstyle(30)),
      ),
      body: Container(
        margin: EdgeInsets.only(left: 20, right: 20, top: 20),
        child: Column(
          children: [
            Row(
              children: [
                // Incoming Bookings Tab
                GestureDetector(
                  onTap: () {
                    setState(() {
                      incoming = true;
                      past = false;
                    });
                  },
                  child: Material(
                    elevation: incoming ? 5.0 : 0,
                    borderRadius: BorderRadius.circular(10),
                    child: Container(
                      width: 150,
                      padding: EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: Color(0xFFececf8),
                        borderRadius: BorderRadius.circular(10),
                        border: incoming
                            ? Border.all(color: Colors.blue, width: 2)
                            : null,
                      ),
                      child: Column(
                        children: [
                          Image.asset(
                            "assets/images/incoming.png",
                            height: 100,
                            width: 100,
                            fit: BoxFit.cover,
                          ),
                          SizedBox(height: 10),
                          Text(
                            "Incoming\nBookings",
                            textAlign: TextAlign.center,
                            style: incoming
                                ? AppWidget.headlinetextstyle(20)
                                : AppWidget.normaltextstyle(20),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                SizedBox(width: 20),
                // Past Bookings Tab
                GestureDetector(
                  onTap: () {
                    setState(() {
                      past = true;
                      incoming = false;
                    });
                  },
                  child: Material(
                    elevation: past ? 5.0 : 0,
                    borderRadius: BorderRadius.circular(10),
                    child: Container(
                      width: 150,
                      padding: EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: Color(0xFFececf8),
                        borderRadius: BorderRadius.circular(10),
                        border: past
                            ? Border.all(color: Colors.blue, width: 2)
                            : null,
                      ),
                      child: Column(
                        children: [
                          Image.asset(
                            "assets/images/past.png",
                            height: 100,
                            width: 100,
                            fit: BoxFit.cover,
                          ),
                          SizedBox(height: 10),
                          Text(
                            "Past\nBookings",
                            textAlign: TextAlign.center,
                            style: past
                                ? AppWidget.headlinetextstyle(20)
                                : AppWidget.normaltextstyle(20),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
            SizedBox(height: 20.0),
            Expanded(child: allUserBookings()),
          ],
        ),
      ),
    );
  }
}
