// lib/subscriptionPages/subscription.dart
import 'package:flutter/material.dart';
import 'package:mars_app/paymentPages/payment.dart';

class SubscriptionPage extends StatelessWidget {
  final String email;
  final String name;
  final String username;
  final String phone;
  final String nif;
  final String eventName;
  final String eventImageUrl;
  final double eventPrice;
  final int currentUserId;
  final int eventID;
  final int salaID; // << ADICIONADO: salaID

  const SubscriptionPage({
    super.key,
    required this.email,
    required this.name,
    required this.username,
    required this.phone,
    required this.nif,
    required this.eventName,
    required this.eventImageUrl,
    required this.eventPrice,
    required this.currentUserId,
    required this.eventID,
    required this.salaID, // << ADICIONADO
  });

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
            Navigator.of(context).pop();
          },
        ),
        centerTitle: true,
        title: const Text(
          'Subscribe',
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.w600,
            fontSize: 20,
          ),
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            const SizedBox(height: 20),
            const Text(
              'Are you sure?',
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
                  image: eventImageUrl.startsWith('http') || eventImageUrl.startsWith('https')
                      ? NetworkImage(eventImageUrl) as ImageProvider
                      : AssetImage(eventImageUrl),
                  fit: BoxFit.cover,
                ),
              ),
            ),
            const SizedBox(height: 20),
            Text(
              '1x ticket for\n"${eventName}"',
              style: const TextStyle(
                fontSize: 18,
                color: Colors.white,
                fontWeight: FontWeight.w500,
                height: 1.4,
              ),
              textAlign: TextAlign.center,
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
                  '${eventPrice.toStringAsFixed(2)}\$',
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
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => PaymentPage(
                      email: email,
                      name: name,
                      username: username,
                      phone: phone,
                      nif: nif,
                      eventName: eventName,
                      eventImageUrl: eventImageUrl,
                      eventPrice: eventPrice,
                    ),
                  ),
                );
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.white,
                foregroundColor: Colors.black,
                padding: const EdgeInsets.symmetric(horizontal: 80, vertical: 20),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              child: const Text(
                'Next',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}