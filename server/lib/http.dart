import 'package:dart_frog/dart_frog.dart';

import 'ledger.dart';
import 'store.dart';

class Caller {
  const Caller(this.role, this.name, this.email);

  final String role;
  final String name;
  final String email;

  bool get isAdmin => role == 'admin';
}

Future<Response> guard(Future<Response> Function() action) async {
  try {
    return await action();
  } on ApiException catch (error) {
    return Response.json(statusCode: error.status, body: {'message': error.message});
  } on TypeError {
    // A field was missing or had the wrong type (e.g. `as int` on null).
    return Response.json(statusCode: 400, body: {'message': 'Invalid request fields.'});
  } on FormatException {
    return Response.json(statusCode: 400, body: {'message': 'Invalid JSON.'});
  }
}

void requireAdmin(RequestContext context) {
  if (!context.read<Caller>().isAdmin) {
    throw ApiException(403, 'Admin only.');
  }
}

Future<Map<String, dynamic>> readBody(RequestContext context) async {
  final body = await context.request.json();
  if (body is Map<String, dynamic>) return body;
  if (body is Map) return Map<String, dynamic>.from(body);
  throw ApiException(400, 'Expected a JSON object.');
}

Future<PostgresStore> store() => PostgresStore.open();

Map<String, int> readQty(Object? raw) {
  if (raw is! Map) return {};
  return {
    for (final entry in raw.entries) entry.key.toString(): (entry.value as num).toInt(),
  };
}
