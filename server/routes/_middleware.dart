import 'dart:io';

import 'package:dart_frog/dart_frog.dart';

import 'package:jeevadaya_server/http.dart';
import 'package:jeevadaya_server/ledger.dart';

Map<String, String> get _corsHeaders => {
      'Access-Control-Allow-Origin': Platform.environment['CORS_ORIGIN'] ?? '*',
      'Access-Control-Allow-Methods': 'GET, POST, PATCH, PUT, DELETE, OPTIONS',
      'Access-Control-Allow-Headers': 'Origin, Content-Type, Authorization',
    };

Handler middleware(Handler handler) {
  return (context) async {
    if (context.request.method == HttpMethod.options) {
      return Response(statusCode: 204, headers: _corsHeaders);
    }

    final path = context.request.uri.path;
    final Response response;
    if (path == '/health' || path == '/login') {
      response = await handler(context);
    } else {
      final header = context.request.headers['authorization'] ?? '';
      final token = header.startsWith('Bearer ') ? header.substring(7) : '';
      final (String, String, String)? session;
      try {
        session = token.isEmpty ? null : await (await store()).findSession(token);
      } on ApiException catch (error) {
        return Response.json(
          statusCode: error.status,
          headers: _corsHeaders,
          body: {'message': error.message},
        );
      }
      if (session == null) {
        return Response.json(
          statusCode: 401,
          headers: _corsHeaders,
          body: {'message': 'Sign in required.'},
        );
      }
      response = await handler(
        context.provide<Caller>(() => Caller(session!.$1, session.$2, session.$3)),
      );
    }
    return response.copyWith(
      headers: {...response.headers, ..._corsHeaders},
    );
  };
}
