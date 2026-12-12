import 'package:dart_frog/dart_frog.dart';

import 'package:jeevadaya_server/http.dart';

Future<Response> onRequest(RequestContext context) {
  return guard(() async {
    if (context.request.method != HttpMethod.get) {
      return Response.json(statusCode: 405, body: {'message': 'Use GET.'});
    }
    requireAdmin(context);
    final params = context.request.uri.queryParameters;
    final from = DateTime.tryParse(params['from'] ?? '') ?? DateTime.utc(2020);
    final to = DateTime.tryParse(params['to'] ?? '') ?? DateTime.now().toUtc();
    final db = await store();
    final report = await db.run((ledger) => ledger.report(from: from, to: to), write: false);
    return Response.json(body: report);
  });
}
