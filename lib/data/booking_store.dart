import 'package:flutter/material.dart';

class RoomModel {
  const RoomModel({
    required this.id,
    required this.name,
    required this.pricePerNight,
    required this.priceLabel,
    required this.amenities,
    required this.availability,
    required this.category,
    required this.location,
    required this.description,
    required this.icon,
  });

  final String id;
  final String name;
  final int pricePerNight;
  final String priceLabel;
  final String amenities;
  final String availability;
  final String category;
  final String location;
  final String description;
  final IconData icon;
}

class BookingRecord {
  const BookingRecord({
    required this.bookingId,
    required this.room,
    required this.guestName,
    required this.phone,
    required this.checkInDate,
    required this.nights,
    required this.totalAmount,
    required this.conciergeNote,
  });

  final String bookingId;
  final RoomModel room;
  final String guestName;
  final String phone;
  final DateTime checkInDate;
  final int nights;
  final int totalAmount;
  final String conciergeNote;
}

class BookingStore {
  BookingStore._();

  static const List<RoomModel> sampleRooms = [
    RoomModel(
      id: 'executive-king-suite',
      name: 'Executive King Suite',
      pricePerNight: 35000,
      priceLabel: 'PKR 35,000 / night',
      amenities: 'King bed, lounge, breakfast, city view',
      availability: 'Available',
      category: 'Suite',
      location: 'Saddar Road, Peshawar',
      description: 'A spacious executive suite with a king bed and a relaxing lounge.',
      icon: Icons.king_bed_rounded,
    ),
    RoomModel(
      id: 'deluxe-twin-room',
      name: 'Deluxe Twin Room',
      pricePerNight: 18900,
      priceLabel: 'PKR 18,900 / night',
      amenities: 'Two beds, work desk, Wi-Fi',
      availability: '3 rooms left',
      category: 'Deluxe',
      location: 'University Road, Peshawar',
      description: 'A comfortable twin room with a dedicated workspace and Wi-Fi.',
      icon: Icons.bed_rounded,
    ),
    RoomModel(
      id: 'margalla-view-studio',
      name: 'Margalla View Studio',
      pricePerNight: 22500,
      priceLabel: 'PKR 22,500 / night',
      amenities: 'Studio kitchen, heater, Margalla Hills view',
      availability: 'Available',
      category: 'Deluxe',
      location: 'F-7 Markaz, Islamabad',
      description: 'A bright studio with a kitchenette and views of the Margalla Hills.',
      icon: Icons.landscape_rounded,
    ),
    RoomModel(
      id: 'family-garden-suite',
      name: 'Family Garden Suite',
      pricePerNight: 41500,
      priceLabel: 'PKR 41,500 / night',
      amenities: 'Two bedrooms, garden, sofa bed',
      availability: '1 suite left',
      category: 'Suite',
      location: 'Phase 5, Hayatabad, Peshawar',
      description: 'A spacious family suite with two bedrooms and a private garden.',
      icon: Icons.yard_rounded,
    ),
    RoomModel(
      id: 'standard-business-room',
      name: 'Standard Business Room',
      pricePerNight: 12500,
      priceLabel: 'PKR 12,500 / night',
      amenities: 'Queen bed, work desk, airport pickup',
      availability: 'Available',
      category: 'Standard',
      location: 'University Town, Peshawar',
      description: 'A practical room with a queen bed and essentials for business travel.',
      icon: Icons.business_center_rounded,
    ),
  ];

  static final List<BookingRecord> bookings = [];
  static final List<String> conciergeRequests = [];

  static void addBooking(BookingRecord booking) => bookings.add(booking);

  static void cancelBooking(String bookingId) {
    bookings.removeWhere((booking) => booking.bookingId == bookingId);
  }

  static void addConciergeRequest(String request) {
    final trimmedRequest = request.trim();
    if (trimmedRequest.isNotEmpty) conciergeRequests.add(trimmedRequest);
  }
}
