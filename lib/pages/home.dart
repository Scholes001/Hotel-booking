import 'package:flutter/material.dart';
import 'package:hotel_booking_application/pages/city_hotel.dart';
import 'package:hotel_booking_application/pages/detail_page.dart';
import 'package:hotel_booking_application/services/widget_support.dart';
import 'package:hotel_booking_application/services/database.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class Home extends StatefulWidget {
  const Home({super.key});

  @override
  State<Home> createState() => _HomeState();
}

class _HomeState extends State<Home> {
  Stream? hotelStream;

  getontheload() async {
    hotelStream = await DatabaseMethods().getallHotels();
    setState(() {});
  }

  @override
  void initState() {
    super.initState();
    getontheload();
    getCityCounts();
  }

  int? mumbaicount, newyorkcount, balicount, dubaicount;

  Future<void> getCityCounts() async {
    final firestore = FirebaseFirestore.instance;

    // Count documents where city == 'Mumbai'
    final mumbaiQuerySnapshot = await firestore
        .collection('Hotel')
        .where('HotelCity', isEqualTo: 'mumbai')
        .get();

    mumbaicount = mumbaiQuerySnapshot.docs.length;

    // Count documents where city == 'New York'
    final newYorkQuerySnapshot = await firestore
        .collection('Hotel')
        .where('HotelCity', isEqualTo: 'newyork')
        .get();

    newyorkcount = newYorkQuerySnapshot.docs.length;
    final BaliQuerySnapshot = await firestore
        .collection('Hotel')
        .where('HotelCity', isEqualTo: 'bali')
        .get();

    balicount = BaliQuerySnapshot.docs.length;

    final DubaiQuerySnapshot = await firestore
        .collection('Hotel')
        .where('HotelCity', isEqualTo: 'dubai')
        .get();

    dubaicount = DubaiQuerySnapshot.docs.length;

    print('Number of hotels in Mumbai: $mumbaicount');
    print('Number of hotels in New York: $newyorkcount');
    print('Number of hotels in New York: $balicount');

    setState(() {});
  }

