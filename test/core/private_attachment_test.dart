import 'dart:io';

import 'package:alma_desktop/core/config/app_config.dart';
import 'package:alma_desktop/core/services/message_media_service.dart';
import 'package:alma_desktop/core/services/server_config_service/server_config_service.dart';
import 'package:flutter_test/flutter_test.dart';

class MemoryServerConfig extends Fake implements ServerConfigService {
  @override
  Future<void> saveBaseUrl(String url) async {}
  @override
  Future<void> clearSavedBaseUrl() async {}
}

void main() {
  test(
    'private attachments authenticate to their CRM and never forward the bearer across a redirect',
    () async {
      final origin = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
      final remote = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
      final config = MemoryServerConfig();
      addTearDown(() async {
        await origin.close(force: true);
        await remote.close(force: true);
        await AppConfig.resetBaseUrl(config);
      });

      await AppConfig.applyBaseUrl('http://127.0.0.1:${origin.port}', config);
      final uri = MessageMediaService.resolve('/crm/messages/12/attachment');
      final remoteUri = Uri.parse('http://127.0.0.1:${remote.port}${uri.path}');
      final authHeaders = <String?>[];
      origin.listen((request) async {
        authHeaders.add(request.headers.value(HttpHeaders.authorizationHeader));
        await request.response.redirect(remoteUri);
      });
      remote.listen((request) async {
        authHeaders.add(request.headers.value(HttpHeaders.authorizationHeader));
        request.response.add([1, 2, 3]);
        await request.response.close();
      });

      expect(MessageMediaService.isPrivateAttachment(uri), isTrue);
      expect(MessageMediaService.isPrivateAttachment(remoteUri), isFalse);
      expect(
        MessageMediaService.headers(uri.replace(path: '/login'), 'local-test'),
        isEmpty,
      );
      expect(
        MessageMediaService.headers(
          uri.replace(userInfo: 'another-user'),
          'local-test',
        ),
        isEmpty,
      );
      expect(await MessageMediaService.bytes(uri, 'local-test'), [1, 2, 3]);
      expect(authHeaders, ['Bearer local-test', null]);
    },
  );
}
