import 'package:material_ui/material_ui.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_app_check/firebase_app_check.dart';

import 'map_page.dart';
import 'gemini_page.dart';
import 'auth_page.dart';
import 'firebase_options.dart';
import 'validators.dart';
import 'services/firestore_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  await FirebaseAppCheck.instance.activate(
    providerAndroid: const AndroidDebugProvider(),
  );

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
        scaffoldBackgroundColor: const Color(0xFFF5F7F8),
        appBarTheme: const AppBarTheme(
          backgroundColor: Colors.teal,
          foregroundColor: Colors.white,
        ),
      ),
      home: const AuthGate(),
    );
  }
}

class AuthGate extends StatelessWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<User?>(
      stream: FirebaseAuth.instance.authStateChanges(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }

        if (snapshot.hasData) {
          return const ReservationPage();
        }

        return const AuthPage();
      },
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

    if (isFormValid && _dateError == null && _policyError == null) {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => RoomListPage(
            guestName: _nameController.text.trim(),
            email: _emailController.text.trim(),
            phone: _phoneController.text.trim(),
            checkInDate: _checkInDate!,
          ),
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
        actions: [
          IconButton(
            icon: const Icon(Icons.map),
            tooltip: 'Hotel Map',
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const MapPage()),
              );
            },
          ),
          IconButton(
            icon: const Icon(Icons.auto_awesome),
            tooltip: 'Gemini AI Assistant',
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const GeminiPage()),
              );
            },
          ),
          IconButton(
            icon: const Icon(Icons.logout),
            tooltip: 'Sign Out',
            onPressed: () async {
              await FirebaseAuth.instance.signOut();
            },
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: TweenAnimationBuilder<double>(
          tween: Tween(begin: 0, end: 1),
          duration: const Duration(milliseconds: 600),
          builder: (context, value, child) {
            return Opacity(opacity: value, child: child);
          },
          child: Card(
            elevation: 1,
            color: Colors.white,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
            child: Padding(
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
                    const SizedBox(height: 6),
                    Text(
                      'Please enter your details to continue.',
                      style: TextStyle(color: Colors.grey.shade600),
                    ),
                    const SizedBox(height: 24),

                    TextFormField(
                      controller: _nameController,
                      autovalidateMode: AutovalidateMode.onUserInteraction,
                      decoration: _inputDecoration(
                        'Full Name',
                        Icons.person_outline,
                      ),
                      validator: validateName,
                    ),
                    const SizedBox(height: 16),

                    TextFormField(
                      controller: _emailController,
                      keyboardType: TextInputType.emailAddress,
                      decoration: _inputDecoration(
                        'Email Address',
                        Icons.email_outlined,
                      ),
                      validator: validateEmail,
                    ),
                    const SizedBox(height: 16),

                    TextFormField(
                      controller: _phoneController,
                      keyboardType: TextInputType.phone,
                      decoration: _inputDecoration(
                        'Phone Number',
                        Icons.phone_outlined,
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
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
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
                      controlAffinity: ListTileControlAffinity.leading,
                      activeColor: Colors.teal,
                    ),

                    if (_policyError != null)
                      Text(
                        _policyError!,
                        style: TextStyle(
                          color: Theme.of(context).colorScheme.error,
                        ),
                      ),

                    const SizedBox(height: 20),

                    FilledButton.icon(
                      onPressed: _submitReservation,
                      icon: const Icon(Icons.arrow_forward),
                      label: const Text('Continue'),
                      style: FilledButton.styleFrom(
                        backgroundColor: Colors.teal,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  InputDecoration _inputDecoration(String label, IconData icon) {
    return InputDecoration(
      labelText: label,
      prefixIcon: Icon(icon, color: Colors.teal),
      filled: true,
      fillColor: const Color(0xFFF5F7F8),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide.none,
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide.none,
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Colors.teal, width: 1.5),
      ),
    );
  }
}

// ROOM SELECTION

class RoomListPage extends StatefulWidget {
  const RoomListPage({
    super.key,
    this.guestName,
    this.email,
    this.phone,
    this.checkInDate,
  });

  final String? guestName;
  final String? email;
  final String? phone;
  final DateTime? checkInDate;

  @override
  State<RoomListPage> createState() => _RoomListPageState();
}

class RoomType {
  RoomType({
    required this.type,
    required this.icon,
    required this.description,
    required this.price,
    this.isExpanded = false,
  });

  final String type;
  final IconData icon;
  final String description;
  final String price;
  bool isExpanded;
}

class _RoomListPageState extends State<RoomListPage> {
  final List<RoomType> _rooms = [
    RoomType(
      type: 'Double Room',
      icon: Icons.bed,
      description: 'Two guests, one double bed, city view. RM 180 per night.',
      price: 'RM 180',
    ),
    RoomType(
      type: 'King Room',
      icon: Icons.king_bed,
      description: 'Two guests, one king bed, sea view. RM 240 per night.',
      price: 'RM 240',
    ),
    RoomType(
      type: 'Family Room',
      icon: Icons.family_restroom,
      description: 'Four guests, two beds, living area. RM 260 per night.',
      price: 'RM 260',
    ),
  ];

  Future<void> _bookRoom(RoomType room) async {
    if (widget.guestName == null ||
        widget.email == null ||
        widget.phone == null ||
        widget.checkInDate == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Guest information is missing.')),
      );
      return;
    }

    try {
      final price = int.parse(room.price.replaceAll(RegExp(r'[^0-9]'), ''));

      await FirestoreService().createReservation(
        guestName: widget.guestName!,
        email: widget.email!,
        phone: widget.phone!,
        checkInDate: widget.checkInDate!,
        roomType: room.type,
        pricePerNight: price,
      );

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('${room.type} reserved successfully!')),
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('Reservation failed: $e')));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Available Rooms')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Choose Your Room',
              style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 6),
            Text(
              'Explore our available accommodation.',
              style: TextStyle(color: Colors.grey.shade600),
            ),
            const SizedBox(height: 20),

            ExpansionPanelList(
              elevation: 1,
              expandedHeaderPadding: const EdgeInsets.symmetric(vertical: 4),
              expansionCallback: (index, isExpanded) {
                setState(() {
                  _rooms[index].isExpanded = isExpanded;
                });
              },
              children: _rooms.map((room) {
                return ExpansionPanel(
                  canTapOnHeader: true,
                  isExpanded: room.isExpanded,
                  backgroundColor: Colors.white,
                  headerBuilder: (context, isExpanded) {
                    return ListTile(
                      leading: CircleAvatar(
                        backgroundColor: Colors.teal.shade50,
                        child: Icon(room.icon, color: Colors.teal),
                      ),
                      title: Text(
                        room.type,
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                      subtitle: Text(
                        '${room.price} per night',
                        style: const TextStyle(
                          color: Colors.teal,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    );
                  },
                  body: AnimatedSize(
                    duration: const Duration(milliseconds: 300),
                    curve: Curves.easeInOut,
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Icon(
                                Icons.info_outline,
                                color: Colors.teal,
                              ),
                              const SizedBox(width: 10),
                              Expanded(child: Text(room.description)),
                            ],
                          ),
                          const SizedBox(height: 16),
                          FilledButton.icon(
                            onPressed: () => _bookRoom(room),
                            icon: const Icon(Icons.hotel),
                            label: const Text('Book This Room'),
                            style: FilledButton.styleFrom(
                              backgroundColor: Colors.teal,
                              foregroundColor: Colors.white,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),
          ],
        ),
      ),
    );
  }
}