  Widget allHotels() {
    return StreamBuilder(
      stream: hotelStream,
      builder: (context, AsyncSnapshot snapshot) {
        return snapshot.hasData
            ? ListView.builder(
                scrollDirection: Axis.horizontal,

                shrinkWrap: true,
                itemCount: snapshot.data.docs.length,
                itemBuilder: (context, index) {
                  DocumentSnapshot ds = snapshot.data.docs[index];
                  return GestureDetector(
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => DetailPage(
                            bathroom: ds["Bathroom"],
                            desc: ds["hotelDesc"],
                            hdtv: ds["HDTV"],
                            kitchen: ds["Kitchen"],
                            name: ds["hotelName"],
                            price: ds["hotelCharges"],
                            wifi: ds["WiFi"],
                            hotelid: ds.id,
                          ),
                        ),
                      );
                    },
                    child: Container(
                      margin: EdgeInsets.only(
                        left: 20.0,
                        bottom: 8.0,
                        right: 20,
                        top: 2,
                      ),
                      child: Material(
                        elevation: 2.0,
                        borderRadius: BorderRadius.circular(30),
                        child: Container(
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(30),
                          ), // BoxDecoration
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              ClipRRect(
                                borderRadius: BorderRadius.circular(30),
                                child: Image.asset(
                                  ds["Image"],
                                  width:
                                      MediaQuery.of(context).size.width / 1.1,
                                  fit: BoxFit.cover,
                                  height: 200,
                                ),
                              ), // Image.asset
                              ClipRRect(),
                              SizedBox(height: 10.0),
                              Padding(
                                padding: const EdgeInsets.only(
                                  left: 20.0,
                                  right: 30,
                                ),
                                child: SizedBox(
                                  width:
                                      MediaQuery.of(context).size.width * 0.75,
                                  child: Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,

                                    children: [
                                      Text(
                                        ds["hotelName"],

                                        style: AppWidget.headlinetextstyle(
                                          22.0,
                                        ),
                                      ), // Text
                                      // SizedBox
                                      Text(
                                        "\$" + ds["hotelCharges"],
                                        style: AppWidget.headlinetextstyle(
                                          25.0,
                                        ),
                                      ), //
                                    ],
                                  ),
                                ),
                              ),

                              Padding(
                                padding: const EdgeInsets.only(
                                  left: 20.0,
                                  bottom: 10,
                                ),
                                child: Row(
                                  children: [
                                    Icon(
                                      Icons.location_on,
                                      color: Colors.blue,
                                      size: 25.0,
                                    ), // Icon
                                    SizedBox(width: 5.0),
                                    Text(
                                      ds["hotelAddress"],
                                      style: AppWidget.normaltextstyle(18.0),
                                    ), // Text
                                  ],
                                ), // Row
                              ), // Padding
                            ],
                          ), // Column
                        ), // Container
                      ),
                    ),
                  );
                },
              ) // ListView.builder
            : Container();
      },
    ); // StreamBuilder
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color.fromARGB(255, 244, 241, 241),
      body: Container(
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Stack(
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.only(
                      bottomLeft: Radius.circular(40),
                      bottomRight: Radius.circular(40),
                    ),
                    child: Image.asset(
                      "assets/images/home.jpg",
                      width: MediaQuery.of(context).size.width,
                      height: 280,
                      fit: BoxFit.cover,
                    ),
                  ),
                  Container(
                    padding: EdgeInsets.only(top: 40.0, left: 20.0),
                    width: MediaQuery.of(context).size.width,
                    height: 280,
                    decoration: BoxDecoration(
                      color: const Color.fromARGB(97, 0, 0, 0),
                      borderRadius: BorderRadius.only(
                        bottomLeft: Radius.circular(40),
                        bottomRight: Radius.circular(40),
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Icon(Icons.location_on, color: Colors.white),
                            SizedBox(width: 10.0),
                            Text(
                              "USA, Miami",
                              style: AppWidget.whitetextstyle(20.0),
                            ),
                          ],
                        ),
                        SizedBox(height: 30.0),
                        Text(
                          "Hey, Scholes! Tell us where you want to go",
                          style: AppWidget.whitetextstyle(24.0),
                        ),
                        SizedBox(height: 20.0),
                        Container(
                          padding: EdgeInsets.only(bottom: 5.0, top: 5.0),
                          margin: EdgeInsets.only(right: 20.0),
                          width: MediaQuery.of(context).size.width,
                          decoration: BoxDecoration(
                            color: const Color.fromARGB(103, 255, 255, 255),
                            borderRadius: BorderRadius.circular(30),
                          ),
                          child: TextField(
                            decoration: InputDecoration(
                              border: InputBorder.none,
                              prefixIcon: Icon(
                                Icons.search,
                                color: Colors.white,
                              ),
                              hintText: "Search Places...",
                              hintStyle: AppWidget.whitetextstyle(20),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              SizedBox(height: 15.0),
              Padding(
                padding: const EdgeInsets.only(left: 20.0),
                child: Text(
                  "The most relevant",
                  style: AppWidget.headlinetextstyle(22.0),
                ),
              ),
              SizedBox(height: 5.0),
              Container(height: 290, child: allHotels()),

              SizedBox(height: 20.0),
              Padding(
                padding: const EdgeInsets.only(left: 20.0),
                child: Text(
                  "Discover new places",
                  style: AppWidget.headlinetextstyle(22.0),
                ),
              ),
              SizedBox(height: 20.0),
              Container(
                margin: EdgeInsets.only(left: 20.0),
                height: 275,
                child: ListView(
                  scrollDirection: Axis.horizontal,

                  children: [
                    GestureDetector(
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => CityHotel(city: "Mumbai"),
                          ),
                        );
                      },
                      child: Container(
                        margin: EdgeInsets.only(bottom: 5.0),
                        child: Material(
                          elevation: 2.0,
                          borderRadius: BorderRadius.circular(30),
                          child: Container(
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(30),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                ClipRRect(
                                  borderRadius: BorderRadius.circular(30),
                                  child: Image.asset(
                                    "assets/images/mumbai.jpg",
                                    height: 200,
                                    width: 180,
                                    fit: BoxFit.cover,
                                  ),
                                ),
                                SizedBox(height: 10.0),
                                Padding(
                                  padding: const EdgeInsets.only(left: 20.0),
                                  child: Text(
                                    "Mumbai",
                                    style: AppWidget.headlinetextstyle(20.0),
                                  ),
                                ),
                                Padding(
                                  padding: const EdgeInsets.only(left: 20.0),
                                  child: Row(
                                    children: [
                                      Icon(Icons.hotel, color: Colors.blue),
                                      SizedBox(width: 5.0),
                                      Text(
                                        "10 Hotels",
                                        style: AppWidget.normaltextstyle(18.0),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                    GestureDetector(
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => CityHotel(city: "NewYork"),
                          ),
                        );
                      },
                      child: Container(
                        margin: EdgeInsets.only(left: 20.0, bottom: 5.0),
                        child: Material(
                          elevation: 2.0,
                          borderRadius: BorderRadius.circular(30),
                          child: Container(
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(30),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                ClipRRect(
                                  borderRadius: BorderRadius.circular(30),
                                  child: Image.asset(
                                    "assets/images/newyork.jpg",
                                    height: 200,
                                    width: 180,
                                    fit: BoxFit.cover,
                                  ),
                                ),
                                SizedBox(height: 10.0),
                                Padding(
                                  padding: const EdgeInsets.only(left: 20.0),
                                  child: Text(
                                    "NewYork",
                                    style: AppWidget.headlinetextstyle(20.0),
                                  ),
                                ),
                                Padding(
                                  padding: const EdgeInsets.only(left: 20.0),
                                  child: Row(
                                    children: [
                                      Icon(Icons.hotel, color: Colors.blue),
                                      SizedBox(width: 5.0),
                                      Text(
                                        "8 Hotels",
                                        style: AppWidget.normaltextstyle(18.0),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                    Container(
                      margin: EdgeInsets.only(left: 20.0, bottom: 5.0),
                      child: Material(
                        elevation: 2.0,
                        borderRadius: BorderRadius.circular(30),
                        child: Container(
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(30),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              ClipRRect(
                                borderRadius: BorderRadius.circular(30),
                                child: Image.asset(
                                  "assets/images/bali.jpg",
                                  height: 200,
                                  width: 180,
                                  fit: BoxFit.cover,
                                ),
                              ),
                              SizedBox(height: 10.0),
                              Padding(
                                padding: const EdgeInsets.only(left: 20.0),
                                child: Text(
                                  "Bali",
                                  style: AppWidget.headlinetextstyle(20.0),
                                ),
                              ),
                              Padding(
                                padding: const EdgeInsets.only(left: 20.0),
                                child: Row(
                                  children: [
                                    Icon(Icons.hotel, color: Colors.blue),
                                    SizedBox(width: 5.0),
                                    Text(
                                      "10 Hotels",
                                      style: AppWidget.normaltextstyle(18.0),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                    Container(
                      margin: EdgeInsets.only(
                        left: 20.0,
                        bottom: 5.0,
                        right: 15.0,
                      ),
                      child: Material(
                        elevation: 2.0,
                        borderRadius: BorderRadius.circular(30),
                        child: Container(
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(30),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              ClipRRect(
                                borderRadius: BorderRadius.circular(30),
                                child: Image.asset(
                                  "assets/images/dubai.jpg",
                                  height: 200,
                                  width: 180,
                                  fit: BoxFit.cover,
                                ),
                              ),
                              SizedBox(height: 10.0),
                              Padding(
                                padding: const EdgeInsets.only(left: 20.0),
                                child: Text(
                                  "Dubai",
                                  style: AppWidget.headlinetextstyle(20.0),
                                ),
                              ),
                              Padding(
                                padding: const EdgeInsets.only(left: 20.0),
                                child: Row(
                                  children: [
                                    Icon(Icons.hotel, color: Colors.blue),
                                    SizedBox(width: 5.0),
                                    Text(
                                      "7 Hotels",
                                      style: AppWidget.normaltextstyle(18.0),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              SizedBox(height: 50.0),
            ],
          ),
        ),
      ),
    );
  }
}
