import 'package:dart_frog/dart_frog.dart';

import 'package:jeevadaya_server/http.dart';

Future<Response> onRequest(RequestContext context) {
  return guard(() async {
    if (context.request.method != HttpMethod.post) {
      return Response.json(statusCode: 405, body: {'message': 'Use POST.'});
    }
    final body = await readBody(context);
    final db = await store();
    final preview = await db.run((ledger) {
      return ledger.previewSettlement(
        issuanceId: body['issuanceId'] as String? ?? '',
        returnedQty: _qty(body['returnedQty']),
        amountPaid: (body['amountPaid'] as num?)?.toDouble() ?? 0,
      );
    });
    return Response.json(body: preview);
  });
}

Map<String, int> _qty(Object? raw) {
  if (raw is! Map) return {};
  return {
    for (final entry in raw.entries) entry.key.toString(): (entry.value as num).toInt(),
  };
}
