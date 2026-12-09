import 'package:dart_frog/dart_frog.dart';

import 'package:jeevadaya_server/http.dart';

Future<Response> onRequest(RequestContext context, String id) {
  return guard(() async {
    if (context.request.method != HttpMethod.patch && context.request.method != HttpMethod.put) {
      return Response.json(statusCode: 405, body: {'message': 'Use PATCH.'});
    }
    final body = await readBody(context);
    final db = await store();
    await db.run((ledger) {
      ledger.updateDevotee(
        id: id,
        fullName: body['fullName'] as String? ?? '',
        phoneNumber: body['phoneNumber'] as String? ?? '',
        groupOrCounselor: body['groupOrCounselor'] as String?,
      );
    });
    return Response.json(body: {'ok': true});
  });
}
