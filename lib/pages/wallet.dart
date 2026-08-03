import 'package:flutter/material.dart';
import 'package:hotel_booking_application/services/database.dart';
import 'package:hotel_booking_application/services/shared_pref.dart';
import 'package:hotel_booking_application/services/widget_support.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:hotel_booking_application/services/constant.dart';
import 'package:flutter_stripe/flutter_stripe.dart';
import 'package:intl/intl.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class Wallet extends StatefulWidget {
  const Wallet({super.key});

  @override
  State<Wallet> createState() => _WalletState();
}

class _WalletState extends State<Wallet> {
  Map<String, dynamic>? paymentIntent;
  String? wallet, id;

  String getCurrentDateFormatted() {
    final now = DateTime.now();
    final day = DateFormat('dd').format(now);
    final month = DateFormat('MMM').format(now);
    return '$day\n$month';
  }

  final TextEditingController moneycontroller = TextEditingController();

  Stream? transactionstream;

  Future<void> getthesharedpref() async {
    try {
      id = await SharedpreferenceHelper().getUserId();
      if (id == null) {
        setState(() => wallet = "0");
        return;
      }

      // Try SharedPrefs first
      wallet = await SharedpreferenceHelper().getUserWallet();

      // If still null, fetch directly from Firestore as fallback
      if (wallet == null || wallet!.isEmpty) {
        Map<String, dynamic>? userData = await DatabaseMethods().getUserDetails(
          id!,
        );
        wallet = userData?['Wallet'] ?? "0";
        // Save it back to SharedPrefs so next time it works
        await SharedpreferenceHelper().saveUserWallet(wallet!);
      }

      transactionstream = await DatabaseMethods().getUserTransactions(id!);
      setState(() {});
    } catch (e) {
      setState(() => wallet = "0");
    }
  }

  @override
  void initState() {
    super.initState();
    getthesharedpref();
  }

