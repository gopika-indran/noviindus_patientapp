import 'package:flutter/material.dart';
import 'package:noviindus_patientapp/loginpage.dart';

class SplashScreen extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    Future.delayed(Duration(seconds: 1), () {
      Navigator.pushReplacement(
          context, MaterialPageRoute(builder: (_) => LoginPage()));
    });

    return Scaffold(
      body: Container(
        width: double.infinity,
        height: double.infinity,
        color: Colors.white, 
        child: Image.asset(
          'assets/lottie.png',
          fit: BoxFit.cover,
        ),
      ),
    );
  }
}