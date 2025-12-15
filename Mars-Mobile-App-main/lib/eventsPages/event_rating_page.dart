// lib/eventsPages/event_rating_page.dart
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import '../eventsPages/event_comment_page.dart';

class EventRatingPage extends StatefulWidget {
  final String eventName;
  final int eventId; // << ADICIONADO: ID do evento
  final int userId;   // << ADICIONADO: ID do utilizador
  // Adicionar todos os dados do utilizador
  final String currentUserEmail;
  final String currentUserName;
  final String currentUserUsername;
  final String currentUserPhone;
  final String currentUserNif;

  const EventRatingPage({
    super.key,
    required this.eventName,
    required this.eventId,
    required this.userId,
    required this.currentUserEmail,
    required this.currentUserName,
    required this.currentUserUsername,
    required this.currentUserPhone,
    required this.currentUserNif,
  });

  @override
  State<EventRatingPage> createState() => _EventRatingPageState();
}

class _EventRatingPageState extends State<EventRatingPage> {
  int _currentRating = 0;

  static const String _ratingsApiUrl = 'https://marsapi2025.azurewebsites.net/api/Avaliacao';

  Future<void> _submitRating() async {
    if (_currentRating == 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select a rating.')),
      );
      return;
    }

    try {
      final response = await http.post(
        Uri.parse(_ratingsApiUrl),
        headers: <String, String>{
          'Content-Type': 'application/json; charset=UTF-8',
        },
        body: jsonEncode(<String, dynamic>{
          'UtilizadorID': widget.userId,
          'EventoID': widget.eventId,
          'Nota': _currentRating,
          'DataAvaliacao': DateTime.now().toIso8601String(),
        }),
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('$_currentRating star rating submitted successfully for "${widget.eventName}"!')),
        );
        _showCompletionDialog(context);
      } else {
        final responseBody = jsonDecode(response.body);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error submitting rating: ${responseBody['message'] ?? response.statusCode}')),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Connection error: $e')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios, color: Colors.white),
          onPressed: () {
            Navigator.of(context).pop();
          },
        ),
        title: const Text(
          'Rate Event',
          style: TextStyle(
            color: Colors.white,
            fontWeight:FontWeight.w600,
            fontSize: 20,
          ),
        ),
        centerTitle: true,
      ),
      body: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            const SizedBox(height: 40),
            Text(
              'Rate the event "${widget.eventName}"',
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 28,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
            const SizedBox(height: 30),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(5, (index) {
                return IconButton(
                  icon: Icon(
                    index < _currentRating ? Icons.star : Icons.star_border,
                    color: Colors.yellow,
                    size: 40,
                  ),
                  onPressed: () {
                    setState(() {
                      _currentRating = index + 1;
                    });
                  },
                );
              }),
            ),
            const SizedBox(height: 50),
            Text(
              _currentRating == 0
                  ? 'Tap a star to rate'
                  : 'Your rating: $_currentRating stars',
              style: const TextStyle(
                color: Colors.grey,
                fontSize: 16,
              ),
            ),
            const Spacer(),
            ElevatedButton(
              onPressed: _currentRating > 0 ? _submitRating : null,
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.white,
                foregroundColor: Colors.black,
                padding: const EdgeInsets.symmetric(horizontal: 80, vertical: 20),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              child: const Text(
                'Submit Rating',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  void _showCompletionDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (BuildContext dialogContext) {
        return AlertDialog(
          backgroundColor: Colors.grey[850],
          title: const Text(
            'Rating Submitted',
            style: TextStyle(color: Colors.white),
          ),
          content: const Text(
            'Your rating has been submitted successfully.',
            style: TextStyle(color: Colors.white70),
          ),
          actions: <Widget>[
            TextButton(
              child: const Text(
                'Back',
                style: TextStyle(color: Colors.blue),
              ),
              onPressed: () {
                Navigator.of(dialogContext).pop();
                Navigator.of(context).pop();
              },
            ),
            TextButton(
              child: const Text(
                'Comment',
                style: TextStyle(color: Colors.blue),
              ),
              onPressed: () {
                Navigator.of(dialogContext).pop();
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => EventCommentPage(
                      eventName: widget.eventName,
                      eventId: widget.eventId, // << ADICIONADO: Passa o ID do evento
                      userId: widget.userId,     // << ADICIONADO: Passa o ID do utilizador
                      currentUserEmail: widget.currentUserEmail,
                      currentUserName: widget.currentUserName,
                      currentUserUsername: widget.currentUserUsername,
                      currentUserPhone: widget.currentUserPhone,
                      currentUserNif: widget.currentUserNif,
                    ),
                  ),
                );
              },
            ),
          ],
        );
      },
    );
  }
}