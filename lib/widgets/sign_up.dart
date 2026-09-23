import "package:flutter/material.dart";
import 'package:go_router/go_router.dart';
import '../Util/api_service.dart';

class SignUpCard extends StatefulWidget {
  final Map<String, dynamic> data;
  // final Function(String make, String model) onVehicleSelected;
  SignUpCard({super.key, required this.data}){
    print(data);
  }

  @override
  State<SignUpCard> createState() => _SignUpCardState();
}

class _SignUpCardState extends State<SignUpCard> {
  final TextEditingController vinController = TextEditingController();
  final TextEditingController makeController = TextEditingController();
  final TextEditingController modelController = TextEditingController();
  final TextEditingController yearController = TextEditingController();
  final TextEditingController mileageController = TextEditingController();
  final TextEditingController fuelTypeController = TextEditingController();
  String? _selectedMake;
  String? _selectedModel;

  static const Map<String, List<String>> vehicleData = {
  'Ford': ['C-Max', 'F-150', 'Mustang', 'Explorer', 'Escape'],
  'Toyota': ['Camry', 'Corolla', 'RAV4', 'Tacoma', 'Highlander'],
  'Honda': ['Civic', 'Accord', 'CR-V', 'Pilot'],
  'Chevrolet': ['Silverado', 'Malibu', 'Equinox', 'Tahoe'],
};

  @override
  void dispose() {
    vinController.dispose();
    makeController.dispose();
    modelController.dispose();
    yearController.dispose();
    mileageController.dispose();
    fuelTypeController.dispose();
    super.dispose();
  }

 void _submitForm(BuildContext context) {
   // Handle form submission logic here
   final vin = vinController.text;
   final make = makeController.text;
   final model = modelController.text;
   final year = yearController.text;
   final mileage = mileageController.text;
   final fuelType = fuelTypeController.text;
  
   // You can perform validation and further processing here
   final Map<String, dynamic> Data = {
     "vin": vin,
     "make": _selectedMake,
     "model": _selectedModel,
     "year": year,
     "mileage": mileage,
     "engine": "2.5l",
     "fuel_type": fuelType,
   };
  Data.addAll(widget.data["data"]);
   print("Combined Data: $Data");
  //Send data to backend
  ApiService.sendData(dest: 'signup', bodyJson: Data).then((response) {
    if (response != null) {
      //Popup with signup success
       // Close the current screen or show a success message
      context.go("/login");
    } else {
      return false;
    }
  });
 }

  @override
  Widget build(BuildContext context) {
    final List<String> makes = vehicleData.keys.toList();
    final List<String> availableModels = _selectedMake != null?vehicleData[_selectedMake]!:[];
    return SafeArea(
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              "Add Your Vehicle",
              style: Theme.of(context)
                  .textTheme
                  .headlineLarge
            ),
            const SizedBox(height: 26.0),
            Text("VIN",
                style: Theme.of(context)
                    .textTheme
                    .bodyLarge
                    ),
            const SizedBox(height: 5.0),
            TextField(
              controller: vinController,
              decoration: const InputDecoration(
                
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 16.0),
            Text("Make", 
                style: Theme.of(context)
                    .textTheme
                    .bodyLarge
                    ),
            const SizedBox(height: 5.0),
           DropdownButtonFormField<String>(
          initialValue: _selectedMake,
          decoration: const InputDecoration(
            border: OutlineInputBorder(),
          ),
          hint: const Text('Select Make'),
          items: makes.map((make) {
            return DropdownMenuItem<String>(
              value: make,
              child: Text(make),
            );
          }).toList(),
          onChanged: (newValue) {
            setState(() {
              _selectedMake = newValue;
              _selectedModel = null; // Reset selected model when make changes
            });
          },
          validator: (val) => val == null ? 'Please select a make' : null,
        ),
            SizedBox(height: 16.0),
            Row(
    children: [
      Expanded(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text("Model"),
            const SizedBox(height: 5.0),
            DropdownButtonFormField<String>(
          initialValue: _selectedModel,
          decoration: const InputDecoration(
            border: OutlineInputBorder(),
          ),
          hint: Text(
            _selectedMake == null ? 'Select a make first' : 'Select Model',
          ),
          // Disable dropdown if no Make is selected yet
          items: _selectedMake == null
              ? []
              : availableModels.map((model) {
                  return DropdownMenuItem<String>(
                    value: model,
                    child: Text(model),
                  );
                }).toList(),
          onChanged: _selectedMake == null
              ? null // Disables interaction
              : (newValue) {
                  setState(() {
                    _selectedModel = newValue;
                  });
                },
          validator: (val) => val == null ? 'Please select a model' : null,
        ),
          ],
        ),
      ),
      const SizedBox(width: 16.0), // Horizontal space between fields
      
      Expanded(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text("Year"),
          const SizedBox(height: 5.0),
          TextField(
            controller: yearController,
            decoration: const InputDecoration(
              
              border: OutlineInputBorder(),
            ),
          ),
        ],
          ),
              ),
    ],
  
  ),
  const SizedBox(height: 16.0),
        Row(
          children: [
            
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text("Mileage"),
                  const SizedBox(height: 5.0),
                  TextField(
                    controller: mileageController,
                    decoration: const InputDecoration(
                      
                      border: OutlineInputBorder(),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 16.0), // Horizontal space between fields
            
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text("Fuel Type"),
                  const SizedBox(height: 5.0),
                  TextField(
                    controller: fuelTypeController, 
                    decoration: const InputDecoration(
                      
                      border: OutlineInputBorder(),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
          TextButton(
            onPressed: () => _submitForm(context),
            child: const Text("Submit"),
          ),
          ],
    ),
     ),
      );
  }
}


