import 'dart:async';
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:http/http.dart' as http;
import 'package:http/io_client.dart';

/// HTTP client that trusts only the certificate bundled for TMDB.
class SslPinningClient extends http.BaseClient {
  SslPinningClient({AssetBundle? assetBundle})
    : _assetBundle = assetBundle ?? rootBundle;

  static const _certificateAsset = 'certificates/tmdb.pem';
  static const _allowedHost = 'api.themoviedb.org';

  final AssetBundle _assetBundle;
  Future<IOClient>? _client;

  Future<IOClient> _createClient() async {
    final certificate = await _assetBundle.load(_certificateAsset);
    final context = SecurityContext(withTrustedRoots: false)
      ..setTrustedCertificatesBytes(certificate.buffer.asUint8List());
    final httpClient = HttpClient(context: context)
      ..badCertificateCallback = (_, _, _) => false;
    return IOClient(httpClient);
  }

  Future<IOClient> get _delegate => _client ??= _createClient();

  @override
  Future<http.StreamedResponse> send(http.BaseRequest request) async {
    if (request.url.scheme != 'https' || request.url.host != _allowedHost) {
      throw StateError('Blocked unpinned host: ${request.url.host}');
    }
    return (await _delegate).send(request);
  }

  @override
  void close() {
    _client?.then((client) => client.close());
    super.close();
  }
}
