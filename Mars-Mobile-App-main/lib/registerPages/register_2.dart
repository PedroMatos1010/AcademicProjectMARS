import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:email_validator/email_validator.dart';
import 'package:mars_app/loginPages/login.dart';
import 'package:flutter/gestures.dart';
import 'package:mars_app/registerPages/registerErrorPage.dart';

class Register2 extends StatefulWidget {
  final String email;
  final String firstName;
  final String password;

  const Register2({
    super.key,
    required this.email,
    required this.firstName,
    required this.password,
  });

  @override
  State<Register2> createState() => _Register2State();
}

class _Register2State extends State<Register2> {
  final _usernameController = TextEditingController();
  final _nifController = TextEditingController();
  final _phoneController = TextEditingController();
  String? _usernameError;
  String? _nifError;
  String? _phoneError;
  String? _selectedGender; // Variável para armazenar o sexo selecionado

  @override
  void dispose() {
    _usernameController.dispose();
    _nifController.dispose();
    _phoneController.dispose();
    super.dispose();
  }

  Future<void> _completeRegistration() async {
    final username = _usernameController.text.trim();
    final nif = _nifController.text.trim();
    final phone = _phoneController.text.trim().isNotEmpty ? '+351${_phoneController.text.trim()}' : '';

    setState(() {
      _usernameError = username.isEmpty ? 'Username is required.' : null; // Translated

      if (nif.isEmpty) {
        _nifError = 'NIF is required.'; // Translated
      } else if (nif.length != 9 || int.tryParse(nif) == null) {
        _nifError = 'NIF must be exactly 9 numeric digits.'; // Translated
      } else {
        _nifError = null;
      }

      if (_phoneController.text.trim().isEmpty) {
        _phoneError = 'Phone is required.'; // Translated
      } else if (_phoneController.text.trim().length != 9 || int.tryParse(_phoneController.text.trim()) == null) {
        _phoneError = 'Phone must be 9 numeric digits.'; // Translated
      } else {
        _phoneError = null;
      }
    });

    if (_usernameError != null || _nifError != null || _phoneError != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please correct the errors before continuing.')), // Translated
      );
      return;
    }

