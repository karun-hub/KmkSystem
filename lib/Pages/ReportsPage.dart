import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:intl/intl.dart';
import 'package:syncfusion_flutter_xlsio/xlsio.dart' as xlsio;
import 'package:path_provider/path_provider.dart';
import 'package:open_file/open_file.dart';
import 'dart:io';
import 'dart:math';
import 'package:permission_handler/permission_handler.dart';

class ReportsPage extends StatefulWidget {
  const ReportsPage({Key? key}) : super(key: key);

  @override
  State<ReportsPage> createState() => _ReportsPageState();
}

class _ReportsPageState extends State<ReportsPage> {
  String? selectedCompany;
  DateTime? fromDate;
  DateTime? toDate;
  bool isLoading = false;

  TextEditingController fromDateController = TextEditingController();
  TextEditingController toDateController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          "Reports",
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
                    padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.start,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Card(
                          elevation: 4,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(15),
                          ),
                          child: Padding(
                            padding: EdgeInsets.all(16),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  "Generate Report",
                                  style: TextStyle(
                                    fontSize: 20,
                                    fontWeight: FontWeight.bold,
                                    color: Theme.of(context).primaryColor,
                                  ),
                                ),
                                SizedBox(height: 16),
                                _buildCompanyDropdown(),
                                SizedBox(height: 16),
                                _buildDateRangePickers(),
                                SizedBox(height: 24),
                                _buildGenerateButton(),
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

