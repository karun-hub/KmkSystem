import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:intl/intl.dart';
import 'package:random_string/random_string.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../services/database.dart';

class addPaymentsPage extends StatefulWidget {
  const addPaymentsPage({super.key});

  @override
  State<addPaymentsPage> createState() => _addPaymentsPageState();
}

class _addPaymentsPageState extends State<addPaymentsPage> {
  TextEditingController dateController = TextEditingController();
  TextEditingController amountController = TextEditingController();
  String? selectedCompany;

  @override
  void initState() {
    super.initState();
    dateController.text = DateFormat('dd-MM-yyyy').format(DateTime.now());
  }

  void validateAndSave() async {
    if (_validateFields()) {
      try {
        var id = randomAlphaNumeric(16);
        Map<String, dynamic> paymentInfo = {
          "id": id,
          "companyName": selectedCompany,
          "date": DateFormat("dd-MM-yyyy").parse(dateController.text),
          "amount": int.parse(amountController.text),
          "type": "payment"
        };

        await DatabaseMethods().addSales(paymentInfo, id, selectedCompany!);
        
        Fluttertoast.showToast(
          msg: "Payment record saved successfully",
          backgroundColor: Colors.green,
          textColor: Colors.white,
        );
        
        // Clear form
        amountController.clear();
        setState(() {
          selectedCompany = null;
        });
      } catch (e) {
        Fluttertoast.showToast(
          msg: "Error saving payment record",
          backgroundColor: Colors.red,
          textColor: Colors.white,
        );
      }
    }
  }

