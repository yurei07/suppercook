import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:suppercook/data/api/api_repository.dart';
import 'package:suppercook/data/api/suppercook_api.dart';

class _FakeChatAdapter implements HttpClientAdapter {
  @override
  void close({bool force = false}) {}

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    if (options.uri.path == '/chat') {
      return ResponseBody.fromString(
        jsonEncode({
          'answer': 'I would make scrambled eggs.',
          'suggestions': [
            {'title': 'Omelette', 'reason': 'You have eggs'},
            {'title': '', 'reason': ''},
          ],
        }),
        200,
        headers: {
          Headers.contentTypeHeader: [Headers.jsonContentType],
        },
      );
    }
    return ResponseBody.fromString('{"message":"nf"}', 404);
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('askChat разбирает ответ ассистента', () async {
    final repository = ApiRepository(
      SuppercookApi(
        Dio(BaseOptions(baseUrl: 'http://test.local'))
          ..httpClientAdapter = _FakeChatAdapter(),
      ),
    );

    final reply = await repository.askChat(message: 'What to cook?', locale: 'en');

    expect(reply.answer, 'I would make scrambled eggs.');
    expect(reply.suggestions, hasLength(2));
    expect(reply.suggestions.first.title, 'Omelette');
  });
}
