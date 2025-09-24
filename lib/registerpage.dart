import 'package:dropdown_button2/dropdown_button2.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:noviindus_patientapp/Provider/loginprovider.dart';
import 'package:noviindus_patientapp/models/treatmentmodel.dart';
import 'package:noviindus_patientapp/pdfgenerator.dart';
import 'package:provider/provider.dart';
import 'package:noviindus_patientapp/Provider/registerprovider.dart';

class RegisterPage extends StatelessWidget {
  const RegisterPage({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<RegisterProvider>(context, listen: true);
WidgetsBinding.instance.addPostFrameCallback((_) {
  final loginProvider = Provider.of<LoginProvider>(context, listen: false);

  if (provider.branches.isEmpty) {
    provider.fetchBranches(loginProvider.token!);
  }

  if (provider.treatments.isEmpty) {
    provider.fetchTreatments(loginProvider.token!);
  }
});




    const fieldRadius = 8.0;
final List<String> locations = [
  "New York",
  "Los Angeles",
  "Chicago",
  "Houston",
  "Miami"
];

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () {
            Navigator.pop(context);
          },
        ),
        actions: [
          Stack(
            children: [
              IconButton(
                icon: const Icon(Icons.notifications_none_outlined),
                onPressed: () {},
              ),
              Positioned(
                right: 13,
                top: 11,
                child: Container(
                  width: 8,
                  height: 8,
                  decoration: const BoxDecoration(
                    color: Colors.red,
                    shape: BoxShape.circle,
                  ),
                ),
              ),
            ],
          )
        ],
      ),
      drawer: Drawer(
        child: ListView(
          padding: EdgeInsets.zero,
          children: const [
            DrawerHeader(
              decoration: BoxDecoration(color: Colors.green),
              child: Text("Menu", style: TextStyle(color: Colors.white, fontSize: 24)),
            ),
            ListTile(title: Text("Dashboard")),
            ListTile(title: Text("Patients")),
            ListTile(title: Text("Settings")),
          ],
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              "Register",
              style: TextStyle(fontSize: 29, fontWeight: FontWeight.bold),
            ),const SizedBox(height: 8), // space after title
Container(
  height: 1, // thickness of the line
  width: double.infinity,
  color: const Color.fromARGB(255, 178, 177, 177), // line color
),

            const SizedBox(height: 16),

            // Full Name
            const Text("Name", style: TextStyle(fontWeight: FontWeight.bold)),
            const SizedBox(height: 6),
            buildTextField(provider.setName,
            "Enter your full name",
             radius: fieldRadius),

            const SizedBox(height: 12),
            const Text("WhatsApp Number",
             style: TextStyle(fontWeight: FontWeight.bold)),
            const SizedBox(height: 6),
            buildTextField(provider.setPhone, 
             "Enter your whatsapp Number",
            keyboard: TextInputType.phone, radius: fieldRadius),

            const SizedBox(height: 12),
            const Text("Address", style: TextStyle(fontWeight: FontWeight.bold)),
            const SizedBox(height: 6),
            buildTextField(provider.setAddress,
             "Enter your full address",
             radius: fieldRadius),

           const SizedBox(height: 12),
const Text(
  "Location",
  style: TextStyle(fontWeight: FontWeight.bold),
),
const SizedBox(height: 6),

// Call Dropdown
buildDropdownLocation(
  selectedValue: provider.selectedLocation, // current selected value
  onChanged: (value) {
    provider.setLocation(value); // update selection in provider
  },
  locations: [
    "New York",
    "London",
    "Tokyo",
    "Paris",
    "Mumbai",
  ], // static locations
  buttonWidth: double.infinity, // optional: make it full width
  buttonHeight: 50,
  radius: 14,
),

            const SizedBox(height: 12),
            const Text("Branch", style: TextStyle(fontWeight: FontWeight.bold)),
            const SizedBox(height: 6),
            buildDropdown(provider.selectedBranch,hintText: "Select the branch", provider.branches, provider.setBranch, radius: fieldRadius),

            const SizedBox(height: 12),
            const Text("Treatments", style: TextStyle(fontWeight: FontWeight.bold)),
            const SizedBox(height: 6),
           // Inside the Column where you show selected treatments
if (provider.selectedTreatments.isNotEmpty)
  Column(
    children: provider.selectedTreatments.asMap().entries.map((entry) {
      int index = entry.key;
      int treatmentId = entry.value;
final treatment = provider.treatments.firstWhere((t) => t.id == treatmentId);

      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 6),
        child: Stack(
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.grey.shade100,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: Colors.grey.shade400),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Top line: index + treatment name
                  Text("${index + 1}. ${treatment.name}",
                      style: const TextStyle(fontWeight: FontWeight.bold)),

                  const SizedBox(height: 8),

                  // Second row: male and female quantities + edit icon
                  Row(
                    children: [
                      // Male
                      Row(
                        children: [
                          const Text("Male: "),
                          Container(
                            width: 30,
                            height: 30,
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              color: Colors.white,
                              border: Border.all(color: Colors.grey.shade400),
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Text(provider.maleCount(treatmentId).toString()),
                          ),
                        ],
                      ),
                      const SizedBox(width: 16),
                      // Female
                      Row(
                        children: [
                          const Text("Female: "),
                          Container(
                            width: 30,
                            height: 30,
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              color: Colors.white,
                              border: Border.all(color: Colors.grey.shade400),
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Text(provider.femaleCount(treatmentId).toString()),
                          ),
                        ],
                      ),
                      const Spacer(),
                      // Edit Icon
                      GestureDetector(
                        onTap: () {
                          // Open bottom sheet again to edit male/female counts
                          showEditTreatment(context, provider, treatmentId);
                        },
                        child: const Icon(Icons.edit, color: Colors.blue),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            // Remove icon (top right)
         Positioned(
  right: 0,
  top: 0,
  child: GestureDetector(
    onTap: () {
      provider.removeTreatment(treatmentId);
    },
    child: const CircleAvatar(
      radius: 12, // adjust size
      backgroundColor: Colors.red,
      child: Icon(Icons.close, size: 16, color: Colors.white),
    ),
  ),
),

          ],
        ),
      );
    }).toList(),
  ),

