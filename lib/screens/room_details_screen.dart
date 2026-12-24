import 'package:flutter/material.dart';

import '../data/booking_store.dart';
import '../services/booking_service.dart';
import '../theme/app_theme.dart';
import '../widgets/custom_button.dart';

class RoomDetailsScreen extends StatefulWidget {
  const RoomDetailsScreen({super.key, required this.room});

  final RoomModel room;

  @override
  State<RoomDetailsScreen> createState() => _RoomDetailsScreenState();
}

class _RoomDetailsScreenState extends State<RoomDetailsScreen> {
  final _formKey = GlobalKey<FormState>();
  final _guestNameController = TextEditingController();
  final _phoneController = TextEditingController();
  final _conciergeController = TextEditingController();
  late DateTime _checkInDate;
  int _nights = 1;
  bool _isSubmitting = false;

  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    _checkInDate = DateTime(now.year, now.month, now.day + 1);
  }

  @override
  void dispose() {
    _guestNameController.dispose();
    _phoneController.dispose();
    _conciergeController.dispose();
    super.dispose();
  }

  String _dateLabel(DateTime date) =>
      '${date.year.toString().padLeft(4, '0')}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';

  String _formatAmount(int amount) =>
      'PKR ${amount.toString().replaceAllMapped(RegExp(r'(?<=\d)(?=(\d{3})+$)'), (_) => ',')}';

  Future<void> _selectCheckInDate() async {
    final today = DateUtils.dateOnly(DateTime.now());
    final selected = await showDatePicker(
      context: context,
      initialDate: _checkInDate,
      firstDate: today,
      lastDate: DateTime(today.year + 2),
    );
    if (selected != null && mounted) {
      setState(() => _checkInDate = selected);
    }
  }

  Future<void> _confirmBooking() async {
    if (!_formKey.currentState!.validate()) return;
    if (_isSubmitting) return;

    setState(() => _isSubmitting = true);
    final note = _conciergeController.text.trim();
    try {
      final result = await BookingService.createBooking(
        roomName: widget.room.name,
        guestName: _guestNameController.text.trim(),
        phone: _phoneController.text.trim(),
        checkInDate: _dateLabel(_checkInDate),
        nights: _nights,
        totalAmount: widget.room.pricePerNight * _nights,
        specialRequest: note,
      );
      if (!mounted) return;

      BookingStore.addBooking(BookingRecord(
        bookingId: result.bookingId,
        room: widget.room,
        guestName: _guestNameController.text.trim(),
        phone: _phoneController.text.trim(),
        checkInDate: _checkInDate,
        nights: _nights,
        totalAmount: widget.room.pricePerNight * _nights,
        conciergeNote: note,
      ));
      if (note.isNotEmpty) BookingStore.addConciergeRequest(note);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Booking confirmed: ${result.bookingId}')),
      );
      Navigator.pushNamed(context, '/my-bookings');
    } catch (error) {
      if (!mounted) return;
      final message = error.toString().replaceFirst('Exception: ', '');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(message),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final room = widget.room;
    return Scaffold(
      appBar: AppBar(title: Text(room.name)),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 900),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _buildRoomSummary(room),
                  const SizedBox(height: 20),
                  _buildBookingForm(),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildRoomSummary(RoomModel room) {
    return Card(
      color: Colors.white,
      elevation: 0,
      shape: RoundedRectangleBorder(
        side: const BorderSide(color: AppTheme.border),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Padding(
        padding: const EdgeInsets.all(22),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Container(
                width: 64,
                height: 64,
                decoration: BoxDecoration(
                  color: AppTheme.paleBlue,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Icon(room.icon, size: 34, color: AppTheme.navy),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(room.name, style: Theme.of(context).textTheme.titleLarge),
                    const SizedBox(height: 4),
                    Text(room.location),
                    const SizedBox(height: 8),
                    Text(room.priceLabel,
                        style: const TextStyle(
                          color: AppTheme.blue,
                          fontWeight: FontWeight.bold,
                          fontSize: 17,
                        )),
                  ],
                ),
              ),
            ]),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: AppTheme.paleBlue,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(room.availability,
                  style: const TextStyle(
                      color: AppTheme.navy, fontWeight: FontWeight.w600)),
            ),
            const SizedBox(height: 14),
            Text(room.description, style: Theme.of(context).textTheme.bodyLarge),
            const SizedBox(height: 12),
            Text('Amenities', style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 4),
            Text(room.amenities),
          ],
        ),
      ),
    );
  }

  Widget _buildBookingForm() {
    return Card(
      color: Colors.white,
      elevation: 0,
      shape: RoundedRectangleBorder(
        side: const BorderSide(color: AppTheme.border),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Padding(
        padding: const EdgeInsets.all(22),
        child: Form(
          key: _formKey,
          autovalidateMode: AutovalidateMode.onUserInteraction,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Booking details', style: Theme.of(context).textTheme.titleLarge),
              const SizedBox(height: 18),
              TextFormField(
                controller: _guestNameController,
                textCapitalization: TextCapitalization.words,
                decoration: const InputDecoration(
                  labelText: 'Guest Full Name',
                  prefixIcon: Icon(Icons.person_outline),
                ),
                validator: (value) => value == null || value.trim().isEmpty
                    ? 'Please enter the guest name.'
                    : null,
              ),
              const SizedBox(height: 14),
              TextFormField(
                controller: _phoneController,
                keyboardType: TextInputType.phone,
                decoration: const InputDecoration(
                  labelText: 'Phone Number',
                  prefixIcon: Icon(Icons.phone_outlined),
                ),
                validator: (value) {
                  final digits = (value ?? '').replaceAll(RegExp(r'\D'), '');
                  return digits.length < 10
                      ? 'Enter a phone number with at least 10 digits.'
                      : null;
                },
              ),
              const SizedBox(height: 14),
              InkWell(
                onTap: _selectCheckInDate,
                borderRadius: BorderRadius.circular(10),
                child: InputDecorator(
                  decoration: const InputDecoration(
                    labelText: 'Check-in Date',
                    prefixIcon: Icon(Icons.calendar_today_outlined),
                  ),
                  child: Text(_dateLabel(_checkInDate)),
                ),
              ),
              const SizedBox(height: 14),
              Row(
                children: [
                  const Expanded(
                    child: Text('Number of nights',
                        style: TextStyle(
                            color: AppTheme.ink, fontWeight: FontWeight.w600)),
                  ),
                  IconButton(
                    tooltip: 'Remove a night',
                    onPressed: _nights > 1
                        ? () => setState(() => _nights--)
                        : null,
                    icon: const Icon(Icons.remove_circle_outline),
                  ),
                  Text('$_nights', style: Theme.of(context).textTheme.titleMedium),
                  IconButton(
                    tooltip: 'Add a night',
                    onPressed: _nights < 14
                        ? () => setState(() => _nights++)
                        : null,
                    icon: const Icon(Icons.add_circle_outline),
                  ),
                ],
              ),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppTheme.paleBlue,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Row(
                  children: [
                    const Expanded(child: Text('Total Amount')),
                    Text(
                      _formatAmount(widget.room.pricePerNight * _nights),
                      style: const TextStyle(
                          color: AppTheme.navy,
                          fontSize: 18,
                          fontWeight: FontWeight.bold),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),
              TextFormField(
                controller: _conciergeController,
                maxLines: 3,
                decoration: const InputDecoration(
                  labelText: 'Concierge / Special Request (Optional)',
                  alignLabelWithHint: true,
                  prefixIcon: Icon(Icons.room_service_outlined),
                ),
              ),
              const SizedBox(height: 20),
              CustomButton(
                text: 'Confirm Booking',
                onPressed: _isSubmitting ? null : _confirmBooking,
                isLoading: _isSubmitting,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
