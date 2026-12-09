import 'package:dart_frog/dart_frog.dart';

import 'package:jeevadaya_server/http.dart';

Future<Response> onRequest(RequestContext context) {
  return guard(() async {
    final db = await store();
    if (context.request.method == HttpMethod.get) {
      final rows = await db.run((ledger) => ledger.payments.map((row) => row.toJson()).toList());
      return Response.json(body: rows);
    }
    if (context.request.method == HttpMethod.post) {
      final body = await readBody(context);
      final payment = await db.run((ledger) {
        return ledger
            .settle(
              issuanceId: body['issuanceId'] as String? ?? '',
              coordinatorName: body['coordinatorName'] as String? ?? '',
              returnedQty: _qty(body['returnedQty']),
              amountPaid: (body['amountPaid'] as num?)?.toDouble() ?? 0,
              paymentMode: body['paymentMode'] as String? ?? 'cash',
              transactionRef: body['transactionRef'] as String?,
            )
            .toJson();
      });
      return Response.json(statusCode: 201, body: payment);
    }
    return Response.json(statusCode: 405, body: {'message': 'Use GET or POST.'});
  });
}

Map<String, int> _qty(Object? raw) {
  if (raw is! Map) return {};
  return {
    for (final entry in raw.entries) entry.key.toString(): (entry.value as num).toInt(),
  };
}
