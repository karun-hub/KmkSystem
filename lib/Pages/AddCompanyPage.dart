import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:random_string/random_string.dart';

class AddCompanyPage extends StatefulWidget {
  final String? companyId;
  final Map<String, dynamic>? initialData;

  const AddCompanyPage({
    super.key,
    this.companyId,
    this.initialData,
  });

  @override
  State<AddCompanyPage> createState() => _AddCompanyPageState();
}

class _AddCompanyPageState extends State<AddCompanyPage> {
  TextEditingController companyNameController = TextEditingController();
  TextEditingController companyAddressController = TextEditingController();
  TextEditingController companyPhoneController = TextEditingController();
  TextEditingController companyEmailController = TextEditingController();
  TextEditingController companyGSTController = TextEditingController();

  final _formKey = GlobalKey<FormState>();

  @override
  void initState() {
    super.initState();
    if (widget.initialData != null) {
      companyNameController.text = widget.initialData!["name"] ?? "";
      companyAddressController.text = widget.initialData!["address"] ?? "";
      companyPhoneController.text = widget.initialData!["phone"] ?? "";
      companyEmailController.text = widget.initialData!["email"] ?? "";
      companyGSTController.text = widget.initialData!["gst"] ?? "";
    }
  }

  addCompany() async {
    if (_formKey.currentState!.validate()) {
      try {
        // Check for GST number duplication only when adding a new company
        if (widget.companyId == null) {
          final gstQuery = await FirebaseFirestore.instance
              .collection("company")
              .where("gst", isEqualTo: companyGSTController.text)
              .get();

          if (gstQuery.docs.isNotEmpty) {
            // Show dialog with existing company details
            if (!context.mounted) return;
            showDialog(
              context: context,
              builder: (BuildContext context) {
                return AlertDialog(
                  title: Text("GST Number Already Exists"),
                  content: Text(
                    "This GST number is already registered with: ${gstQuery.docs.first["name"]}",
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: Theme.of(context).primaryColor,
                    ),
                  ),
                  actions: [
                    TextButton(
                      onPressed: () => Navigator.pop(context),
                      child: Text("OK"),
                    ),
                  ],
                );
              },
            );
            return;
          }
        }

        Map<String, dynamic> companyInfo = {
          "name": companyNameController.text,
          "address": companyAddressController.text,
          "phone": companyPhoneController.text,
          "email": companyEmailController.text,
          "gst": companyGSTController.text,
        };

        if (widget.companyId != null) {
          // Update existing company
          await FirebaseFirestore.instance
              .collection("company")
              .doc(widget.companyId)
              .update(companyInfo);
          
          Fluttertoast.showToast(
            msg: "Company Updated Successfully",
            toastLength: Toast.LENGTH_SHORT,
            gravity: ToastGravity.BOTTOM,
            backgroundColor: Theme.of(context).primaryColor,
            textColor: Colors.white,
          );
        } else {
          // Add new company
          String Id = randomAlphaNumeric(16);
          companyInfo["Id"] = Id;
          
          await FirebaseFirestore.instance
              .collection("company")
              .doc(Id)
              .set(companyInfo);
          
          Fluttertoast.showToast(
            msg: "Company Added Successfully",
            toastLength: Toast.LENGTH_SHORT,
            gravity: ToastGravity.BOTTOM,
            backgroundColor: Theme.of(context).primaryColor,
            textColor: Colors.white,
          );
        }

        Navigator.pop(context);
      } catch (e) {
        Fluttertoast.showToast(
          msg: "Error: ${e.toString()}",
          toastLength: Toast.LENGTH_SHORT,
          gravity: ToastGravity.BOTTOM,
          backgroundColor: Colors.red,
          textColor: Colors.white,
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          widget.companyId != null ? "Edit Company" : "Add Company",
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
                    child: Form(
                      key: _formKey,
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        crossAxisAlignment: CrossAxisAlignment.start,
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
                                    "Company Details",
                                    style: TextStyle(
                                      fontSize: 24,
                                      fontWeight: FontWeight.bold,
                                      color: Theme.of(context).primaryColor,
                                    ),
                                  ),
                                  SizedBox(height: 20),
                                  _buildTextField(
                                    controller: companyNameController,
                                    label: "Company Name *",
                                    validator: (value) {
                                      if (value == null || value.isEmpty) {
                                        return 'Company name is required';
                                      }
                                      return null;
                                    },
                                  ),
                                  SizedBox(height: 16),
                                  _buildTextField(
                                    controller: companyAddressController,
                                    label: "Company Address",
                                    maxLines: 3,
                                  ),
                                  SizedBox(height: 16),
                                  _buildTextField(
                                    controller: companyPhoneController,
                                    label: "Phone Number",
                                    keyboardType: TextInputType.phone,
                                  ),
                                  SizedBox(height: 16),
                                  _buildTextField(
                                    controller: companyEmailController,
                                    label: "Email",
                                    keyboardType: TextInputType.emailAddress,
                                    validator: (value) {
                                      if (value != null && value.isNotEmpty) {
                                        if (!RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$')
                                            .hasMatch(value)) {
                                          return 'Please enter a valid email';
                                        }
                                      }
                                      return null;
                                    },
                                  ),
                                  SizedBox(height: 16),
                                  _buildTextField(
                                    controller: companyGSTController,
                                    label: "GST Number *",
                                    validator: (value) {
                                      if (value == null || value.isEmpty) {
                                        return 'GST number is required';
                                      }
                                      return null;
                                    },
                                  ),
                                  SizedBox(height: 8),
                                  Text(
                                    "* Required fields",
                                    style: TextStyle(
                                      color: Colors.red,
                                      fontSize: 12,
                                      fontStyle: FontStyle.italic,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                          SizedBox(height: 20),
                          SizedBox(
                            width: double.infinity,
                            height: 50,
                            child: ElevatedButton(
                              onPressed: addCompany,
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Theme.of(context).primaryColor,
                                foregroundColor: Colors.white,
                                elevation: 2,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(10),
                                ),
                              ),
                              child: Text(
                                widget.companyId != null ? "Update Company" : "Add Company",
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
                ),
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    int maxLines = 1,
    TextInputType? keyboardType,
    String? Function(String?)? validator,
  }) {
    return TextFormField(
      controller: controller,
      decoration: InputDecoration(
        labelText: label,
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
      ),
      maxLines: maxLines,
      keyboardType: keyboardType,
      validator: validator,
    );
  }
} 