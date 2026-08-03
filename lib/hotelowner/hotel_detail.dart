import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter/material.dart';
import 'package:hotel_booking_application/hotelowner/owner_home.dart';
import 'package:hotel_booking_application/services/database.dart';
import 'package:hotel_booking_application/services/shared_pref.dart';
import 'package:hotel_booking_application/services/widget_support.dart';
import 'dart:io';
import 'package:image_picker/image_picker.dart';
import 'package:random_string/random_string.dart';

class HotelDetail extends StatefulWidget {
  const HotelDetail({super.key});

  @override
  State<HotelDetail> createState() => _HotelDetailState();
}

class _HotelDetailState extends State<HotelDetail> {
  bool isChecked = false,
      isChecked1 = false,
      isChecked2 = false,
      isChecked3 = false;

  String? id;

  getonthesharedpref() async {
    id = await SharedpreferenceHelper().getUserId();
    setState(() {});
  }

  @override
  void initState() {
    super.initState();
    getonthesharedpref();
  }

  File? selectedImage;
  final ImagePicker _picker = ImagePicker();

  TextEditingController hotelnamecontroller = new TextEditingController();
  TextEditingController hotelchargescontroller = new TextEditingController();
  TextEditingController hoteladdresscontroller = new TextEditingController();
  TextEditingController hoteldesccontroller = new TextEditingController();
  TextEditingController hotelcitycontroller = new TextEditingController();
  Future getImage() async {
    var image = await _picker.pickImage(source: ImageSource.gallery);
    selectedImage = File(image!.path);
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.blue,
      body: Container(
        margin: EdgeInsets.only(top: 40),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text("Hotel Details", style: AppWidget.boldwhitetextstyle(26)),
              ],
            ),
            SizedBox(height: 20.0),
            Expanded(
              child: Container(
                padding: EdgeInsets.only(left: 20, right: 20),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.only(
                    topLeft: Radius.circular(30),
                    topRight: Radius.circular(30),
                  ),
                ),
                width: MediaQuery.of(context).size.width,
                child: SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SizedBox(height: 20),
                      selectedImage != null
                          ? Center(
                              child: Container(
                                height: 200,
                                width: 200,
                                child: ClipRRect(
                                  borderRadius: BorderRadius.circular(20),
                                  child: Image.file(
                                    selectedImage!,
                                    fit: BoxFit.cover,
                                  ),
                                ),
                              ),
                            )
                          : GestureDetector(
                              onTap: () {
                                getImage();
                              },
                              child: Center(
                                child: Container(
                                  height: 200,
                                  width: 200,
                                  decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(20),
                                    border: Border.all(
                                      width: 2.0,
                                      color: Colors.black45,
                                    ),
                                  ),
                                  child: Icon(
                                    Icons.camera_alt,
                                    color: Colors.blue,
                                    size: 35.0,
                                  ),
                                ),
                              ),
                            ),
                      SizedBox(height: 20),
                      Text("Hotel Name", style: AppWidget.normaltextstyle(20)),
                      SizedBox(height: 5),
                      Container(
                        padding: EdgeInsets.only(left: 20),
                        decoration: BoxDecoration(
                          color: Color(0xFFececf8),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: TextField(
                          controller: hotelnamecontroller,
                          decoration: InputDecoration(
                            border: InputBorder.none,
                            hintText: "Enter Hotel Name",
                            hintStyle: AppWidget.normaltextstyle(18),
                          ),
                        ),
                      ),
                      SizedBox(height: 20),
                      Text(
                        "Hotel Room Charges",
                        style: AppWidget.normaltextstyle(20),
                      ),
                      SizedBox(height: 5),
                      Container(
                        padding: EdgeInsets.only(left: 20),
                        decoration: BoxDecoration(
                          color: Color(0xFFececf8),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: TextField(
                          controller: hotelchargescontroller,
                          decoration: InputDecoration(
                            border: InputBorder.none,
                            hintText: "Enter Room Charges",
                            hintStyle: AppWidget.normaltextstyle(18),
                          ),
                        ),
                      ),
                      SizedBox(height: 20),
                      Text(
                        "Hotel Address",
                        style: AppWidget.normaltextstyle(20),
                      ),
                      SizedBox(height: 5),
                      Container(
                        padding: EdgeInsets.only(left: 20),
                        decoration: BoxDecoration(
                          color: Color(0xFFececf8),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: TextField(
                          controller: hoteladdresscontroller,
                          decoration: InputDecoration(
                            border: InputBorder.none,
                            hintText: "Enter Hotel Address",
                            hintStyle: AppWidget.normaltextstyle(18),
                          ),
                        ),
                      ),
                      SizedBox(height: 20),
                      Text("City", style: AppWidget.normaltextstyle(20)),
                      SizedBox(height: 5),
                      Container(
                        padding: EdgeInsets.only(left: 20),
                        decoration: BoxDecoration(
                          color: Color(0xFFececf8),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: TextField(
                          controller: hotelcitycontroller,
                          decoration: InputDecoration(
                            border: InputBorder.none,
                            hintText: "Enter City",
                            hintStyle: AppWidget.normaltextstyle(18),
                          ),
                        ),
                      ),
                      SizedBox(height: 20),
                      Text(
                        "What service you want to offer?",
                        style: AppWidget.normaltextstyle(20),
                      ),
                      SizedBox(height: 5.0),
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Checkbox(
                            value: isChecked,
                            onChanged: (bool? value) {
                              setState(() {
                                isChecked = value!;
                              });
                            },
                          ), // Checkbox
                          Icon(
                            Icons.wifi,
                            color: const Color.fromARGB(255, 7, 102, 179),
                            size: 30.0,
                          ), // Icon
                          SizedBox(width: 10.0),
                          Text("WiFi", style: AppWidget.normaltextstyle(23.0)),
                        ],
                      ), // Row
                      SizedBox(height: 5.0),
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Checkbox(
                            value: isChecked1,
                            onChanged: (bool? value) {
                              setState(() {
                                isChecked1 = value!;
                              });
                            },
                          ), // Checkbox
                          Icon(
                            Icons.tv,
                            color: const Color.fromARGB(255, 7, 102, 179),
                            size: 30.0,
                          ), // Icon
                          SizedBox(width: 10.0),
                          Text("HDTV", style: AppWidget.normaltextstyle(23.0)),
                        ], // Row
                      ),
                      SizedBox(height: 5.0),
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Checkbox(
                            value: isChecked2,
                            onChanged: (bool? value) {
                              setState(() {
                                isChecked2 = value!;
                              });
                            },
                          ), // Checkbox
                          Icon(
                            Icons.kitchen,
                            color: const Color.fromARGB(255, 7, 102, 179),
                            size: 30.0,
                          ), // Icon
                          SizedBox(width: 10.0),
                          Text(
                            "Kitchen",
                            style: AppWidget.normaltextstyle(23.0),
                          ),
                        ],
                      ), // Row
                      SizedBox(height: 5.0),
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Checkbox(
                            value: isChecked3,
                            onChanged: (bool? value) {
                              setState(() {
                                isChecked3 = value!;
                              });
                            },
                          ),
                          Icon(
                            Icons.bathroom,
                            color: const Color.fromARGB(255, 7, 102, 179),
                            size: 30.0,
                          ), // Icon
                          SizedBox(width: 10.0),
                          Text(
                            "Bathroom",
                            style: AppWidget.normaltextstyle(23.0),
                          ),
                        ], // Row
                      ),
                      SizedBox(height: 20),
                      Text(
                        "Hotel Description",
                        style: AppWidget.normaltextstyle(20),
                      ),
                      SizedBox(height: 5.0),
                      Container(
                        padding: EdgeInsets.only(left: 20),
                        decoration: BoxDecoration(
                          color: Color(0xFFececf8),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: TextField(
                          controller: hoteldesccontroller,
                          maxLines: 6,
                          decoration: InputDecoration(
                            border: InputBorder.none,
                            hintText: "Enter About Hotel",
                            hintStyle: AppWidget.normaltextstyle(18),
                          ),
                        ),
                      ),
                      SizedBox(height: 20),
                      GestureDetector(
                        onTap: () async {
                          // Reference firebaseStorageRef = FirebaseStorage
                          //     .instance
                          //     .ref()
                          //     .child("blogImage")
                          //     .child(addId);
                          // final UploadTask task = firebaseStorageRef.putFile(
                          //   selectedImage!,
                          // );
                          // var downloadURL = await (await task).ref
                          //     .getDownloadURL();
                          Map<String, dynamic> addHotel = {
                            "Image": "",
                            "hotelName": hotelnamecontroller.text,
                            "hotelCharges": hotelchargescontroller.text,
                            "HotelCity": hotelcitycontroller.text.toLowerCase(),
                            "hotelAddress": hoteladdresscontroller.text,
                            "hotelDesc": hoteldesccontroller.text,
                            "WiFi": isChecked ? "true" : "false",
                            "HDTV": isChecked1 ? "true" : "false",
                            "Kitchen": isChecked2 ? "true" : "false",
                            "Bathroom": isChecked3 ? "true" : "false",
                            "Id": id,
                          };
                          await DatabaseMethods().AddHotel(addHotel, id!);

                          if (!mounted) return;
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              backgroundColor: Colors.green,
                              content: Text(
                                "Hotel Details has been Uploaded Successfully!",
                                style: TextStyle(
                                  fontSize: 20.0,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          );

                          if (!mounted) return;
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => OwnerHome(),
                            ),
                          );
                        },
                        child: Center(
                          child: Container(
                            height: 55,
                            decoration: BoxDecoration(
                              color: Colors.blue,
                              borderRadius: BorderRadius.circular(10),
                            ),
                            width: MediaQuery.of(context).size.width / 1.5,
                            child: Center(
                              child: Text(
                                "Submit",
                                style: AppWidget.boldwhitetextstyle(26),
                              ),
                            ),
                          ),
                        ),
                      ),
                      SizedBox(height: 30),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
