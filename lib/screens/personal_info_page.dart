import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:google_fonts/google_fonts.dart';

class PersonalInfoPage extends StatefulWidget {
  final String userId;
  const PersonalInfoPage({super.key, required this.userId});

  @override
  State<PersonalInfoPage> createState() => _PersonalInfoPageState();
}

class _PersonalInfoPageState extends State<PersonalInfoPage> {
  int _currentStep = 0;

  final TextEditingController dobController = TextEditingController();
  final TextEditingController heightController = TextEditingController();
  final TextEditingController weightController = TextEditingController();
  final TextEditingController targetWeightController = TextEditingController();
  final TextEditingController medicalConditionsController =
      TextEditingController();
  final TextEditingController allergiesController = TextEditingController();

  String? gender;
  String? activityLevel;
  String? dietType;

  bool isLoading = false;

  @override
  Widget build(BuildContext context) {
    List<Step> steps = [
      Step(
        title: Text(
          "Basic Info",
          style: GoogleFonts.poppins(fontWeight: FontWeight.bold),
        ),
        content: Column(
          children: [
            _buildTextField(
              dobController,
              "Date of Birth (YYYY-MM-DD)",
              Icons.cake,
            ),
            const SizedBox(height: 12),
            _buildDropdown(
              "Gender",
              ["Male", "Female"],
              gender,
              (val) => setState(() => gender = val),
            ),
          ],
        ),
      ),
      Step(
        title: Text(
          "Physical Stats",
          style: GoogleFonts.poppins(fontWeight: FontWeight.bold),
        ),
        content: Column(
          children: [
            _buildTextField(heightController, "Height (cm)", Icons.height),
            const SizedBox(height: 12),
            _buildTextField(
              weightController,
              "Current Weight (kg)",
              Icons.fitness_center,
            ),
            const SizedBox(height: 12),
            _buildTextField(
              targetWeightController,
              "Target Weight (kg)",
              Icons.monitor_weight,
            ),
            const SizedBox(height: 12),
            _buildDropdown(
              "Activity Level",
              ["Sedentary", "Lightly Active", "Active", "Very Active"],
              activityLevel,
              (val) => setState(() => activityLevel = val),
            ),
          ],
        ),
      ),
      Step(
        title: Text(
          "Health & Lifestyle",
          style: GoogleFonts.poppins(fontWeight: FontWeight.bold),
        ),
        content: Column(
          children: [
            _buildTextField(
              medicalConditionsController,
              "Medical Conditions",
              Icons.medical_services,
            ),
            const SizedBox(height: 12),
            _buildTextField(
              allergiesController,
              "Allergies / Dietary Restrictions",
              Icons.no_food,
            ),
          ],
        ),
      ),
      Step(
        title: Text(
          "Diet & Preferences",
          style: GoogleFonts.poppins(fontWeight: FontWeight.bold),
        ),
        content: _buildDropdown(
          "Diet Type",
          ["Omnivore", "Vegetarian", "Vegan", "Keto", "Other"],
          dietType,
          (val) => setState(() => dietType = val),
        ),
      ),
      Step(
        title: Text(
          "Summary",
          style: GoogleFonts.poppins(fontWeight: FontWeight.bold),
        ),
        content: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text("DOB: ${dobController.text}", style: GoogleFonts.poppins()),
            Text("Gender: $gender", style: GoogleFonts.poppins()),
            Text(
              "Height: ${heightController.text} cm",
              style: GoogleFonts.poppins(),
            ),
            Text(
              "Weight: ${weightController.text} kg",
              style: GoogleFonts.poppins(),
            ),
            Text(
              "Target Weight: ${targetWeightController.text} kg",
              style: GoogleFonts.poppins(),
            ),
            Text(
              "Activity Level: $activityLevel",
              style: GoogleFonts.poppins(),
            ),
            Text(
              "Medical Conditions: ${medicalConditionsController.text}",
              style: GoogleFonts.poppins(),
            ),
            Text(
              "Allergies/Diet: ${allergiesController.text}",
              style: GoogleFonts.poppins(),
            ),
            Text("Diet Type: $dietType", style: GoogleFonts.poppins()),
          ],
        ),
      ),
    ];

    return Scaffold(
      appBar: AppBar(
        title: const Text("Complete Your Profile"),
        backgroundColor: Colors.blue,
      ),
      backgroundColor: Colors.grey[100],
      body: Stepper(
        type: StepperType.vertical,
        currentStep: _currentStep,
        steps: steps,
        onStepContinue: () {
          if (_currentStep < steps.length - 1) {
            setState(() => _currentStep++);
          } else {
            _submitData();
          }
        },
        onStepCancel: () {
          if (_currentStep > 0) setState(() => _currentStep--);
        },
      ),
    );
  }

  Widget _buildTextField(
    TextEditingController controller,
    String label,
    IconData icon,
  ) {
    return TextField(
      controller: controller,
      decoration: InputDecoration(
        hintText: label,
        prefixIcon: Icon(icon),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
        filled: true,
        fillColor: Colors.white,
      ),
    );
  }

  Widget _buildDropdown(
    String label,
    List<String> items,
    String? value,
    Function(String?) onChanged,
  ) {
    return DropdownButtonFormField<String>(
      value: value,
      decoration: InputDecoration(
        labelText: label,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
        filled: true,
        fillColor: Colors.white,
      ),
      items: items
          .map((e) => DropdownMenuItem(value: e, child: Text(e)))
          .toList(),
      onChanged: onChanged,
    );
  }

  Future<void> _submitData() async {
    setState(() => isLoading = true);

    final url = Uri.parse("http://10.118.75.134:5000/update-profile");
    final payload = {
      "user_id": widget.userId,
      "dob": dobController.text.trim(),
      "gender": gender,
      "height": heightController.text.trim(),
      "weight": weightController.text.trim(),
      "target_weight": targetWeightController.text.trim(),
      "activity_level": activityLevel,
      "medical_conditions": medicalConditionsController.text.trim(),
      "allergies": allergiesController.text.trim(),
      "diet_type": dietType,
    };

    print("📤 Sending POST to $url");
    print("📦 Payload: $payload");

    try {
      final response = await http.post(
        url,
        headers: {"Content-Type": "application/json"},
        body: jsonEncode(payload),
      );

      print("📥 Response: ${response.statusCode} ${response.body}");

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        if (data['status'] == 'success') {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text("Profile updated successfully!")),
          );
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(data['message'] ?? "Update failed")),
          );
        }
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Error: ${response.statusCode}")),
        );
      }
    } catch (e) {
      print("🔥 API Exception: $e");
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text("API call failed: $e")));
    } finally {
      setState(() => isLoading = false);
    }
  }
}
