import 'package:flutter/material.dart';
import 'package:hotel_booking_application/services/database.dart';
import 'package:hotel_booking_application/services/shared_pref.dart';
import 'package:hotel_booking_application/services/widget_support.dart';
import 'package:intl/intl.dart';
import 'package:flutter_stripe/flutter_stripe.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:random_string/random_string.dart';

class DetailPage extends StatefulWidget {
  String name, price, wifi, hdtv, kitchen, bathroom, desc, hotelid;
  DetailPage({
    required this.bathroom,
    required this.desc,
    required this.hdtv,
    required this.kitchen,
    required this.name,
    required this.price,
    required this.wifi,
    required this.hotelid,
  });

  @override
  State<DetailPage> createState() => _DetailPageState();
}

class _DetailPageState extends State<DetailPage> {
  Map<String, dynamic>? paymentIntent;
  TextEditingController guestscontroller = TextEditingController(text: "1");
  DateTime? startDate;
  DateTime? endDate;
  int daysDifference = 1;
  int guests = 1;
  String? username, userid, userimage;

  getontheload() async {
    username = await SharedpreferenceHelper().getUserName();
    userid = await SharedpreferenceHelper().getUserId();
    userimage = await SharedpreferenceHelper().getUserImage();
    setState(() {});
  }

  @override
  void initState() {
    super.initState();
    getontheload();
  }

  int get finalamount {
    return int.parse(widget.price) * daysDifference * guests;
  }

  Future<void> _selectStartDate(BuildContext context) async {
    DateTime? picked = await showDatePicker(
      context: context,
      initialDate: startDate ?? DateTime.now(),
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );
    if (picked != null) {
      setState(() {
        startDate = picked;
        _calculateDifference();
      });
    }
  }

  Future<void> _selectEndDate(BuildContext context) async {
    DateTime? picked = await showDatePicker(
      context: context,
      initialDate:
          endDate ?? (startDate ?? DateTime.now()).add(Duration(days: 1)),
      firstDate: startDate ?? DateTime.now(),
      lastDate: DateTime(2100),
    );
    if (picked != null) {
      setState(() {
        endDate = picked;
        _calculateDifference();
      });
    }
  }

  void _calculateDifference() {
    if (startDate != null && endDate != null) {
      daysDifference = endDate!.difference(startDate!).inDays;
      if (daysDifference < 1) daysDifference = 1;
    }
  }

