// lib/ticketPages/Ticket.dart - CÓDIGO COMPLETO COM A CORREÇÃO NO URL DO ENDPOINT

import 'package:flutter/material.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

class TicketPage extends StatefulWidget {
  final String email;
  final String name;
  final String username;
  final String phone;
  final String nif;
  final int userId; // ID do utilizador

  const TicketPage({
    super.key,
    required this.email,
    required this.name,
    required this.username,
    required this.phone,
    required this.nif,
    required this.userId,
  });

  @override
  State<TicketPage> createState() => _TicketPageState();
}

class _TicketPageState extends State<TicketPage> {
  late PageController _pageController;
  int _currentPage = 0;
  List<Map<String, String>> _userTickets = [];
  bool _isLoading = true;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _pageController = PageController(initialPage: 0);
    _pageController.addListener(() {
      if (_pageController.page != null) {
        setState(() {
          _currentPage = _pageController.page!.round();
        });
      }
    });
    _fetchUserTickets();
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  Future<void> _fetchUserTickets() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
      _userTickets = [];
    });

    // <<-- URL DO NOVO ENDPOINT: CORRIGIDO AQUI
    final String userTicketsApiUrl =
        'https://marsapi2025.azurewebsites.net/api/Bilhete/UserTickets/${widget.userId}'; // <<-- Removido o %7BuserId%7D

    try {
      // Mudar de POST para GET
      final response = await http.get(
        Uri.parse(userTicketsApiUrl),
        headers: <String, String>{
          'Content-Type': 'application/json; charset=UTF-8',
        },
      );

      if (response.statusCode == 200) {
        List<dynamic> ticketsJson = jsonDecode(response.body);
        if (ticketsJson.isEmpty) {
          setState(() {
            _errorMessage = 'You have no available tickets.';
          });
        } else {
          _userTickets = ticketsJson.map((ticket) {
            return {
              'eventName': ticket['nomeEvento']?.toString() ?? 'Unknown Event',
              'date': ticket['dataEvento']?.toString() ?? 'Unknown Date',
              'duration': ticket['duracao']?.toString() ?? 'Unknown Duration',
              'ticketId': ticket['bilheteID']?.toString() ?? 'Unknown ID',
              'imageUrl': ticket['imageUrlEvento']?.toString() ?? 'assets/event_placeholder.png',
              'description': ticket['descricaoEvento']?.toString() ?? 'No description',
            };
          }).toList();
          if (_userTickets.isNotEmpty && _currentPage >= _userTickets.length) {
            _currentPage = _userTickets.length - 1;
            _pageController.jumpToPage(_currentPage);
          } else if (_userTickets.isEmpty) {
            _currentPage = 0;
          }
        }
      } else if (response.statusCode == 404) {
        setState(() {
          _errorMessage = 'You have no available tickets.';
        });
        print('Nenhum bilhete encontrado (404): ${response.body}');
      }
      else {
        setState(() {
          _errorMessage = 'Error loading tickets: Code ${response.statusCode}. Try again. Response: ${response.body}';
        });
        print('Error loading tickets: ${response.statusCode} - ${response.body}');
      }
    } catch (e) {
      setState(() {
        _errorMessage = 'Connection error: Check your internet connection. ($e)';
      });
      print('Error fetching tickets: $e');
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }


  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () {
            Navigator.pop(context);
          },
        ),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator(color: Colors.white))
          : _errorMessage != null
          ? Center(
        child: Padding(
          padding: const EdgeInsets.all(20.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                _errorMessage!,
                style: const TextStyle(color: Colors.red, fontSize: 18),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 20),
              OutlinedButton(
                onPressed: _fetchUserTickets,
                style: OutlinedButton.styleFrom(
                  side: const BorderSide(color: Colors.white, width: 1.0),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8.0),
                  ),
                  padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 10),
                ),
                child: const Text(
                  'Try Again',
                  style: TextStyle(color: Colors.white, fontSize: 16),
                ),
              ),
            ],
          ),
        ),
      )
          : _userTickets.isEmpty
          ? const Center(
        child: Text(
          'You have no available tickets.',
          style: TextStyle(color: Colors.white70, fontSize: 18),
          textAlign: TextAlign.center,
        ),
      )
          : Column(
        children: [
          Expanded(
            child: PageView.builder(
              controller: _pageController,
              itemCount: _userTickets.length,
              itemBuilder: (context, index) {
                final ticket = _userTickets[index];
                return _buildTicketCard(
                  eventName: ticket['eventName']!,
                  date: ticket['date']!,
                  duration: ticket['duration']!,
                  ticketId: ticket['ticketId']!,
                  imageUrl: ticket['imageUrl']!,
                  description: ticket['description']!,
                );
              },
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 20.0),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(_userTickets.length, (index) {
                return Container(
                  margin: const EdgeInsets.symmetric(horizontal: 4.0),
                  width: _currentPage == index ? 12.0 : 8.0,
                  height: 8.0,
                  decoration: BoxDecoration(
                    color: _currentPage == index ? Colors.white : Colors.grey,
                    borderRadius: BorderRadius.circular(4.0),
                  ),
                );
              }),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTicketCard({
    required String eventName,
    required String date,
    required String duration,
    required String ticketId,
    required String imageUrl,
    required String description,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        const SizedBox(height: 40),
        Container(
          width: double.infinity,
          height: 150,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(10),
            image: DecorationImage(
              image: imageUrl.startsWith('http') || imageUrl.startsWith('https')
                  ? NetworkImage(imageUrl) as ImageProvider
                  : AssetImage(imageUrl),
              fit: BoxFit.cover,
            ),
          ),
        ),
        const SizedBox(height: 20),
        Text(
          eventName,
          textAlign: TextAlign.center,
          style: const TextStyle(
            fontSize: 48,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
        const SizedBox(height: 10),
        Text(
          '$duration | $date',
          style: const TextStyle(
            fontSize: 18,
            color: Colors.grey,
          ),
        ),
        const SizedBox(height: 40),
        Center(
          child: QrImageView(
            data: ticketId,
            version: QrVersions.auto,
            size: MediaQuery.of(context).size.width * 0.7,
            gapless: true,
            backgroundColor: Colors.white,
            foregroundColor: Colors.black,
            errorStateBuilder: (cxt, err) {
              return const Center(
                child: Text(
                  "Uh oh! Something went wrong generating the QR Code.",
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 18),
                ),
              );
            },
          ),
        ),
        const SizedBox(height: 20),
        Text(
          'ID: $ticketId',
          style: const TextStyle(
            fontSize: 16,
            color: Colors.grey,
          ),
        ),
        const Spacer(),
      ],
    );
  }
}