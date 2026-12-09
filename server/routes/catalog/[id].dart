import 'package:dart_frog/dart_frog.dart';

import 'package:jeevadaya_server/http.dart';

Future<Response> onRequest(RequestContext context, String id) {
  return guard(() async {
    if (context.request.method != HttpMethod.patch && context.request.method != HttpMethod.put) {
      return Response.json(statusCode: 405, body: {'message': 'Use PATCH.'});
    }
    requireAdmin(context);
    final body = await readBody(context);
    final db = await store();
    await db.run((ledger) {
      ledger.updateStockAndPrice(
        itemId: id,
        availableStock: body['availableStock'] as int,
        costPrice: (body['costPrice'] as num).toDouble(),
        sellingPrice: (body['sellingPrice'] as num).toDouble(),
      );
    });
    return Response.json(body: {'ok': true});
  });
}
