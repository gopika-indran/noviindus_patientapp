import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:noviindus_patientapp/Provider/patient_provider.dart';
import 'package:noviindus_patientapp/models/PatientModel.dart';
import 'package:noviindus_patientapp/registerpage.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  List<Patient> _patients = [];
  bool _isLoading = true;
  TextEditingController _searchController = TextEditingController();
  DateTime? _selectedDate;

  @override
void initState() {
  super.initState();
  _fetchPatients(); // fetch immediately
}


  Future<void> _fetchPatients() async {
    setState(() => _isLoading = true);
    try {
      final patients = await PatientProvider().fetchPatients();
      setState(() {
        _patients = patients;
        _isLoading = false;
      });
    } catch (e) {
      setState(() => _isLoading = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error fetching patients: $e')),
      );
    }
  }

  Future<void> _refresh() async {
    await _fetchPatients();
  }

  Future<void> _pickDate() async {
    DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate ?? DateTime.now(),
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );
    if (picked != null) {
      setState(() {
        _selectedDate = picked;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
        leading: IconButton(icon: const Icon(Icons.arrow_back), onPressed: () {}),
        actions: [
          Stack(
            children: [
              IconButton(icon: const Icon(Icons.notifications_none_outlined), onPressed: () {}),
              Positioned(
                right: 13,
                top: 11,
                child: Container(width: 8, height: 8, decoration: BoxDecoration(color: Colors.red, shape: BoxShape.circle)),
              ),
            ],
          )
        ],
      ),
      body: RefreshIndicator(
        onRefresh: _refresh,
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Stack(
            children: [
              Column(
                children: [
                  // Search Row
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: _searchController,
                          decoration: InputDecoration(
                            prefixIcon: const Icon(Icons.search, color: Colors.grey),
                            hintText: 'Search for treatments',
                            hintStyle: const TextStyle(color: Colors.grey),
                            border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                            contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color.fromARGB(255, 33, 90, 35),
                          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 15),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                        ),
                        onPressed: () {
                          // Implement search logic
                        },
                        child: const Text('Search', style: TextStyle(color: Colors.white)),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  // Sort & Date Row
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text('Sort by:'),
                      GestureDetector(
                        onTap: _pickDate,
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                          decoration: BoxDecoration(
                            border: Border.all(color: Colors.grey),
                            borderRadius: BorderRadius.circular(19),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                _selectedDate != null
                                    ? DateFormat('dd/MM/yyyy').format(_selectedDate!)
                                    : 'Date',
                                style: const TextStyle(fontSize: 14),
                              ),
                              const SizedBox(width: 4),
                              const Icon(Icons.arrow_drop_down, size: 20, color: Colors.black54),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  const Divider(thickness: 1),
                  const SizedBox(height: 8),
                  // Patient List
                  Expanded(
                    child: _isLoading
                        ? const Center(child: CircularProgressIndicator())
                        : _patients.isEmpty
                            ? Center(child: Image.asset('assets/empty_list.png', width: 200))
                            : ListView.builder(
                                itemCount: _patients.length,
                                itemBuilder: (context, index) {
                                  final patient = _patients[index];
                                  final firstTreatment = patient.details.isNotEmpty
                                      ? patient.details[0].treatmentName
                                      : 'No treatment';
                                  return Container(
                                    margin: const EdgeInsets.symmetric(vertical: 6),
                                    padding: const EdgeInsets.all(12),
                                    decoration: BoxDecoration(
                                      color: Colors.green.withOpacity(0.1),
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Row(
                                          crossAxisAlignment: CrossAxisAlignment.start,
                                          children: [
                                            SizedBox(
                                              width: 24,
                                              child: Text('${index + 1}.',
                                                  style: const TextStyle(
                                                      fontWeight: FontWeight.bold, fontSize: 16)),
                                            ),
                                            const SizedBox(width: 8),
                                            Expanded(
                                              child: Column(
                                                crossAxisAlignment: CrossAxisAlignment.start,
                                                children: [
                                                  Text(patient.name,
                                                      style: const TextStyle(
                                                          fontWeight: FontWeight.bold, fontSize: 16)),
                                                  const SizedBox(height: 4),
                                                  Text(
                                                    firstTreatment,
                                                    style: const TextStyle(
                                                        color: Color.fromARGB(255, 14, 84, 16),
                                                        fontWeight: FontWeight.w500,
                                                        fontSize: 14),
                                                    overflow: TextOverflow.ellipsis,
                                                  ),
                                                  const SizedBox(height: 8),
                                                  Row(
                                                    children: [
                                                      const Icon(Icons.calendar_today, color: Colors.orange, size: 16),
                                                      const SizedBox(width: 4),
                                                      Text(
                                                        DateFormat('dd/MM/yyyy').format(DateTime.now()),
                                                        style: const TextStyle(fontSize: 14),
                                                      ),
                                                      const SizedBox(width: 16),
                                                      const Icon(Icons.person, color: Colors.orange, size: 16),
                                                      const SizedBox(width: 4),
                                                      Text(patient.user ?? '', style: const TextStyle(fontSize: 14)),
                                                    ],
                                                  ),
                                                ],
                                              ),
                                            ),
                                          ],
                                        ),
                                        const SizedBox(height: 8),
                                        const Divider(thickness: 1),
                                        Padding(
                                          padding: const EdgeInsets.only(left: 32),
                                          child: GestureDetector(
                                            onTap: () {
                                              // Navigate to patient details
                                            },
                                            child: Row(
                                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                              children: const [
                                                Text('View Booking Details', style: TextStyle(color: Colors.black)),
                                                Icon(Icons.arrow_forward_ios, size: 16)
                                              ],
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  );
                                },
                              ),
                  ),
                ],
              ),
              // Register Now button
              Positioned(
                bottom: 0,
                left: 0,
                right: 0,
                child: ElevatedButton(
                  onPressed: () {
                    Navigator.push(context, MaterialPageRoute(builder: (context) => RegisterPage()));
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color.fromARGB(255, 33, 90, 35),
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                  ),
                  child: const Text("Register Now", style: TextStyle(color: Colors.white)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
