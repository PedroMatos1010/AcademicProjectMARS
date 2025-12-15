// lib/AdminHome/adminHome.dart
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http; // Importado para chamadas HTTP
import 'dart:convert'; // Importado para codificação/decodificação JSON

import 'package:mars_app/AdminHome/Statistics/statistics_page.dart'; //
import 'package:mars_app/loginPages/login.dart'; //

// Modelo de dados para um Evento (ATUALIZADO PARA CORRESPONDER AO CriarEventoDTO e ao modelo Evento da API)
class Event {
  final int? eventID; // Pode ser nulo para novos eventos (API atribui ID), usado para PUT
  final String nome; //
  final String? descricao; // Opcional no DTO C#
  final String? imageUrl; // Opcional no DTO C#
  final DateTime dataEvento; // Corresponde a DataEvento no DTO e é REQUIRED
  final String duration;
  final int? capacity; // Made nullable
  final bool isPastEvent;
  final double? preco;
  final int? salaID; // Made nullable
  final int? tipoEventoID; // Made nullable
  final Sala? sala;

  Event({
    this.eventID,
    required this.nome,
    this.descricao,
    this.imageUrl,
    required this.dataEvento,
    required this.duration,
    this.capacity, // Made nullable
    required this.isPastEvent,
    this.preco,
    this.salaID, // Made nullable
    this.tipoEventoID, // Made nullable
    this.sala,
  });

  factory Event.fromJson(Map<String, dynamic> json) {
    return Event(
      eventID: json['eventoID'] as int?,
      nome: json['nome'] as String,
      descricao: json['descricao'] as String?,
      imageUrl: json['imageUrl'] as String?,
      dataEvento: DateTime.parse(json['dataEvento'] as String),
      duration: json['duration'] as String,
      capacity: json['capacity'] as int?, // Allow null
      isPastEvent: json['isPastEvent'] as bool,
      preco: json['preco'] != null ? (json['preco'] as num).toDouble() : null,
      salaID: json['salaID'] as int?, // Allow null
      tipoEventoID: json['tipoEventoID'] as int?, // Allow null
      sala: json['sala'] != null ? Sala.fromJson(json['sala'] as Map<String, dynamic>) : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      if (eventID != null) 'eventoID': eventID,
      'nome': nome,
      'descricao': descricao,
      'imageUrl': imageUrl,
      'dataEvento': dataEvento.toIso8601String(),
      'duration': duration,
      // Only include if not null, or ensure backend DTO handles null for these non-nullable in DB fields if sent as null.
      // For now, let's send them if they have values, otherwise the backend will use default or might error if not nullable there.
      // The backend DTOs for Create/Update (CriarEventoDTO, AtualizarEventoDto) should have these as int, not int? if they are truly required.
      // Based on current C# DTOs, salaID and tipoEventoID are required (int), capacity is required (int).
      // This means the frontend should ensure these are provided before sending.
      // If API can return them as null (e.g. from GET /api/Evento), then Event.fromJson is fine with nullable.
      // But for POST/PUT, they must be non-null based on typical DTOs.
      'capacity': capacity, 
      'isPastEvent': isPastEvent,
      'Preco': preco,
      'salaID': salaID, 
      'tipoEventoID': tipoEventoID, 
      if (sala != null) 'Sala': sala!.toJsonForEvent(),
    };
  }

  Event copyWith({
    int? eventID,
    String? nome,
    String? descricao,
    String? imageUrl,
    DateTime? dataEvento,
    String? duration,
    int? capacity, // Nullable
    bool? isPastEvent,
    double? preco,
    int? salaID, // Nullable
    int? tipoEventoID, // Nullable
    Sala? sala,
  }) {
    return Event(
      eventID: eventID ?? this.eventID,
      nome: nome ?? this.nome,
      descricao: descricao ?? this.descricao,
      imageUrl: imageUrl ?? this.imageUrl,
      dataEvento: dataEvento ?? this.dataEvento,
      duration: duration ?? this.duration,
      capacity: capacity ?? this.capacity,
      isPastEvent: isPastEvent ?? this.isPastEvent,
      preco: preco ?? this.preco,
      salaID: salaID ?? this.salaID,
      tipoEventoID: tipoEventoID ?? this.tipoEventoID,
      sala: sala ?? this.sala,
    );
  }
}

// Modelo de dados para um Utilizador (para visualização no Admin Panel) - Mantido
class AdminUser {
  final int utilizadorID;
  final String email;
  final bool isAdmin;
  final String nif;
  final String nome;
  final String phone;
  final String username;

  AdminUser({
    required this.utilizadorID,
    required this.email,
    required this.isAdmin,
    required this.nif,
    required this.nome,
    required this.phone,
    required this.username,
  });

  factory AdminUser.fromJson(Map<String, dynamic> json) {
    return AdminUser(
      utilizadorID: json['utilizadorID'],
      email: json['email'],
      isAdmin: json['isAdmin'],
      nif: json['nif'],
      nome: json['nome'],
      phone: json['phone'],
      username: json['username'],
    );
  }
}

// NOVO: Modelo de dados para TipoEvento
class TipoEvento {
  final int tipoEventoID;
  final String nome;
  // Adicione outros campos se o seu modelo TipoEvento da API tiver mais (ex: Descricao)

