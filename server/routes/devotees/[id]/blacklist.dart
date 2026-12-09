import 'package:dart_frog/dart_frog.dart';

import 'package:jeevadaya_server/http.dart';

Future<Response> onRequest(RequestContext context, String id) {
  return guard(() async {
    if (context.request.method != HttpMethod.post) {
      return Response.json(statusCode: 405, body: {'message': 'Use POST.'});
    }
    requireAdmin(context);
    final body = await readBody(context);
    final db = await store();
    await db.run((ledger) {
      ledger.setBlacklist(
        devoteeId: id,
        blacklisted: body['blacklisted'] as bool? ?? false,
        reason: body['reason'] as String?,
      );
    });
    return Response.json(body: {'ok': true});
  });
}
