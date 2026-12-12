import 'package:dart_frog/dart_frog.dart';

import 'package:jeevadaya_server/http.dart';

Future<Response> onRequest(RequestContext context) {
  return guard(() async {
    final db = await store();
    if (context.request.method == HttpMethod.get) {
      final devotees = await db.run(
        (ledger) => ledger.devotees.map((devotee) => devotee.toJson()).toList(), write: false,
      );
      return Response.json(body: devotees);
    }
    if (context.request.method == HttpMethod.post) {
      final body = await readBody(context);
      final devotee = await db.run(
        (ledger) => ledger
            .addDevotee(
              fullName: body['fullName'] as String? ?? '',
              phoneNumber: body['phoneNumber'] as String? ?? '',
              groupOrCounselor: body['groupOrCounselor'] as String?,
            )
            .toJson(),
      );
      return Response.json(statusCode: 201, body: devotee);
    }
    return Response.json(statusCode: 405, body: {'message': 'Use GET or POST.'});
  });
}
