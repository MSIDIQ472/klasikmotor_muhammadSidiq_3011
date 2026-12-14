import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:klasikmotor_3011/services/wikipedia_service.dart';

/// Unit test service dengan MockClient (W8): tidak ada request ke internet.
/// MockClient berasal dari package:http/testing.dart (bagian package http),
/// jadi tidak perlu package tambahan.
void main() {
  final sampleJson = File('test/fixtures/search_sample.json')
      .readAsStringSync();

  test(
    'search: status 200 → daftar motor, halaman "List_of" dibuang',
    () async {
      late Uri requested;
      final client = MockClient((request) async {
        requested = request.url;
        return http.Response(
          sampleJson,
          200,
          headers: {'content-type': 'application/json; charset=utf-8'},
        );
      });
      final service = WikipediaService(client: client);

      final result = await service.searchMotorcycles('classic motorcycles');

      expect(requested.path, '/w/rest.php/v1/search/page');
      expect(requested.queryParameters['q'], 'classic motorcycles');
      expect(requested.queryParameters['limit'], '30');
      // 4 item di fixture: 1 halaman List_of dan 1 artikel tanpa foto dibuang.
      expect(result.length, 2);
      expect(result.any((m) => m.key.startsWith('List_of')), isFalse);
      expect(result.every((m) => m.thumbnailUrl != null), isTrue);
    },
  );

  test('status 429 dua kali → pesan "terlalu banyak permintaan"', () async {
    var calls = 0;
    final service = WikipediaService(
      retryDelay: Duration.zero,
      client: MockClient((_) async {
        calls++;
        return http.Response('Too many requests', 429);
      }),
    );

    await expectLater(
      () => service.searchMotorcycles('x'),
      throwsA(
        isA<WikipediaException>().having(
          (e) => e.message,
          'message',
          contains('Terlalu banyak permintaan'),
        ),
      ),
    );
    expect(calls, 2); // 1 request + 1 percobaan ulang
  });

  test('status 429 sekali lalu 200 → data tetap tampil', () async {
    var calls = 0;
    final service = WikipediaService(
      retryDelay: Duration.zero,
      client: MockClient((_) async {
        calls++;
        return calls == 1
            ? http.Response('Too many requests', 429)
            : http.Response(sampleJson, 200);
      }),
    );

    final result = await service.searchMotorcycles('x');

    expect(result, isNotEmpty);
    expect(calls, 2);
  });

  test('status 500 → pesan berisi kode', () async {
    final service = WikipediaService(
      client: MockClient((_) async => http.Response('error', 500)),
    );

    expect(
      () => service.searchMotorcycles('x'),
      throwsA(
        isA<WikipediaException>().having(
          (e) => e.message,
          'message',
          contains('500'),
        ),
      ),
    );
  });

  test('server lambat → timeout', () async {
    final service = WikipediaService(
      timeout: const Duration(milliseconds: 50),
      client: MockClient((_) async {
        await Future<void>.delayed(const Duration(milliseconds: 200));
        return http.Response(sampleJson, 200);
      }),
    );

    expect(
      () => service.searchMotorcycles('x'),
      throwsA(
        isA<WikipediaException>().having(
          (e) => e.message,
          'message',
          contains('terlalu lama'),
        ),
      ),
    );
  });

  test(
    'summary: key dengan tanda kurung dipakai di path dengan benar',
    () async {
      late Uri requested;
      final service = WikipediaService(
        client: MockClient((request) async {
          requested = request.url;
          return http.Response(
            '{"title":"Greeves (motorcycles)","extract":"Greeves Motorcycles was a British motorcycle manufacturer."}',
            200,
          );
        }),
      );

      final detail = await service.fetchSummary('Greeves_(motorcycles)');

      expect(requested.path, '/api/rest_v1/page/summary/Greeves_(motorcycles)');
      expect(detail.title, 'Greeves (motorcycles)');
    },
  );
}
