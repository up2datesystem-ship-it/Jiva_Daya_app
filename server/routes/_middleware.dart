import 'package:dart_frog/dart_frog.dart';

import 'package:jeevadaya_server/http.dart';

Handler middleware(Handler handler) {
  return (context) async {
    final path = context.request.uri.path;
    if (path == '/health' || path == '/login') return handler(context);
    final header = context.request.headers['authorization'] ?? '';
    final token = header.startsWith('Bearer ') ? header.substring(7) : '';
    // shortcut: demo tokens are the role names, replace with signed tokens before a public deploy.
    if (token != 'admin' && token != 'coordinator') {
      return Response.json(statusCode: 401, body: {'message': 'Sign in required.'});
    }
    return handler(context.provide<Caller>(() => Caller(token)));
  };
}
