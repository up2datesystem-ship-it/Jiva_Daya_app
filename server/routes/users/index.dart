import 'package:dart_frog/dart_frog.dart';

import 'package:jeevadaya_server/http.dart';

Future<Response> onRequest(RequestContext context) {
  return guard(() async {
    requireAdmin(context);
    final db = await store();
    if (context.request.method == HttpMethod.get) {
      final users = await db.listUsers();
      return Response.json(body: users);
    }
    if (context.request.method == HttpMethod.post) {
      final body = await readBody(context);
      final created = await db.createUser(
        email: body['email'] as String? ?? '',
        name: body['name'] as String? ?? '',
        role: body['role'] as String? ?? 'coordinator',
        pin: body['pin'] as String? ?? '',
      );
      return Response.json(statusCode: 201, body: created);
    }
    return Response.json(statusCode: 405, body: {'message': 'Use GET or POST.'});
  });
}