  TipoEvento({required this.tipoEventoID, required this.nome});

  factory TipoEvento.fromJson(Map<String, dynamic> json) {
    return TipoEvento(
      tipoEventoID: json['tipoEventoID'], // Corresponde ao nome da propriedade no JSON da API
      nome: json['nome'], // Corresponde ao nome da propriedade no JSON da API
    );
  }
}

// Modelo para Sala (Room) - COM AS CORREÇÕES ANTERIORES
class Sala {
  final int? salaID; // Made nullable
  final String? nome;
  final int? capacity; // Made nullable, Corresponde a LotacaoMaxima no modelo Sala C#

  Sala({
    this.salaID, // Made nullable
    this.nome,
    this.capacity, // Made nullable
  });

  factory Sala.fromJson(Map<String, dynamic> json) {
    return Sala(
      salaID: json['salaID'] as int?, // Allow null
      nome: json['nome'] as String?,
      capacity: json['lotacaoMaxima'] as int?, // Allow null, Mapeia 'lotacaoMaxima' do JSON para 'capacity'
    );
  }

  // NOVO: Método para serializar Sala para uso dentro do objeto Evento
  Map<String, dynamic> toJsonForEvent() {
    return {
      // Only include if not null, as backend SalaID and LotacaoMaxima are likely non-nullable in their own table
      if (salaID != null) 'SalaID': salaID, 
      if (capacity != null) 'LotacaoMaxima': capacity,
      if (nome != null) 'Nome': nome, // Include if your backend Sala model expects it
    };
  }
}

class AdminPage extends StatefulWidget {
  const AdminPage({super.key});

  @override
  State<AdminPage> createState() => _AdminPageState();
}

class _AdminPageState extends State<AdminPage> {
  final String _apiEventsUrlBase = 'https://marsapi2025.azurewebsites.net/api/Evento'; //
  final String _apiUsersUrlBase = 'https://marsapi2025.azurewebsites.net/api/Utilizador'; //
  final String _apiRoomsUrlBase = 'https://marsapi2025.azurewebsites.net/api/Sala'; //
  final String _apiTipoEventoUrlBase = 'https://marsapi2025.azurewebsites.net/api/TipoEvento'; // NOVO: URL base para TipoEvento

  final TextEditingController _eventNameController = TextEditingController();
  final TextEditingController _eventDescriptionController = TextEditingController();
  final TextEditingController _eventImageUrlController = TextEditingController();
  final TextEditingController _eventDurationController = TextEditingController();
  final TextEditingController _eventCapacityController = TextEditingController();
  final TextEditingController _eventSalaIDController = TextEditingController();
  final TextEditingController _eventPriceController = TextEditingController(); // <<-- NOVO CAMPO
  DateTime? _selectedDate;
  TimeOfDay? _selectedTime;
  // bool _isPastEvent = false; // <<-- REMOVIDO: Será calculado automaticamente

  List<Event> _allEvents = []; // Todos os eventos carregados da API
  List<Event> _futureEvents = []; // Eventos futuros
  List<Event> _pastEvents = []; // Eventos passados
  List<Event> _filteredEvents = []; // Lista para exibir com base no filtro e pesquisa

  Event? _editingEvent; // Evento atualmente em edição no diálogo
  List<AdminUser> _users = []; // Lista de utilizadores para o diálogo de utilizadores
  List<TipoEvento> _tiposEvento = []; // NOVO: Lista para armazenar os tipos de evento
  int? _selectedTipoEventoID; // NOVO: Para armazenar o ID do TipoEvento selecionado no formulário

  // Variáveis de estado para o novo layout
  bool _showPastEvents = false; // Controla se mostra eventos futuros ou passados na lista principal
  String _selectedToggle = 'view_events_button'; // <<-- MUDANÇA: Nomes de estado mais claros
  bool _isSearchActive = false; // Controla a visibilidade da barra de pesquisa
  final TextEditingController _searchController = TextEditingController(); // Controlador da barra de pesquisa

  @override
  void initState() {
    super.initState();
    _fetchEvents(); // Carrega os eventos ao iniciar a página
    _fetchTiposEvento(); // NOVO: Carrega os tipos de evento
    _searchController.addListener(_filterEvents); // Adiciona listener para a pesquisa
    // _selectedToggle já é 'view_events_button' e _showPastEvents já é false por padrão.
  }

  @override
  void dispose() {
    _eventNameController.dispose();
    _eventDescriptionController.dispose();
    _eventImageUrlController.dispose();
    _eventDurationController.dispose();
    _eventCapacityController.dispose();
    _eventSalaIDController.dispose();
    _eventPriceController.dispose(); // <<-- NOVO CAMPO: Dispor
    _searchController.dispose(); // Dispor o controlador de pesquisa
    super.dispose();
  }

  void _clearEventForm() {
    _eventNameController.clear();
    _eventDescriptionController.clear();
    _eventImageUrlController.clear();
    _eventDurationController.clear();
    _eventCapacityController.clear();
    _eventSalaIDController.clear();
    _eventPriceController.clear(); // <<-- NOVO CAMPO: Limpar
    setState(() {
      _selectedDate = null;
      _selectedTime = null;
      _editingEvent = null;
      _selectedTipoEventoID = null; // NOVO: Limpar o ID do tipo de evento selecionado
    });
  }

