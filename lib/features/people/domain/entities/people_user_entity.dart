import 'package:equatable/equatable.dart';

class PeopleUser extends Equatable {
  final String id;
  final String name;
  final String status;
  final String? imageUrl;
  final bool isOnline; // ← from user_presence table (replaces mock isConnected)

  const PeopleUser({
    required this.id,
    required this.name,
    required this.status,
    this.imageUrl,
    this.isOnline = false,
  });

  PeopleUser copyWith({
    String? id,
    String? name,
    String? status,
    String? imageUrl,
    bool? isOnline,
  }) {
    return PeopleUser(
      id: id ?? this.id,
      name: name ?? this.name,
      status: status ?? this.status,
      imageUrl: imageUrl ?? this.imageUrl,
      isOnline: isOnline ?? this.isOnline,
    );
  }

  @override
  List<Object?> get props => [id, name, status, imageUrl, isOnline];
}
