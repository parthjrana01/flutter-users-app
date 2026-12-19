import 'package:equatable/equatable.dart';

class Geo extends Equatable {
  const Geo({required this.lat, required this.lng});

  factory Geo.fromJson(Map<String, dynamic> json) =>
      Geo(lat: json['lat'] as String? ?? '', lng: json['lng'] as String? ?? '');

  final String lat;
  final String lng;

  Map<String, dynamic> toJson() => {'lat': lat, 'lng': lng};

  @override
  List<Object?> get props => [lat, lng];
}