  bool _validateFields() {
    if (dateController.text.isEmpty ||
        selectedCompany == null ||
        amountController.text.isEmpty) {
      Fluttertoast.showToast(msg: "Please fill all fields");
      return false;
    }
    return true;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          "Add Payment",
          style: TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.bold,
            letterSpacing: 1.5,
          ),
        ),
        centerTitle: true,
      ),
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Theme.of(context).primaryColor,
              Theme.of(context).colorScheme.background,
            ],
            stops: [0.0, 0.3],
          ),
        ),
        child: SafeArea(
          child: LayoutBuilder(
            builder: (context, constraints) {
              return SingleChildScrollView(
                child: ConstrainedBox(
                  constraints: BoxConstraints(
                    minHeight: constraints.maxHeight,
                  ),
                  child: Padding(
                    padding: EdgeInsets.all(20),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Card(
                          elevation: 4,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(15),
                          ),
                          child: Padding(
                            padding: EdgeInsets.all(20),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  "Payment Details",
                                  style: TextStyle(
                                    fontSize: 24,
                                    fontWeight: FontWeight.bold,
                                    color: Theme.of(context).primaryColor,
                                  ),
                                ),
                                SizedBox(height: 20),
                                _buildFormField(
                                  "Date",
                                  Icons.calendar_today,
                                  InkWell(
                                    onTap: _selectDate,
                                    child: TextField(
                                      controller: dateController,
                                      enabled: false,
                                      decoration: InputDecoration(
                                        hintText: "Select Date",
                                        filled: true,
                                        fillColor: Colors.white,
                                        border: OutlineInputBorder(
                                          borderRadius: BorderRadius.circular(10),
                                        ),
                                        enabledBorder: OutlineInputBorder(
                                          borderRadius: BorderRadius.circular(10),
                                          borderSide: BorderSide(color: Colors.grey[300]!),
                                        ),
                                        focusedBorder: OutlineInputBorder(
                                          borderRadius: BorderRadius.circular(10),
                                          borderSide: BorderSide(
                                            color: Theme.of(context).primaryColor,
                                            width: 2,
                                          ),
                                        ),
                                        prefixIcon: Icon(Icons.calendar_today),
                                      ),
                                    ),
                                  ),
                                ),
                                SizedBox(height: 20),
                                _buildFormField(
                                  "Company",
                                  Icons.business,
                                  StreamBuilder<QuerySnapshot>(
                                    stream: FirebaseFirestore.instance.collection('company').snapshots(),
                                    builder: (context, snapshot) {
                                      if (!snapshot.hasData) {
                                        return CircularProgressIndicator();
                                      }

                                      List<String> companies = snapshot.data!.docs
                                          .map((doc) => doc['name'] as String)
                                          .toList();

                                      return DropdownButtonFormField<String>(
                                        value: selectedCompany,
                                        isExpanded: true,
                                        decoration: InputDecoration(
                                          hintText: "Select Company",
                                          filled: true,
                                          fillColor: Colors.white,
                                          border: OutlineInputBorder(
                                            borderRadius: BorderRadius.circular(10),
                                          ),
                                          enabledBorder: OutlineInputBorder(
                                            borderRadius: BorderRadius.circular(10),
                                            borderSide: BorderSide(color: Colors.grey[300]!),
                                          ),
                                          focusedBorder: OutlineInputBorder(
                                            borderRadius: BorderRadius.circular(10),
                                            borderSide: BorderSide(
                                              color: Theme.of(context).primaryColor,
                                              width: 2,
                                            ),
                                          ),
                                          prefixIcon: Icon(Icons.business),
                                          contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                                        ),
                                        items: companies.map((company) {
                                          return DropdownMenuItem(
                                            value: company,
                                            child: Text(
                                              company,
                                              overflow: TextOverflow.ellipsis,
                                              maxLines: 1,
                                            ),
                                          );
                                        }).toList(),
                                        onChanged: (value) {
                                          setState(() {
                                            selectedCompany = value;
                                          });
                                        },
                                      );
                                    },
                                  ),
                                ),
                                SizedBox(height: 20),
                                _buildFormField(
                                  "Amount",
                                  Icons.money,
                                  TextField(
                                    controller: amountController,
                                    keyboardType: TextInputType.number,
                                    decoration: InputDecoration(
                                      hintText: "Enter Amount",
                                      filled: true,
                                      fillColor: Colors.white,
                                      border: OutlineInputBorder(
                                        borderRadius: BorderRadius.circular(10),
                                      ),
                                      enabledBorder: OutlineInputBorder(
                                        borderRadius: BorderRadius.circular(10),
                                        borderSide: BorderSide(color: Colors.grey[300]!),
                                      ),
                                      focusedBorder: OutlineInputBorder(
                                        borderRadius: BorderRadius.circular(10),
                                        borderSide: BorderSide(
                                          color: Theme.of(context).primaryColor,
                                          width: 2,
                                        ),
                                      ),
                                      prefixIcon: Icon(Icons.money),
                                      prefixText: "₹ ",
                                    ),
                                  ),
                                ),
                                SizedBox(height: 30),
                                SizedBox(
                                  width: double.infinity,
                                  height: 50,
                                  child: ElevatedButton(
                                    onPressed: validateAndSave,
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: Theme.of(context).primaryColor,
                                      foregroundColor: Colors.white,
                                      elevation: 2,
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(10),
                                      ),
                                    ),
                                    child: Text(
                                      "Save Payment Record",
                                      style: TextStyle(
                                        fontSize: 18,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ),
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
            },
          ),
        ),
      ),
    );
  }

  Widget _buildFormField(String label, IconData icon, Widget field) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: Colors.blue[900],
          ),
        ),
        SizedBox(height: 8),
        field,
      ],
    );
  }

  Future<void> _selectDate() async {
    DateTime? pickedDate = await showDatePicker(
      context: context,
      firstDate: DateTime(2023),
      lastDate: DateTime(2030),
      initialDate: DateTime.now(),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: ColorScheme.light(
              primary: Colors.blue[700]!,
              onPrimary: Colors.white,
              surface: Colors.white,
              onSurface: Colors.black,
            ),
          ),
          child: child!,
        );
      },
    );
    
    if (pickedDate != null) {
      setState(() {
        dateController.text = DateFormat('dd-MM-yyyy').format(pickedDate);
      });
    }
  }
}
