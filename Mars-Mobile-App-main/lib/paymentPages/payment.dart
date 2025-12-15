// lib/paymentPages/payment.dart
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:mars_app/homePages/home.dart'; // Certifique-se que HomePage está corretamente importado

class PaymentPage extends StatefulWidget {
  final String email;
  final String name;
  final String username;
  final String phone;
  final String nif;
  final String eventName;
  final String eventImageUrl;
  final double eventPrice;
  // Se você tiver userId e eventId como propriedades que são passadas para PaymentPage,
  // descomente-as e passe-as para o payload em _processarSubscricaoCompleta se o backend as esperar.
  // final int? userId; // Exemplo: poderia ser widget.userId
  // final int? eventId; // Exemplo: poderia ser widget.eventId

  const PaymentPage({
    Key? key,
    required this.email,
    required this.name,
    required this.username,
    required this.phone,
    required this.nif,
    required this.eventName,
    required this.eventImageUrl,
    required this.eventPrice,
    // this.userId,
    // this.eventId,
  }) : super(key: key);

  @override
  State<PaymentPage> createState() => _PaymentPageState();
}



class _PaymentPageState extends State<PaymentPage> {
  bool _isLoading = false;
  String? _selectedPaymentMethod;
  final _formKey = GlobalKey<FormState>();

  final TextEditingController _cardHolderNameController = TextEditingController();
  final TextEditingController _cardNumberController = TextEditingController();
  final TextEditingController _expiryDateController = TextEditingController();
  final TextEditingController _cvvController = TextEditingController();
  final TextEditingController _mbwayPhoneController = TextEditingController();

  @override
  void dispose() {
    _cardHolderNameController.dispose();
    _cardNumberController.dispose();
    _expiryDateController.dispose();
    _cvvController.dispose();
    _mbwayPhoneController.dispose();
    super.dispose();
  }

  bool get _isCardMethodSelected =>
      _selectedPaymentMethod == 'credit_card' ||
      _selectedPaymentMethod == 'debit_card' ||
      _selectedPaymentMethod == 'mastercard';

  bool get _isMbwayMethodSelected => _selectedPaymentMethod == 'mbway';

  // Definição da função _processarSubscricaoCompleta
  Future<Map<String, dynamic>?> _processarSubscricaoCompleta() async {
    print("--- _processarSubscricaoCompleta FOI CHAMADA ---");
    const String apiUrl = 'https://marsapi2025.azurewebsites.net/api/SubscricaoCompleta/Processar';

    Map<String, dynamic> payload = {
      // O DTO do backend (ProcessarSubscricaoCompletaDto) espera:
      // EmailUtilizador, NomeEvento, PrecoEvento, MetodoPagamentoSelecionado, StatusPagamento
      // E opcionalmente: UtilizadorID, EventoID, CardHolderName, CardNumberLast4, CardExpiryDate, MbwayPhone
      'EmailUtilizador': widget.email,
      'NomeEvento': widget.eventName,
      'PrecoEvento': widget.eventPrice,
      'MetodoPagamentoSelecionado': _selectedPaymentMethod,
      'StatusPagamento': 'Concluido',

      // Se você tiver UserID e EventoID disponíveis no widget, pode enviá-los:
      // 'UtilizadorID': widget.userId, // Descomente e use se tiver widget.userId
      // 'EventoID': widget.eventId,     // Descomente e use se tiver widget.eventId

      if (_isCardMethodSelected) ...{
        'CardHolderName': _cardHolderNameController.text,
        'CardNumberLast4': _cardNumberController.text.length >= 4
            ? _cardNumberController.text.substring(_cardNumberController.text.length - 4)
            : _cardNumberController.text,
        'CardExpiryDate': _expiryDateController.text,
      },
      if (_isMbwayMethodSelected) ...{
        'MbwayPhone': _mbwayPhoneController.text,
      },
    };

    print('Sending payload to $apiUrl: ${jsonEncode(payload)}');

    try {
      final response = await http.post(
        Uri.parse(apiUrl),
        headers: <String, String>{
          'Content-Type': 'application/json; charset=UTF-8',
        },
        body: jsonEncode(payload),
      );

      print('API Response Status Code: ${response.statusCode}');
      print('API Response Body: ${response.body}');

      if (response.body.isNotEmpty) {
        try {
          return jsonDecode(response.body) as Map<String, dynamic>;
        } catch(e) {
          print('Error decoding JSON response: ${response.body} - Error: $e');
          if (response.statusCode >= 400) {
            return {'message': 'API Error ${response.statusCode}', 'details': response.body};
          }
          return {'message': 'Failed to decode API response.', 'details': response.body};
        }
      } else if (response.statusCode >= 200 && response.statusCode < 300) {
        return {'message': 'Subscription processed (HTTP ${response.statusCode}), but no details returned from API.', 'statusPagamento': 'Unknown'};
      } else {
         return {'message': 'API Error: ${response.statusCode}', 'details': 'No response body from server.'};
      }
    } catch (e) {
      print('Network or other error sending data to API: $e');
      return {'message': 'Could not connect to the server. Please check your internet connection.', 'details': e.toString()};
    }
  }