  String _formatDate(DateTime? date) {
    return date != null
        ? DateFormat("dd, MMM yyyy").format(date)
        : "Select date";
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
                    width: MediaQuery.of(context).size.width,
                    height: MediaQuery.of(context).size.height / 2.5,
                    child: ClipRRect(
                      borderRadius: BorderRadius.only(
                        bottomRight: Radius.circular(50),
                        bottomLeft: Radius.circular(50),
                      ),
                      child: Image.asset(
                        "assets/images/hotel1.jpg",
                        fit: BoxFit.cover,
                      ),
                    ),
                  ),
                  GestureDetector(
                    onTap: () => Navigator.pop(context),
                    child: Container(
                      padding: EdgeInsets.all(5),
                      margin: EdgeInsets.only(top: 50, left: 20),
                      decoration: BoxDecoration(
                        color: Colors.black,
                        borderRadius: BorderRadius.circular(60),
                      ),
                      child: Icon(
                        Icons.arrow_back,
                        color: Colors.white,
                        size: 30.0,
                      ),
                    ),
                  ),
                ],
              ),
              Padding(
                padding: const EdgeInsets.only(left: 20.0, right: 20.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SizedBox(height: 20.0),
                    Text(widget.name, style: AppWidget.headlinetextstyle(27.0)),
                    Text(
                      "\$" + widget.price,
                      style: AppWidget.normaltextstyle(27.0),
                    ),
                    Divider(thickness: 2.0),
                    SizedBox(height: 10.0),
                    Text(
                      "What this place offers",
                      style: AppWidget.headlinetextstyle(22.0),
                    ),
                    SizedBox(height: 5.0),
                    if (widget.wifi == "true")
                      Row(
                        children: [
                          Icon(
                            Icons.wifi,
                            color: Color.fromARGB(255, 7, 102, 179),
                            size: 30.0,
                          ),
                          SizedBox(width: 10.0),
                          Text("Wifi", style: AppWidget.normaltextstyle(23.0)),
                        ],
                      ),
                    SizedBox(height: 20.0),
                    if (widget.hdtv == "true")
                      Row(
                        children: [
                          Icon(
                            Icons.tv,
                            color: Color.fromARGB(255, 7, 102, 179),
                            size: 30.0,
                          ),
                          SizedBox(width: 10.0),
                          Text("HDTV", style: AppWidget.normaltextstyle(23.0)),
                        ],
                      ),
                    SizedBox(height: 20.0),
                    if (widget.kitchen == "true")
                      Row(
                        children: [
                          Icon(
                            Icons.kitchen,
                            color: Color.fromARGB(255, 7, 102, 179),
                            size: 30.0,
                          ),
                          SizedBox(width: 10.0),
                          Text(
                            "Kitchen",
                            style: AppWidget.normaltextstyle(23.0),
                          ),
                        ],
                      ),
                    SizedBox(height: 20.0),
                    if (widget.bathroom == "true")
                      Row(
                        children: [
                          Icon(
                            Icons.bathroom,
                            color: Color.fromARGB(255, 7, 102, 179),
                            size: 30.0,
                          ),
                          SizedBox(width: 10.0),
                          Text(
                            "Bathroom",
                            style: AppWidget.normaltextstyle(23.0),
                          ),
                        ],
                      ),
                    SizedBox(height: 20.0),
                    Divider(thickness: 2.0),
                    SizedBox(height: 5.0),
                    Text(
                      "About this place",
                      style: AppWidget.headlinetextstyle(22.0),
                    ),
                    SizedBox(height: 5.0),
                    Text(widget.desc, style: AppWidget.normaltextstyle(20)),
                    SizedBox(height: 20.0),
                    Material(
                      elevation: 3.0,
                      borderRadius: BorderRadius.circular(20),
                      child: Container(
                        padding: EdgeInsets.all(10),
                        height: 420,
                        width: MediaQuery.of(context).size.width,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            SizedBox(height: 10),
                            Text(
                              "\$${finalamount.toString()} for ${daysDifference.toString()} nights",
                              style: AppWidget.headlinetextstyle(20.0),
                            ),
                            SizedBox(height: 5),
                            Text(
                              "Check-in Date",
                              style: AppWidget.normaltextstyle(20),
                            ),
                            Divider(),
                            Row(
                              children: [
                                GestureDetector(
                                  onTap: () => _selectStartDate(context),
                                  child: Container(
                                    padding: EdgeInsets.all(4),
                                    decoration: BoxDecoration(
                                      color: Colors.blue,
                                      borderRadius: BorderRadius.circular(20),
                                    ),
                                    child: Icon(
                                      Icons.calendar_month,
                                      color: Colors.white,
                                      size: 30,
                                    ),
                                  ),
                                ),
                                SizedBox(width: 10),
                                Text(
                                  _formatDate(startDate),
                                  style: AppWidget.normaltextstyle(20),
                                ),
                              ],
                            ),
                            SizedBox(height: 5),
                            Text(
                              "Check-out Date",
                              style: AppWidget.normaltextstyle(20),
                            ),
                            Divider(),
                            Row(
                              children: [
                                GestureDetector(
                                  onTap: () => _selectEndDate(context),
                                  child: Container(
                                    padding: EdgeInsets.all(4),
                                    decoration: BoxDecoration(
                                      color: Colors.blue,
                                      borderRadius: BorderRadius.circular(20),
                                    ),
                                    child: Icon(
                                      Icons.calendar_month,
                                      color: Colors.white,
                                      size: 30,
                                    ),
                                  ),
                                ),
                                SizedBox(width: 10),
                                Text(
                                  _formatDate(endDate),
                                  style: AppWidget.normaltextstyle(20),
                                ),
                              ],
                            ),
                            SizedBox(height: 5.0),
                            Text(
                              "Number of guests",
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
                                onChanged: (value) {
                                  // Fixed: calculate from base values, not multiply repeatedly
                                  int parsed = int.tryParse(value) ?? 1;
                                  setState(() {
                                    guests = parsed < 1 ? 1 : parsed;
                                  });
                                },
                                controller: guestscontroller,
                                keyboardType: TextInputType.number,
                                style: AppWidget.headlinetextstyle(20),
                                decoration: InputDecoration(
                                  border: InputBorder.none,
                                  hintText: "1",
                                  hintStyle: TextStyle(
                                    color: Colors.black,
                                    fontSize: 20.0,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ),
                            ),
                            SizedBox(height: 20),
                            GestureDetector(
                              onTap: () {
                                if (startDate == null || endDate == null) {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(
                                      content: Text(
                                        "Please select check-in and check-out dates",
                                      ),
                                    ),
                                  );
                                  return;
                                }
                                makePayment(finalamount.toString());
                              },
                              child: Container(
                                height: 50,
                                width: MediaQuery.of(context).size.width,
                                decoration: BoxDecoration(
                                  color: Colors.blue,
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                child: Center(
                                  child: Text(
                                    "Book Now",
                                    style: AppWidget.whitetextstyle(22.0),
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    SizedBox(height: 30),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> makePayment(String amount) async {
    try {
      paymentIntent = await createPaymentIntent(amount, 'USD');
      await Stripe.instance.initPaymentSheet(
        paymentSheetParameters: SetupPaymentSheetParameters(
          paymentIntentClientSecret: paymentIntent?['client_secret'],
          style: ThemeMode.dark,
          merchantDisplayName: 'Adnan',
        ),
      );
      displayPaymentSheet(amount);
    } catch (e, s) {
      print('exception: $e$s');
    }
  }

  displayPaymentSheet(String amount) async {
    try {
      await Stripe.instance
          .presentPaymentSheet()
          .then((value) async {
            String addId = randomAlphaNumeric(10);
            Map<String, dynamic> userhotelbooking = {
              "Username": username,
              "CheckIn": _formatDate(startDate),
              "CheckOut": _formatDate(endDate),
              "Guests": guestscontroller.text.isEmpty
                  ? "1"
                  : guestscontroller.text, // Fixed: fallback to "1"
              "Total": finalamount.toString(),
              "HotelName": widget.name,
            };
            await DatabaseMethods().AddUserBooking(
              userhotelbooking,
              userid!,
              addId,
            );
            await DatabaseMethods().AddHotelOwnerBooking(
              userhotelbooking,
              widget.hotelid,
              addId,
            );

            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                backgroundColor: Colors.green,
                content: Text(
                  "Hotel Booked Successfully!",
                  style: TextStyle(fontSize: 20.0, fontWeight: FontWeight.bold),
                ),
              ),
            );
            showDialog(
              context: context,
              builder: (_) => AlertDialog(
                content: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Row(
                      children: [
                        Icon(Icons.check_circle, color: Colors.green),
                        SizedBox(width: 8),
                        Text("Payment Successful!"),
                      ],
                    ),
                  ],
                ),
              ),
            );
            paymentIntent = null;
          })
          .onError((error, stackTrace) {
            print('Error is ===> $error $stackTrace');
          });
    } on StripeException catch (e) {
      print('Error is: ===> $e');
      showDialog(
        context: context,
        builder: (_) => AlertDialog(content: Text("Cancelled")),
      );
    } catch (e) {
      print('$e');
    }
  }

  createPaymentIntent(String amount, String currency) async {
    try {
      Map<String, dynamic> body = {
        'amount': calculateAmount(amount),
        'currency': currency,
        'payment_method_types[]': 'card',
      };
      var response = await http.post(
        Uri.parse('https://api.stripe.com/v1/payment_intents'),
        headers: {
          'Authorization':
              'Bearer sk_test_51TiZcqEvlxHxg8PuVZFUyMoXV28sLfHSvjZOAkaCufCBT34jtxQiGgP7rX221zZGHn1YCquvgKqinAA4v0p4w7no00v9EMtxGb',
          'Content-Type': 'application/x-www-form-urlencoded',
        },
        body: body,
      );
      return jsonDecode(response.body);
    } catch (err) {
      print('err charging user: ${err.toString()}');
    }
  }

  calculateAmount(String amount) {
    final calculatedAmount = (int.parse(amount) * 100);
    return calculatedAmount.toString();
  }
}
