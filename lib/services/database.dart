import 'package:cloud_firestore/cloud_firestore.dart';

class DatabaseMethods
{
  Future addSales(Map<String,dynamic> salesinfo,String id,String companyName) async
  {
    return await FirebaseFirestore.instance.collection(companyName).doc(id).set(salesinfo);
  }

}
