import 'package:dart_frog/dart_frog.dart';

import 'package:jeevadaya_server/http.dart';

Future<Response> onRequest(RequestContext context, String id) {
  return guard(() async {
    requireAdmin(context);
    if (context.request.method != HttpMethod.patch &&
        context.request.method != HttpMethod.put) {
      return Response.json(statusCode: 405, body: {'message': 'Use PATCH.'});
    }
    final body = await readBody(context);
    final db = await store();
    final updated = await db.updateUser(
      id: id,
      name: body['name'] as String?,
      role: body['role'] as String?,
      isActive: body['isActive'] as bool?,
      pin: body['pin'] as String?,
    );
    return Response.json(body: updated);
  });
}
