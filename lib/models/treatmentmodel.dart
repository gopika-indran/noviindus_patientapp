class Branch {
  final int id;
  final String name;
  final int patientsCount;
  final String location;
  final String phone;
  final String mail;
  final String address;
  final String gst;
  final bool isActive;

  Branch({
    required this.id,
    required this.name,
    required this.patientsCount,
    required this.location,
    required this.phone,
    required this.mail,
    required this.address,
    required this.gst,
    required this.isActive,
  });

  factory Branch.fromJson(Map<String, dynamic> json) {
    return Branch(
      id: json['id'],
      name: json['name'] ?? '',
      patientsCount: json['patients_count'] ?? 0,
      location: json['location'] ?? '',
      phone: json['phone'] ?? '',
      mail: json['mail'] ?? '',
      address: json['address'] ?? '',
      gst: json['gst'] ?? '',
      isActive: json['is_active'] ?? false,
    );
  }

  @override
  String toString() => name; // ✅ This ensures dropdown shows the branch name
}

class Treatment {
  final int id;
  final String name;
  final String duration;
  final String price;
  final bool isActive;
  final List<Branch> branches;

  Treatment({
    required this.id,
    required this.name,
    required this.duration,
    required this.price,
    required this.isActive,
    required this.branches,
  });

  factory Treatment.fromJson(Map<String, dynamic> json) {
    List<dynamic> branchJson = json['branches'] ?? [];
    return Treatment(
      id: json['id'],
      name: json['name'] ?? '',
      duration: json['duration'] ?? '',
      price: json['price'] ?? '0',
      isActive: json['is_active'] ?? false,
      branches: branchJson.map((b) => Branch.fromJson(b)).toList(),
    );
  }

  @override
  String toString() => name; // ✅ This ensures dropdown shows the treatment name
}
