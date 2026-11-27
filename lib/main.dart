
import 'package:flutter/material.dart';
import 'validators.dart';

void main() {
  runApp(const HotelReservationApp());
}

class HotelReservationApp extends StatelessWidget {
  const HotelReservationApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Hotel Reservation',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorSchemeSeed: Colors.teal,
        useMaterial3: true,
      ),
      home: const ReservationPage(),
    );
  }
}

class ReservationPage extends StatefulWidget {
  const ReservationPage({super.key});

  @override
  State<ReservationPage> createState() => _ReservationPageState();
}

class _ReservationPageState extends State<ReservationPage> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _phoneController = TextEditingController();

  DateTime? _checkInDate;
  bool _acceptedPolicy = false;
  String? _dateError;
  String? _policyError;

  Future<void> _selectDate() async {
    final selected = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );

    if (selected != null) {
      setState(() {
        _checkInDate = selected;
        _dateError = null;
      });
    }
  }

  void _submitReservation() {
    final isFormValid = _formKey.currentState!.validate();

    setState(() {
      _dateError = validateCheckIn(_checkInDate);
      _policyError = validateAgreement(_acceptedPolicy);
    });

    if (isFormValid &&
        _dateError == null &&
        _policyError == null) {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => const RoomListPage(),
        ),
      );
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Hotel Reservation'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text(
                'Guest Information',
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 20),
              TextFormField(
                controller: _nameController,
                decoration: const InputDecoration(
                  labelText: 'Full Name',
                  border: OutlineInputBorder(),
                ),
                validator: validateName,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _emailController,
                keyboardType: TextInputType.emailAddress,
                decoration: const InputDecoration(
                  labelText: 'Email Address',
                  border: OutlineInputBorder(),
                ),
                validator: validateEmail,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _phoneController,
                keyboardType: TextInputType.phone,
                decoration: const InputDecoration(
                  labelText: 'Phone Number',
                  border: OutlineInputBorder(),
                ),
                validator: validatePhone,
              ),
              const SizedBox(height: 20),
              OutlinedButton.icon(
                onPressed: _selectDate,
                icon: const Icon(Icons.calendar_today),
                label: Text(
                  _checkInDate == null
                      ? 'Select Check-in Date'
                      : 'Check-in: ${_checkInDate!.day}/${_checkInDate!.month}/${_checkInDate!.year}',
                ),
              ),
              if (_dateError != null)
                Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: Text(
                    _dateError!,
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.error,
                    ),
                  ),
                ),
              const SizedBox(height: 12),
              CheckboxListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('I accept the hotel policy'),
                value: _acceptedPolicy,
                onChanged: (value) {
                  setState(() {
                    _acceptedPolicy = value ?? false;
                    _policyError = null;
                  });
                },
              ),
              if (_policyError != null)
                Text(
                  _policyError!,
                  style: TextStyle(
                    color: Theme.of(context).colorScheme.error,
                  ),
                ),
              const SizedBox(height: 20),
              FilledButton(
                onPressed: _submitReservation,
                child: const Text('Continue'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class RoomListPage extends StatefulWidget {
  const RoomListPage({super.key});

  @override
  State<RoomListPage> createState() => _RoomListPageState();
}

class RoomType {
  RoomType({
    required this.type,
    required this.icon,
    required this.description,
    this.isExpanded = false,
  });

  final String type;
  final IconData icon;
  final String description;
  bool isExpanded;
}

class _RoomListPageState extends State<RoomListPage> {
  final List<RoomType> _rooms = [
    RoomType(
      type: 'Double Room',
      icon: Icons.bed,
      description:
          'Two guests, one double bed, city view. RM 180 per night.',
    ),
    RoomType(
      type: 'King Room',
      icon: Icons.king_bed,
      description:
          'Two guests, one king bed, sea view. RM 240 per night.',
    ),
    RoomType(
      type: 'Family Room',
      icon: Icons.family_restroom,
      description:
          'Four guests, two beds, living area. RM 260 per night.',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Available Rooms'),
      ),
      body: SingleChildScrollView(
        child: ExpansionPanelList(
          expansionCallback: (index, isExpanded) {
            setState(() {
              _rooms[index].isExpanded = isExpanded;
            });
          },
          children: _rooms.map((room) {
            return ExpansionPanel(
              canTapOnHeader: true,
              isExpanded: room.isExpanded,
              headerBuilder: (context, isExpanded) {
                return ListTile(
                  leading: Icon(room.icon),
                  title: Text(room.type),
                );
              },
              body: ListTile(
                title: Text(room.description),
              ),
            );
          }).toList(),
        ),
      ),
    );
  }
}