  Widget _buildCompanyDropdown() {
    return StreamBuilder<QuerySnapshot>(
      stream: FirebaseFirestore.instance.collection('company').snapshots(),
      builder: (context, snapshot) {
        if (!snapshot.hasData) {
          return CircularProgressIndicator();
        }

        List<String> companies = snapshot.data!.docs
            .map((doc) => doc['name'] as String)
            .toList();

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              "Select Company",
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.bold,
                color: Colors.blue[900],
              ),
            ),
            SizedBox(height: 8),
            DropdownButtonFormField<String>(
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
            ),
          ],
        );
      },
    );
  }

  Widget _buildDateRangePickers() {
    return Column(
      children: [
        _buildDateField(
          "From Date",
          fromDateController,
          () => _selectDate(isFromDate: true),
        ),
        SizedBox(height: 16),
        _buildDateField(
          "To Date",
          toDateController,
          () => _selectDate(isFromDate: false),
        ),
      ],
    );
  }

  Widget _buildDateField(
    String label,
    TextEditingController controller,
    VoidCallback onTap,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.bold,
            color: Colors.blue[900],
          ),
        ),
        SizedBox(height: 8),
        InkWell(
          onTap: onTap,
          child: TextField(
            controller: controller,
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
              contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 12),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildGenerateButton() {
    return SizedBox(
      width: double.infinity,
      height: 48,
      child: ElevatedButton.icon(
        onPressed: isLoading ? null : generateReport,
        style: ElevatedButton.styleFrom(
          backgroundColor: Theme.of(context).primaryColor,
          foregroundColor: Colors.white,
          elevation: 2,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
          padding: EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        ),
        icon: isLoading
            ? Container(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(
                  color: Colors.white,
                  strokeWidth: 2,
                ),
              )
            : Icon(Icons.file_download),
        label: Text(
          isLoading ? "Generating Report..." : "Generate Excel Report",
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }

  Future<void> _selectDate({required bool isFromDate}) async {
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
        if (isFromDate) {
          fromDate = pickedDate;
          fromDateController.text = DateFormat('dd-MM-yyyy').format(pickedDate);
        } else {
          toDate = pickedDate;
          toDateController.text = DateFormat('dd-MM-yyyy').format(pickedDate);
        }
      });
    }
  }

  Future<bool> requestStoragePermission() async {
    if (!Platform.isAndroid) return true;  // Only Android needs runtime permission

    if (await Permission.manageExternalStorage.status.isDenied) {
      final result = await Permission.manageExternalStorage.request();
      if (!result.isGranted) {
        if (!context.mounted) return false;
        // Show settings dialog if permission denied
        await showDialog(
          context: context,
          barrierDismissible: false,
          builder: (BuildContext context) {
            return AlertDialog(
              title: Text('Permission Required'),
              content: Text('Storage access is needed to save Excel files. Please enable it in settings.'),
              actions: [
                TextButton(
                  onPressed: () {
                    Navigator.pop(context);
                    openAppSettings();
                  },
                  child: Text('Open Settings'),
                ),
              ],
            );
          },
        );
        return false;
      }
    }
    return true;
  }

  Future<String?> getDownloadPath() async {
    if (Platform.isAndroid) {
      try {
        // Try to get the Downloads directory using getExternalStorageDirectory
        final directory = await getExternalStorageDirectory();
        if (directory == null) {
          throw Exception('Could not access external storage');
        }
        
        // Navigate up to get to the Download folder
        String newPath = "";
        List<String> paths = directory.path.split("/");
        for (int x = 1; x < paths.length; x++) {
          String folder = paths[x];
          if (folder != "Android") {
            newPath += "/" + folder;
          } else {
            break;
          }
        }
        newPath = newPath + "/Download";
        
        // Create directory if it doesn't exist
        final downloadDir = Directory(newPath);
        if (!await downloadDir.exists()) {
          await downloadDir.create(recursive: true);
        }
        
        // Log the path for debugging
        print('Download path: $newPath');
        return newPath;
      } catch (e) {
        print('Error getting download path: $e');
        // Fallback to app's external storage directory
        final directory = await getExternalStorageDirectory();
        if (directory != null) {
          print('Using fallback path: ${directory.path}');
          return directory.path;
        }
        return null;
      }
    } else {
      // For iOS, use documents directory
      final directory = await getApplicationDocumentsDirectory();
      return directory.path;
    }
  }

  Future<void> generateReport() async {
    if (!validateInputs()) return;

    setState(() => isLoading = true);

    try {
      // Request permission first
      if (!await requestStoragePermission()) {
        setState(() => isLoading = false);
        return;
      }

      // Get download path
      final downloadPath = await getDownloadPath();
      if (downloadPath == null) {
        throw Exception('Could not access storage directory');
      }

      // Check internet connectivity first
      try {
        // Add retry logic for Firestore connection
        QuerySnapshot? salesData;
        int retryCount = 0;
        const maxRetries = 3;
        
        while (retryCount < maxRetries) {
          try {
            salesData = await FirebaseFirestore.instance
                .collection(selectedCompany!)
                .get();
            break;
          } catch (e) {
            retryCount++;
            if (retryCount == maxRetries) {
              throw Exception('Failed to connect to Firestore after $maxRetries attempts');
            }
            await Future.delayed(Duration(seconds: pow(2, retryCount).toInt()));
          }
        }

        if (salesData == null) {
          throw Exception('Failed to fetch data from Firestore');
        }

        // Filter the data in memory
        final filteredData = salesData.docs.where((doc) {
          final data = doc.data() as Map<String, dynamic>;
          DateTime transactionDate;
          if (data['date'] is Timestamp) {
            transactionDate = (data['date'] as Timestamp).toDate();
          } else if (data['date'] is DateTime) {
            transactionDate = data['date'] as DateTime;
          } else {
            try {
              transactionDate = DateFormat("dd-MM-yyyy").parse(data['date'].toString());
            } catch (e) {
              print("Error parsing date: ${data['date']}");
              return false;
            }
          }
          
          final normalizedTransactionDate = DateTime(
            transactionDate.year, 
            transactionDate.month, 
            transactionDate.day
          );
          
          final normalizedFromDate = DateTime(
            fromDate!.year, 
            fromDate!.month, 
            fromDate!.day
          );
          
          final normalizedToDate = DateTime(
            toDate!.year, 
            toDate!.month, 
            toDate!.day
          );
          
          return (normalizedTransactionDate.isAtSameMomentAs(normalizedFromDate) || 
                  normalizedTransactionDate.isAfter(normalizedFromDate)) && 
                 (normalizedTransactionDate.isAtSameMomentAs(normalizedToDate) || 
                  normalizedTransactionDate.isBefore(normalizedToDate));
        }).toList();

        if (filteredData.isEmpty) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('No data found for the selected criteria'),
              backgroundColor: Colors.orange,
            ),
          );
          setState(() => isLoading = false);
          return;
        }

        // Calculate totals for preview
        double totalSales = 0.0;
        double totalPayments = 0.0;
        for (var doc in filteredData) {
          final data = doc.data() as Map<String, dynamic>;
          final amount = double.tryParse(data['amount'].toString()) ?? 0.0;
          if (data['type'] == 'sales') {
            totalSales += amount;
          } else if (data['type'] == 'payment') {
            totalPayments += amount;
          }
        }

        // Calculate previous balance
        final DateTime previousDay = fromDate!.subtract(Duration(days: 1));
        QuerySnapshot? historicalData;
        retryCount = 0;
        
        while (retryCount < maxRetries) {
          try {
            historicalData = await FirebaseFirestore.instance
                .collection(selectedCompany!)
                .where('date', isLessThan: Timestamp.fromDate(fromDate!))
                .get();
            break;
          } catch (e) {
            retryCount++;
            if (retryCount == maxRetries) {
              throw Exception('Failed to fetch historical data after $maxRetries attempts');
            }
            await Future.delayed(Duration(seconds: pow(2, retryCount).toInt()));
          }
        }

        int previousBalance = 0;
        if (historicalData != null) {
          for (var doc in historicalData.docs) {
            final data = doc.data() as Map<String, dynamic>;
            final amount = int.tryParse(data['amount'].toString()) ?? 0;
            if (data['type'] == 'sales') {
              previousBalance += amount;
            } else if (data['type'] == 'payment') {
              previousBalance -= amount;
            }
          }
        }

        // Show preview dialog first
        final bool shouldDownload = await showDialog<bool>(
          context: context,
          builder: (BuildContext context) {
            return AlertDialog(
              title: Text('Report Preview'),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Company: ${selectedCompany}'),
                  SizedBox(height: 8),
                  Text('Period: ${DateFormat('dd-MM-yyyy').format(fromDate!)} to ${DateFormat('dd-MM-yyyy').format(toDate!)}'),
                  SizedBox(height: 8),
                  Text('Total Sales: ₹${totalSales.toStringAsFixed(2)}'),
                  Text('Total Payments: ₹${totalPayments.toStringAsFixed(2)}'),
                  Text('Final Balance: ₹${(previousBalance + totalSales - totalPayments).toStringAsFixed(2)}'),
                  SizedBox(height: 16),
                  Text('Would you like to download this report?'),
                ],
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context, false),
                  child: Text('Cancel'),
                ),
                TextButton(
                  onPressed: () => Navigator.pop(context, true),
                  child: Text('Download'),
                ),
              ],
            );
          },
        ) ?? false;

        if (!shouldDownload) {
          setState(() => isLoading = false);
          return;
        }

        // Only generate and save the Excel file if user confirmed download
        final xlsio.Workbook workbook = xlsio.Workbook();
        final xlsio.Worksheet sheet = workbook.worksheets[0];
        sheet.name = 'Report';

        // Set column widths using the correct API
        sheet.getRangeByName('A1').columnWidth = 2; // Column A - Small gap
        sheet.getRangeByName('B1').columnWidth = 12; // Column B - Date
        sheet.getRangeByName('C1').columnWidth = 15; // Column C - Invoice No
        sheet.getRangeByName('D1').columnWidth = 12; // Column D - Amount
        sheet.getRangeByName('E1').columnWidth = 2; // Column E - Small gap

        // Auto-fit columns for better visibility
        sheet.getRangeByName('B1').autoFitColumns();
        sheet.getRangeByName('C1').autoFitColumns();
        sheet.getRangeByName('D1').autoFitColumns();

        // Style definitions
        final xlsio.Style boldStyle = workbook.styles.add('BoldStyle');
        boldStyle.bold = true;
        boldStyle.fontSize = 14;
        boldStyle.hAlign = xlsio.HAlignType.center;

        final xlsio.Style headerStyle = workbook.styles.add('HeaderStyle');
        headerStyle.bold = true;
        headerStyle.hAlign = xlsio.HAlignType.center;
        headerStyle.fontSize = 12;
        headerStyle.borders.all.lineStyle = xlsio.LineStyle.thin;
        headerStyle.borders.all.color = '#000000';

        final xlsio.Style companyhead = workbook.styles.add('companyhead');
        companyhead.bold = true;
        companyhead.hAlign = xlsio.HAlignType.center;
        companyhead.fontSize = 15;

        final xlsio.Style cellStyle = workbook.styles.add('CellStyle');
        cellStyle.fontColor = '#000000';
        cellStyle.backColor = '#FFFFFF';
        cellStyle.fontSize = 12;
        cellStyle.hAlign = xlsio.HAlignType.center;
        cellStyle.borders.all.lineStyle = xlsio.LineStyle.thin;
        cellStyle.borders.all.color = '#000000';

        // Add red bold style for balance
        final xlsio.Style balanceStyle = workbook.styles.add('BalanceStyle');
        balanceStyle.bold = true;
        balanceStyle.fontSize = 12;
        balanceStyle.fontColor = '#FF0000';
        balanceStyle.hAlign = xlsio.HAlignType.left;

        // Merge cells for company name
        sheet.getRangeByName('C2:E2').merge();
        sheet.getRangeByName('C2').setText(selectedCompany!);
        sheet.getRangeByName('C2').cellStyle = companyhead;

        // Add SALE title
        sheet.getRangeByName('B5').setText('SALES');
        sheet.getRangeByName('B5').cellStyle = boldStyle;

        // Add date range
        final formattedFrom = DateFormat('dd-MM-yyyy').format(fromDate!);
        final formattedTo = DateFormat('dd-MM-yyyy').format(toDate!);
        sheet.getRangeByName('C5').setText('From $formattedFrom To $formattedTo');

        int currentRow = 7;

        // Add headers for sales table
        sheet.getRangeByIndex(currentRow, 2).setText('Date');
        sheet.getRangeByIndex(currentRow, 3).setText('Invoice No');
        sheet.getRangeByIndex(currentRow, 4).setText('Amount');
        sheet.getRangeByIndex(currentRow, 2, currentRow, 4).cellStyle = headerStyle;

        currentRow++;

        double excelTotalSales = 0.0;
        var saleslist = filteredData.where((doc) => doc['type'] == 'sales').toList()..sort((a, b) {
          // Get invoice numbers
          final invoiceA = a['invoiceNo']?.toString() ?? '';
          final invoiceB = b['invoiceNo']?.toString() ?? '';
          
          // Try to parse as numbers if possible
          final numA = int.tryParse(invoiceA);
          final numB = int.tryParse(invoiceB);
          
          if (numA != null && numB != null) {
            return numA.compareTo(numB);
          }
          
          // Fallback to string comparison if not numbers
          return invoiceA.compareTo(invoiceB);
        });
        var paymentlist = filteredData.where((doc) => doc['type'] == 'payment').toList()..sort((a, b) => a['date'].toDate().compareTo(b['date'].toDate()));
        for (var doc in saleslist){
          final data = doc.data() as Map<String, dynamic>;
          final date = DateFormat('dd-MM-yyyy').format(data['date'].toDate());
          final invoice = data['invoiceNo'] ?? '-';
          final amount = double.tryParse(data['amount'].toString()) ?? 0.0;

          sheet.getRangeByIndex(currentRow, 2).setText(date);
          sheet.getRangeByIndex(currentRow, 3).setText(invoice);
          sheet.getRangeByIndex(currentRow, 4).setText(amount.toStringAsFixed(2));
          sheet.getRangeByIndex(currentRow, 2, currentRow, 4).cellStyle = cellStyle;

          excelTotalSales += amount;
          currentRow++;
        }

        // Total Sales
        sheet.getRangeByIndex(currentRow, 2).setText('Total');
        sheet.getRangeByIndex(currentRow, 4).setText(excelTotalSales.toStringAsFixed(2));
        sheet.getRangeByIndex(currentRow, 2, currentRow, 4).cellStyle = headerStyle;

        currentRow += 3;

        // PAYMENT Section
        sheet.getRangeByIndex(currentRow, 2).setText('PAYMENT');
        sheet.getRangeByIndex(currentRow, 2).cellStyle = boldStyle;
        sheet.getRangeByIndex(currentRow, 3).setText('From $formattedFrom To $formattedTo');
        currentRow+=2;
        // old month balance
        var prevbal= previousBalance!=0? previousBalance.toStringAsFixed(2): "Nil";
        sheet.getRangeByIndex(currentRow, 2).setText(
          'As on ${DateFormat('dd-MM-yyyy').format(previousDay)} Bal: ${prevbal}'
        );
        currentRow++;
        // Payment table headers
        sheet.getRangeByIndex(currentRow, 2).setText('Date');
        sheet.getRangeByIndex(currentRow, 3).setText('Amount');
        sheet.getRangeByIndex(currentRow, 2, currentRow, 3).cellStyle = headerStyle;
        currentRow++;

        double excelTotalPayments = 0.0;
        for (var doc in paymentlist) {
          final data = doc.data() as Map<String, dynamic>;
          final date = DateFormat('dd-MM-yyyy').format(data['date'].toDate());
          final amount = double.tryParse(data['amount'].toString()) ?? 0.0;

          sheet.getRangeByIndex(currentRow, 2).setText(date);
          sheet.getRangeByIndex(currentRow, 3).setText(amount.toStringAsFixed(2));
          sheet.getRangeByIndex(currentRow, 2, currentRow, 3).cellStyle = cellStyle;

          excelTotalPayments += amount;
          currentRow++;
        }

        // Total Payments
        sheet.getRangeByIndex(currentRow, 2).setText('Total');
        sheet.getRangeByIndex(currentRow, 3).setText(excelTotalPayments.toStringAsFixed(2));
        sheet.getRangeByIndex(currentRow, 2, currentRow, 3).cellStyle = headerStyle;

        currentRow += 2;

        // Update the final balance calculation to include previous balance
        final balanceCell = sheet.getRangeByIndex(currentRow, 2);
        final finalBalance = previousBalance + excelTotalSales - excelTotalPayments;
        balanceCell.setText(
          'As on ${DateFormat('dd-MM-yyyy').format(toDate!)} Balance ${finalBalance == 0 ? "Nil" : finalBalance.toStringAsFixed(2)}'
        );
        balanceCell.cellStyle = balanceStyle;

        // Save file
        final List<int> bytes = workbook.saveAsStream();
        workbook.dispose();

        final String timestamp = DateFormat('yyyyMMdd_HHmmss').format(DateTime.now());
        final String fileName = '${selectedCompany}_${DateFormat('dd_MM_yyyy').format(fromDate!)}_to_${DateFormat('dd_MM_yyyy').format(toDate!)}_$timestamp.xlsx';
        final String filePath = '$downloadPath/$fileName';

        final File file = File(filePath);
        await file.writeAsBytes(bytes);

        if (!context.mounted) return;

        // Show download confirmation dialog
        showDialog(
          context: context,
          builder: (BuildContext context) {
            return AlertDialog(
              title: Text('Report Downloaded'),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('File saved as:'),
                  SizedBox(height: 8),
                  Text(
                    fileName,
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                ],
              ),
              actions: [
                TextButton(
                  onPressed: () {
                    Navigator.pop(context);
                  },
                  child: Text('Close'),
                ),
                TextButton(
                  onPressed: () async {
                    Navigator.pop(context);
                    try {
                      final result = await OpenFile.open(filePath);
                      if (result.type != ResultType.done) {
                        if (!context.mounted) return;
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text('Failed to open file: ${result.message}'),
                            backgroundColor: Colors.red,
                          ),
                        );
                      }
                    } catch (e) {
                      if (!context.mounted) return;
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text('Error opening file: $e'),
                          backgroundColor: Colors.red,
                        ),
                      );
                    }
                  },
                  child: Text('Open'),
                ),
              ],
            );
          },
        );

        // Show success snackbar
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Report downloaded successfully!'),
            backgroundColor: Colors.green,
            duration: Duration(seconds: 3),
          ),
        );
      } catch (e) {
        if (e.toString().contains('Unable to resolve host') || 
            e.toString().contains('No address associated with hostname') ||
            e.toString().contains('Stream closed with status') ||
            e.toString().contains('Rst Stream')) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Network error: Please check your internet connection and try again'),
              backgroundColor: Colors.red,
              duration: Duration(seconds: 5),
              action: SnackBarAction(
                label: 'Retry',
                onPressed: () {
                  generateReport();
                },
              ),
            ),
          );
        } else {
          throw e; // Re-throw other errors
        }
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error generating report: ${e.toString()}'),
          backgroundColor: Colors.red,
          duration: Duration(seconds: 5),
        ),
      );
    } finally {
      setState(() => isLoading = false);
    }
  }

  bool validateInputs() {
    if (selectedCompany == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Please select a company')),
      );
      return false;
    }

    if (fromDate == null || toDate == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Please select both dates')),
      );
      return false;
    }

    if (toDate!.isBefore(fromDate!)) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('To date must be after from date')),
      );
      return false;
    }

    return true;
  }
} 