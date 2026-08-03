import 'package:flutter/material.dart';
import 'package:hotel_booking_application/pages/signup.dart';
import 'package:hotel_booking_application/services/widget_support.dart';

class Onboarding extends StatefulWidget {
  const Onboarding({super.key});

  @override
  State<Onboarding> createState() => _OnboardingState();
}

class _OnboardingState extends State<Onboarding> {
  bool owner = true;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        child: Stack(
          children: [
            Image.asset(
              "assets/images/bg.png",
              height: MediaQuery.of(context).size.height,
              width: MediaQuery.of(context).size.width,
              fit: BoxFit.cover,
            ), // Image.asset

            Padding(
              padding: const EdgeInsets.only(
                top: 90.0,
                left: 20.0,
                right: 20.0,
              ), // EdgeInsets.only
              child: Column(
                children: [
                  // Title text
                  Text(
                    "Please select your role to get started:",
                    style: TextStyle(
                      color: Colors.black,
                      fontSize: 24.0,
                      fontWeight: FontWeight.bold,
                    ), // TextStyle
                  ), // Text

                  SizedBox(height: 40.0),

                  // ---------- "Looking for guests?" card ----------
                  GestureDetector(
                    onTap: () {
                      setState(() {
                        owner = true;
                      });
                    },
                    child: Material(
                      elevation: 6.0,
                      borderRadius: BorderRadius.circular(20),
                      child: Container(
                        padding: EdgeInsets.all(20),
                        width: MediaQuery.of(context).size.width,
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                            color: owner
                                ? Color.fromARGB(255, 0, 6, 10)
                                : Colors.transparent,
                            width: 2.0,
                          ),
                        ), // BoxDecoration
                        child: Row(
                          children: [
                            Container(
                              padding: EdgeInsets.all(10),
                              decoration: BoxDecoration(
                                border: Border.all(
                                  color: Color(0xff67C0FB),
                                  width: 2.0,
                                ), // Border.all
                                borderRadius: BorderRadius.circular(60),
                              ),
                              child: ClipOval(
                                child: Image.asset(
                                  "assets/images/hotel.png",
                                  width: 30,
                                  height: 30,
                                  fit: BoxFit.cover,
                                ),
                              ), // BoxDecoration
                            ),
                            SizedBox(width: 10),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    "Looking for guests?",
                                    style: AppWidget.normaltextstyle(20),
                                  ), // Text

                                  Text(
                                    "Easily find guests for your hotel.",
                                    style: TextStyle(
                                      color: Colors.grey[800],
                                      fontSize: 14.0,
                                    ),
                                  ), // Text
                                ],
                              ), // Column
                            ), // Expanded
                          ],
                        ), // Row
                      ), // Container
                    ), // Material
                  ), // GestureDetector

                  SizedBox(height: 20.0),

                  // ---------- "Looking for a hotel?" card ----------
                  GestureDetector(
                    onTap: () {
                      setState(() {
                        owner = false;
                      });
                    },
                    child: Material(
                      elevation: 6.0,
                      borderRadius: BorderRadius.circular(20),
                      child: Container(
                        padding: EdgeInsets.all(15),
                        width: MediaQuery.of(context).size.width,
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                            color: !owner
                                ? Color.fromARGB(255, 0, 6, 10)
                                : Colors.transparent,
                            width: 2.0,
                          ),
                        ), // BoxDecoration
                        child: Row(
                          children: [
                            Container(
                              padding: EdgeInsets.all(10),
                              decoration: BoxDecoration(
                                border: Border.all(
                                  color: Color(0xff67C0FB),
                                  width: 2.0,
                                ), // Border.all
                                borderRadius: BorderRadius.circular(60),
                              ), // BoxDecoration
                              child: Icon(
                                Icons.person,
                                color: Color.fromARGB(255, 21, 129, 202),
                                size: 30,
                              ),
                            ), // Container

                            SizedBox(width: 10.0),

                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    "Looking for a hotel?",
                                    style: AppWidget.normaltextstyle(20),
                                  ), //
                                  Text(
                                    "Join our platform to find and book the best hotels.",
                                    style: TextStyle(
                                      color: Colors.grey[800],
                                      fontSize: 14.0,
                                    ),
                                  ), // Text
                                ],
                              ), // Column
                            ), // Expanded
                          ],
                        ), // Row
                      ), // Container
                    ), // Material
                  ), // GestureDetector

                  Spacer(),

                  // ---------- "Next" button ----------
                  GestureDetector(
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) =>
                              SignUp(redirect: owner ? "Owner" : "User"),
                        ),
                      );
                    },
                    child: Container(
                      margin: EdgeInsets.only(bottom: 40.0),
                      height: 60,
                      width: MediaQuery.of(context).size.width,
                      decoration: BoxDecoration(
                        color: Color(0xff432277),
                        borderRadius: BorderRadius.circular(30),
                      ), // BoxDecoration
                      child: Center(
                        child: Text(
                          "Next",
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 24.0,
                            fontWeight: FontWeight.bold,
                          ), // TextStyle
                        ), // Text
                      ), // Center
                    ), // Container
                  ), // GestureDetector
                ],
              ), // Column
            ), // Padding
          ],
        ), // Stack
      ), // Container
    ); // Scaffold
  }
}