  void _populateEventFormForEdit(Event event) {
    _editingEvent = event;

    setState(() {
      _eventNameController.text = event.nome;
      _eventDescriptionController.text = event.descricao ?? '';
      _eventImageUrlController.text = event.imageUrl ?? '';
      _eventDurationController.text = event.duration;
      _eventCapacityController.text = event.capacity?.toString() ?? ''; // Handle null
      _eventSalaIDController.text = event.salaID?.toString() ?? ''; // Handle null
      _selectedDate = event.dataEvento;
      _selectedTime = TimeOfDay.fromDateTime(event.dataEvento);
      _eventPriceController.text = event.preco?.toString() ?? '';
      _selectedTipoEventoID = event.tipoEventoID; // tipoEventoID is already nullable in Event model
    });
  }

  // NOVO: Método para buscar Tipos de Evento
  Future<void> _fetchTiposEvento() async {
    try {
      final response = await http.get(Uri.parse(_apiTipoEventoUrlBase));
      if (response.statusCode == 200) {
        final List<dynamic> data = jsonDecode(response.body);
        setState(() {
          _tiposEvento = data.map((json) => TipoEvento.fromJson(json)).toList();
        });
      } else {
        if (mounted) { // Check if the widget is still in the tree
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Error loading event types: ${response.statusCode} - ${response.body}')),
          );
        }
      }
    } catch (e) {
      if (mounted) { // Check if the widget is still in the tree
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Connection error loading event types: $e')),
        );
      }
    }
  }

  // Obter detalhes da sala por ID
  Future<Sala?> _fetchRoomDetails(int salaId) async {
    try {
      final response = await http.get(Uri.parse('$_apiRoomsUrlBase/$salaId')); //
      if (response.statusCode == 200) { //
        return Sala.fromJson(jsonDecode(response.body)); //
      } else if (response.statusCode == 404) { //
        return null; //
      } else {
        print('API error fetching room $salaId: ${response.statusCode} - ${response.body}'); //
        return null; //
      }
    } catch (e) {
      print('Connection error fetching room $salaId: $e'); //
      return null; //
    }
  }

  Future<void> _fetchEvents() async {
    try {
      final response = await http.get(Uri.parse(_apiEventsUrlBase)); //
      if (response.statusCode == 200) { //
        final List<dynamic> data = jsonDecode(response.body); //
        setState(() { //
          _allEvents = data.map((json) => Event.fromJson(json)).toList(); //
          _filterAndSortEvents(); // Atualiza as listas de futuros/passados e filtered
        });
      } else {
        // Capturar e exibir o corpo da resposta para erros não-200 (como 500)
        String errorMessage = 'Error loading events: ${response.statusCode}'; //
        if (response.body.isNotEmpty) { //
          try { //
            // Tentar fazer parse do corpo da resposta como JSON, se for um objeto de erro
            final errorData = jsonDecode(response.body); //
            if (errorData is Map && errorData.containsKey('message')) { //
              errorMessage += '\nDetails: ${errorData['message']}'; //
            } else if (errorData is String) { // Se o corpo for uma string simples
              errorMessage += '\nDetails: ${errorData}'; //
            } else {
              errorMessage += '\nDetails: ${response.body}'; // Caso contrário, mostra o corpo completo
            }
          } catch (_) { //
            errorMessage += '\nDetails: ${response.body}'; // Se o corpo não for JSON válido
          }
        }
        ScaffoldMessenger.of(context).showSnackBar( //
          SnackBar(content: Text(errorMessage)), //
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar( //
        SnackBar(content: Text('Connection error loading events: $e')), //
      );
    }
  }

  void _filterAndSortEvents() {
    final now = DateTime.now();
    _futureEvents = [];
    _pastEvents = [];

    for (var event in _allEvents) {
      if (event.dataEvento.isAfter(now)) {
        _futureEvents.add(event);
      } else {
        _pastEvents.add(event);
      }
    }
    _futureEvents.sort((a, b) => a.dataEvento.compareTo(b.dataEvento));
    _pastEvents.sort((a, b) => b.dataEvento.compareTo(a.dataEvento)); // Mais recentes primeiro

    _filterEvents(); // Aplica a pesquisa e o filtro de upcoming/past
  }

  void _filterEvents() {
    final query = _searchController.text.toLowerCase();
    setState(() {
      final List<Event> sourceList = _showPastEvents ? _pastEvents : _futureEvents;
      _filteredEvents = sourceList
          .where((event) => event.nome.toLowerCase().contains(query))
          .toList();
    });
  }

  Future<void> _createEvent(Event event) async {
    try {
      final response = await http.post( //
        Uri.parse(_apiEventsUrlBase), //
        headers: {'Content-Type': 'application/json'}, //
        body: jsonEncode(event.toJson()), //
      );

      if (response.statusCode == 201) { // 201 Created para sucesso
        ScaffoldMessenger.of(context).showSnackBar( //
          const SnackBar(content: Text('Event created successfully!')), //
        );
        _clearEventForm(); //
        _fetchEvents(); // Atualiza a lista de eventos
        if (mounted) Navigator.of(context).pop(); // Fecha o diálogo
      } else {
        String errorMessage = 'Error creating event.'; //
        try {
          final errorData = jsonDecode(response.body); //
          errorMessage = errorData['message'] ?? (errorData['errors'] != null ? errorData['errors'].values.expand((e) => e).join('\n') : errorMessage); //
        } catch (_) {
          errorMessage = response.body.isNotEmpty ? response.body : errorMessage; //
        }
        ScaffoldMessenger.of(context).showSnackBar( //
          SnackBar(content: Text(errorMessage)), //
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar( //
        SnackBar(content: Text('Connection error creating event: $e')), //
      );
    }
  }

  Future<void> _updateEvent(Event event) async {
    if (event.eventID == null) { //
      ScaffoldMessenger.of(context).showSnackBar( //
        const SnackBar(content: Text('Error: Event ID missing for update.')), //
      );
      return; //
    }

    try {
      final response = await http.put( //
        Uri.parse('$_apiEventsUrlBase/${event.eventID}'), //
        headers: {'Content-Type': 'application/json'}, //
        body: jsonEncode(event.toJson()), //
      );

      if (response.statusCode == 204) { // 204 No Content para sucesso na atualização
        ScaffoldMessenger.of(context).showSnackBar( //
          const SnackBar(content: Text('Event updated successfully!')), //
        );
        _clearEventForm(); //
        _fetchEvents(); // Atualiza a lista de eventos
        if (mounted) Navigator.of(context).pop(); // Fecha o diálogo
      } else if (response.statusCode == 404) { //
        ScaffoldMessenger.of(context).showSnackBar( //
          const SnackBar(content: Text('Event not found.')), //
        );
      } else {
        String errorMessage = 'Error updating event.'; //
        try {
          final errorData = jsonDecode(response.body); //
          errorMessage = errorData['message'] ?? (errorData['errors'] != null ? errorData['errors'].values.expand((e) => e).join('\n') : errorMessage); //
        } catch (_) {
          errorMessage = response.body.isNotEmpty ? response.body : errorMessage; //
        }
        ScaffoldMessenger.of(context).showSnackBar( //
          SnackBar(content: Text(errorMessage)), //
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar( //
        SnackBar(content: Text('Connection error updating event: $e')), //
      );
    }
  }

  Future<void> _deleteEvent(int eventId) async {
    try {
      final response = await http.delete(Uri.parse('$_apiEventsUrlBase/$eventId')); //

      if (response.statusCode == 204) { // 204 No Content para sucesso na eliminação
        ScaffoldMessenger.of(context).showSnackBar( //
          const SnackBar(content: Text('Event deleted successfully!')), //
        );
        _fetchEvents(); // Atualiza a lista de eventos
      } else if (response.statusCode == 404) { //
        ScaffoldMessenger.of(context).showSnackBar( //
          const SnackBar(content: Text('Event not found for deletion.')), //
        );
      } else {
        String errorMessage = 'Error deleting event.'; //
        try {
          final errorData = jsonDecode(response.body); //
          errorMessage = errorData['message'] ?? errorMessage; //
        } catch (_) {
          errorMessage = response.body.isNotEmpty ? response.body : errorMessage; //
        }
        ScaffoldMessenger.of(context).showSnackBar( //
          SnackBar(content: Text(errorMessage)), //
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar( //
        SnackBar(content: Text('Connection error deleting event: $e')), //
      );
    }
  }

  Future<void> _fetchUsers() async {
    try {
      final response = await http.get(Uri.parse(_apiUsersUrlBase)); //
      if (response.statusCode == 200) { //
        final List<dynamic> data = jsonDecode(response.body); //
        setState(() { //
          _users = data.map((json) => AdminUser.fromJson(json)).toList(); //
        });
      } else {
        ScaffoldMessenger.of(context).showSnackBar( //
          SnackBar(content: Text('Error loading users: ${response.statusCode}')), //
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar( //
        SnackBar(content: Text('Connection error loading users: $e')), //
      );
    }
  }

  void _showManageEventsDialog() {
    // <<-- CORREÇÃO AQUI: Limpar o formulário SOMENTE se estiver a criar um novo evento
    if (_editingEvent == null) {
      _clearEventForm();
    }

    showDialog(
      context: context,
      builder: (BuildContext dialogContext) {
        return StatefulBuilder(
          builder: (context, setStateInDialog) {
            return AlertDialog(
              backgroundColor: Colors.grey[900],
              title: Text(
                _editingEvent == null ? 'Create New Event' : 'Edit Event',
                style: const TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.bold),
              ),
              content: SizedBox(
                width: double.maxFinite,
                height: MediaQuery.of(context).size.height * 0.7,
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: <Widget>[
                      _buildTextField(controller: _eventNameController, labelText: 'Event Name (Required)'),
                      _buildTextField(controller: _eventDescriptionController, labelText: 'Description (Optional)'),
                      _buildTextField(controller: _eventImageUrlController, labelText: 'Image URL (Optional)'),
                      _buildTextField(controller: _eventDurationController, labelText: 'Duration (e.g., 2h30min, Required)'),
                      _buildTextField(
                        controller: _eventCapacityController,
                        labelText: 'Event Capacity (Required)',
                        keyboardType: TextInputType.number,
                        isNumeric: true,
                      ),
                      _buildTextField(
                        controller: _eventSalaIDController,
                        labelText: 'Room ID (Required)',
                        keyboardType: TextInputType.number,
                        isNumeric: true,
                      ),
                      _buildTextField(
                        controller: _eventPriceController,
                        labelText: 'Price (Optional)',
                        keyboardType: TextInputType.number,
                        isNumeric: true,
                      ),
                      // NOVO: Dropdown para TipoEvento
                      if (_tiposEvento.isNotEmpty)
                        Padding(
                          padding: const EdgeInsets.symmetric(vertical: 8.0),
                          child: DropdownButtonFormField<int>(
                            decoration: InputDecoration(
                              labelText: 'Event Type (Required)',
                              labelStyle: const TextStyle(color: Colors.white70),
                              enabledBorder: const OutlineInputBorder(
                                borderSide: BorderSide(color: Colors.white54),
                              ),
                              focusedBorder: const OutlineInputBorder(
                                borderSide: BorderSide(color: Colors.blue),
                              ),
                              filled: true,
                              fillColor: Colors.grey[800], // Background color for the dropdown
                            ),
                            dropdownColor: Colors.grey[800], // Background color for the dropdown menu items
                            style: const TextStyle(color: Colors.white), // Text color for selected item
                            value: _selectedTipoEventoID, // O ID do tipo de evento atualmente selecionado
                            items: _tiposEvento.map<DropdownMenuItem<int>>((TipoEvento tipo) {
                              return DropdownMenuItem<int>(
                                value: tipo.tipoEventoID,
                                child: Text(tipo.nome, style: const TextStyle(color: Colors.white)), // Text color for dropdown items
                              );
                            }).toList(),
                            onChanged: (int? newValue) {
                              setStateInDialog(() { // Use setStateInDialog se estiver dentro de StatefulBuilder
                                _selectedTipoEventoID = newValue;
                              });
                            },
                            validator: (value) => value == null ? 'Please select an event type' : null,
                          ),
                        )
                      else if (_tiposEvento.isEmpty)
                        const Center(child: Text("Loading event types...", style: TextStyle(color: Colors.white70))),
                      const SizedBox(height: 10),
                      ListTile(
                        title: Text(
                          _selectedDate == null
                              ? 'Select Date (Required)'
                              : 'Date: ${_selectedDate!.toLocal().toShortDateString()}',
                          style: const TextStyle(color: Colors.white),
                        ),
                        trailing: const Icon(Icons.calendar_today, color: Colors.white),
                        onTap: () async {
                          final DateTime? picked = await showDatePicker(
                            context: context,
                            initialDate: _selectedDate ?? DateTime.now(),
                            firstDate: DateTime.now(),
                            lastDate: DateTime(2101),
                            builder: (context, child) {
                              return Theme(
                                data: Theme.of(context).copyWith(
                                  colorScheme: const ColorScheme.dark(
                                    primary: Colors.blue,
                                    onPrimary: Colors.white,
                                    surface: Colors.grey,
                                    onSurface: Colors.white,
                                  ),
                                  textButtonTheme: TextButtonThemeData(
                                    style: TextButton.styleFrom(
                                      foregroundColor: Colors.blue,
                                    ),
                                  ),
                                ),
                                child: child!,
                              );
                            },
                          );
                          if (picked != null && picked != _selectedDate) {
                            setStateInDialog(() {
                              _selectedDate = picked;
                            });
                          }
                        },
                      ),
                      ListTile(
                        title: Text(
                          _selectedTime == null
                              ? 'Select Time (Required)'
                              : 'Time: ${_selectedTime!.format(context)}',
                          style: const TextStyle(color: Colors.white),
                        ),
                        trailing: const Icon(Icons.access_time, color: Colors.white),
                        onTap: () async {
                          final TimeOfDay? picked = await showTimePicker(
                            context: context,
                            initialTime: _selectedTime ?? TimeOfDay.now(),
                            builder: (context, child) {
                              return Theme(
                                data: Theme.of(context).copyWith(
                                  colorScheme: const ColorScheme.dark(
                                    primary: Colors.blue,
                                    onPrimary: Colors.white,
                                    surface: Colors.grey,
                                    onSurface: Colors.white,
                                  ),
                                  textButtonTheme: TextButtonThemeData(
                                    style: TextButton.styleFrom(
                                      foregroundColor: Colors.blue,
                                    ),
                                  ),
                                ),
                                child: child!,
                              );
                            },
                          );
                          if (picked != null && picked != _selectedTime) {
                            setStateInDialog(() {
                              _selectedTime = picked;
                            });
                          }
                        },
                      ),
                    ],
                  ),
                ),
              ),
              actions: <Widget>[
                TextButton(
                  child: const Text('Cancel', style: TextStyle(color: Colors.red)),
                  onPressed: () {
                    _clearEventForm();
                    Navigator.of(context).pop();
                  },
                ),
                TextButton(
                  child: Text(_editingEvent == null ? 'Create' : 'Update', style: const TextStyle(color: Colors.blue)),
                  onPressed: () async {
                    if (_eventNameController.text.isEmpty ||
                        _eventDurationController.text.isEmpty ||
                        _eventCapacityController.text.isEmpty || // If capacity can be null, this check might change
                        _eventSalaIDController.text.isEmpty ||   // If salaID can be null, this check might change
                        _selectedDate == null ||
                        _selectedTime == null ||
                        _selectedTipoEventoID == null) { // Added check for _selectedTipoEventoID
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Please fill in all required fields: Name, Duration, Capacity, Room ID, Event Type, and select date/time.')),
                      );
                      return;
                    }
                    
                    // Ensure that if these fields are meant to be non-null for creation/update,
                    // they are validated before creating the Event object.
                    final parsedSalaID = int.tryParse(_eventSalaIDController.text);
                    if (parsedSalaID == null) { // This implies salaID is required for POST/PUT
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Please enter a valid numeric Room ID.')),
                      );
                      return;
                    }

                    final parsedCapacity = int.tryParse(_eventCapacityController.text);
                    if (parsedCapacity == null) { // This implies capacity is required for POST/PUT
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Please enter a valid numeric Capacity.')),
                      );
                      return;
                    }

                    double? parsedPrice;
                    if (_eventPriceController.text.isNotEmpty) {
                      parsedPrice = double.tryParse(_eventPriceController.text);
                      if (parsedPrice == null) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('Please enter a valid numeric Price.')),
                        );
                        return;
                      }
                    }

                    final Sala? room = await _fetchRoomDetails(parsedSalaID);
                    if (room == null) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Error: Room ID does not correspond to an existing room.')),
                      );
                      return;
                    }

                    // Ensure room.capacity is not null for comparison
                    if (room.capacity == null) {
                       ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Error: Room capacity is undefined. Cannot validate event capacity.')),
                      );
                      return;
                    }
                    if (parsedCapacity > room.capacity!) { // Use ! because we checked for null
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text('Error: Event capacity ($parsedCapacity) exceeds room capacity (${room.capacity}).')),
                      );
                      return;
                    }

                    final DateTime combinedDateTime = DateTime(
                      _selectedDate!.year,
                      _selectedDate!.month,
                      _selectedDate!.day,
                      _selectedTime!.hour,
                      _selectedTime!.minute,
                    );

                    final bool calculatedIsPastEvent = combinedDateTime.isBefore(DateTime.now());

                    // Validação para _selectedTipoEventoID ANTES de criar/atualizar
                    if (_selectedTipoEventoID == null) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Please select an Event Type.')),
                      );
                      return;
                    }

                    final newEvent = Event(
                      eventID: _editingEvent?.eventID,
                      nome: _eventNameController.text,
                      descricao: _eventDescriptionController.text.isEmpty ? null : _eventDescriptionController.text,
                      imageUrl: _eventImageUrlController.text.isEmpty ? null : _eventImageUrlController.text,
                      duration: _eventDurationController.text,
                      capacity: parsedCapacity,
                      salaID: parsedSalaID,
                      tipoEventoID: _selectedTipoEventoID!, 
                      dataEvento: combinedDateTime,
                      isPastEvent: calculatedIsPastEvent,
                      preco: parsedPrice,
                      // capacity: parsedCapacity, // Duplicate removed
                      // salaID: parsedSalaID,     // Duplicate removed
                      sala: room,
                    );

                    if (_editingEvent == null) {
                      await _createEvent(newEvent);
                    } else {
                      await _updateEvent(newEvent);
                    }
                  },
                ),
              ],
            );
          },
        );
      },
    ).then((_) {
      _fetchEvents();
      _clearEventForm();
      setState(() {
        _selectedToggle = 'view_events_button'; // <<-- MUDANÇA: Resetar para o ID do botão de visualização
      });
    });
  }

  void _showUsersListDialog() {
    _fetchUsers();
    showDialog(
      context: context,
      builder: (BuildContext dialogContext) {
        return StatefulBuilder(
          builder: (context, setStateInDialog) {
            return AlertDialog(
              backgroundColor: Colors.grey[900],
              title: const Text('User List', style: TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.bold)),
              content: SizedBox(
                width: double.maxFinite,
                height: 400,
                child: _users.isEmpty
                    ? const Center(child: Text('No users found.', style: TextStyle(color: Colors.white70)))
                    : ListView.builder(
                  itemCount: _users.length,
                  itemBuilder: (context, index) {
                    final user = _users[index];
                    return Card(
                      color: Colors.grey[800],
                      margin: const EdgeInsets.symmetric(vertical: 4.0),
                      child: ListTile(
                        title: Text(user.nome, style: const TextStyle(color: Colors.white)),
                        subtitle: Text(
                          '${user.username} | ${user.email}\nTel: ${user.phone} | NIF: ${user.nif}',
                          style: const TextStyle(color: Colors.white70),
                        ),
                      ),
                    );
                  },
                ),
              ),
              actions: <Widget>[
                TextButton(
                  child: const Text('Close', style: TextStyle(color: Colors.blue)),
                  onPressed: () {
                    Navigator.of(context).pop();
                  },
                ),
              ],
            );
          },
        );
      },
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String labelText,
    TextInputType keyboardType = TextInputType.text,
    bool isNumeric = false,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: TextField(
        controller: controller,
        keyboardType: isNumeric ? TextInputType.numberWithOptions(decimal: true) : keyboardType,
        style: const TextStyle(color: Colors.white),
        decoration: InputDecoration(
          labelText: labelText,
          labelStyle: const TextStyle(color: Colors.white70),
          enabledBorder: const OutlineInputBorder(
            borderSide: BorderSide(color: Colors.white54),
          ),
          focusedBorder: const OutlineInputBorder(
            borderSide: BorderSide(color: Colors.blue),
          ),
          errorStyle: const TextStyle(color: Colors.red),
        ),
      ),
    );
  }

  Widget _buildEventListItem(
      BuildContext context,
      String title,
      String date,
      String imagePath,
      String description,
      {required int eventID, required bool isPastEvent} // Added isPastEvent
      ) {
    final DateTime eventDateTime = DateTime.parse(date);
    final String formattedDate = eventDateTime.toLocal().toShortDateString();
    final Event eventObject = _allEvents.firstWhere((e) => e.eventID == eventID); // Get the full event object

    return Container(
      margin: const EdgeInsets.symmetric(vertical: 8.0),
      child: ListTile(
        leading: SizedBox(
          width: 80,
          height: 80,
          child: ClipRRect(
            borderRadius: BorderRadius.circular(8.0),
            child: imagePath.startsWith('http') || imagePath.startsWith('https')
                ? Image.network(imagePath, fit: BoxFit.cover, errorBuilder: (context, error, stackTrace) {
              return const Center(child: Icon(Icons.broken_image, color: Colors.grey));
            })
                : Image.asset(imagePath, fit: BoxFit.cover, errorBuilder: (context, error, stackTrace) {
              return const Center(child: Icon(Icons.image_not_supported, color: Colors.grey));
            }),
          ),
        ),
        title: Text(title, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        subtitle: Text(formattedDate, style: const TextStyle(color: Colors.white70)),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            IconButton(
              icon: const Icon(Icons.edit, color: Colors.white),
              tooltip: 'Edit Event',
              onPressed: () {
                // final eventToEdit = _allEvents.firstWhere((event) => event.eventID == eventID);
                _populateEventFormForEdit(eventObject);
                _showManageEventsDialog();
              },
            ),
            if (!eventObject.isPastEvent) // Only show delete for non-past events
              IconButton(
                icon: const Icon(Icons.delete_forever, color: Colors.redAccent),
                tooltip: 'Archive Event',
                onPressed: () {
                  _confirmAndArchiveEvent(eventObject);
                },
              ),
          ],
        ),
      ),
    );
  }

  Future<void> _confirmAndArchiveEvent(Event event) async {
    if (event.isPastEvent) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Past events cannot be archived.')),
      );
      return;
    }
    if (event.eventID == null) return; // Should not happen if button is visible

    final bool? confirmed = await showDialog<bool>(
      context: context,
      builder: (BuildContext dialogContext) {
        return AlertDialog(
          backgroundColor: Colors.grey[900],
          title: const Text('Confirm Archive', style: TextStyle(color: Colors.white)),
          content: Text(
            'Are you sure you want to archive the event "${event.nome}"? This will remove it from the active list and archive its associated data.',
            style: const TextStyle(color: Colors.white70),
          ),
          actions: <Widget>[
            TextButton(
              child: const Text('Cancel', style: TextStyle(color: Colors.grey)),
              onPressed: () => Navigator.of(dialogContext).pop(false),
            ),
            TextButton(
              child: const Text('Archive', style: TextStyle(color: Colors.redAccent)),
              onPressed: () => Navigator.of(dialogContext).pop(true),
            ),
          ],
        );
      },
    );

    if (confirmed == true) {
      await _performArchiveEvent(event.eventID!);
    }
  }

  Future<void> _performArchiveEvent(int eventId) async {
    // TODO: Add loading state management if desired (e.g., _isArchiving = true)
    final String archiveUrl = '$_apiEventsUrlBase/$eventId/archive';
    try {
      final response = await http.post(Uri.parse(archiveUrl));

      if (response.statusCode == 204) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Event archived successfully!')),
        );
        await _fetchEvents(); // Refresh the list
      } else {
        String errorMessage = 'Failed to archive event: ${response.statusCode}';
        if (response.body.isNotEmpty) {
          try {
            final errorData = jsonDecode(response.body);
            if (errorData is Map && errorData.containsKey('message')) {
              errorMessage += ' - ${errorData['message']}';
            } else {
              errorMessage += ' - ${response.body}';
            }
          } catch (_) {
            errorMessage += ' - ${response.body}';
          }
        }
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(errorMessage)),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Connection error while archiving event: $e')),
      );
    }
    // TODO: Add loading state management if desired (e.g., _isArchiving = false)
  }


  // <<-- MUDANÇA: Função _buildToggleOption atualizada para o novo design dos botões e aumento de tamanho
  Widget _buildToggleOption({
    required String label,
    required String currentSelectedToggle,
    required VoidCallback onTap,
  }) {
    // Definir o ID interno do botão com base na label
    String buttonId;
    if (label == 'Create') {
      buttonId = 'create_event_button';
    } else {
      buttonId = 'view_events_button';
    }

    bool isSelected = currentSelectedToggle == buttonId;

    Color outerOutlineColor;
    Color innerDotFillColor = Colors.transparent;

    if (buttonId == 'create_event_button') {
      outerOutlineColor = Colors.white;
      if (isSelected) {
        innerDotFillColor = Colors.white;
      }
    } else {
      outerOutlineColor = Colors.white;
      if (isSelected) {
        innerDotFillColor = Colors.red;
      }
    }

    return GestureDetector(
      onTap: onTap,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (label == 'Create') ...[
            Container(
              width: 30,
              height: 30,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: outerOutlineColor,
                  width: 2.0,
                ),
              ),
              child: Center(
                child: Container(
                  width: 15,
                  height: 15,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: innerDotFillColor,
                  ),
                ),
              ),
            ),
            const SizedBox(width: 10),
          ],
          Text(
            label,
            style: TextStyle(
              color: Colors.white,
              fontSize: 20,
              fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
            ),
          ),
          if (label == 'Past' || label == 'Upcoming') ...[
            const SizedBox(width: 10),
            Container(
              width: 30,
              height: 30,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: outerOutlineColor,
                  width: 2.0,
                ),
              ),
              child: Center(
                child: Container(
                  width: 15,
                  height: 15,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: innerDotFillColor,
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final double eventListHeight = MediaQuery.of(context).size.height * 0.35;

    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        elevation: 0,
        automaticallyImplyLeading: false,
        actions: [
          IconButton(
            icon: const Icon(Icons.people, color: Colors.white),
            onPressed: _showUsersListDialog,
            tooltip: 'View Users',
          ),
          IconButton(
            icon: const Icon(Icons.bar_chart, color: Colors.white),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const StatisticsPage()),
              );
            },
            tooltip: 'View Statistics',
          ),
          IconButton(
            icon: const Icon(Icons.logout, color: Colors.white),
            onPressed: () {
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(builder: (context) => const LoginPage()),
              );
            },
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            const Text(
              'ADMIN',
              style: TextStyle(
                fontSize: 60,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
            const SizedBox(height: 30),

            Center(
              child: Text(
                _showPastEvents ? 'Past Events' : 'Upcoming Events',
                style: const TextStyle(
                  fontSize: 32,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
            ),
            const SizedBox(height: 16),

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
              height: eventListHeight,
              child: _allEvents.isEmpty
                  ? const Center(child: CircularProgressIndicator(color: Colors.white))
                  : _filteredEvents.isEmpty && _searchController.text.isEmpty
                  ? Center(
                child: Text(
                  _showPastEvents ? 'No past events available.' : 'No upcoming events available.',
                  style: const TextStyle(color: Colors.white70, fontSize: 18),
                  textAlign: TextAlign.center,
                ),
              )
                  : _filteredEvents.isEmpty && _searchController.text.isNotEmpty
                  ? const Center(
                child: Text(
                  'No events found for your search.',
                  style: TextStyle(color: Colors.white70, fontSize: 18),
                  textAlign: TextAlign.center,
                ),
              )
                  : ListView.builder(
                itemCount: _filteredEvents.length,
                itemBuilder: (context, index) {
                  final event = _filteredEvents[index];
                  return _buildEventListItem(
                    context,
                    event.nome,
                    event.dataEvento.toIso8601String(),
                    event.imageUrl ?? 'assets/images/placeholder_event.png',
                    event.descricao ?? 'No description.',
                    eventID: event.eventID!,
                    isPastEvent: event.isPastEvent, // Pass isPastEvent
                  );
                },
              ),
            ),
            const SizedBox(height: 16),

            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                _buildToggleOption(
                  label: 'Create',
                  currentSelectedToggle: _selectedToggle,
                  onTap: () {
                    setState(() {
                      _selectedToggle = 'create_event_button';
                    });
                    _showManageEventsDialog();
                  },
                ),
                const SizedBox(height: 16),
                _buildToggleOption(
                  label: _showPastEvents ? 'Upcoming' : 'Past',
                  currentSelectedToggle: _selectedToggle,
                  onTap: () {
                    setState(() {
                      _selectedToggle = 'view_events_button';
                      _showPastEvents = !_showPastEvents;
                      _filterEvents();
                    });
                  },
                ),
              ],
            ),
            const SizedBox(height: 24),

            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Container(
                    height: 1,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(width: 16),
                GestureDetector(
                  onTap: () {
                    setState(() {
                      _isSearchActive = !_isSearchActive;
                      if (!_isSearchActive) {
                        _searchController.clear();
                        _filterEvents();
                      }
                    });
                  },
                  child: Container(
                    width: 50,
                    height: 50,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: Colors.white,
                    ),
                    child: Center(
                      child: Icon(
                        _isSearchActive ? Icons.close : Icons.search,
                        color: Colors.black,
                        size: 30,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

extension DateTimeExtension on DateTime {
  String toShortDateString() {
    return '${day.toString().padLeft(2, '0')}/${month.toString().padLeft(2, '0')}/${year.toString()}';
  }
}