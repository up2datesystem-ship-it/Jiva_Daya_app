import 'package:dart_frog/dart_frog.dart';

import 'package:jeevadaya_server/http.dart';
import 'package:jeevadaya_server/ledger.dart';

Future<Response> onRequest(RequestContext context) {
  return guard(() async {
    final db = await store();
    if (context.request.method == HttpMethod.get) {
      final rows = await db.run(
        (ledger) => ledger.issuances.map((row) => row.toJson()).toList(), write: false,
      );
      return Response.json(body: rows);
    }
    if (context.request.method == HttpMethod.post) {
      final body = await readBody(context);
      final lines = (body['lines'] as List? ?? [])
          .map((line) => Map<String, dynamic>.from(line as Map))
          .map((line) => CartLine(itemId: line['itemId'] as String, qty: line['qty'] as int))
          .toList();
      final customIssuedBy = (body['coordinatorName'] as String?)?.trim();
      final callerName = context.read<Caller>().name;
      final record = await db.run(
        (ledger) => ledger
            .issue(
              devoteeId: body['devoteeId'] as String? ?? '',
              coordinatorName: (customIssuedBy != null && customIssuedBy.isNotEmpty)
                  ? customIssuedBy
                  : callerName,
              lines: lines,
            )
            .toJson(),
      );
      return Response.json(statusCode: 201, body: record);
    }
    return Response.json(statusCode: 405, body: {'message': 'Use GET or POST.'});
  });
}
