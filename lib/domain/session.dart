import '../core/constants/enums.dart';

class Session {
  const Session({
    required this.role,
    required this.name,
    this.email = '',
  });

  final UserRole role;
  final String name;
  final String email;
}
