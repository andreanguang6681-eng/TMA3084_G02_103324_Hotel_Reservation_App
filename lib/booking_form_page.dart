import 'package:material_ui/material_ui.dart';

import 'room_type.dart';
import 'room_list_page.dart';
import 'validators.dart';
import 'map_page.dart';

class BookingFormPage extends StatefulWidget {
  const BookingFormPage({super.key});

  @override
  State<BookingFormPage> createState() => _BookingFormPageState();
}

class _BookingFormPageState extends State<BookingFormPage> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _phoneController = TextEditingController();

  DateTime? _checkIn;
  double _guests = 2;
  RoomPreference _room = RoomPreference.double;
  bool _breakfast = false;
  bool _accepted = false;

  String? _dateError;
  String? _policyError;

  static const Color navy = Color(0xFF172B4D);
  static const Color gold = Color(0xFFC49A52);
  static const Color background = Color(0xFFF5F6FA);

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final now = DateTime.now();

    final picked = await showDatePicker(
      context: context,
      initialDate: _checkIn ?? now,
      firstDate: now,
      lastDate: now.add(const Duration(days: 365)),
    );

    if (!mounted || picked == null) return;

    setState(() {
      _checkIn = picked;
      _dateError = null;
    });
  }

  void _submit() {
    final formIsValid = _formKey.currentState!.validate();
    final dateError = validateCheckIn(_checkIn);
    final policyError = validateAgreement(_accepted);

    setState(() {
      _dateError = dateError;
      _policyError = policyError;
    });

    if (!formIsValid || dateError != null || policyError != null) {
      return;
    }

    final guest = _nameController.text.trim();

    final checkInText = MaterialLocalizations.of(context)
        .formatShortDate(_checkIn!);

    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text('Booking saved for $guest')));

    Navigator.push(
      context,
      MaterialPageRoute<void>(
        builder: (_) => RoomListPage(
          preferred: _room,
          guests: _guests.round(),
          checkIn: checkInText,
        ),
      ),
    );
  }

  Widget _sectionTitle(String title, IconData icon) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        children: [
          Icon(icon, color: gold),
          const SizedBox(width: 10),
          Text(
            title,
            style: const TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.bold,
              color: navy,
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final errorStyle = TextStyle(
      color: Theme.of(context).colorScheme.error,
      fontSize: 12,
    );

    return Scaffold(
      backgroundColor: background,
      appBar: AppBar(
        title: const Text(
          'LUXE STAY',
          style: TextStyle(fontWeight: FontWeight.bold, letterSpacing: 2),
        ),
        backgroundColor: navy,
        foregroundColor: Colors.white,
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          autovalidateMode: AutovalidateMode.onUserInteraction,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // ANIMATION 1: Welcome banner fade and slide
              TweenAnimationBuilder<double>(
                tween: Tween<double>(begin: 0, end: 1),
                duration: const Duration(milliseconds: 900),
                curve: Curves.easeOutCubic,
                builder: (context, value, child) {
                  return Opacity(
                    opacity: value,
                    child: Transform.translate(
                      offset: Offset(0, 20 * (1 - value)),
                      child: child,
                    ),
                  );
                },
                child: Container(
                  padding: const EdgeInsets.all(22),
                  decoration: BoxDecoration(
                    color: navy,
                    borderRadius: BorderRadius.circular(18),
                  ),
                  child: const Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'YOUR NEXT GETAWAY',
                        style: TextStyle(
                          color: Color(0xFFE5C98D),
                          letterSpacing: 2,
                          fontSize: 11,
                        ),
                      ),
                      SizedBox(height: 10),
                      Text(
                        'Stay somewhere\nspecial.',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 27,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      SizedBox(height: 8),
                      Text(
                        'Reserve your comfortable stay with us.',
                        style: TextStyle(color: Colors.white70),
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 24),

              _sectionTitle('Guest Information', Icons.person_outline),

              TextFormField(
                controller: _nameController,
                decoration: const InputDecoration(
                  labelText: 'Guest name',
                  prefixIcon: Icon(Icons.person),
                  border: OutlineInputBorder(),
                  filled: true,
                  fillColor: Colors.white,
                ),
                validator: validateName,
              ),

              const SizedBox(height: 16),

              TextFormField(
                controller: _phoneController,
                keyboardType: TextInputType.phone,
                decoration: const InputDecoration(
                  labelText: 'Phone number',
                  prefixIcon: Icon(Icons.phone),
                  border: OutlineInputBorder(),
                  filled: true,
                  fillColor: Colors.white,
                ),
                validator: validatePhone,
              ),

              const SizedBox(height: 24),

              _sectionTitle('Stay Details', Icons.calendar_month),

              OutlinedButton.icon(
                onPressed: _pickDate,
                icon: const Icon(Icons.calendar_month),
                label: Text(
                  _checkIn == null
                      ? 'Choose check-in date'
                      : MaterialLocalizations.of(context)
                            .formatShortDate(_checkIn!),
                ),
              ),

              if (_dateError != null)
                Padding(
                  padding: const EdgeInsets.only(top: 6, left: 12),
                  child: Text(_dateError!, style: errorStyle),
                ),

              const SizedBox(height: 20),

              // ANIMATION 2: Guest counter transition
              AnimatedSwitcher(
                duration: const Duration(milliseconds: 300),
                transitionBuilder: (child, animation) {
                  return FadeTransition(
                    opacity: animation,
                    child: SlideTransition(
                      position: Tween<Offset>(
                        begin: const Offset(0, 0.3),
                        end: Offset.zero,
                      ).animate(animation),
                      child: child,
                    ),
                  );
                },
                child: Text(
                  'Guests: ${_guests.round()}',
                  key: ValueKey(_guests.round()),
                  style: const TextStyle(
                    color: navy,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),

              Slider(
                value: _guests,
                min: 1,
                max: 6,
                divisions: 5,
                activeColor: gold,
                label: _guests.round().toString(),
                onChanged: (value) {
                  setState(() {
                    _guests = value;
                  });
                },
              ),

              const SizedBox(height: 12),

              const Text(
                'Preferred Room',
                style: TextStyle(color: navy, fontWeight: FontWeight.bold),
              ),

              const SizedBox(height: 10),

              SegmentedButton<RoomPreference>(
                segments: const [
                  ButtonSegment(
                    value: RoomPreference.single,
                    label: Text('Single'),
                    icon: Icon(Icons.single_bed),
                  ),
                  ButtonSegment(
                    value: RoomPreference.double,
                    label: Text('Double'),
                    icon: Icon(Icons.king_bed),
                  ),
                  ButtonSegment(
                    value: RoomPreference.family,
                    label: Text('Family'),
                    icon: Icon(Icons.family_restroom),
                  ),
                ],
                selected: {_room},
                onSelectionChanged: (selection) {
                  setState(() {
                    _room = selection.first;
                  });
                },
              ),

              const SizedBox(height: 16),

              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('Include breakfast'),
                subtitle: const Text('Add breakfast to your stay'),
                value: _breakfast,
                activeThumbColor: gold,
                onChanged: (value) {
                  setState(() {
                    _breakfast = value;
                  });
                },
              ),

              const SizedBox(height: 8),

              CheckboxListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('I accept the hotel policy'),
                controlAffinity: ListTileControlAffinity.leading,
                value: _accepted,
                onChanged: (value) {
                  setState(() {
                    _accepted = value ?? false;
                    _policyError = null;
                  });
                },
              ),

              if (_policyError != null)
                Padding(
                  padding: const EdgeInsets.only(left: 12),
                  child: Text(_policyError!, style: errorStyle),
                ),

              const SizedBox(height: 20),

              SizedBox(
                height: 54,
                child: FilledButton.icon(
                  style: FilledButton.styleFrom(
                    backgroundColor: navy,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  onPressed: _submit,
                  icon: const Icon(Icons.hotel),
                  label: const Text(
                    'RESERVE NOW',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      letterSpacing: 1,
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 12),

              // VIEW HOTEL LOCATION
              OutlinedButton.icon(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute<void>(builder: (_) => const MapPage()),
                  );
                },
                icon: const Icon(Icons.location_on),
                label: const Text('VIEW HOTEL LOCATION'),
                style: OutlinedButton.styleFrom(
                  foregroundColor: navy,
                  side: const BorderSide(color: navy),
                  minimumSize: const Size(double.infinity, 50),
                ),
              ),

              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }
}