class PersonalInfo extends StatefulWidget {
  const PersonalInfo({super.key});
  
  @override
  State<PersonalInfo> createState() => _PersonalInfoState();
}

class _PersonalInfoState extends State<PersonalInfo> {
  final TextEditingController firstNameController = TextEditingController();
  final TextEditingController lastNameController = TextEditingController();
  final TextEditingController phoneController = TextEditingController();
  final TextEditingController emailController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();
  final TextEditingController confirmPasswordController = TextEditingController();

  @override
  void dispose() {
    firstNameController.dispose();
    lastNameController.dispose();
    emailController.dispose();
    passwordController.dispose();
    phoneController.dispose();
    confirmPasswordController.dispose();
    super.dispose();
  }

  void _submitForm(BuildContext context) {
    // Handle form submission logic here
    final firstName = firstNameController.text;
    final lastName = lastNameController.text;
    final email = emailController.text;
    final password = passwordController.text;
    final confirmPassword = confirmPasswordController.text;

    final e = {
      "first_name": firstName,
      "last_name": lastName,
      "phone": phoneController.text,
      "email": email,
      "password_hash": password,
    };
    // You can perform validation and further processing here

    if (password != confirmPassword) {
      print("Passwords do not match");
      return;
    }
   context.push("/email_verification", extra: e);
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            "Personal Information",
            style: Theme.of(context)
                .textTheme
                .headlineLarge
          ),
          const SizedBox(height: 26.0),
          Row(
            children: [
              Expanded(
                child: Column(
                  children: [
 Text("First Name",
              style: Theme.of(context)
                  .textTheme
                  .bodyLarge
                  ),
          const SizedBox(height: 5.0),
          TextField(
            controller: firstNameController,
            decoration: const InputDecoration(
              
              border: OutlineInputBorder(),
            ),
          ),
                  ]
                )
              ),
              const SizedBox(width: 16.0),
              Expanded(
                child: Column(
                  children: [
                    Text("Last Name",
                        style: Theme.of(context)
                            .textTheme
                            .bodyLarge
                            ),
                    const SizedBox(height: 5.0),
                    TextField(
                      controller: lastNameController,
                      decoration: const InputDecoration(
                        
                        border: OutlineInputBorder(),
                      ),
                    ),
                  ]
                )
              )
            ],
          ),
          const SizedBox(height: 16.0),
          Text("Email", 
              style: Theme.of(context)
                  .textTheme
                  .bodyLarge
                  ),
          const SizedBox(height: 5.0),
          TextField(
            controller: emailController,
            decoration: const InputDecoration(
              
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 16.0),
          Text("Phone", 
              style: Theme.of(context)
                  .textTheme
                  .bodyLarge
                  ),
          const SizedBox(height: 5.0),
          TextField(
            controller: phoneController,
            decoration: const InputDecoration(
              
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 16.0),
          Text("Password", 
              style: Theme.of(context)
                  .textTheme
                  .bodyLarge
                  ),
          const SizedBox(height: 5.0),
          TextField(
            obscureText: true,
            controller: passwordController,
            decoration: const InputDecoration(
              
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 16.0),
          Text("Confirm Password", 
              style: Theme.of(context)
                  .textTheme
                  .bodyLarge
                  ),
          const SizedBox(height: 5.0),
          TextField(
            obscureText: true,
            controller: confirmPasswordController,
            decoration: const InputDecoration(
              
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 16.0),
          ElevatedButton(
            onPressed: () {
              // Handle form submission logic here
              _submitForm(context);
              
            },
            child: const Text("Submit"),
          ),
        ],
      ),
    );
  }
}


class EmailVerification extends StatefulWidget {
  final String otp;
  final Map<String, dynamic> data;
  const EmailVerification({super.key, required this.otp, required this.data});

  @override
  State<EmailVerification> createState() => _EmailVerificationState();
}

class _EmailVerificationState extends State<EmailVerification> {
  final TextEditingController verificationCodeController = TextEditingController();

  @override
  void dispose() {
    verificationCodeController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Text(
            "Check Your Email",
            style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 16.0),
          const Text(
            "A six digit verification code has been sent to your email. Please enter the code below to verify your email address.",
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 16.0),
          TextField(
            controller: verificationCodeController,
            decoration: const InputDecoration(
              labelText: "Verification Code",
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 16.0),
          ElevatedButton(
            onPressed: () {
              // Handle resend verification email logic here
              String text = verificationCodeController.text;
              if (text == widget.otp) {
                // Verification successful, navigate to the next screen
                context.push("/vehicle_info", extra: {"data": widget.data});
              } else {
                // Verification failed, show an error message
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text("Invalid verification code")),
                );
              }
            },
            child: const Text("Resend Verification Email"),
          ),
        ],
      ),
    );
  }
}