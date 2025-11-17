import 'dart:io';
import 'package:app/Choice-Screen/colors.dart';
import 'package:app/SignIn-Screen/SignIn.dart';
import 'package:app/bezier.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../services/auth_services.dart';

class SignUp extends StatefulWidget {
  const SignUp({super.key});

  @override
  State<SignUp> createState() => _SignUpState();
}

class _SignUpState extends State<SignUp> {
  final _formKey = GlobalKey<FormState>();
  bool isLoading = false;
  bool _isObscure = true;

  final TextEditingController firstNameController = TextEditingController();
  final TextEditingController lastNameController = TextEditingController();
  final TextEditingController emailController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();
  final TextEditingController jobController = TextEditingController();
  final TextEditingController ageController = TextEditingController();
  final TextEditingController competencesController = TextEditingController();

  String? selectedType;

  // Image picker
  File? _selectedImage;
  final ImagePicker _picker = ImagePicker();

  Future<void> _pickImage() async {
    final pickedFile = await _picker.pickImage(source: ImageSource.gallery);
    if (pickedFile != null) {
      setState(() {
        _selectedImage = File(pickedFile.path);
      });
    }
  }

  void _register() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => isLoading = true);

    String firstName = firstNameController.text.trim();
    String lastName = lastNameController.text.trim();
    String email = emailController.text.trim();
    String password = passwordController.text.trim();
    String job = jobController.text.trim();
    int age = int.tryParse(ageController.text.trim()) ?? 0;
    String type = selectedType ?? '';
    List<String> competences = competencesController.text
        .trim()
        .split(',')
        .map((e) => e.trim())
        .toList();

    bool success = await AuthService().register(
      firstName,
      lastName,
      email,
      job,
      password,
      age,
      type,
      competences,
      _selectedImage,
    );

    setState(() => isLoading = false);
//yotubersuper46@gmail.com
    if (success) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Registration successful!")),
      );
      Navigator.push(
          context, MaterialPageRoute(builder: (context) => const SignIn()));
    } else if (success == false) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Email already exists.")),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Registration failed.")),
      );
    }
  }

  InputDecoration _decoration(String label) => InputDecoration(
        labelText: label,
        labelStyle: TextStyle(
          color: ktextColor2,
          fontWeight: FontWeight.w600,
          fontSize: 16,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
        ),
        filled: true,
        fillColor: Colors.white,
      );

  @override
  void dispose() {
    firstNameController.dispose();
    lastNameController.dispose();
    emailController.dispose();
    passwordController.dispose();
    jobController.dispose();
    ageController.dispose();
    competencesController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: kbackgroundColor,
      body: SingleChildScrollView(
        child: Column(
          children: [
            ClipPath(
              clipper: WaveClipper(),
              child: Container(
                height: 180,
                color: Colors.deepPurple,
                alignment: Alignment.center,
                child: const Text(
                  'Sign Up',
                  style: TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24.0),
              child: Form(
                key: _formKey,
                child: Column(
                  children: [
                    const SizedBox(height: 20),
                    // Profile Image Picker
                    GestureDetector(
                      onTap: _pickImage,
                      child: CircleAvatar(
                        radius: 50,
                        backgroundImage: _selectedImage != null
                            ? FileImage(_selectedImage!)
                            : null,
                        backgroundColor: Colors.grey[200],
                        child: _selectedImage == null
                            ? const Icon(Icons.add_a_photo, size: 30)
                            : null,
                      ),
                    ),
                    const SizedBox(height: 20),

                    // First Name
                    TextFormField(
                      controller: firstNameController,
                      decoration: _decoration('First Name'),
                      validator: (value) => value == null || value.isEmpty
                          ? 'Please enter your first name'
                          : null,
                    ),
                    const SizedBox(height: 10),

                    // Last Name
                    TextFormField(
                      controller: lastNameController,
                      decoration: _decoration('Last Name'),
                      validator: (value) => value == null || value.isEmpty
                          ? 'Please enter your last name'
                          : null,
                    ),
                    const SizedBox(height: 10),

                    // Email
                    TextFormField(
                      controller: emailController,
                      keyboardType: TextInputType.emailAddress,
                      decoration: _decoration('Email'),
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Please enter your email';
                        }
                        final emailRegex =
                            RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$');
                        if (!emailRegex.hasMatch(value)) {
                          return 'Invalid email format';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 10),

                    // Password
                    TextFormField(
                      controller: passwordController,
                      obscureText: _isObscure,
                      decoration: _decoration('Password').copyWith(
                        suffixIcon: IconButton(
                          icon: Icon(
                            _isObscure
                                ? Icons.visibility_off
                                : Icons.visibility,
                          ),
                          onPressed: () =>
                              setState(() => _isObscure = !_isObscure),
                        ),
                      ),
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Please enter your password';
                        }
                        if (value.length < 6) {
                          return 'Password must be at least 6 characters';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 10),

                    // Job
                    TextFormField(
                      controller: jobController,
                      decoration: _decoration('Job'),
                      validator: (value) => value == null || value.isEmpty
                          ? 'Please enter your job'
                          : null,
                    ),
                    const SizedBox(height: 10),

                    // Age
                    TextFormField(
                      controller: ageController,
                      keyboardType: TextInputType.number,
                      decoration: _decoration('Age'),
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Please enter your age';
                        }
                        if (int.tryParse(value) == null) {
                          return 'Age must be a number';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 10),

                    // Type
                    DropdownButtonFormField<String>(
                      value: selectedType,
                      items: ['Junior', 'Senior']
                          .map((type) => DropdownMenuItem(
                                value: type,
                                child: Text(type),
                              ))
                          .toList(),
                      decoration: _decoration('Type'),
                      onChanged: (value) {
                        setState(() {
                          selectedType = value;
                        });
                      },
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Please select your type';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 10),

                    // Competences
                    TextFormField(
                      controller: competencesController,
                      decoration: _decoration('Competences').copyWith(
                        hintText: 'e.g. Flutter, Node.js, UI/UX',
                      ),
                      validator: (value) => value == null || value.isEmpty
                          ? 'Please enter your competences'
                          : null,
                    ),
                    const SizedBox(height: 20),

                    // Register Button
                    isLoading
                        ? const CircularProgressIndicator()
                        : ElevatedButton(
                            onPressed: _register,
                            style: ElevatedButton.styleFrom(
                              backgroundColor:
                                  const Color.fromARGB(255, 44, 1, 112),
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 99, vertical: 14),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(30),
                              ),
                            ),
                            child: const Text(
                              'Sign Up',
                              style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold),
                            ),
                          ),
                    const SizedBox(height: 40),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
