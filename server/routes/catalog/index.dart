import 'package:dart_frog/dart_frog.dart';

import 'package:jeevadaya_server/http.dart';
import 'package:jeevadaya_server/ledger.dart';

Future<Response> onRequest(RequestContext context) {
  return guard(() async {
    final db = await store();
    if (context.request.method == HttpMethod.get) {
      final items = await db.run((ledger) => ledger.items.map((item) => item.toJson()).toList(), write: false);
      return Response.json(body: items);
    }
    if (context.request.method == HttpMethod.post) {
      requireAdmin(context);
      final body = await readBody(context);
      final item = await db.run(
        (ledger) => ledger.addItem(CatalogRow.fromJson(Map<String, Object?>.from(body))).toJson(),
      );
      return Response.json(statusCode: 201, body: item);
    }
    return Response.json(statusCode: 405, body: {'message': 'Use GET or POST.'});
  });
}
