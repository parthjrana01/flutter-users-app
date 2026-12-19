import 'package:equatable/equatable.dart';

import 'address.dart';
import 'company.dart';

class User extends Equatable {
  const User({
    required this.id,
    required this.name,
    required this.username,
    required this.email,
    required this.phone,
    required this.website,
    this.address,
    this.company,
  });

  /// Required fields (`id`, `name`) throw if missing or of the wrong type so
  /// that malformed payloads surface as a parsing failure instead of silently
  /// producing broken users. Optional fields fall back to sensible defaults.
  factory User.fromJson(Map<String, dynamic> json) => User(
    id: json['id'] as int,
    name: json['name'] as String,
    username: json['username'] as String? ?? '',
    email: json['email'] as String? ?? '',
    phone: json['phone'] as String? ?? '',
    website: json['website'] as String? ?? '',
    address: json['address'] is Map<String, dynamic>
        ? Address.fromJson(json['address'] as Map<String, dynamic>)
        : null,
    company: json['company'] is Map<String, dynamic>
        ? Company.fromJson(json['company'] as Map<String, dynamic>)
        : null,
  );

  final int id;
  final String name;
  final String username;
  final String email;
  final String phone;
  final String website;
  final Address? address;
  final Company? company;

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'username': username,
    'email': email,
    'phone': phone,
    'website': website,
    'address': address?.toJson(),
    'company': company?.toJson(),
  };

  @override
  List<Object?> get props => [
    id,
    name,
    username,
    email,
    phone,
    website,
    address,
    company,
  ];
}
