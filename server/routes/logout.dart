import 'package:dart_frog/dart_frog.dart';

import 'package:jeevadaya_server/http.dart';

Future<Response> onRequest(RequestContext context) {
  return guard(() async {
    if (context.request.method != HttpMethod.post) {
      return Response.json(statusCode: 405, body: {'message': 'Use POST.'});
    }
    final header = context.request.headers['authorization'] ?? '';
    final token = header.startsWith('Bearer ') ? header.substring(7) : '';
    if (token.isNotEmpty) {
      await (await store()).deleteSession(token);
    }
    return Response.json(body: {'ok': true});
  });
}