  Future<void> _pay() async {
    if (_selectedPaymentMethod == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please choose a payment method.')),
      );
      return;
    }

    bool isFormValid = true;
    if (_isCardMethodSelected) {
      isFormValid = _formKey.currentState?.validate() ?? false;
    } else if (_isMbwayMethodSelected) {
      if (_mbwayPhoneController.text.isEmpty || _mbwayPhoneController.text.length != 9) {
        ScaffoldMessenger.of(context).showSnackBar(
           const SnackBar(content: Text('Please enter a valid 9-digit MBWay phone number.')),
        );
        isFormValid = false;
      }
    }
    if (!isFormValid) {
       ScaffoldMessenger.of(context).showSnackBar(
         const SnackBar(content: Text('Please fill in all payment details correctly.')),
       );
      return;
    }

    setState(() {
      _isLoading = true;
    });

    // Chamada à função _processarSubscricaoCompleta
    Map<String, dynamic>? apiResponse = await _processarSubscricaoCompleta();

    if (mounted) {
      setState(() {
        _isLoading = false;
      });

      bool isSuccess = apiResponse != null &&
                       apiResponse.containsKey('bilheteId') &&
                       apiResponse['bilheteId'] != null &&
                       apiResponse['statusPagamento']?.toString().toLowerCase() == 'concluido';

      if (isSuccess) {
        showDialog(
          context: context,
          builder: (BuildContext dialogContext) {
            return AlertDialog(
              backgroundColor: Colors.grey[850],
              title: const Text('Payment & Ticket Successful!', style: TextStyle(color: Colors.white)),
              content: Text(
                'Your subscription and ticket have been successfully registered. Ticket Code: ${apiResponse['ticketCode'] ?? apiResponse['bilheteId']}',
                style: const TextStyle(color: Colors.white70),
              ),
              actions: <Widget>[
                TextButton(
                  child: const Text('OK', style: TextStyle(color: Colors.blueAccent)),
                  onPressed: () {
                    Navigator.of(dialogContext).pop();
                    Navigator.pushAndRemoveUntil(
                      context,
                      MaterialPageRoute(
                        builder: (context) => HomePage(
                          currentUserEmail: widget.email,
                          currentUserName: widget.name,
                          currentUserUsername: widget.username,
                          currentUserPhone: widget.phone,
                          currentUserNif: widget.nif,
                          currentUserId: (apiResponse['utilizadorId'] is int)
                              ? apiResponse['utilizadorId']
                              : (apiResponse['utilizadorId'] is String ? int.tryParse(apiResponse['utilizadorId']) ?? 0 : 0),
                        ),
                      ),
                      (Route<dynamic> route) => false,
                    );
                  },
                ),
              ],
            );
          },
        );
      } else {
        String errorMessage = "Subscription processing issue.";
        if (apiResponse != null) {
            if (apiResponse.containsKey('message') && apiResponse['message'] != null) {
              errorMessage = apiResponse['message'];
            } else if (apiResponse.containsKey('detail')  && apiResponse['detail'] != null) {
              errorMessage = "Error from server: ${apiResponse['detail']}";
            } else if (apiResponse.containsKey('errors')) {
                try {
                    Map<String, dynamic> errors = apiResponse['errors'] as Map<String,dynamic>;
                    StringBuffer messages = StringBuffer();
                    errors.forEach((key, value) {
                        if (value is List) {
                            messages.writeln("$key: ${value.join(', ')}");
                        } else {
                           messages.writeln("$key: $value");
                        }
                    });
                    if (messages.isNotEmpty) errorMessage = messages.toString(); else errorMessage = "Validation errors occurred.";
                } catch (e) {
                    print("Error parsing API 'errors' field: $e");
                    errorMessage = "Failed to parse error details from API.";
                }
            } else if (apiResponse.containsKey('statusPagamento') && apiResponse['statusPagamento']?.toString().toLowerCase() != 'concluido' ) {
                 errorMessage = "Subscription registered, but payment not confirmed or ticket not issued. Status: ${apiResponse['statusPagamento']}.";
            } else {
                errorMessage = "An unknown issue occurred while processing your subscription.";
            }
        } else {
            errorMessage = "No response from server or network error.";
        }

        showDialog(
          context: context,
          builder: (BuildContext dialogContext) {
            return AlertDialog(
              backgroundColor: Colors.grey[850],
              title: const Text('Subscription Status', style: TextStyle(color: Colors.orangeAccent)),
              content: Text(errorMessage, style: const TextStyle(color: Colors.white70)),
              actions: <Widget>[
                TextButton(
                  child: const Text('OK', style: TextStyle(color: Colors.blueAccent)),
                  onPressed: () {
                    Navigator.of(dialogContext).pop();
                     if (apiResponse != null && apiResponse.containsKey('inscricaoId') && apiResponse['inscricaoId'] != null && !isSuccess) {
                        Navigator.pushAndRemoveUntil(
                          context,
                          MaterialPageRoute(
                            builder: (context) => HomePage(
                              currentUserEmail: widget.email,
                              currentUserName: widget.name,
                              currentUserUsername: widget.username,
                              currentUserPhone: widget.phone,
                              currentUserNif: widget.nif,
                              currentUserId: (apiResponse['utilizadorId'] is int)
                                  ? apiResponse['utilizadorId']
                                  : (apiResponse['utilizadorId'] is String ? int.tryParse(apiResponse['utilizadorId']) ?? 0 : 0),
                            ),
                          ),
                          (Route<dynamic> route) => false,
                        );
                    }
                  },
                ),
              ],
            );
          },
        );
      }
    }
  }

  void _showPaymentMethodChooser() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (BuildContext bc) {
        return Container(
          decoration: BoxDecoration(
            color: Colors.grey[900],
            borderRadius: const BorderRadius.vertical(top: Radius.circular(25.0)),
          ),
          padding: const EdgeInsets.all(20),
          child: Wrap(
            children: <Widget>[
              const Padding(
                padding: EdgeInsets.only(bottom: 16.0),
                child: Text(
                  'Choose payment method',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              _buildPaymentOption('Credit Card', 'credit_card'),
              _buildPaymentOption('Debit Card', 'debit_card'),
              _buildPaymentOption('Mastercard', 'mastercard'),
              _buildPaymentOption('MBWay', 'mbway'),
            ],
          ),
        );
      },
    );
  }

  Widget _buildPaymentOption(String title, String value) {
    return ListTile(
      leading: Icon(
        _selectedPaymentMethod == value ? Icons.radio_button_on : Icons.radio_button_off,
        color: Colors.blueAccent,
      ),
      title: Text(title, style: const TextStyle(color: Colors.white)),
      onTap: () {
        setState(() {
          _selectedPaymentMethod = value;
          _cardHolderNameController.clear();
          _cardNumberController.clear();
          _expiryDateController.clear();
          _cvvController.clear();
          _mbwayPhoneController.clear();
        });
        Navigator.pop(context);
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios, color: Colors.white),
          onPressed: () {
            if (!_isLoading) Navigator.of(context).pop();
          },
        ),
        title: const Text(
          'Payment',
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.w600,
            fontSize: 20,
          ),
        ),
        centerTitle: true,
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator(color: Colors.white))
          : SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            const SizedBox(height: 20),
            const Text(
              'You sure\nyou want to\nsubscribe?',
              style: TextStyle(
                fontSize: 30,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 20),
            Container(
              width: double.infinity,
              height: 200,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(10),
                image: DecorationImage(
                  image: widget.eventImageUrl.startsWith('http') || widget.eventImageUrl.startsWith('https')
                      ? NetworkImage(widget.eventImageUrl) as ImageProvider
                      : AssetImage(widget.eventImageUrl),
                  fit: BoxFit.cover,
                  onError: (exception, stackTrace) {
                    print('Error loading network image for event: $exception');
                  },
                ),
              ),
            ),
            const SizedBox(height: 20),
            const Align(
              alignment: Alignment.centerLeft,
              child: Text(
                'Payment Method',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            const SizedBox(height: 10),
            Container(
              padding: const EdgeInsets.all(16.0),
              decoration: BoxDecoration(
                color: Colors.grey[850],
                borderRadius: BorderRadius.circular(10),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      _selectedPaymentMethod == null
                          ? const Icon(Icons.credit_card, color: Colors.white70) 
                          : _isCardMethodSelected
                          ? Icon(Icons.credit_card, color: _selectedPaymentMethod == 'mastercard' ? Colors.orange : Colors.blue) 
                          : _isMbwayMethodSelected
                          ? const Icon(Icons.phone_android, color: Colors.green) 
                          : const Icon(Icons.help_outline, color: Colors.white70),
                      const SizedBox(width: 10),
                      Text(
                        _selectedPaymentMethod == null
                            ? 'No method selected' 
                            : _selectedPaymentMethod == 'credit_card'
                            ? 'Credit Card' 
                            : _selectedPaymentMethod == 'debit_card'
                            ? 'Debit Card' 
                            : _selectedPaymentMethod == 'mastercard'
                            ? 'Mastercard'
                            : _selectedPaymentMethod == 'mbway'
                            ? (_mbwayPhoneController.text.isNotEmpty ? _mbwayPhoneController.text : 'MBWay')
                            : 'Unknown',
                        style: const TextStyle(color: Colors.white, fontSize: 16),
                      ),
                    ],
                  ),
                  if (_isCardMethodSelected && _expiryDateController.text.isNotEmpty)
                    Text(
                      _expiryDateController.text,
                      style: const TextStyle(color: Colors.white70, fontSize: 14),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            GestureDetector(
              onTap: _showPaymentMethodChooser,
              child: const Column(
                children: [
                  Text(
                    '+ choose payment method',
                    style: TextStyle(
                      color: Colors.blueAccent,
                      fontSize: 16,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  SizedBox(height: 10),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.credit_card, color: Colors.white70, size: 30),
                      SizedBox(width: 5),
                      Icon(Icons.payment, color: Colors.white70, size: 30),
                      SizedBox(width: 5),
                      Icon(Icons.phone_android, color: Colors.white70, size: 30),
                    ],
                  ),
                  SizedBox(height: 20),
                ],
              ),
            ),
            if (_isCardMethodSelected)
              Form(
                key: _formKey,
                child: Column(
                  children: [
                    _buildTextField(
                      controller: _cardHolderNameController,
                      labelText: 'Cardholder Name',
                      validator: (value) => value!.isEmpty ? 'Cardholder name is required.' : null, 
                    ),
                    _buildTextField(
                      controller: _cardNumberController,
                      labelText: 'Card Number',
                      keyboardType: TextInputType.number,
                      validator: (value) => (value!.isEmpty || value.length < 16) ? 'Invalid card number (at least 16 digits).' : null, 
                    ),
                    Row(
                      children: [
                        Expanded(
                          child: _buildTextField(
                            controller: _expiryDateController,
                            labelText: 'Expiry (MM/YY)',
                            keyboardType: TextInputType.datetime,
                            validator: (value) => (value!.isEmpty || value.length != 5 || !value.contains('/')) ? 'Invalid MM/YY format.' : null, 
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: _buildTextField(
                            controller: _cvvController,
                            labelText: 'CVV',
                            keyboardType: TextInputType.number,
                            obscureText: true,
                            validator: (value) => (value!.isEmpty || value.length < 3) ? 'Invalid CVV (3 or 4 digits).' : null, 
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),
                  ],
                ),
              ),
            if (_isMbwayMethodSelected)
              _buildTextField(
                controller: _mbwayPhoneController,
                labelText: 'MBWay Phone Number',
                keyboardType: TextInputType.phone,
                validator: (value) => (value!.isEmpty || value.length != 9) ? 'Invalid phone number (9 digits).' : null,
              ),
            const SizedBox(height: 20),
            Container(
              width: double.infinity,
              height: 1,
              color: Colors.grey.shade700,
              margin: const EdgeInsets.symmetric(vertical: 10),
            ),
            const SizedBox(height: 10),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Text(
                  'Total',
                  style: TextStyle(
                    fontSize: 18,
                    color: Colors.white,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(width: 10),
                Text(
                  '${widget.eventPrice.toStringAsFixed(2)}\$',
                  style: const TextStyle(
                    fontSize: 18,
                    color: Colors.white,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 30),
            ElevatedButton(
              onPressed: _isLoading ? null : _pay,
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.white,
                foregroundColor: Colors.black,
                padding: const EdgeInsets.symmetric(horizontal: 80, vertical: 20),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
                disabledBackgroundColor: Colors.grey[300],
              ),
              child: _isLoading 
                  ? const SizedBox(height: 20, width: 20, child: CircularProgressIndicator(color: Colors.black, strokeWidth: 3.0))
                  : const Text(
                      'Pay',
                      style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
                    ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String labelText,
    TextInputType keyboardType = TextInputType.text,
    bool obscureText = false,
    String? Function(String?)? validator,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: TextFormField(
        controller: controller,
        keyboardType: keyboardType,
        obscureText: obscureText,
        style: const TextStyle(color: Colors.white),
        decoration: InputDecoration(
          labelText: labelText,
          labelStyle: const TextStyle(color: Colors.white70),
          enabledBorder: const OutlineInputBorder(
            borderSide: BorderSide(color: Colors.white54),
          ),
          focusedBorder: const OutlineInputBorder(
            borderSide: BorderSide(color: Colors.blueAccent),
          ),
          errorStyle: const TextStyle(color: Colors.redAccent),
          errorBorder: const OutlineInputBorder(
            borderSide: BorderSide(color: Colors.redAccent),
          ),
          focusedErrorBorder: const OutlineInputBorder(
            borderSide: BorderSide(color: Colors.redAccent, width: 2.0),
          ),
        ),
        validator: validator,
      ),
    );
  }
}