import 'package:flutter/material.dart';
import '../widgets/sign_up.dart';
import '../Util/email.dart';


class SignupScreen extends StatelessWidget {
  final Map<String, dynamic> data;
  late final String otp; 
  SignupScreen({super.key, required this.data}) {
    print(data);
    otp = sendVerificationEmail();
  }



  String sendVerificationEmail() {
    final otp = EmailService.generateOTP();
    EmailService.sendEmail(
      toEmail: data['email'],
      otp: otp,
      
    );
    return otp;
  }

  //ru

  @override
  Widget build(BuildContext context) {
    
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () {
            Navigator.pop(context);
          },
        ),
      ),
      body: Padding(
        padding: EdgeInsets.all(16.0),
        // child: PersonalInfoScreen(),
        child:EmailVerification(otp: otp, data: data),
      ),
    );
  }
}

class PersonalInfoScreen extends StatelessWidget {
  const PersonalInfoScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () {
            Navigator.pop(context);
          },
        ),
      ),
      body: const Padding(
        padding: EdgeInsets.all(16.0),
        child: PersonalInfo(),
      ),
    );
  }
}

class VehicleInfoScreen extends StatelessWidget {
  final Map<String, dynamic> data;
   const VehicleInfoScreen({super.key, required this.data});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () {
            Navigator.pop(context);
          },
        ),
      ),
      body: Padding(
        padding: EdgeInsets.all(16.0),
        child: SignUpCard(data:data),
      ),
    );
  }
}