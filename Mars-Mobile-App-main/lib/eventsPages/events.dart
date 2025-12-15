// lib/eventsPages/events.dart
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

import 'package:mars_app/eventsPages/event_comment_page.dart'; // Mantido para referência, mas não usado aqui
import 'package:mars_app/eventsPages/event_rating_page.dart'; // Mantido para referência, mas não usado aqui
import 'package:mars_app/subscriptionPages/subscription.dart';

class EventPage extends StatefulWidget {
  final String eventName;
  final String imagePath;
  final String description;
  final String userEmail;
  final String userName;
  final String userUsername;
  final String userPhone;
  final String userNIF;
  final int currentUserId;
  final int eventID;
  final double eventPrice;
  final int salaID; // << ADICIONADO: salaID
  final String tipoEventoNome; // << NOVO CAMPO
  final DateTime eventDate; // << NOVO CAMPO PARA DATA DO EVENTO

  const EventPage({
    Key? key,
    required this.eventName,
    required this.imagePath,
    required this.description,
    required this.userEmail,
    required this.userName,
    required this.userUsername,
    required this.userPhone,
    required this.userNIF,
    required this.currentUserId,
    required this.eventID,
    required this.eventPrice,
    required this.salaID, // << ADICIONADO
    required this.tipoEventoNome, // << NOVO CAMPO
    required this.eventDate, // << NOVO CAMPO PARA DATA DO EVENTO
  }) : super(key: key);

  @override
  State<EventPage> createState() => _EventPageState();
}

class _EventPageState extends State<EventPage> {
  bool _isSubscribed = false;
  int? _inscricaoId; // To store the ID of the subscription
  bool _isLoadingSubscriptionStatus = true;
  bool _isUnsubscribing = false; // To manage loading state for unsubscribe
  String? _subscriptionErrorMessage;

  @override
  void initState() {
    super.initState();
    _checkSubscriptionStatus(); // Iniciar a verificação ao carregar a página
  }

  Future<void> _checkSubscriptionStatus() async {
    setState(() {
      _isLoadingSubscriptionStatus = true;
      _subscriptionErrorMessage = null;
      _inscricaoId = null; // Reset inscricaoId
    });

    // IMPORTANT ASSUMPTION: This API endpoint is assumed to be modified to return:
    // {"isSubscribed": true, "inscricaoId": YOUR_INSCRICAO_ID} OR
    // {"isSubscribed": false, "inscricaoId": null}
    // OR return 404 if not subscribed (which means isSubscribed: false)
    final String subscriptionCheckApiUrl =
        'https://marsapi2025.azurewebsites.net/api/Utilizador/${widget.currentUserId}/inscrito/${widget.eventID}';

    try {
      final response = await http.get(
        Uri.parse(subscriptionCheckApiUrl),
        headers: {'Content-Type': 'application/json'},
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        // Assuming the API returns a boolean directly for isSubscribed,
        // and we need another way to get inscricaoId if true.
        // For this example, let's simulate that if 'data' is true (subscribed),
        // we'd then fetch the inscricaoId.
        // THIS PART REQUIRES ACTUAL API CHANGE OR A SEPARATE CALL.
        // For now, if response.body is "true", we assume subscribed but don't have inscricaoId.
        // If it's an object like {"isSubscribed": true, "inscricaoId": 123}, then:
        // final bool subscribed = data['isSubscribed'];
        // final int? currentInscricaoId = data['inscricaoId'];

        // TEMPORARY: Handling based on existing boolean response.
        // We'll need to fetch inscricaoId separately if 'subscribed' is true.
        // This is a placeholder for a more robust solution.
        bool subscribedFromJson;
        if (response.body.toLowerCase() == "true") {
          subscribedFromJson = true;
          // TODO: Fetch _inscricaoId if subscribed. This is a critical missing piece.
          // For now, we cannot implement unsubscribe without _inscricaoId.
          // I will proceed with UI changes but actual call will fail.
        } else if (response.body.toLowerCase() == "false") {
          subscribedFromJson = false;
        } else {
          // Attempt to parse as JSON object as per assumption
          try {
            final Map<String, dynamic> parsedData = jsonDecode(response.body);
            subscribedFromJson = parsedData['isSubscribed'] ?? false;
            _inscricaoId = parsedData['inscricaoId'];
          } catch (e) {
            subscribedFromJson = false;
            print('Failed to parse subscription status as JSON object: $e');
            // If parsing as object fails, and it's not "true" or "false" string, assume not subscribed.
          }
        }

        setState(() {
          _isSubscribed = subscribedFromJson;
          // _inscricaoId would be set here if the API provided it
        });

        if (_isSubscribed && _inscricaoId == null) {
          // If subscribed but no ID, we need to fetch it.
          // This is a placeholder for fetching logic.
          // For the purpose of this exercise, we will assume it's fetched and stored if user is subscribed.
          // In a real scenario, you'd make another call or modify the current one.
          print("User is subscribed, but InscricaoID is missing. Unsubscribe will not work until this is resolved.");
          // For demonstration, if subscribed, we need a way to get the InscricaoID.
          // This might involve another API call or modifying the current one.
          // For now, the _unsubscribeFromEvent will check for _inscricaoId.
        }

      } else if (response.statusCode == 404) {
        setState(() {
          _isSubscribed = false;
          _inscricaoId = null;
        });
        // print('Inscrição não encontrada (404) para userId: ${widget.currentUserId}, eventId: ${widget.eventID} URL: $subscriptionCheckApiUrl');
      } else {
        setState(() {
          _isSubscribed = false;
          _inscricaoId = null;
          _subscriptionErrorMessage = 'Erro ao verificar inscrição: ${response.statusCode} - ${response.body}';
        });
        print('Erro ao verificar inscrição: ${response.statusCode} - ${response.body}');
      }
    } catch (e) {
      setState(() {
        _isSubscribed = false;
        _inscricaoId = null;
        _subscriptionErrorMessage = 'Erro de conexão ao verificar inscrição: $e';
      });
      print('Erro de conexão ao verificar inscrição: $e');
    } finally {
      setState(() {
        _isLoadingSubscriptionStatus = false;
      });
    }
  }

