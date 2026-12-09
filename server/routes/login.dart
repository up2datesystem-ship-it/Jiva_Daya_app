import 'package:dart_frog/dart_frog.dart';

import 'package:jeevadaya_server/http.dart';
import 'package:jeevadaya_server/ledger.dart';

Future<Response> onRequest(RequestContext context) {
  return guard(() async {
    if (context.request.method != HttpMethod.post) {
      return Response.json(statusCode: 405, body: {'message': 'Use POST.'});
    }
    final body = await readBody(context);
    return Response.json(
      body: login(
        role: body['role'] as String? ?? '',
        pin: body['pin'] as String? ?? '',
      ),
    );
  });
}