           SizedBox(
  width: double.infinity,
  child: ElevatedButton.icon(
    onPressed: () => showTreatmentSelector(context, provider),
    icon: const Icon(Icons.add,color: Colors.white),
    label: const Text("Add Treatments",style: TextStyle(color: Colors.white),),
    style: ElevatedButton.styleFrom(
      backgroundColor: const Color.fromARGB(255, 6, 115, 9), // ✅ green color
      padding: const EdgeInsets.symmetric(vertical: 16),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(8),
      ),
    ),
  ),
),


            const SizedBox(height: 12),
            const Text("Total Amount", style: TextStyle(fontWeight: FontWeight.bold)),
            const SizedBox(height: 6),
            buildTextField(provider.setTotalAmount,"", keyboard: TextInputType.number, radius: fieldRadius),

            const SizedBox(height: 12),
            const Text("Discount Amount", style: TextStyle(fontWeight: FontWeight.bold)),
            const SizedBox(height: 6),
            buildTextField(provider.setDiscount,"", keyboard: TextInputType.number, radius: fieldRadius),

            const SizedBox(height: 12),
            const Text("Payment Option", style: TextStyle(fontWeight: FontWeight.bold)),
            Row(mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: provider.paymentOptions.map((option) {
                return Row(
                  children: [
                    Radio<String>(
                      value: option,
                      groupValue: provider.selectedPayment,
                      onChanged: provider.setPayment,
                    ),
                    Text(option),
                  ],
                );
              }).toList(),
            ),

            const SizedBox(height: 12),
            const Text("Advance Amount", style: TextStyle(fontWeight: FontWeight.bold)),
            const SizedBox(height: 6),
            buildTextField(provider.setAdvance,"", keyboard: TextInputType.number, radius: fieldRadius),

            const SizedBox(height: 12),
            const Text("Balance Amount", style: TextStyle(fontWeight: FontWeight.bold)),
            const SizedBox(height: 6),
            buildTextField(provider.setBalance,"", keyboard: TextInputType.number, radius: fieldRadius),

            const SizedBox(height: 12),
