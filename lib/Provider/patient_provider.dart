import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:noviindus_patientapp/models/PatientModel.dart';

class PatientProvider with ChangeNotifier {
    List<Patient> _allPatients = [];
  List<Patient> _filteredPatients = [];
  bool _loading = false;
  DateTime? _selectedDate;

  List<Patient> get patients => _filteredPatients;
  bool get loading => _loading;
  DateTime? get selectedDate => _selectedDate;

Future<List<Patient>> fetchPatients() async {
  final response = await http.get(
    Uri.parse('https://flutter-amr.noviindus.in/api/PatientList'),
    headers: {
      'Authorization':
          'Bearer eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJ0b2tlbl90eXBlIjoiYWNjZXNzIiwiZXhwIjoxODQ1MDU1NDU1LCJpYXQiOjE3NTg2NTU0NTUsImp0aSI6IjQ4ZTk0OTY3MWZkMTQyODk5OGZlOTZlMTc4ODIxMjUxIiwidXNlcl9pZCI6MjF9.LJYYSjk7iEFmtaK0SVK1R3BScC3C7U3CY16uVfY7DP8',
      'Accept': 'application/json',
    },
  );

  if (response.statusCode == 200) {
    final data = jsonDecode(response.body);
    if (data['status'] == true) {
      List patientsJson = data['patient'];
      return patientsJson.map((p) => Patient.fromJson(p)).toList();
    } else {
      return [];
    }
  } else {
    throw Exception(
        'Failed to load patients, status code: ${response.statusCode}');
  }
}



    void pickDate(DateTime date) {
    _selectedDate = date;
    _filteredPatients = _allPatients.where((p) {
      // Filter by first treatment date if exists
      if (p.details.isNotEmpty) {
        final treatmentDate = DateTime.now(); // Replace with real date field if available
        return treatmentDate.day == date.day &&
            treatmentDate.month == date.month &&
            treatmentDate.year == date.year;
      }
      return false;
    }).toList();
    notifyListeners();
  }


    void searchPatients(String query) {
    _filteredPatients = _allPatients.where((p) {
      return p.details.any((d) =>
          d.treatmentName.toLowerCase().contains(query.toLowerCase()));
    }).toList();
    notifyListeners();
  }

}
