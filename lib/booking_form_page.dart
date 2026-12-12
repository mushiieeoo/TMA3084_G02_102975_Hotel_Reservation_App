import 'package:flutter/material.dart';

import 'room_list_page.dart';
import 'room_type.dart';
import 'services/auth_service.dart';
import 'services/hotel_repository.dart';
import 'validators.dart';

class BookingFormPage extends StatefulWidget {
  const BookingFormPage({
    super.key,
    required this.repository,
    required this.user,
    this.actions = const [],
  });

  final HotelRepository repository;
  final AppUser user;
  final List<Widget> actions;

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
  String? _hotelId;
  List<Hotel> _hotels = const [];
  bool _saving = false;
  late final Stream<List<Hotel>> _hotelStream;

  @override
  void initState() {
    super.initState();
    _hotelStream = widget.repository.watchHotels();
    // Fill the hotels collection the first time the app runs.
    widget.repository.seedIfEmpty().ignore();
  }

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final today = DateUtils.dateOnly(DateTime.now());
    final picked = await showDatePicker(
      context: context,
      initialDate: _checkIn ?? today,
      firstDate: today,
      lastDate: today.add(const Duration(days: 365)),
    );
    if (!mounted || picked == null) return;
    setState(() {
      _checkIn = picked;
      _dateError = null;
    });
  }

  Future<void> _submit() async {
    final formIsValid = _formKey.currentState!.validate();
    final dateError = validateCheckIn(_checkIn);
    final policyError = validateAgreement(_accepted);
    setState(() {
      _dateError = dateError;
      _policyError = policyError;
    });
    if (!formIsValid || dateError != null || policyError != null) return;

    final guest = _nameController.text.trim();
    final hotel = _hotels.firstWhere((h) => h.id == _hotelId);
    setState(() => _saving = true);
    try {
      await widget.repository.addReservation(
        Reservation(
          userId: widget.user.uid,
          userEmail: widget.user.email ?? '',
          hotelId: hotel.id,
          hotelName: hotel.name,
          guestName: guest,
          phone: _phoneController.text.trim(),
          checkIn: _checkIn!,
          guests: _guests.round(),
          room: _room.name,
          breakfast: _breakfast,
        ),
      );
    } catch (_) {
      if (!mounted) return;
      setState(() => _saving = false);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Could not save the booking. Try again.'),
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }
    if (!mounted) return;
    setState(() => _saving = false);

    final checkInText = MaterialLocalizations.of(context)
        .formatShortDate(_checkIn!);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Booking saved for $guest at ${hotel.name}'),
        behavior: SnackBarBehavior.floating,
      ),
    );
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

  @override
  Widget build(BuildContext context) {
    final errorStyle = TextStyle(
      color: Theme.of(context).colorScheme.error,
      fontSize: 12,
    );
    final checkIn = _checkIn;
    final dateError = _dateError;
    final policyError = _policyError;

    return Scaffold(
      appBar: AppBar(title: const Text('Book a Room'), actions: widget.actions),
      body: Form(
        key: _formKey,
        autovalidateMode: AutovalidateMode.onUserInteraction,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Card(
                color: Theme.of(context).colorScheme.primaryContainer,
                child: ListTile(
                  leading: const Icon(Icons.hotel, size: 40),
                  title: const Text('Welcome to Kebaya Hotel'),
                  subtitle: Text(
                    'Signed in as ${widget.user.email ?? 'guest'}\n'
                    'Fill in your details to reserve a room',
                  ),
                ),
              ),
              const SizedBox(height: 16),
              StreamBuilder<List<Hotel>>(
                stream: _hotelStream,
                builder: (context, snapshot) {
                  if (snapshot.hasError) {
                    return Text(
                      'Could not load hotels. Check your connection.',
                      style: errorStyle,
                    );
                  }
                  _hotels = snapshot.data ?? const [];
                  return DropdownButtonFormField<String>(
                    initialValue: _hotelId,
                    isExpanded: true,
                    decoration: InputDecoration(
                      labelText: 'Hotel',
                      prefixIcon: const Icon(Icons.apartment),
                      filled: true,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                    ),
                    hint: Text(
                      snapshot.hasData ? 'Select a hotel' : 'Loading hotels...',
                    ),
                    items: [
                      for (final hotel in _hotels)
                        DropdownMenuItem(
                          value: hotel.id,
                          child: Text(hotel.name),
                        ),
                    ],
                    onChanged: (value) => setState(() => _hotelId = value),
                    validator: validateHotel,
                  );
                },
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _nameController,
                decoration: InputDecoration(
                  labelText: 'Guest name',
                  prefixIcon: const Icon(Icons.person),
                  filled: true,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
                validator: validateName,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _phoneController,
                keyboardType: TextInputType.phone,
                decoration: InputDecoration(
                  labelText: 'Phone number',
                  prefixIcon: const Icon(Icons.phone),
                  filled: true,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
                validator: validatePhone,
              ),
              const SizedBox(height: 16),
              OutlinedButton.icon(
                onPressed: _pickDate,
                icon: const Icon(Icons.calendar_month),
                label: Text(
                  checkIn == null
                      ? 'Choose check-in date'
                      : MaterialLocalizations.of(context)
                            .formatShortDate(checkIn),
                ),
              ),
              if (dateError != null)
                Padding(
                  padding: const EdgeInsets.only(top: 6, left: 12),
                  child: Text(dateError, style: errorStyle),
                ),
              const SizedBox(height: 16),
              AnimatedSwitcher(
                duration: const Duration(milliseconds: 300),
                transitionBuilder: (child, animation) =>
                    ScaleTransition(scale: animation, child: child),
                child: Text(
                  'Guests: ${_guests.round()}',
                  key: ValueKey(_guests.round()),
                  style: Theme.of(context).textTheme.titleMedium,
                ),
              ),
              Slider(
                value: _guests,
                min: 1,
                max: 6,
                divisions: 5,
                label: '${_guests.round()}',
                onChanged: (value) => setState(() => _guests = value),
              ),
              SegmentedButton<RoomPreference>(
                segments: const [
                  ButtonSegment(
                    value: RoomPreference.single,
                    label: Text('Single'),
                  ),
                  ButtonSegment(
                    value: RoomPreference.double,
                    label: Text('Double'),
                  ),
                  ButtonSegment(
                    value: RoomPreference.family,
                    label: Text('Family'),
                  ),
                ],
                selected: {_room},
                onSelectionChanged: (selection) =>
                    setState(() => _room = selection.first),
              ),
              SwitchListTile(
                title: const Text('Include breakfast'),
                value: _breakfast,
                onChanged: (value) => setState(() => _breakfast = value),
              ),
              CheckboxListTile(
                title: const Text('I accept the hotel policy'),
                value: _accepted,
                controlAffinity: ListTileControlAffinity.leading,
                onChanged: (bool? value) {
                  setState(() {
                    _accepted = value ?? false;
                    _policyError = null;
                  });
                },
              ),
              if (policyError != null)
                Padding(
                  padding: const EdgeInsets.only(left: 12),
                  child: Text(policyError, style: errorStyle),
                ),
              const SizedBox(height: 16),
              FilledButton(
                onPressed: _saving ? null : _submit,
                child: Text(_saving ? 'Saving...' : 'Reserve'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
