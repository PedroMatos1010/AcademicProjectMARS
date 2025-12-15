// lib/homePages/home.dart
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

import 'package:mars_app/eventsPages/events.dart';
import 'package:mars_app/accountPages/account.dart';
import 'package:mars_app/ticketPages/Ticket.dart';
import 'package:mars_app/userListPages/userList.dart';
import 'package:mars_app/loginPages/login.dart';
import 'package:mars_app/eventsPages/past_events.dart';

// Classe para desenhar o ícone personalizado com dois tracinhos
class CustomTwoLinesIcon extends StatelessWidget {
  final Color color;
  final double size;

  const CustomTwoLinesIcon({super.key, required this.color, required this.size});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(
        painter: TwoLinesPainter(color: color),
      ),
    );
  }
}

class TwoLinesPainter extends CustomPainter {
  final Color color;

  TwoLinesPainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = 2.0
      ..strokeCap = StrokeCap.round;

    final double spacing = size.height / 4;
    canvas.drawLine(
      Offset(0, spacing),
      Offset(size.width, spacing),
      paint,
    );
    canvas.drawLine(
      Offset(0, 3 * spacing),
      Offset(size.width, 3 * spacing),
      paint,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class HomePage extends StatefulWidget {
  final String currentUserEmail;
  final String currentUserName;
  final String currentUserUsername;
  final String currentUserPhone;
  final String currentUserNif;
  final int currentUserId;

  const HomePage({
    super.key,
    required this.currentUserEmail,
    required this.currentUserName,
    required this.currentUserUsername,
    required this.currentUserPhone,
    required this.currentUserNif,
    required this.currentUserId,
  });

  @override
  _HomePageState createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  bool _isSearchActive = false;
  final TextEditingController _searchController = TextEditingController();

  List<Map<String, dynamic>> _allEvents = [];
  List<Map<String, dynamic>> _futureEvents = [];
  List<Map<String, dynamic>> _pastEvents = [];
  List<Map<String, dynamic>> _filteredEvents = [];

  bool _isLoading = true;
  String? _errorMessage;

  List<Map<String, String>> _userTickets = [];
  int _selectedIndex = 0;

  List<DateTime> _displayedDates = [];
  Map<DateTime, int> _eventsCountPerDay = {};

  String? _selectedEventTypeFilter;
  List<String> _availableEventTypes = [];

  @override
  void initState() {
    super.initState();
    _fetchEvents();
    _searchController.addListener(_filterEvents);
    _fetchUserTickets();

    _generateDisplayedDates();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _fetchEvents() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    const String eventsApiUrl = 'https://marsapi2025.azurewebsites.net/api/Evento';

    try {
      final response = await http.get(Uri.parse(eventsApiUrl));

      if (response.statusCode == 200) {
        List<dynamic> eventsJson = jsonDecode(response.body);
        _allEvents = eventsJson.map((event) {
          final eventDateString = event['dataEvento']?.toString() ?? DateTime.now().toIso8601String();
          final eventDate = DateTime.tryParse(eventDateString) ?? DateTime.now();

          return {
            'id': event['eventoID'],
            'title': event['nome']?.toString() ?? 'Untitled',
            'description': event['descricao']?.toString() ?? 'No description',
            'image': event['imageUrl']?.toString() ?? '',
            'date': eventDate.toIso8601String(),
            'preco': event['preco'],
            'salaID': event['salaID'],
            'tipoEventoNome': event['tipoEventoNome']?.toString() ?? 'General',
          };
        }).toList();

        _extractUniqueEventTypes();
        _filterAndSortEvents();
      } else {
        String errorMessage = 'Error loading events: Code ${response.statusCode}.';
        if (response.body.isNotEmpty) {
          try {
            final errorData = jsonDecode(response.body);
            errorMessage = errorData['message'] ?? errorMessage;
          } catch (jsonError) {
            errorMessage = response.body.isNotEmpty ? response.body : errorMessage;
          }
        }
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(errorMessage)),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Connection error: Check your internet connection.')),
      );
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  void _extractUniqueEventTypes() {
    final Set<String> types = {};
    for (var event in _allEvents) {
      if (event['tipoEventoNome'] != null && event['tipoEventoNome']!.isNotEmpty) {
        types.add(event['tipoEventoNome']!);
      }
    }
    _availableEventTypes = types.toList()..sort();
  }

  Future<void> _fetchUserTickets() async {
    await Future.delayed(const Duration(seconds: 1));

    setState(() {
      _userTickets = [
        {
          'eventName': 'Concerto de Verão',
          'date': '2025-06-18',
          'duration': '3 dias',
          'ticketId': 'TICKET-ABC-123',
        },
        {
          'eventName': 'Festival de Outono',
          'date': '2025-06-19',
          'duration': '1 dia',
          'ticketId': 'TICKET-DEF-456',
        },
        {
          'eventName': 'Workshop Tech',
          'date': '2025-06-18',
          'duration': '2 dias',
          'ticketId': 'TICKET-GHI-789',
        },
        {
          'eventName': 'Festa de Aniversário',
          'date': '2025-06-20',
          'duration': '1 dia',
          'ticketId': 'TICKET-JKL-012',
        },
      ];
    });

    _calculateEventsCountPerDay();
  }

  void _filterAndSortEvents() {
    final now = DateTime.now();
    _futureEvents = [];
    _pastEvents = [];

    for (var event in _allEvents) {
      try {
        final eventDate = DateTime.parse(event['date']!);
        if (eventDate.isAfter(now)) {
          _futureEvents.add(event);
        } else {
          _pastEvents.add(event);
        }
      } catch (e) {
        print('Error parsing event date ${event['title']}: $e');
        _futureEvents.add(event);
      }
    }

    _futureEvents.sort((a, b) => DateTime.parse(a['date']!).compareTo(DateTime.parse(b['date']!)));
    _pastEvents.sort((a, b) => DateTime.parse(b['date']!).compareTo(DateTime.parse(a['date']!)));

    _filterEvents();
  }

  void _filterEvents() {
    final query = _searchController.text.toLowerCase();
    setState(() {
      _filteredEvents = _futureEvents.where((event) {
        final matchesSearch = event['title']!.toLowerCase().contains(query);
        final matchesFilter = _selectedEventTypeFilter == null ||
            event['tipoEventoNome'] == _selectedEventTypeFilter;
        return matchesSearch && matchesFilter;
      }).toList();
    });
  }

  void _generateDisplayedDates() {
    final now = DateTime.now();
    _displayedDates = [
      DateTime(now.year, now.month, now.day),
      DateTime(now.year, now.month, now.day).add(const Duration(days: 1)),
      DateTime(now.year, now.month, now.day).add(const Duration(days: 2)),
    ];
  }

  void _calculateEventsCountPerDay() {
    _eventsCountPerDay = {};
    for (var date in _displayedDates) {
      _eventsCountPerDay[date] = 0;
    }

    for (var ticket in _userTickets) {
      try {
        final ticketDate = DateTime.parse(ticket['date']!);
        final normalizedTicketDate = DateTime(ticketDate.year, ticketDate.month, ticketDate.day);

        for (var displayedDate in _displayedDates) {
          if (normalizedTicketDate == displayedDate) {
            _eventsCountPerDay[displayedDate] = (_eventsCountPerDay[displayedDate] ?? 0) + 1;
            break;
          }
        }
      } catch (e) {
        print('Error parsing ticket date ${ticket['date']} - $e');
      }
    }
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        actions: <Widget>[
          // REMOVIDO: Botão de filtro movido para o corpo da página
          // REMOVIDO: Botão de pesquisa movido para o corpo da página
          PopupMenuButton<String>(
            icon: const CustomTwoLinesIcon(color: Colors.white, size: 24),
            onSelected: (String result) {
              if (result == 'logout') {
                Navigator.pushReplacement(
                  context,
                  MaterialPageRoute(builder: (context) => const LoginPage()),
                );
              } else if (result == 'account') {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => AccountPage(
                      email: widget.currentUserEmail,
                      name: widget.currentUserName,
                      username: widget.currentUserUsername,
                      phone: widget.currentUserPhone,
                      nif: widget.currentUserNif,
                    ),
                  ),
                );
              } else if (result == 'past_events') {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => PastEventsPage(
                      pastEvents: _pastEvents.map((e) => e.map((k, v) => MapEntry(k, v.toString()))).toList(),
                      currentUserEmail: widget.currentUserEmail,
                      currentUserName: widget.currentUserName,
                      currentUserUsername: widget.currentUserUsername,
                      currentUserPhone: widget.currentUserPhone,
                      currentUserNif: widget.currentUserNif,
                      currentUserId: widget.currentUserId,
                    ),
                  ),
                );
              }
            },
            itemBuilder: (BuildContext context) => <PopupMenuEntry<String>>[
              const PopupMenuItem<String>(
                value: 'account',
                child: Text(
                  'Account Details',
                  style: TextStyle(color: Colors.black),
                ),
              ),
              const PopupMenuItem<String>(
                value: 'past_events',
                child: Text(
                  'Past Events',
                  style: TextStyle(color: Colors.black),
                ),
              ),
              const PopupMenuItem<String>(
                value: 'logout',
                child: Text(
                  'Logout',
                  style: TextStyle(color: Colors.black),
                ),
              ),
            ],
            color: Colors.grey[850],
          ),
          const SizedBox(width: 16),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            const Text(
              'Welcome',
              style: TextStyle(
                fontSize: 60,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
            const SizedBox(height: 20),
            Text(
              widget.currentUserName,
              style: const TextStyle(
                fontSize: 48,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
            const SizedBox(height: 16),
            SizedBox(
              height: 100,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Row(
                    children: _userTickets.take(3).map((ticket) {
                      return GestureDetector(
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => TicketPage(
                                email: widget.currentUserEmail,
                                name: widget.currentUserName,
                                username: widget.currentUserUsername,
                                phone: widget.currentUserPhone,
                                nif: widget.currentUserNif,
                                userId: widget.currentUserId, // Passa o ID do utilizador
                              ),
                            ),
                          );
                        },
                        child: Container(
                          width: 60,
                          height: 60,
                          margin: const EdgeInsets.only(right: 8.0),
                          decoration: const BoxDecoration(
                            shape: BoxShape.circle,
                          ),
                          child: ClipOval(
                            child: Image.asset(
                              'assets/your_account_bg.png',
                              fit: BoxFit.cover,
                              errorBuilder: (context, error, stackTrace) {
                                return const Center(
                                  child: Icon(
                                    Icons.local_activity,
                                    color: Colors.grey,
                                  ),
                                );
                              },
                            ),
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                  GestureDetector(
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => AccountPage(
                            email: widget.currentUserEmail,
                            name: widget.currentUserName,
                            username: widget.currentUserUsername,
                            phone: widget.currentUserPhone,
                            nif: widget.currentUserNif,
                          ),
                        ),
                      );
                    },
                    child: Container(
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 8,
                      ),
                      child: const Text(
                        'Your Account',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          color: Colors.black,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: _displayedDates.asMap().entries.map((entry) {
                final index = entry.key;
                final date = entry.value;
                final bool isSelected = index == 1;
                final Color color = index == 0
                    ? Colors.white
                    : index == 1
                    ? Colors.yellow
                    : Colors.orange;

                return Column(
                  children: [
                    Text(
                      _formatDate(date, index == 0 ? 'dd' : 'dd / MM'),
                      style: TextStyle(color: isSelected ? Colors.white : Colors.grey),
                    ),
                    const SizedBox(height: 8),
                    GestureDetector(
                      onTap: () {
                        print('Circle for ${date.toIso8601String()} touched!');
                      },
                      child: _buildDateIndicator(
                        isSelected: isSelected,
                        color: color,
                        eventCount: _eventsCountPerDay[date] ?? 0,
                      ),
                    ),
                  ],
                );
              }).toList(),
            ),
            const SizedBox(height: 32),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Upcoming Events',
                  style: TextStyle(
                    fontSize: 32,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                // ADICIONADO: Envolver os botões de filtro e pesquisa numa Row para espaçamento
                Row(
                  children: [
                    IconButton(
                      icon: Icon(
                        _selectedEventTypeFilter != null ? Icons.filter_alt : Icons.filter_alt_outlined,
                        color: Colors.white,
                      ),
                      iconSize: 32,
                      onPressed: () {
                        _showEventTypeFilterMenu(context);
                      },
                    ),
                    const SizedBox(width: 8), // Espaçamento entre os botões
                    IconButton(
                      icon: Icon(_isSearchActive ? Icons.close : Icons.search, color: Colors.white),
                      iconSize: 32,
                      onPressed: () {
                        setState(() {
                          _isSearchActive = !_isSearchActive;
                          if (!_isSearchActive) {
                            _searchController.clear();
                            _filterEvents();
                          }
                        });
                      },
                    ),
                  ],
                ),
              ],
            ),
            if (_isSearchActive)
              Padding(
                padding: const EdgeInsets.only(bottom: 16.0),
                child: TextField(
                  controller: _searchController,
                  style: const TextStyle(color: Colors.white),
                  decoration: InputDecoration(
                    hintText: 'Search events by name...',
                    hintStyle: const TextStyle(color: Colors.grey),
                    filled: true,
                    fillColor: Colors.grey[800],
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                      borderSide: BorderSide.none,
                    ),
                    prefixIcon: const Icon(Icons.search, color: Colors.white),
                  ),
                  onChanged: (query) {
                    _filterEvents();
                  },
                ),
              ),
            SizedBox(
              height: 240,
              child: _allEvents.isEmpty
                  ? const Center(child: CircularProgressIndicator(color: Colors.white))
                  : _filteredEvents.isEmpty && _searchController.text.isEmpty && _selectedEventTypeFilter == null
                  ? const Center(
                child: Text(
                  'No upcoming events available.',
                  style: TextStyle(color: Colors.white70, fontSize: 18),
                  textAlign: TextAlign.center,
                ),
              )
                  : _filteredEvents.isEmpty && (_searchController.text.isNotEmpty || _selectedEventTypeFilter != null)
                  ? const Center(
                child: Text(
                  'No events found for your current filters.',
                  style: TextStyle(color: Colors.white70, fontSize: 18),
                  textAlign: TextAlign.center,
                ),
              )
                  : ListView.builder(
                scrollDirection: Axis.vertical,
                itemCount: _filteredEvents.length,
                itemBuilder: (context, index) {
                  final event = _filteredEvents[index];
                  return _buildEventCard(
                    context,
                    event['title']!,
                    event['description']!,
                    event['image']!,
                    event['id'] as int,
                    (event['preco'] as num?)?.toDouble() ?? 0.0,
                    event['salaID'] as int,
                    event['tipoEventoNome']!,
                    event['date']!,
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  // NOVO: Função para mostrar o menu de filtro de tipo de evento
  void _showEventTypeFilterMenu(BuildContext context) {
    showMenu(
      context: context,
      position: RelativeRect.fromLTRB(
        MediaQuery.of(context).size.width - 100, // Ajuste a posição X conforme necessário
        AppBar().preferredSize.height + MediaQuery.of(context).padding.top + 10, // Abaixo da AppBar
        0,
        0,
      ),
      items: <PopupMenuEntry<String>>[
        // Opção para limpar o filtro
        PopupMenuItem<String>(
          value: null,
          child: Text(
            'All Types',
            style: TextStyle(
              color: _selectedEventTypeFilter == null ? Colors.blue : Colors.black,
              fontWeight: _selectedEventTypeFilter == null ? FontWeight.bold : FontWeight.normal,
            ),
          ),
        ),
        const PopupMenuDivider(),
        // Opções para cada tipo de evento disponível
        ..._availableEventTypes.map((type) => PopupMenuItem<String>(
          value: type,
          child: Text(
            type,
            style: TextStyle(
              color: _selectedEventTypeFilter == type ? Colors.blue : Colors.black,
              fontWeight: _selectedEventTypeFilter == type ? FontWeight.bold : FontWeight.normal,
            ),
          ),
        )),
      ],
      elevation: 8.0,
      color: Colors.grey[850], // Cor de fundo do menu
    ).then((value) {
      if (value != null || value == null) {
        setState(() {
          _selectedEventTypeFilter = value;
          _filterEvents();
        });
      }
    });
  }


  String _formatDate(DateTime date, String format) {
    final day = date.day.toString().padLeft(2, '0');
    final month = date.month.toString().padLeft(2, '0');

    if (format == 'dd') {
      return day;
    } else if (format == 'dd / MM') {
      return '$day / $month';
    }
    return '';
  }

  Widget _buildDateIndicator({
    required bool isSelected,
    required Color color,
    required int eventCount,
  }) {
    return Column(
      children: [
        Container(
          width: 24,
          height: 24,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(color: color, width: 2),
          ),
          child: isSelected
              ? Center(
            child: Container(
              width: 8,
              height: 8,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: color,
              ),
            ),
          )
              : null,
        ),
        const SizedBox(height: 4),
        if (isSelected)
          Container(
            width: 4,
            height: 4,
            decoration: const BoxDecoration(
              shape: BoxShape.circle,
              color: Colors.grey,
            ),
          ),
        if (eventCount > 0)
          Padding(
            padding: const EdgeInsets.only(top: 8.0),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(
                eventCount,
                    (index) => Container(
                  width: 6,
                  height: 6,
                  margin: const EdgeInsets.symmetric(horizontal: 1),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: color,
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildEventCard(
      BuildContext context,
      String title,
      String description,
      String imagePath,
      int eventId,
      double eventPrice,
      int salaID,
      String tipoEventoNome,
      String dateString,
      ) {
    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => EventPage(
              userEmail: widget.currentUserEmail,
              userName: widget.currentUserName,
              userUsername: widget.currentUserUsername,
              userPhone: widget.currentUserPhone,
              userNIF: widget.currentUserNif,
              currentUserId: widget.currentUserId,
              eventName: title,
              eventID: eventId,
              imagePath: imagePath,
              description: description,
              eventPrice: eventPrice,
              salaID: salaID,
              tipoEventoNome: tipoEventoNome,
              eventDate: DateTime.parse(dateString),
            ),
          ),
        );
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: 16),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(10),
          color: Colors.transparent,
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: <Widget>[
            SizedBox(
              width: 120,
              height: 120,
              child: ClipRRect(
                borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(10),
                  bottomLeft: Radius.circular(10),
                ),
                child: (imagePath.startsWith('http') || imagePath.startsWith('https'))
                    ? Image.network(
                  imagePath,
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stackTrace) {
                    return const Center(
                      child: Icon(
                        Icons.broken_image,
                        color: Colors.grey,
                        size: 40,
                      ),
                    );
                  },
                )
                    : const Center(
                  child: Icon(
                    Icons.image_not_supported,
                    color: Colors.grey,
                    size: 40,
                  ),
                ),
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: <Widget>[
                  Text(
                    title,
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 18,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    description,
                    style: const TextStyle(color: Colors.grey),
                    overflow: TextOverflow.ellipsis,
                    maxLines: 2,
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
          ],
        ),
      ),
    );
  }

  Widget _buildPastEventList(List<Map<String, dynamic>> events) {
    if (events.isEmpty) {
      return const Center(
        child: Text(
          'No past events to show.',
          style: TextStyle(color: Colors.white70, fontSize: 16),
          textAlign: TextAlign.center,
        ),
      );
    }
    return SizedBox(
      height: 250,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        itemCount: events.length,
        itemBuilder: (context, index) {
          final event = events[index];
          return _buildEventCard(
            context,
            event['title']!,
            event['description']!,
            event['image']!,
            event['id'] as int,
            (event['preco'] as num?)?.toDouble() ?? 0.0,
            event['salaID'] as int,
            event['tipoEventoNome']!,
            event['date']!,
          );
        },
      ),
    );
  }
}

extension DateTimeExtension on DateTime {
  String toShortDateString() {
    return '${day.toString().padLeft(2, '0')}/${month.toString().padLeft(2, '0')}/${year.toString()}';
  }
}