const Text("Treatment Date", style: TextStyle(fontWeight: FontWeight.bold)),
const SizedBox(height: 6),
GestureDetector(
  onTap: () async {
    DateTime? picked = await showDatePicker(
      context: context,
      initialDate: provider.selectedDate,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );
    if (picked != null) {
      TimeOfDay? time = await showTimePicker(
        context: context,
        initialTime: TimeOfDay.now(),
      );
      if (time != null) {
        provider.setDate(DateTime(
          picked.year,
          picked.month,
          picked.day,
          time.hour,
          time.minute,
        ));
      }
    }
  },
  child: Container(
    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
    decoration: BoxDecoration(
      color: Colors.green.withOpacity(0.1), // same fill color
      border: Border.all(color: Colors.grey.shade400),
      borderRadius: BorderRadius.circular(fieldRadius),
    ),
    child: Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          DateFormat('dd/MM/yyyy - hh:mm a').format(provider.selectedDate),
        ),
        const Icon(Icons.calendar_today, color: Colors.orange),
      ],
    ),
  ),
),

            const SizedBox(height: 12),
            const Text("Treatment Time", style: TextStyle(fontWeight: FontWeight.bold)),
            const SizedBox(height: 6),
            Row(
              children: [
                Expanded(
                  child: buildDropdown(
                    provider.selectedDate.hour,
                    List.generate(24, (i) => i),
                    (val) {
                      if (val != null) {
                        provider.setDate(DateTime(
                          provider.selectedDate.year,
                          provider.selectedDate.month,
                          provider.selectedDate.day,
                          val,
                          provider.selectedDate.minute,
                        ));
                      }
                    },
                    radius: fieldRadius,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: buildDropdown(
                    provider.selectedDate.minute,
                    List.generate(60, (i) => i),
                    (val) {
                      if (val != null) {
                        provider.setDate(DateTime(
                          provider.selectedDate.year,
                          provider.selectedDate.month,
                          provider.selectedDate.day,
                          provider.selectedDate.hour,
                          val,
                        ));
                      }
                    },
                    radius: fieldRadius,
                  ),
                ),
              ],
            ),

            const SizedBox(height: 20),
            Center(
              child:SizedBox(
                width: double.infinity,
                child: ElevatedButton(onPressed: () async{
                    await generateAndPrintPdf(provider);

                  },
                   style: ElevatedButton.styleFrom(
                    
                backgroundColor: const Color.fromARGB(255, 33, 90, 35),
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
                            ),
                   child: Text("Save",style: TextStyle(color: Colors.white),)),
              )
            ),
          ],
        ),
      ),
    );
  }
