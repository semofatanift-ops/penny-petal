import 'dart:convert';
import 'dart:io';

const projectPath = r'C:\path\to\your\flutter\project';
const webRoot = '$projectPath\\build\\web';

Future<void> main() async {
  final port = int.tryParse(Platform.environment['BUDGET_PORT'] ?? '') ?? 8080;
  final server = await HttpServer.bind(InternetAddress.anyIPv4, port);
  stdout.writeln('Budget server listening on http://0.0.0.0:$port');
  await for (final request in server) {
    _handle(request);
  }
}

Future<void> _handle(HttpRequest request) async {
  final clientIp = request.headers.value('cf-connecting-ip') ??
      request.connectionInfo?.remoteAddress.address ??
      'unknown';
  final deviceId = request.headers.value('x-device-id');
  final dataKey = deviceId != null && deviceId.isNotEmpty ? deviceId : clientIp;
  final dataFile = File('$projectPath\\device_${_safeIp(dataKey)}.json');
  if (request.method == 'GET' && request.uri.path == '/api/data') {
    final body = await dataFile.exists() ? await dataFile.readAsString() : '{"salary":3000,"expenses":[],"installments":[]}';
    request.response.headers.contentType = ContentType.json;
    request.response.write(body);
    await request.response.close();
    return;
  }
  if (request.method == 'PUT' && request.uri.path == '/api/data') {
    final body = await utf8.decoder.bind(request).join();
    final decoded = jsonDecode(body);
    if (decoded is! Map<String, dynamic>) {
      request.response.statusCode = HttpStatus.badRequest;
      await request.response.close();
      return;
    }
    await dataFile.writeAsString(jsonEncode(decoded), flush: true);
    request.response.statusCode = HttpStatus.noContent;
    await request.response.close();
    return;
  }
  if (request.method == 'POST' && request.uri.path == '/api/activity') {
    final body = await utf8.decoder.bind(request).join();
    final event = jsonDecode(body);
    if (event is! Map<String, dynamic> ||
        !{'page_visit', 'action'}.contains(event['type']) ||
        event['name'] is! String ||
        (event['name'] as String).isEmpty) {
      request.response.statusCode = HttpStatus.badRequest;
      await request.response.close();
      return;
    }
    final record = {
      'serverTime': DateTime.now().toUtc().toIso8601String(),
      'ip': clientIp,
      'userAgent': request.headers.value(HttpHeaders.userAgentHeader) ?? '',
      ...event,
    };
    await File('$projectPath\\activity.log').writeAsString(
      '${jsonEncode(record)}\n',
      mode: FileMode.append,
      flush: true,
    );
    request.response.statusCode = HttpStatus.noContent;
    await request.response.close();
    return;
  }

  final downloadPath = request.uri.path;
  final downloadFile = downloadPath == '/downloads/penny-petal-android.apk'
      ? File('$projectPath\\build\\app\\outputs\\flutter-apk\\app-release.apk')
      : downloadPath == '/downloads/penny-petal-windows.zip'
          ? File('$projectPath\\build\\web\\downloads\\penny-petal-windows.zip')
          : null;
  if (downloadFile != null) {
    if (!await downloadFile.exists()) {
      request.response.statusCode = HttpStatus.notFound;
      await request.response.close();
      return;
    }
    request.response.headers.contentType = downloadPath.endsWith('.apk')
        ? ContentType('application', 'vnd.android.package-archive')
        : ContentType('application', 'zip');
    request.response.headers.set('Content-Disposition', 'attachment; filename="${downloadPath.split('/').last}"');
    if (request.method == 'GET') await request.response.addStream(downloadFile.openRead());
    await request.response.close();
    return;
  }

  if (request.method != 'GET' && request.method != 'HEAD') {
    request.response.statusCode = HttpStatus.methodNotAllowed;
    await request.response.close();
    return;
  }

  final requestedPath = request.uri.path == '/' ? '/index.html' : request.uri.path;
  if (requestedPath.split('/').contains('..')) {
    request.response.statusCode = HttpStatus.badRequest;
    await request.response.close();
    return;
  }
  var file = File('$webRoot${Uri.decodeComponent(requestedPath)}');
  if (!await file.exists()) file = File('$webRoot\\index.html');
  if (!await file.exists()) {
    request.response.statusCode = HttpStatus.notFound;
    await request.response.close();
    return;
  }

  final extension = file.path.split('.').last.toLowerCase();
  request.response.headers.contentType = _contentType(extension);
  final cacheControl = extension == 'html' || extension == 'js'
      ? 'no-cache'
      : 'public, max-age=31536000, immutable';
  request.response.headers.set('Cache-Control', cacheControl);
  if (request.method == 'GET') {
    await request.response.addStream(file.openRead());
  }
  await request.response.close();
}

String _safeIp(String ip) => ip.replaceAll(RegExp(r'[^a-zA-Z0-9_.-]'), '_');

ContentType _contentType(String extension) {
  final types = {
    'html': ContentType.html,
    'js': ContentType('application', 'javascript'),
    'css': ContentType('text', 'css'),
    'json': ContentType.json,
    'png': ContentType('image', 'png'),
    'jpg': ContentType('image', 'jpeg'),
    'jpeg': ContentType('image', 'jpeg'),
    'svg': ContentType('image', 'svg+xml'),
    'ico': ContentType('image', 'x-icon'),
    'woff': ContentType('font', 'woff'),
    'woff2': ContentType('font', 'woff2'),
  };
  return types[extension] ?? ContentType('application', 'octet-stream');
}
