import 'package:flutter/material.dart';
import 'package:hotel_booking_application/services/database.dart';
import 'package:hotel_booking_application/services/widget_support.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:hotel_booking_application/pages/detail_page.dart';

class CityHotel extends StatefulWidget {
  String city;
  CityHotel({required this.city});

  @override
  State<CityHotel> createState() => _CityHotelState();
}

class _CityHotelState extends State<CityHotel> {
  Stream? cityStream;
  getontheload() async {
    cityStream = await DatabaseMethods().getUserCityHotel(widget.city);
    setState(() {});
  }

  @override
  void initState() {
    super.initState();
    getontheload();
  }

  Widget allHotels() {
    return StreamBuilder(
      stream: cityStream,
      builder: (context, AsyncSnapshot snapshot) {
        return snapshot.hasData
            ? ListView.builder(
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
      appBar: AppBar(
        title: Text(widget.city, style: AppWidget.headlinetextstyle(28)),
      ),
      body: allHotels(),
    );
  }
}
