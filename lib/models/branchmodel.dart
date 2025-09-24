class Branch {
  final int id;
  final String name;
  final String location;
  final String phone;
  final String mail;
  final String address;
  final bool isActive;
  final int patientsCount;

  Branch({
    required this.id,
    required this.name,
    required this.location,
    required this.phone,
    required this.mail,
    required this.address,
    required this.isActive,
    required this.patientsCount,
  });

  factory Branch.fromJson(Map<String, dynamic> json) {
    return Branch(
      id: json['id'],
      name: json['name'],
      location: json['location'] ?? '',
      phone: json['phone'] ?? '',
      mail: json['mail'] ?? '',
      address: json['address'] ?? '',
      isActive: json['is_active'] ?? true,
      patientsCount: json['patients_count'] ?? 0,
    );
  }
}
 