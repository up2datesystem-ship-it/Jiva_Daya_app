import 'package:dart_frog/dart_frog.dart';

import 'ledger.dart';
import 'store.dart';

class Caller {
  const Caller(this.role);

  final String role;

  bool get isAdmin => role == 'admin';
}

Future<Response> guard(Future<Response> Function() action) async {
  try {
    return await action();
  } on ApiException catch (error) {
    return Response.json(statusCode: error.status, body: {'message': error.message});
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
