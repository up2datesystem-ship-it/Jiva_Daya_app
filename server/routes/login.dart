import 'dart:io';

import 'package:dart_frog/dart_frog.dart';

import 'package:jeevadaya_server/http.dart';
import 'package:jeevadaya_server/ledger.dart';

// shortcut: failed-PIN counter is per process; move to Postgres if the server runs more than one instance.
final _failures = <String, List<DateTime>>{};
const _maxFailures = 5;
const _window = Duration(minutes: 10);

Future<Response> onRequest(RequestContext context) {
  return guard(() async {
    if (context.request.method != HttpMethod.post) {
      return Response.json(statusCode: 405, body: {'message': 'Use POST.'});
    }
    final body = await readBody(context);
    final email = (body['email'] as String? ?? '').trim().toLowerCase();
    final pin = body['pin'] as String? ?? '';
    final key = email.isNotEmpty ? email : (body['role'] as String? ?? '');

    final now = DateTime.now();
    final recent = (_failures[key] ?? [])..removeWhere((t) => now.difference(t) > _window);
    if (recent.length >= _maxFailures) {
      throw ApiException(429, 'Too many wrong PINs. Try again in a few minutes.');
    }

    final db = await store();
    if (email.isNotEmpty) {
      final Map<String, Object?> user;
      try {
        user = await db.authenticateEmail(email: email, pin: pin);
      } on ApiException catch (error) {
        if (error.status == 401) _failures[key] = [...recent, now];
        rethrow;
      }
      _failures.remove(key);
      final userRole = user['role'] as String;
      final userName = user['name'] as String;
      final userEmail = user['email'] as String;
      final token = await db.createSession(userRole, userName, userEmail);
      return Response.json(
        body: {'role': userRole, 'name': userName, 'email': userEmail, 'token': token},
      );
    }

    // Legacy role+PIN fallback (disabled unless ALLOW_LEGACY_ROLE_LOGIN=true)
    if (Platform.environment['ALLOW_LEGACY_ROLE_LOGIN'] != 'true') {
      throw ApiException(400, 'Email address and PIN are required.');
    }
    final role = body['role'] as String? ?? '';
    final String name;
    try {
      name = checkPin(
        role: role,
        pin: pin,
        pins: {
          'admin': Platform.environment['ADMIN_PIN'],
          'coordinator': Platform.environment['COORDINATOR_PIN'],
        },
      );
    } on ApiException catch (error) {
      if (error.status == 401) _failures[key] = [...recent, now];
      rethrow;
    }
    _failures.remove(key);
    final token = await db.createSession(role, name, '');
    return Response.json(body: {'role': role, 'name': name, 'email': '', 'token': token});
  });
}