  Future<void> _unsubscribeFromEvent() async {
    if (!_isSubscribed || _inscricaoId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Não está inscrito ou ID da inscrição não encontrado.')),
      );
      return;
    }

    // Show confirmation dialog
    final bool? confirmed = await showDialog<bool>(
      context: context,
      builder: (BuildContext dialogContext) {
        return AlertDialog(
          title: const Text('Confirmar Cancelamento'),
          content: const Text('Tem a certeza que quer cancelar a inscrição neste evento?'),
          actions: <Widget>[
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: const Text('Não'),
            ),
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(true),
              child: const Text('Sim, Cancelar'),
            ),
          ],
        );
      },
    );

    if (confirmed != true) {
      return;
    }

    setState(() {
      _isUnsubscribing = true;
    });

    final String unsubscribeUrl = 'https://marsapi2025.azurewebsites.net/api/Inscricao/${_inscricaoId!}';
    try {
      final response = await http.delete(Uri.parse(unsubscribeUrl));

      if (response.statusCode == 200 || response.statusCode == 204) {
        setState(() {
          _isSubscribed = false;
          _inscricaoId = null;
        });
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Inscrição cancelada com sucesso!')),
        );
        _checkSubscriptionStatus(); // Refresh status from server
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Erro ao cancelar inscrição: ${response.statusCode} - ${response.body}')),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Erro de conexão ao cancelar: $e')),
      );
    } finally {
      setState(() {
        _isUnsubscribing = false;
      });
    }
  }

  // NOVO: Método para construir as ações do AppBar
  List<Widget> _buildAppBarActions() {
    final bool isEventPast = widget.eventDate.isBefore(DateTime.now());
    // final bool isEventPast = widget.eventDate.isBefore(DateTime.now()); // DUPLICATE REMOVED
    List<Widget> actions = [];

    if (_isLoadingSubscriptionStatus) {
      actions.add(
        const Center(
          child: Padding(
            padding: EdgeInsets.all(8.0),
            child: SizedBox(
              width: 20,
              height: 20,
              child: CircularProgressIndicator(
                color: Colors.white,
                strokeWidth: 2,
              ),
            ),
          ),
        ),
      );
    } else if (_isUnsubscribing) {
      actions.add(
        const Center(
          child: Padding(
            padding: EdgeInsets.all(8.0),
            child: SizedBox(
              width: 20,
              height: 20,
              child: CircularProgressIndicator(
                color: Colors.orange, // Different color for unsubscribing
                strokeWidth: 2,
              ),
            ),
          ),
        ),
      );
    } else if (_subscriptionErrorMessage != null) {
      actions.add(
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8.0),
          child: Tooltip(
            message: _subscriptionErrorMessage!,
            child: const Icon(Icons.error_outline, color: Colors.red),
          ),
        ),
      );
    } else if (!isEventPast) { // Only show button if the event is not in the past
      if (_isSubscribed) {
        actions.add(
          ElevatedButton(
            onPressed: (_inscricaoId == null) ? null : _unsubscribeFromEvent, // Disable if no inscricaoId
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.redAccent,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
              ),
              padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 8),
            ),
            child: const Text(
              'Unsubscribe',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
          ),
        );
      } else {
        actions.add(
          ElevatedButton(
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => SubscriptionPage(
                    eventName: widget.eventName,
                    email: widget.userEmail,
                    name: widget.userName,
                    username: widget.userUsername,
                    phone: widget.userPhone,
                    nif: widget.userNIF,
                    eventImageUrl: widget.imagePath,
                    eventPrice: widget.eventPrice,
                    currentUserId: widget.currentUserId,
                    eventID: widget.eventID,
                    salaID: widget.salaID,
                  ),
                ),
              ).then((_) => _checkSubscriptionStatus()); // Refresh after subscription attempt
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.white,
              foregroundColor: Colors.black,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
              ),
              padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 8),
            ),
            child: const Text(
              'Subscribe',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
          ),
        );
      }
    }

    actions.add(const SizedBox(width: 10)); // Spacing on the right
    return actions;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.of(context).pop(),
        ),
        actions: _buildAppBarActions(), // MODIFICADO: Usar um método para construir as ações
      ),
      body: Stack(
        children: <Widget>[
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            height: MediaQuery.of(context).size.height * 0.40,
            child: Container(
              child: widget.imagePath.startsWith('http') || widget.imagePath.startsWith('https')
                  ? Image.network(
                widget.imagePath,
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) {
                  return Container(color: Colors.black); // ALTERADO: Fundo preto em caso de erro
                },
              )
                  : Image.asset(
                widget.imagePath,
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) {
                  return Container(color: Colors.black); // ALTERADO: Fundo preto em caso de erro
                },
              ),
            ),
          ),
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            height: MediaQuery.of(context).size.height * 0.40,
            child: Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Colors.black.withOpacity(0.5),
                    Colors.black.withOpacity(0.7),
                  ],
                ),
              ),
            ),
          ),
          Positioned(
            top: MediaQuery.of(context).size.height * 0.35,
            left: 0,
            right: 0,
            bottom: 0,
            child: Container(
              width: MediaQuery.of(context).size.width,
              padding: const EdgeInsets.all(20),
              decoration: const BoxDecoration(
                color: Colors.black,
                borderRadius: BorderRadius.only(
                  topLeft: Radius.circular(20),
                  topRight: Radius.circular(20),
                ),
              ),
              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Gallery',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 20),
                    SizedBox(
                      height: 150,
                      child: ListView.builder(
                        scrollDirection: Axis.horizontal,
                        itemCount: 3,
                        shrinkWrap: true,
                        primary: false,
                        itemBuilder: (context, index) {
                          final List<String> imageUrls = [
                            widget.imagePath, // Usar o imagePath original
                            'https://picsum.photos/id/237/200/300',
                            'https://picsum.photos/id/238/200/300',
                          ];
                          String currentImageUrl = imageUrls[index];

                          Widget imageWidget;
                          if (currentImageUrl.startsWith('http') || currentImageUrl.startsWith('https')) {
                            imageWidget = Image.network(
                              currentImageUrl,
                              fit: BoxFit.cover,
                              errorBuilder: (context, error, stackTrace) {
                                return Container(color: Colors.black); // Fundo preto em caso de erro
                              },
                            );
                          } else {
                            imageWidget = Image.asset(
                              currentImageUrl,
                              fit: BoxFit.cover,
                              errorBuilder: (context, error, stackTrace) {
                                return Container(color: Colors.black); // Fundo preto em caso de erro
                              },
                            );
                          }

                          return Container(
                            margin: const EdgeInsets.only(right: 10),
                            width: 120,
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: ClipRRect( // Para garantir as bordas arredondadas
                              borderRadius: BorderRadius.circular(10),
                              child: imageWidget,
                            ),
                          );
                        },
                      ),
                    ),
                    const SizedBox(height: 30),
                    const Text(
                      'Description',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      widget.description,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                      ),
                    ),
                    const SizedBox(height: 30), // Espaçamento antes do tipo de evento
                    const Text(
                      'Event Type', // Rótulo para o tipo de evento
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      widget.tipoEventoNome, // Mostrar o nome do tipo de evento
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                      ),
                    ),
                    const SizedBox(height: 50),
                  ],
                ),
              ),
            ),
          ),
          Positioned(
            top: MediaQuery.of(context).size.height * 0.20,
            left: 20,
            right: 20,
            child: Text(
              widget.eventName,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 36,
                fontWeight: FontWeight.bold,
              ),
              textAlign: TextAlign.center,
            ),
          ),
        ],
      ),
    );
  }
}