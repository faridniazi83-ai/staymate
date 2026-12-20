import 'package:flutter/material.dart';

import '../data/booking_store.dart';
import '../theme/app_theme.dart';
import '../widgets/room_card.dart';
import 'my_bookings_screen.dart';
import 'room_details_screen.dart';
import 'welcome_screen.dart';

class ExploreRoomsScreen extends StatefulWidget {
  const ExploreRoomsScreen({super.key});

  @override
  State<ExploreRoomsScreen> createState() => _ExploreRoomsScreenState();
}

class _ExploreRoomsScreenState extends State<ExploreRoomsScreen> {
  static const List<String> _categories = ['All', 'Suite', 'Deluxe', 'Standard'];

  String _query = '';
  String _category = 'All';

  List<RoomModel> get _visibleRooms {
    final query = _query.trim().toLowerCase();
    final selectedCategory = _category.toLowerCase();
    return BookingStore.sampleRooms.where((room) {
      final matchesCategory =
          selectedCategory == 'all' || room.category.toLowerCase() == selectedCategory;
      final matchesQuery = query.isEmpty ||
          room.name.toLowerCase().contains(query) ||
          room.amenities.toLowerCase().contains(query) ||
          room.location.toLowerCase().contains(query);
      return matchesCategory && matchesQuery;
    }).toList();
  }

  void _returnToWelcome() {
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (_) => const WelcomeScreen()),
    );
  }

  bool _isSelected(String category) =>
      category.toLowerCase() == _category.toLowerCase();

  Widget _categoryChip(String category) {
    final selected = _isSelected(category);
    return ChoiceChip(
      label: Text(category),
      selected: selected,
      labelStyle: TextStyle(
        color: selected ? Colors.white : AppTheme.navy,
        fontWeight: FontWeight.w600,
      ),
      selectedColor: AppTheme.navy,
      backgroundColor: Colors.white,
      side: BorderSide(color: selected ? AppTheme.navy : AppTheme.border),
      materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
      onSelected: (_) => setState(() => _category = category),
    );
  }

  @override
  Widget build(BuildContext context) {
    final rooms = _visibleRooms;
    return Scaffold(
      backgroundColor: AppTheme.background,
      appBar: AppBar(
        title: const Text('Explore Rooms'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded),
          tooltip: 'Back to Welcome',
          onPressed: _returnToWelcome,
        ),
        actions: [
          IconButton(
            tooltip: 'My Bookings',
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const MyBookingsScreen()),
            ),
            icon: const Icon(Icons.receipt_long_rounded),
          ),
          IconButton(
            tooltip: 'Log out',
            onPressed: _returnToWelcome,
            icon: const Icon(Icons.logout_rounded),
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
            child: TextField(
              onChanged: (value) => setState(() => _query = value),
              decoration: const InputDecoration(
                hintText: 'Search rooms or amenities...',
                prefixIcon: Icon(Icons.search),
              ),
            ),
          ),
          SizedBox(
            height: 56,
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Row(
                children: [
                  for (var i = 0; i < _categories.length; i++) ...[
                    _categoryChip(_categories[i]),
                    if (i != _categories.length - 1) const SizedBox(width: 8),
                  ],
                ],
              ),
            ),
          ),
          Expanded(
            child: rooms.isEmpty
                ? const Center(
                    child: Padding(
                      padding: EdgeInsets.all(24),
                      child: Text(
                        'No matching rooms found. Try clearing your search or switching category.',
                        textAlign: TextAlign.center,
                        style: TextStyle(color: AppTheme.muted, fontSize: 15),
                      ),
                    ),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
                    itemCount: rooms.length,
                    itemBuilder: (context, index) {
                      final room = rooms[index];
                      return Padding(
                        padding: EdgeInsets.only(
                          bottom: index == rooms.length - 1 ? 0 : 12,
                        ),
                        child: InkWell(
                          borderRadius: BorderRadius.circular(12),
                          onTap: () => Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => RoomDetailsScreen(room: room),
                            ),
                          ),
                          child: RoomCard(
                            roomName: room.name,
                            pricePerNight: room.priceLabel,
                            amenities: room.amenities,
                            availability: room.availability,
                            roomIcon: room.icon,
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}
