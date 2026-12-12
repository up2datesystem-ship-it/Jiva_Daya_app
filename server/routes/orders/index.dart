import 'package:dart_frog/dart_frog.dart';

import 'package:jeevadaya_server/http.dart';
import 'package:jeevadaya_server/ledger.dart';

Future<Response> onRequest(RequestContext context) {
  return guard(() async {
    final db = await store();
    if (context.request.method == HttpMethod.get) {
      final orders = await db.run((ledger) => ledger.orders.map((order) => order.toJson()).toList(), write: false);
      return Response.json(body: orders);
    }
    if (context.request.method == HttpMethod.post) {
      requireAdmin(context);
      final body = await readBody(context);
      final lines = (body['items'] as List? ?? [])
          .map((line) => OrderLine.fromJson(Map<String, Object?>.from(line as Map)))
          .toList();
      final order = await db.run(
        (ledger) => ledger
            .placeOrder(supplierName: body['supplierName'] as String? ?? '', lines: lines)
            .toJson(),
      );
      return Response.json(statusCode: 201, body: order);
    }
    return Response.json(statusCode: 405, body: {'message': 'Use GET or POST.'});
  });
}