    if (_selectedGender == null || _selectedGender!.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select your gender.')), // Translated
      );
      return;
    }

    // NOVO: Mapear a string selecionada para 'M', 'F' ou null/vazio para 'Outro'
    String? genderForApi;
    if (_selectedGender == 'Male') { // Changed from 'Masculino'
      genderForApi = 'M';
    } else if (_selectedGender == 'Female') { // Changed from 'Feminino'
      genderForApi = 'F';
    } else { // 'Other'
      genderForApi = null; // Ou String.empty se a API aceitar string vazia para Outro
    }


    const String apiUrl = 'https://marsapi2025.azurewebsites.net/api/Utilizador';

    try {
      final response = await http.post(
        Uri.parse(apiUrl),
        headers: <String, String>{
          'Content-Type': 'application/json; charset=UTF-8',
        },
        body: jsonEncode(<String, dynamic>{
          'email': widget.email,
          'nome': widget.firstName,
          'username': username,
          'phone': phone,
          'nif': nif,
          'password': widget.password,
          'sexo': genderForApi, // NOVO: Envia o valor mapeado para a API
        }),
      );

      if (response.statusCode == 201) {
        print('User registered successfully!'); // Translated
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (context) => const LoginPage()),
        );
      } else if (response.statusCode == 400) {
        String errorMessage = 'Data error. Please check the information.'; // Translated
        try {
          final responseData = jsonDecode(response.body);
          errorMessage = responseData['message'] ?? response.body;
        } catch (e) {
          errorMessage = response.body.isNotEmpty ? response.body : errorMessage;
        }
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(errorMessage),
          ),
        );
      } else {
        print('Error registering user: ${response.statusCode}'); // Translated
        String errorMessage = 'Unexpected server error (${response.statusCode}). Please try again later.'; // Translated
        try {
          final responseData = jsonDecode(response.body);
          errorMessage = responseData['message'] ?? response.body;
        } catch (e) {
          errorMessage = response.body.isNotEmpty ? response.body : errorMessage;
        }
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(errorMessage),
          ),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Server connection error: $e. Check your internet connection.')), // Translated
      );
    }
  }

  Widget _buildTextField({
    required String label,
    required TextEditingController controller,
    TextInputType keyboardType = TextInputType.text,
    String? errorText,
    ValueChanged<String>? onChanged,
    bool obscureText = false,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(color: Colors.white, fontSize: 16),
        ),
        TextField(
          controller: controller,
          keyboardType: keyboardType,
          obscureText: obscureText,
          style: const TextStyle(color: Colors.white),
          decoration: InputDecoration(
            enabledBorder: const UnderlineInputBorder(
              borderSide: BorderSide(color: Colors.white),
            ),
            focusedBorder: const UnderlineInputBorder(
              borderSide: BorderSide(color: Colors.white),
            ),
            errorText: errorText,
            errorStyle: const TextStyle(color: Colors.red, fontSize: 12),
          ),
          onChanged: onChanged,
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: Padding(
        padding: const EdgeInsets.all(24.0),
        child: ListView(
          children: [
            Align(
              alignment: Alignment.topRight,
              child: IconButton(
                icon: const Icon(Icons.arrow_back_ios, color: Colors.white),
                onPressed: () => Navigator.pop(context),
              ),
            ),
            const SizedBox(height: 32),
            const Text(
              'Complete Your Registration',
              style: TextStyle(
                fontSize: 40,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
            const SizedBox(height: 48),
            _buildTextField(
              label: 'Username',
              controller: _usernameController,
              errorText: _usernameError,
              onChanged: (value) {
                setState(() => _usernameError = value.trim().isEmpty ? 'Username is required.' : null); // Translated
              },
            ),
            const SizedBox(height: 32),
            _buildTextField(
              label: 'NIF',
              controller: _nifController,
              keyboardType: TextInputType.number,
              errorText: _nifError,
              onChanged: (value) {
                setState(() {
                  if (value.isEmpty) {
                    _nifError = 'NIF is required.'; // Translated
                  } else if (value.length != 9 || int.tryParse(value) == null) {
                    _nifError = 'NIF must be exactly 9 numeric digits.'; // Translated
                  } else {
                    _nifError = null;
                  }
                });
              },
            ),
            const SizedBox(height: 32),
            const Text(
              'Phone', // Translated from "Telefone"
              style: TextStyle(color: Colors.white, fontSize: 16),
            ),
            Row(
              children: [
                const Text('+351', style: TextStyle(color: Colors.white)),
                const SizedBox(width: 8),
                Expanded(
                  child: TextField(
                    controller: _phoneController,
                    keyboardType: TextInputType.phone,
                    style: const TextStyle(color: Colors.white),
                    decoration: InputDecoration(
                      enabledBorder: const UnderlineInputBorder(
                        borderSide: BorderSide(color: Colors.white),
                      ),
                      focusedBorder: const UnderlineInputBorder(
                        borderSide: BorderSide(color: Colors.white),
                      ),
                      errorText: _phoneError,
                      errorStyle: const TextStyle(color: Colors.red, fontSize: 12),
                    ),
                    onChanged: (value) {
                      setState(() {
                        if (value.isEmpty) {
                          _phoneError = 'Phone is required.'; // Translated
                        } else if (value.length != 9 || int.tryParse(value) == null) {
                          _phoneError = 'Phone must be 9 numeric digits.'; // Translated
                        } else {
                          _phoneError = null;
                        }
                      });
                    },
                  ),
                ),
              ],
            ),
            const SizedBox(height: 32),
            // Campo de seleção para o sexo (DropdownButtonFormField)
            DropdownButtonFormField<String>(
              decoration: InputDecoration(
                labelText: 'Gender', // Translated from "Sexo"
                labelStyle: const TextStyle(color: Colors.white70),
                enabledBorder: const OutlineInputBorder(
                  borderSide: BorderSide(color: Colors.white54),
                ),
                focusedBorder: const OutlineInputBorder(
                  borderSide: BorderSide(color: Colors.blueAccent),
                ),
                errorStyle: const TextStyle(color: Colors.red),
                filled: true,
                fillColor: Colors.grey[800],
              ),
              value: _selectedGender,
              dropdownColor: Colors.grey[800],
              style: const TextStyle(color: Colors.white),
              iconEnabledColor: Colors.white,
              items: <String>['Male', 'Female', 'Other'] // Translated from ['Masculino', 'Feminino', 'Outro']
                  .map<DropdownMenuItem<String>>((String value) {
                return DropdownMenuItem<String>(
                  value: value,
                  child: Text(value),
                );
              }).toList(),
              onChanged: (String? newValue) {
                setState(() {
                  _selectedGender = newValue;
                });
              },
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'Please select your gender.'; // Translated
                }
                return null;
              },
            ),
            const SizedBox(height: 48),
            Align(
              alignment: Alignment.center,
              child: ElevatedButton(
                onPressed: _completeRegistration,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.transparent,
                  side: const BorderSide(color: Colors.white),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(30),
                  ),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 48,
                    vertical: 16,
                  ),
                ),
                child: const Text(
                  'Finish', // Translated from "Finalizar"
                  style: TextStyle(color: Colors.white, fontSize: 18),
                ),
              ),
            ),
            const SizedBox(height: 24),
            Align(
              alignment: Alignment.center,
              child: RichText(
                text: TextSpan(
                  style: const TextStyle(color: Colors.grey),
                  children: [
                    const TextSpan(text: 'Already have an account? '), // Translated from "Já tem uma conta? "
                    TextSpan(
                      text: 'Login Here',
                      style: const TextStyle(
                        color: Colors.blue,
                        decoration: TextDecoration.underline,
                      ),
                      // Usar TapGestureRecognizer para o clique no texto
                      recognizer: TapGestureRecognizer()
                        ..onTap = () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => const LoginPage(),
                            ),
                          );
                        },
                    ),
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