Widget buildTextField(
  Function(String) onChanged,
  String message, {
  TextInputType keyboard = TextInputType.text,
  double radius = 30, // large for circular look
}) {
  return TextFormField(
    decoration: InputDecoration(
      filled: true,
      fillColor: Colors.green.withOpacity(0.1),
      hintText: message,
      hintStyle:TextStyle(fontSize: 13) ,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(radius),
        borderSide: BorderSide.none, // ✅ removes border
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(radius),
        borderSide: BorderSide.none, // ✅ removes border
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(radius),
        borderSide: BorderSide.none, // ✅ removes border
      ),
      contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
    ),
    keyboardType: keyboard,
    onChanged: onChanged,
  );
}
Widget buildDropdown<T>(
  T? value,
  List<T> items,
  ValueChanged<T?> onChanged, {
  double radius = 30, // circular
  String? hintText,
  TextStyle? hintStyle,
  Color fillColor = const Color(0x1A4CAF50),
  EdgeInsetsGeometry contentPadding =
      const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
  double buttonHeight = 50,
  double buttonWidth = double.infinity,
}) {
  return DropdownButtonHideUnderline(
    child: DropdownButton2<T>(
      isExpanded: true,
      hint: hintText != null
          ? Text(
              hintText,
              style: hintStyle ?? TextStyle(color: Colors.grey.shade600,fontSize: 13),
            )
          : null,
      value: value,
      items: items
          .map((item) => DropdownMenuItem<T>(
                value: item,
                child: Text(
                  item.toString(),
                  style: TextStyle( fontSize: 14,),
                  overflow: TextOverflow.ellipsis,
                ),
              ))
          .toList(),
      onChanged: onChanged,
      buttonStyleData: ButtonStyleData(
        height: buttonHeight,
        width: buttonWidth,
        padding: contentPadding,
        decoration: BoxDecoration(
          color: fillColor,
          borderRadius: BorderRadius.circular(radius),
          border: Border.all(color: Colors.transparent),
        ),
        elevation: 0,
      ),
      iconStyleData: const IconStyleData(
        icon: Icon(Icons.arrow_drop_down),
        iconSize: 24,
        iconEnabledColor: Colors.black54,
      ),
      dropdownStyleData: DropdownStyleData(
        maxHeight: 200,
        width: buttonWidth,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(radius),
          color: Colors.white,
        ),
        scrollbarTheme: ScrollbarThemeData(
          radius: const Radius.circular(40),
          thickness: MaterialStateProperty.all<double>(6),
          thumbVisibility: MaterialStateProperty.all<bool>(true),
        ),
      ),
      menuItemStyleData: const MenuItemStyleData(
        height: 40,
        padding: EdgeInsets.symmetric(horizontal: 14),
      ),
    ),
  );
}
Widget buildDropdownLocation({
  required String? selectedValue,
  required ValueChanged<String?> onChanged,
  List<String> locations = const [
    "New York",
    "London",
    "Tokyo",
    "Paris",
    "Mumbai"
  ],
  double radius = 14,
  double buttonHeight = 50,
  double buttonWidth = double.infinity, // full width
}) {
  return DropdownButtonHideUnderline(
    child: DropdownButton2<String>(
      isExpanded: true,
      hint: const Text(
        'Select Location',
        style: TextStyle(color: Colors.black54,fontSize: 13),
        overflow: TextOverflow.ellipsis,
      ),
      items: locations
          .map((location) => DropdownMenuItem<String>(
                value: location,
                child: Text(
                  location,
                  style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      color: Colors.black87),
                  overflow: TextOverflow.ellipsis,
                ),
              ))
          .toList(),
      value: selectedValue,
      onChanged: onChanged,
      buttonStyleData: ButtonStyleData(
        height: buttonHeight,
        width: buttonWidth,
        padding: const EdgeInsets.symmetric(horizontal: 20),
        decoration: BoxDecoration(
          color: Colors.green.withOpacity(0.1), // ✅ same as text fields
          borderRadius: BorderRadius.circular(radius),
        ),
        elevation: 0,
      ),
      iconStyleData: const IconStyleData(
        icon: Icon(Icons.arrow_drop_down),
        iconSize: 24,
        iconEnabledColor: Colors.black54,
      ),
      dropdownStyleData: DropdownStyleData(
        maxHeight: 200,
        width: buttonWidth,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(radius),
          color: Colors.white, // dropdown list background
        ),
        scrollbarTheme: ScrollbarThemeData(
          radius: const Radius.circular(40),
          thickness: MaterialStateProperty.all<double>(6),
          thumbVisibility: MaterialStateProperty.all<bool>(true),
        ),
      ),
      menuItemStyleData: const MenuItemStyleData(
        height: 40,
        padding: EdgeInsets.symmetric(horizontal: 14),
      ),
      dropdownSearchData: DropdownSearchData(
        searchController: TextEditingController(),
        searchInnerWidgetHeight: 50,
        searchInnerWidget: Padding(
          padding: const EdgeInsets.all(8.0),
          
        ),
      ),
    ),
  );
}


