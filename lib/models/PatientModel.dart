class PatientDetail {
  final int id;
  final String male;
  final String female;
  final String treatmentName;

  PatientDetail({
    required this.id,
    required this.male,
    required this.female,
    required this.treatmentName,

  });

  factory PatientDetail.fromJson(Map<String, dynamic> json) {
    return PatientDetail(
      id: json['id'],
      male: json['male'] ?? '',
      female: json['female'] ?? '',
      treatmentName: json['treatment_name'] ?? '',
    );
  }
}

class Patient {
  final int id;
  final String name;
  final String phone;
  final List<PatientDetail> details;
   final String? user;

  Patient({
    required this.id,
    required this.name,
    required this.phone,
    required this.details,
            this.user,

  });

  factory Patient.fromJson(Map<String, dynamic> json) {
    var detailsJson = json['patientdetails_set'] as List;
    List<PatientDetail> patientDetails =
        detailsJson.map((d) => PatientDetail.fromJson(d)).toList();

    return Patient(
      id: json['id'],
      name: json['name'] ?? '',
      phone: json['phone'] ?? '',
      details: patientDetails,
      user: json['user'],
    );
  }
}
