import 'package:flutter/material.dart';

import '../data/booking_store.dart';
import '../theme/app_theme.dart';
import '../widgets/custom_button.dart';
import 'explore_rooms_screen.dart';

class MyBookingsScreen extends StatefulWidget {
  const MyBookingsScreen({super.key});

  @override
  State<MyBookingsScreen> createState() => _MyBookingsScreenState();
}

class _MyBookingsScreenState extends State<MyBookingsScreen> {
  final _conciergeFormKey = GlobalKey<FormState>();
  final _requestController = TextEditingController();

  @override
  void dispose() {
    _requestController.dispose();
    super.dispose();
  }

  String _dateLabel(DateTime date) =>
      '${date.year.toString().padLeft(4, '0')}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';

  String _formatAmount(int amount) =>
      'PKR ${amount.toString().replaceAllMapped(RegExp(r'(?<=\d)(?=(\d{3})+$)'), (_) => ',')}';

  void _cancelBooking(BookingRecord record) {
    setState(() => BookingStore.cancelBooking(record.bookingId));
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Booking cancelled')),
    );
  }

  void _sendConciergeRequest() {
    if (!_conciergeFormKey.currentState!.validate()) return;
    BookingStore.addConciergeRequest(_requestController.text);
    _requestController.clear();
    setState(() {});
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Concierge request sent')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final bookings = List<BookingRecord>.of(BookingStore.bookings);
    final requests = List<String>.of(BookingStore.conciergeRequests);
    return Scaffold(
      appBar: AppBar(
        title: const Text('My Bookings & Concierge'),
        leading: IconButton(
          tooltip: 'Back',
          icon: const Icon(Icons.arrow_back_rounded),
          onPressed: () => Navigator.maybePop(context),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 900),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text('Confirmed Reservations',
                      style: Theme.of(context).textTheme.titleLarge),
                  const SizedBox(height: 12),
                  if (bookings.isEmpty)
                    _emptyReservationsCard()
                  else
                    for (final booking in bookings) ...[
                      _bookingCard(booking),
                      const SizedBox(height: 12),
                    ],
                  const SizedBox(height: 24),
                  Text('AI Concierge',
                      style: Theme.of(context).textTheme.titleLarge),
                  const SizedBox(height: 12),
                  _conciergeCard(requests),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _emptyReservationsCard() {
    return Card(
      color: Colors.white,
      elevation: 0,
      shape: RoundedRectangleBorder(
        side: const BorderSide(color: AppTheme.border),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            const Icon(Icons.event_busy_rounded,
                size: 52, color: AppTheme.blue),
            const SizedBox(height: 12),
            Text('No Reservations Yet',
                style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 8),
            const Text(
              'Explore our rooms and confirm your stay to see bookings here.',
              textAlign: TextAlign.center,
              style: TextStyle(color: AppTheme.muted),
            ),
            const SizedBox(height: 18),
            CustomButton(
              text: 'Explore Rooms',
              onPressed: () => Navigator.pushReplacement(
                context,
                MaterialPageRoute(builder: (_) => const ExploreRoomsScreen()),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _bookingCard(BookingRecord booking) {
    return Card(
      color: Colors.white,
      elevation: 0,
      shape: RoundedRectangleBorder(
        side: const BorderSide(color: AppTheme.border),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Text(booking.room.name,
                      style: Theme.of(context).textTheme.titleLarge),
                ),
                TextButton(
                  onPressed: () => _cancelBooking(booking),
                  child: const Text('Cancel Booking'),
                ),
              ],
            ),
            const SizedBox(height: 4),
            _detailLine('Booking ID', booking.bookingId),
            _detailLine('Guest', booking.guestName),
            _detailLine('Phone', booking.phone),
            _detailLine('Check-in', _dateLabel(booking.checkInDate)),
            _detailLine('Nights', '${booking.nights}'),
            _detailLine('Total', _formatAmount(booking.totalAmount)),
            if (booking.conciergeNote.trim().isNotEmpty)
              _detailLine('Concierge note', booking.conciergeNote),
          ],
        ),
      ),
    );
  }

  Widget _detailLine(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 130,
            child: Text(label,
                style: const TextStyle(
                    color: AppTheme.muted, fontWeight: FontWeight.w600)),
          ),
          Expanded(child: Text(value)),
        ],
      ),
    );
  }

  Widget _conciergeCard(List<String> requests) {
    return Card(
      color: Colors.white,
      elevation: 0,
      shape: RoundedRectangleBorder(
        side: const BorderSide(color: AppTheme.border),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Form(
              key: _conciergeFormKey,
              child: Column(
                children: [
                  TextFormField(
                    controller: _requestController,
                    minLines: 3,
                    maxLines: 5,
                    decoration: const InputDecoration(
                      labelText:
                          'Ask StayMate Concierge, e.g., airport pickup or late check-out...',
                      alignLabelWithHint: true,
                      prefixIcon: Icon(Icons.room_service_outlined),
                    ),
                    validator: (value) => value == null || value.trim().isEmpty
                        ? 'Please enter a concierge request.'
                        : null,
                  ),
                  const SizedBox(height: 16),
                  CustomButton(
                    text: 'Send Concierge Request',
                    onPressed: _sendConciergeRequest,
                  ),
                ],
              ),
            ),
            if (requests.isNotEmpty) ...[
              const SizedBox(height: 22),
              Text('Submitted Requests',
                  style: Theme.of(context).textTheme.titleMedium),
              const SizedBox(height: 8),
              for (final request in requests)
                Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Icon(Icons.check_circle_outline,
                          size: 20, color: AppTheme.blue),
                      const SizedBox(width: 8),
                      Expanded(child: Text(request)),
                    ],
                  ),
                ),
            ],
          ],
        ),
      ),
    );
  }
}
