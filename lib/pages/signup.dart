import 'package:flutter/material.dart';
import 'package:hotel_booking_application/hotelowner/hotel_detail.dart';
import 'package:hotel_booking_application/pages/bottomnav.dart';
import 'package:hotel_booking_application/pages/home.dart';
import 'package:hotel_booking_application/pages/login.dart';
import 'package:hotel_booking_application/services/database.dart';
import 'package:hotel_booking_application/services/shared_pref.dart';
import 'package:hotel_booking_application/services/widget_support.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:random_string/random_string.dart';
import 'package:shared_preferences/shared_preferences.dart';

class SignUp extends StatefulWidget {
  String redirect;
  SignUp({required this.redirect});
  @override
  State<SignUp> createState() => _SignUpState();
}

class _SignUpState extends State<SignUp> {
  String email = "", password = "", name = "";
  TextEditingController namecontroller = TextEditingController();
  TextEditingController passwordcontroller = TextEditingController();
  TextEditingController mailcontroller = TextEditingController();

  Future<void> registration() async {
    if (passwordcontroller.text.isNotEmpty &&
        namecontroller.text.isNotEmpty &&
        mailcontroller.text.isNotEmpty) {
      try {
        UserCredential userCredential = await FirebaseAuth.instance
            .createUserWithEmailAndPassword(
              email: mailcontroller.text.trim(),
              password: passwordcontroller.text.trim(),
            );
        String id = randomAlphaNumeric(10);
        Map<String, dynamic> userInfoMap = {
          "Name": namecontroller.text,
          "Email": mailcontroller.text,
          "Id": id,
          "Role": widget.redirect == "Owner" ? "Owner" : "User",
          "Wallet": "0",
        };
        await SharedpreferenceHelper().saveUserName(namecontroller.text);
        await SharedpreferenceHelper().saveUserEmail(mailcontroller.text);
        await SharedpreferenceHelper().saveUserId(id);
        await DatabaseMethods().AddUserInfo(userInfoMap, id);
        await SharedpreferenceHelper().saveUserWallet("0");
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              backgroundColor: Colors.green,
              content: Text(
                "Registered Successfully!",
                style: TextStyle(fontSize: 20.0, fontWeight: FontWeight.bold),
              ),
            ),
          );
          widget.redirect == "Owner"
              ? Navigator.pushReplacement(
                  context,
                  MaterialPageRoute(builder: (context) => HotelDetail()),
                )
              : Navigator.pushReplacement(
                  context,
                  MaterialPageRoute(builder: (context) => BottomNav()),
                );
        }
      } on FirebaseAuthException catch (e) {
        if (e.code == "weak-password") {
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                backgroundColor: Colors.orangeAccent,
                content: Text(
                  "Password Provided is too Weak",
                  style: TextStyle(fontSize: 18.0),
                ),
              ),
            );
          }
        } else if (e.code == "email-already-in-use") {
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                backgroundColor: Colors.orangeAccent,
                content: Text(
                  "Account Already exists",
                  style: TextStyle(fontSize: 18.0),
                ),
              ),
            );
          }
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SingleChildScrollView(
        child: Container(
          margin: EdgeInsets.only(top: 40.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              GestureDetector(
                onTap: () {
                  if (namecontroller.text != "" &&
                      mailcontroller.text != "" &&
                      passwordcontroller.text != "") {
                    setState(() {
                      email = mailcontroller.text;
                      password = passwordcontroller.text;
                    });
                  }
                  registration();
                },
                child: Center(
                  child: Image.asset(
                    "assets/images/signup.png",
                    height: 250,
                    width: 300,
                    fit: BoxFit.cover,
                  ),
                ),
              ),
              SizedBox(height: 5.0),
              Center(
                child: Text("Sign Up", style: AppWidget.headlinetextstyle(25)),
              ),
              SizedBox(height: 5.0),
              Center(
                child: Text(
                  "Please enter your details to continue.",
                  style: AppWidget.normaltextstyle(17),
                ),
              ),
              SizedBox(height: 20),
              Padding(
                padding: const EdgeInsets.only(left: 30.0),
                child: Text("Name", style: AppWidget.normaltextstyle(20)),
              ),
              SizedBox(height: 10),
              Container(
                margin: EdgeInsets.only(left: 30, right: 30),
                decoration: BoxDecoration(
                  color: Color(0xFFececf8),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: TextField(
                  controller: namecontroller,
                  decoration: InputDecoration(
                    border: InputBorder.none,
                    prefixIcon: Icon(
                      Icons.person,
                      color: const Color.fromARGB(255, 31, 33, 146),
                    ),
                    hintText: "Enter Name",
                    hintStyle: AppWidget.normaltextstyle(18),
                  ),
                ),
              ),
              SizedBox(height: 20),
              Padding(
                padding: const EdgeInsets.only(left: 30.0),
                child: Text("Email", style: AppWidget.normaltextstyle(20)),
              ),
              SizedBox(height: 10),
              Container(
                margin: EdgeInsets.only(left: 30, right: 30),
                decoration: BoxDecoration(
                  color: Color(0xFFececf8),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: TextField(
                  controller: mailcontroller,
                  decoration: InputDecoration(
                    border: InputBorder.none,
                    prefixIcon: Icon(
                      Icons.mail,
                      color: Color.fromARGB(255, 31, 33, 146),
                    ),
                    hintText: "Enter Email",
                    hintStyle: AppWidget.normaltextstyle(18),
                  ),
                ),
              ),
              SizedBox(height: 20),
              Padding(
                padding: const EdgeInsets.only(left: 30.0),
                child: Text("Password", style: AppWidget.normaltextstyle(20)),
              ),
              SizedBox(height: 10),
              Container(
                margin: EdgeInsets.only(left: 30, right: 30),
                decoration: BoxDecoration(
                  color: Color(0xFFececf8),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: TextField(
                  obscureText: true,
                  controller: passwordcontroller,
                  decoration: InputDecoration(
                    border: InputBorder.none,
                    prefixIcon: Icon(
                      Icons.password,
                      color: Color.fromARGB(255, 31, 33, 146),
                    ),
                    hintText: "Enter Password",
                    hintStyle: AppWidget.normaltextstyle(18),
                  ),
                ),
              ),
              SizedBox(height: 30),
              GestureDetector(
                onTap: () async {
                  await registration();
                },
                child: Center(
                  child: Container(
                    height: 60,
                    decoration: BoxDecoration(
                      color: Colors.green,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    width: MediaQuery.of(context).size.width / 2,
                    child: Center(
                      child: Text(
                        "Sign Up",
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 23,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              SizedBox(height: 20),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    "Already have account? ",
                    style: AppWidget.normaltextstyle(18),
                  ),
                  GestureDetector(
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) =>
                              LogIn(redirect: widget.redirect),
                        ),
                      );
                    },
                    child: Text(
                      "LogIn",
                      style: AppWidget.headlinetextstyle(20),
                    ),
                  ),
                ],
              ),
              SizedBox(height: 60),
            ],
          ),
        ),
      ),
    );
  }
}
