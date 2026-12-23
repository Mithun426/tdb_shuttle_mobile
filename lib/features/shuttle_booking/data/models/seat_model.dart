import 'package:tdb_shuttle_mobile/features/shuttle_booking/domain/entities/seat.dart';

class SeatModel extends Seat {
  const SeatModel({
    required super.id,
    required super.seatNumber,
    required super.row,
    required super.column,
    required super.status,
    required super.type,
  });

  factory SeatModel.fromJson(Map<String, dynamic> json) {
    return SeatModel(
      id: json['id'] as String,
      seatNumber: json['seatNumber'] as String,
      row: json['row'] as int,
      column: json['column'] as int,
      status: SeatStatus.values.byName(json['status'] as String),
      type: SeatType.values.byName(json['type'] as String),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'seatNumber': seatNumber,
      'row': row,
      'column': column,
      'status': status.name,
      'type': type.name,
    };
  }

  @override
  SeatModel copyWith({
    String? id,
    String? seatNumber,
    int? row,
    int? column,
    SeatStatus? status,
    SeatType? type,
  }) {
    return SeatModel(
      id: id ?? this.id,
      seatNumber: seatNumber ?? this.seatNumber,
      row: row ?? this.row,
      column: column ?? this.column,
      status: status ?? this.status,
      type: type ?? this.type,
    );
  }
}