  Widget allTransaction() {
    return StreamBuilder(
      stream: transactionstream,
      builder: (context, AsyncSnapshot snapshot) {
        if (!snapshot.hasData) {
          return Center(
            child: Text(
              "No transactions yet",
              style: AppWidget.normaltextstyle(16),
            ),
          );
        }
        return ListView.builder(
          shrinkWrap: true,
          itemCount: snapshot.data.docs.length,
          itemBuilder: (context, index) {
            DocumentSnapshot ds = snapshot.data.docs[index];
            return Container(
              margin: EdgeInsets.symmetric(horizontal: 30, vertical: 5),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Row(
                children: [
                  Container(
                    padding: EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: Colors.black,
                      borderRadius: BorderRadius.only(
                        topLeft: Radius.circular(20),
                        bottomLeft: Radius.circular(20),
                      ),
                    ),
                    child: Text(
                      ds["Date"],
                      textAlign: TextAlign.center,
                      style: AppWidget.boldwhitetextstyle(24),
                    ),
                  ),
                  SizedBox(width: 50),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        "Amount Added",
                        style: AppWidget.normaltextstyle(18),
                      ),
                      Text(
                        "    \$" + ds["Amount"],
                        style: AppWidget.headlinetextstyle(30),
                      ),
                    ],
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Center(
          child: Text("WALLET", style: AppWidget.headlinetextstyle(30)),
        ),
      ),
      body: wallet == null
          ? const Center(child: CircularProgressIndicator())
          : Column(
              children: [
                SizedBox(height: 10),
                Center(
                  child: Container(
                    margin: EdgeInsets.only(left: 20, right: 20),
                    child: Material(
                      elevation: 3.0,
                      borderRadius: BorderRadius.circular(10),
                      child: Container(
                        padding: EdgeInsets.all(10),
                        width: MediaQuery.of(context).size.width / 1.22,
                        decoration: BoxDecoration(
                          color: Color(0xFFECECF8),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Row(
                          children: [
                            Image.asset(
                              "assets/images/wallet.png",
                              height: 80,
                              width: 80,
                              fit: BoxFit.cover,
                            ),
                            SizedBox(width: 40),
                            Column(
                              children: [
                                Text(
                                  "Your Wallet",
                                  style: AppWidget.normaltextstyle(20),
                                ),
                                Text(
                                  "\$" + wallet!,
                                  style: AppWidget.headlinetextstyle(35),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
                SizedBox(height: 30),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    _amountButton("50"),
                    SizedBox(width: 30),
                    _amountButton("100"),
                    SizedBox(width: 30),
                    _amountButton("200"),
                  ],
                ),
                SizedBox(height: 20),
                GestureDetector(
                  onTap: () => openBox(),
                  child: Container(
                    height: 50,
                    margin: EdgeInsets.only(left: 20, right: 20),
                    width: MediaQuery.of(context).size.width,
                    decoration: BoxDecoration(
                      color: Colors.black,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Center(
                      child: Text(
                        "Add Money",
                        style: AppWidget.boldwhitetextstyle(20),
                      ),
                    ),
                  ),
                ),
                SizedBox(height: 20),
                Expanded(
                  child: Container(
                    width: MediaQuery.of(context).size.width,
                    decoration: BoxDecoration(
                      color: Color(0xFFececf8),
                      borderRadius: BorderRadius.only(
                        topLeft: Radius.circular(60),
                        topRight: Radius.circular(60),
                      ),
                    ),
                    child: Column(
                      children: [
                        SizedBox(height: 10),
                        Text(
                          "Your transactions",
                          style: AppWidget.headlinetextstyle(20),
                        ),
                        SizedBox(height: 10),
                        Expanded(child: allTransaction()),
                      ],
                    ),
                  ),
                ),
              ],
            ),
    );
  }

  Widget _amountButton(String amount) {
    return GestureDetector(
      onTap: () {
        moneycontroller.text = amount;
        makePayment(amount);
      },
      child: Container(
        height: 40,
        width: 80,
        decoration: BoxDecoration(
          color: Colors.blue,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: Colors.white, width: 2),
        ),
        child: Center(
          child: Text(amount, style: AppWidget.boldwhitetextstyle(25)),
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
            int updatedAmount = int.parse(wallet!) + int.parse(amount);
            await DatabaseMethods().updateWallet(id!, updatedAmount.toString());
            await SharedpreferenceHelper().saveUserWallet(
              updatedAmount.toString(),
            );
            await getthesharedpref();
            String currentdate = getCurrentDateFormatted();
            Map<String, dynamic> addTransaction = {
              "Date": currentdate,
              "Amount": amount,
            };
            await DatabaseMethods().addUserTransaction(addTransaction, id!);
            setState(() {});
            showDialog(
              context: context,
              builder: (_) => AlertDialog(
                content: Row(
                  children: [
                    Icon(Icons.check_circle, color: Colors.green),
                    SizedBox(width: 8),
                    Text("Payment Successful!"),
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

  Future openBox() => showDialog(
    context: context,
    builder: (context) => AlertDialog(
      content: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                GestureDetector(
                  onTap: () => Navigator.pop(context),
                  child: Icon(Icons.cancel),
                ),
                SizedBox(width: 50.0),
                Text(
                  "Add Money",
                  style: TextStyle(
                    color: Color(0xff008080),
                    fontWeight: FontWeight.bold,
                    fontSize: 20.0,
                  ),
                ),
              ],
            ),
            SizedBox(height: 20.0),
            Text("Enter amount"),
            SizedBox(height: 10.0),
            Container(
              padding: EdgeInsets.symmetric(horizontal: 10.0),
              decoration: BoxDecoration(
                border: Border.all(color: Colors.black38, width: 2),
                borderRadius: BorderRadius.circular(10),
              ),
              child: TextField(
                controller: moneycontroller,
                keyboardType: TextInputType.number,
                decoration: InputDecoration(
                  border: InputBorder.none,
                  hintText: "Enter Money",
                ),
              ),
            ),
            SizedBox(height: 20.0),
            GestureDetector(
              onTap: () async {
                makePayment(moneycontroller.text);
                Navigator.pop(context);
              },
              child: Center(
                child: Container(
                  width: 100,
                  padding: EdgeInsets.all(5),
                  decoration: BoxDecoration(
                    color: Color(0xFF008080),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Center(
                    child: Text(
                      "Add Money",
                      style: TextStyle(color: Colors.white),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    ),
  );
}
