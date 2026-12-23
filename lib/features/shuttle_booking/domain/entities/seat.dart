import 'package:equatable/equatable.dart';

enum SeatStatus { available, booked }

enum SeatType { window, aisle }

class Seat extends Equatable {
  const Seat({
    required this.id,
    required this.seatNumber,
    required this.row,
    required this.column,
    required this.status,
    required this.type,
  });

  final String id;
  final String seatNumber;
  final int row;
  final int column;
  final SeatStatus status;
  final SeatType type;

  bool get isAvailable => status == SeatStatus.available;

  Seat copyWith({
    String? id,
    String? seatNumber,
    int? row,
    int? column,
    SeatStatus? status,
    SeatType? type,
  }) {
    return Seat(
      id: id ?? this.id,
      seatNumber: seatNumber ?? this.seatNumber,
      row: row ?? this.row,
      column: column ?? this.column,
      status: status ?? this.status,
      type: type ?? this.type,
    );
  }

  @override
  List<Object?> get props => [id, seatNumber, row, column, status, type];
}