void showTreatmentSelector(BuildContext context, RegisterProvider provider) {
  showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    builder: (_) {
      Treatment? selectedTreatment; // Use Treatment object
      int maleCount = 0;
      int femaleCount = 0;

      return StatefulBuilder(
        builder: (context, setState) {
          return Padding(
            padding: EdgeInsets.only(
              left: 16,
              right: 16,
              bottom: MediaQuery.of(context).viewInsets.bottom + 16,
              top: 16,
            ),
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    "Choose Treatment",
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 12),

                  // Dropdown for selecting treatment
                  buildDropdown<Treatment>(
                    selectedTreatment,
                    provider.treatments,
                    (val) => setState(() => selectedTreatment = val),
                    hintText: "Choose preferred treatment",
                    radius: 8,
                    buttonHeight: 50,
                    buttonWidth: double.infinity,
                  ),

                  const SizedBox(height: 16),
                  const Text("Add Patients", style: TextStyle(fontWeight: FontWeight.bold)),
                  const SizedBox(height: 12),

                  // Male Row
                  Row(
                    children: [
                      Expanded(
                        flex: 1,
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
                          decoration: BoxDecoration(
                            color: Colors.green.withOpacity(0.1),
                            border: Border.all(color: Colors.grey.shade400),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: const Center(child: Text("Male")),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        flex: 1,
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            GestureDetector(
                              onTap: () => setState(() {
                                if (maleCount > 0) maleCount--;
                              }),
                              child: const CircleAvatar(
                                radius: 15,
                                backgroundColor: Color.fromARGB(255, 33, 90, 35),
                                child: Icon(Icons.remove, size: 18, color: Colors.white),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Container(
                              width: 30,
                              height: 30,
                              alignment: Alignment.center,
                              decoration: BoxDecoration(
                                color: Colors.white,
                                border: Border.all(color: Colors.grey.shade400),
                                borderRadius: BorderRadius.circular(6),
                              ),
                              child: Text(
                                maleCount.toString(),
                                style: const TextStyle(fontWeight: FontWeight.bold),
                              ),
                            ),
                            const SizedBox(width: 8),
                            GestureDetector(
                              onTap: () => setState(() => maleCount++),
                              child: const CircleAvatar(
                                radius: 15,
                                backgroundColor: Color.fromARGB(255, 33, 90, 35),
                                child: Icon(Icons.add, size: 18, color: Colors.white),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 12),

                  // Female Row
                  Row(
                    children: [
                      Expanded(
                        flex: 1,
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
                          decoration: BoxDecoration(
                            color: Colors.green.withOpacity(0.1),
                            border: Border.all(color: Colors.grey.shade400),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: const Center(child: Text("Female")),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        flex: 1,
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            GestureDetector(
                              onTap: () => setState(() {
                                if (femaleCount > 0) femaleCount--;
                              }),
                              child: const CircleAvatar(
                                radius: 15,
                                backgroundColor: Color.fromARGB(255, 33, 90, 35),
                                child: Icon(Icons.remove, size: 18, color: Colors.white),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Container(
                              width: 30,
                              height: 30,
                              alignment: Alignment.center,
                              decoration: BoxDecoration(
                                color: Colors.white,
                                border: Border.all(color: Colors.grey.shade400),
                                borderRadius: BorderRadius.circular(6),
                              ),
                              child: Text(
                                femaleCount.toString(),
                                style: const TextStyle(fontWeight: FontWeight.bold),
                              ),
                            ),
                            const SizedBox(width: 8),
                            GestureDetector(
                              onTap: () => setState(() => femaleCount++),
                              child: const CircleAvatar(
                                radius: 15,
                                backgroundColor: Color.fromARGB(255, 33, 90, 35),
                                child: Icon(Icons.add, size: 18, color: Colors.white),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 20),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: () {
                      if (selectedTreatment != null) {
  provider.addTreatment(
    selectedTreatment, // ✅ pass the object itself
    maleCount,
    femaleCount,
  );
  Navigator.pop(context);
}

                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color.fromARGB(255, 33, 90, 35),
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                      child: const Text("Save", style: TextStyle(color: Colors.white)),
                    ),
                  ),
                  const SizedBox(height: 16),
                ],
              ),
            ),
          );
        },
      );
    },
  );
}


void showEditTreatment(BuildContext context, RegisterProvider provider, int treatmentId) {
  int male = provider.maleCount(treatmentId);
  int female = provider.femaleCount(treatmentId);
final treatment = provider.treatments.firstWhere((t) => t.id == treatmentId);

  showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    builder: (_) {
      return StatefulBuilder(
        builder: (context, setState) {
          return Padding(
            padding: EdgeInsets.only(
                left: 16, right: 16, bottom: MediaQuery.of(context).viewInsets.bottom + 16, top: 16),
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    "Edit ${treatment.name}",
                    style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 16),

                  // Male Row
                  Row(
                    children: [
                      Expanded(
                        flex: 1,
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
                          decoration: BoxDecoration(
                            color: Colors.green.withOpacity(0.1),
                            border: Border.all(color: Colors.grey.shade400),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: const Center(child: Text("Male")),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        flex: 1,
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            GestureDetector(
                              onTap: () => setState(() {
                                if (male > 0) male--;
                              }),
                              child: const CircleAvatar(
                                radius: 15,
                                backgroundColor: Color.fromARGB(255, 33, 90, 35),
                                child: Icon(Icons.remove, size: 18, color: Colors.white),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Container(
                              width: 30,
                              height: 30,
                              alignment: Alignment.center,
                              decoration: BoxDecoration(
                                color: Colors.white,
                                border: Border.all(color: Colors.grey.shade400),
                                borderRadius: BorderRadius.circular(6),
                              ),
                              child: Text(
                                male.toString(),
                                style: const TextStyle(fontWeight: FontWeight.bold),
                              ),
                            ),
                            const SizedBox(width: 8),
                            GestureDetector(
                              onTap: () => setState(() => male++),
                              child: const CircleAvatar(
                                radius: 15,
                                backgroundColor: Color.fromARGB(255, 33, 90, 35),
                                child: Icon(Icons.add, size: 18, color: Colors.white),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 12),

                  // Female Row
                  Row(
                    children: [
                      Expanded(
                        flex: 1,
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
                          decoration: BoxDecoration(
                            color: Colors.green.withOpacity(0.1),
                            border: Border.all(color: Colors.grey.shade400),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: const Center(child: Text("Female")),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        flex: 1,
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            GestureDetector(
                              onTap: () => setState(() {
                                if (female > 0) female--;
                              }),
                              child: const CircleAvatar(
                                radius: 15,
                                backgroundColor: Color.fromARGB(255, 33, 90, 35),
                                child: Icon(Icons.remove, size: 18, color: Colors.white),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Container(
                              width: 30,
                              height: 30,
                              alignment: Alignment.center,
                              decoration: BoxDecoration(
                                color: Colors.white,
                                border: Border.all(color: Colors.grey.shade400),
                                borderRadius: BorderRadius.circular(6),
                              ),
                              child: Text(
                                female.toString(),
                                style: const TextStyle(fontWeight: FontWeight.bold),
                              ),
                            ),
                            const SizedBox(width: 8),
                            GestureDetector(
                              onTap: () => setState(() => female++),
                              child: const CircleAvatar(
                                radius: 15,
                                backgroundColor: Color.fromARGB(255, 33, 90, 35),
                                child: Icon(Icons.add, size: 18, color: Colors.white),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 20),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: () {
                        provider.editTreatment(treatmentId, male, female);
                        Navigator.pop(context);
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color.fromARGB(255, 33, 90, 35),
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                      child: const Text("Save", style: TextStyle(color: Colors.white)),
                    ),
                  ),
                  const SizedBox(height: 16),
                ],
              ),
            ),
          );
        },
      );
    },
  );
}

}
