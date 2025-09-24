import 'package:flutter/material.dart';
import 'package:noviindus_patientapp/Provider/loginprovider.dart';
import 'package:noviindus_patientapp/Provider/patient_provider.dart';
import 'package:noviindus_patientapp/Provider/registerprovider.dart';
import 'package:provider/provider.dart';
import 'package:noviindus_patientapp/splashscreen.dart';

void main() {
    WidgetsFlutterBinding.ensureInitialized();

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => LoginProvider()),
        ChangeNotifierProvider(create: (context) => PatientProvider(),),
        ChangeNotifierProvider(create: (context) => RegisterProvider(),)
        // Add more providers here in the future if needed
      ],
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      home: SplashScreen(),
    );
  }
}
