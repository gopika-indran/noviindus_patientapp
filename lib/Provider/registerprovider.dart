import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:http/http.dart' as http;
import 'package:noviindus_patientapp/models/treatmentmodel.dart';

class RegisterProvider extends ChangeNotifier {
  String name = '';
  String phone = '';
  String address = '';
  String totalAmount = '';
  String discount = '';
  String advance = '';
  String balance = '';

  DateTime selectedDate = DateTime.now();

  String? selectedPayment;
  List<String> paymentOptions = ["Cash", "Card", "UPI"];

  String? selectedLocation;
  String? selectedBranch;
  List<String> branches = [];
  List<Treatment> treatments = [];
Future<void> fetchTreatments(String token) async {
  try {
    final response = await http.get(
      Uri.parse('https://flutter-amr.noviindus.in/api/TreatmentList'),
      headers: {
        "Content-Type": "application/json",
        "Authorization": "Bearer $token",
      },
    );

    if (response.statusCode == 200) {
      final data = json.decode(response.body);
      if (data['status'] == true) {
        List treatmentsJson = data['treatments'];
        treatments = treatmentsJson.map((t) => Treatment.fromJson(t)).toList();
        notifyListeners();
      } else {
        debugPrint('Failed to load treatments: ${data['message']}');
      }
    } else {
      debugPrint('Failed to fetch treatments: ${response.statusCode}');
    }
  } catch (e) {
    debugPrint('Error fetching treatments: $e');
  }
}


void setLocation(String? location) {
  selectedLocation = location;
  notifyListeners();
}

  Map<int, int> maleTreatmentCount = {};
  Map<int, int> femaleTreatmentCount = {};
  List<int> selectedTreatments = [];
  
  void setName(String val) { name = val; notifyListeners(); }
  void setPhone(String val) { phone = val; notifyListeners(); }
  void setAddress(String val) { address = val; notifyListeners(); }
  void setTotalAmount(String val) { totalAmount = val; notifyListeners(); }
  void setDiscount(String val) { discount = val; notifyListeners(); }
  void setAdvance(String val) { advance = val; notifyListeners(); }
  void setBalance(String val) { balance = val; notifyListeners(); }
 
  void setBranch(String? val) { selectedBranch = val; notifyListeners(); }
  void setPayment(String? val) { selectedPayment = val; notifyListeners(); }
  void setDate(DateTime val) { selectedDate = val; notifyListeners(); }

  int maleCount(int id) => maleTreatmentCount[id] ?? 0;
  int femaleCount(int id) => femaleTreatmentCount[id] ?? 0;

  void incrementMale(int id) {
    maleTreatmentCount[id] = (maleTreatmentCount[id] ?? 0) + 1;
    if (!selectedTreatments.contains(id)) selectedTreatments.add(id);
    notifyListeners();
  }

  void decrementMale(int id) {
    if ((maleTreatmentCount[id] ?? 0) > 0) {
      maleTreatmentCount[id] = maleTreatmentCount[id]! - 1;
      if (maleTreatmentCount[id]! + (femaleTreatmentCount[id] ?? 0) == 0) {
        selectedTreatments.remove(id);
      }
      notifyListeners();
    }
  }

  void incrementFemale(int id) {
    femaleTreatmentCount[id] = (femaleTreatmentCount[id] ?? 0) + 1;
    if (!selectedTreatments.contains(id)) selectedTreatments.add(id);
    notifyListeners();
  }

  void decrementFemale(int id) {
    if ((femaleTreatmentCount[id] ?? 0) > 0) {
      femaleTreatmentCount[id] = femaleTreatmentCount[id]! - 1;
      if (femaleTreatmentCount[id]! + (maleTreatmentCount[id] ?? 0) == 0) {
        selectedTreatments.remove(id);
      }
      notifyListeners();
    }
  }
 void addTreatment(Treatment? treatment, int male, int female) {
  if (treatment == null) return; 
  final id = treatment.id;
  maleTreatmentCount[id] = male;
  femaleTreatmentCount[id] = female;
  if (!selectedTreatments.contains(id)) selectedTreatments.add(id);
  notifyListeners();
}





  void removeTreatment(int id) {
    maleTreatmentCount.remove(id);
    femaleTreatmentCount.remove(id);
    selectedTreatments.remove(id);
    notifyListeners();
  }

  void editTreatment(int id, int male, int female) {
    maleTreatmentCount[id] = male;
    femaleTreatmentCount[id] = female;
    if (male + female == 0) selectedTreatments.remove(id);
    notifyListeners();
  }

 Future<void> fetchBranches(String? token) async {
  if (token == null) return;
  try {
    final response = await http.get(
      Uri.parse("https://flutter-amr.noviindus.in/api/BranchList"),
      headers: {
        "Content-Type": "application/json",
        "Authorization": "Bearer $token",
      },
    );
    if (response.statusCode == 200) {
      final Map<String, dynamic> jsonData = json.decode(response.body);
      final List<dynamic> branchList = jsonData['branches'] ?? [];
      branches = branchList.map((b) => b['name'].toString()).toList();
      notifyListeners();
      debugPrint("Branches fetched: $branches");
    } else {
      debugPrint("Failed to fetch branches: ${response.body}");
    }
  } catch (e) {
    debugPrint("Error fetching branches: $e");
  }
}

  // Submit patient
  Future<bool> submitPatient() async {
    final body = {
      "name": name,
      "phone": phone,
      "address": address,
      "payment": selectedPayment ?? "",
      "total_amount": double.tryParse(totalAmount) ?? 0,
      "discount_amount": double.tryParse(discount) ?? 0,
      "advance_amount": double.tryParse(advance) ?? 0,
      "balance_amount": double.tryParse(balance) ?? 0,
      "date_nd_time": DateFormat('dd/MM/yyyy-HH:mm a').format(selectedDate),
      "location": selectedLocation ?? "",
      "branch": selectedBranch ?? "",
      "treatments": selectedTreatments.map((id) {
        return {
          "id": id,
          "male": maleTreatmentCount[id] ?? 0,
          "female": femaleTreatmentCount[id] ?? 0,
        };
      }).toList(),
    };

    try {
      final response = await http.post(
        Uri.parse("https://flutter-amr.noviindus.in/api/PatientUpdate"),
        headers: {"Content-Type": "application/json"},
        body: jsonEncode(body),
      );
      return response.statusCode == 200;
    } catch (e) {
      debugPrint("Error submitting patient: $e");
      return false;
    }
  }
}
