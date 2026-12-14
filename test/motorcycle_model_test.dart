import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:klasikmotor_3011/models/motorcycle.dart';
import 'package:klasikmotor_3011/models/motorcycle_detail.dart';

/// Unit test model (W8). Data uji diambil dari respons ASLI Wikipedia
/// (test/fixtures/search_sample.json), bukan dibuat-buat.
void main() {
  late List<Map<String, dynamic>> pages;

  setUpAll(() {
    final raw = File('test/fixtures/search_sample.json').readAsStringSync();
    pages = (jsonDecode(raw)['pages'] as List).cast<Map<String, dynamic>>();
  });

  Map<String, dynamic> pageWithKey(String key) =>
      pages.firstWhere((p) => p['key'] == key);

  group('Motorcycle.fromJson', () {
    test('membaca field utama dan membersihkan HTML di excerpt', () {
      final m = Motorcycle.fromJson(pageWithKey('Royal_Enfield'));

      expect(m.pageId, 18187125);
      expect(m.key, 'Royal_Enfield');
      expect(m.title, 'Royal Enfield');
      expect(m.description, 'Indian motorcycle manufacturing company');
      expect(m.excerpt, isNot(contains('<span')));
      expect(m.excerpt, contains('motorcycles'));
    });

    test('URL thumbnail "//..." diubah menjadi "https://..."', () {
      final m = Motorcycle.fromJson(pageWithKey('Royal_Enfield'));

      expect(m.thumbnailUrl, startsWith('https://'));
      expect(m.thumbnailUrl, isNot(startsWith('https:////')));
    });

    test('thumbnail null tidak membuat error', () {
      final m = Motorcycle.fromJson(pageWithKey('Greeves_(motorcycles)'));

      expect(m.thumbnailUrl, isNull);
    });

    test('description null dan "" sama-sama menjadi null', () {
      final museum = Motorcycle.fromJson(
        pageWithKey('Cyprus_Classic_Motorcycle_Museum'),
      );
      final list = Motorcycle.fromJson(
        pageWithKey('List_of_motor_scooter_manufacturers_and_brands'),
      );

      expect(museum.description, isNull);
      expect(list.description, isNull);
    });

    test('thumbnailUrlWithWidth mengganti lebar 60px', () {
      final m = Motorcycle.fromJson(pageWithKey('Royal_Enfield'));

      expect(m.thumbnailUrlWithWidth(330), contains('/330px-'));
      expect(m.thumbnailUrlWithWidth(330), isNot(contains('/60px-')));
    });

    test('displayDescription menyembunyikan deskripsi yang terlalu umum', () {
      Motorcycle withDescription(String? description) => Motorcycle(
        pageId: 1,
        key: 'BSA_M20',
        title: 'BSA M20',
        excerpt: '',
        description: description,
      );

      expect(withDescription('Type of motorcycle').displayDescription, isNull);
      expect(withDescription('Motorcycle').displayDescription, isNull);
      expect(withDescription(null).displayDescription, isNull);
      expect(
        withDescription('British motorcycle').displayDescription,
        'British motorcycle',
      );
    });

    test('toMap lalu fromMap menghasilkan data yang sama (SQLite)', () {
      final original = Motorcycle.fromJson(pageWithKey('Royal_Enfield'));
      final copy = Motorcycle.fromMap(original.toMap());

      expect(copy.key, original.key);
      expect(copy.title, original.title);
      expect(copy.thumbnailUrl, original.thumbnailUrl);
    });
  });

  group('MotorcycleDetail.fromJson', () {
    test('artikel tanpa gambar: imageUrl null, link artikel terisi', () {
      // Potongan respons asli /page/summary/Greeves_(motorcycles).
      final detail = MotorcycleDetail.fromJson({
        'title': 'Greeves (motorcycles)',
        'description': 'British motorcycle manufacturer',
        'timestamp': '2026-11-30T22:07:23Z',
        'extract': 'Greeves Motorcycles was a British motorcycle manufacturer.',
        'content_urls': {
          'desktop': {
            'page': 'https://en.wikipedia.org/wiki/Greeves_(motorcycles)',
          },
          'mobile': {
            'page': 'https://en.wikipedia.org/wiki/Greeves_(motorcycles)',
          },
        },
      });

      expect(detail.imageUrl, isNull);
      expect(
        detail.articleUrl,
        'https://en.wikipedia.org/wiki/Greeves_(motorcycles)',
      );
      expect(detail.lastUpdated, DateTime.utc(2026, 11, 30, 22, 7, 23));
    });

    test('gambar asli yang besar diganti thumbnail 960 px', () {
      // Potongan respons asli /page/summary/Harley-Davidson_WLA.
      final detail = MotorcycleDetail.fromJson({
        'title': 'Harley-Davidson WLA',
        'extract': 'The Harley-Davidson WLA is a Harley-Davidson motorcycle.',
        'thumbnail': {
          'source':
              'https://thumb.wikimedia.org/wikipedia/commons/thumb/e/ec/'
              'AWM-Harley-Davidson-42WLA-1.jpg/330px-AWM-Harley-Davidson-42WLA-1.jpg',
          'width': 330,
          'height': 245,
        },
        'originalimage': {
          'source':
              'https://upload.wikimedia.org/wikipedia/commons/e/ec/'
              'AWM-Harley-Davidson-42WLA-1.jpg',
          'width': 2397,
          'height': 1782,
        },
      });

      expect(
        detail.imageUrl,
        contains('/960px-AWM-Harley-Davidson-42WLA-1.jpg'),
      );
    });

    test('gambar asli yang kecil dipakai apa adanya', () {
      final detail = MotorcycleDetail.fromJson({
        'title': 'Contoh',
        'thumbnail': {'source': '//thumb.example/a/330px-A.jpg', 'width': 330},
        'originalimage': {'source': '//upload.example/a/A.jpg', 'width': 800},
      });

      expect(detail.imageUrl, 'https://upload.example/a/A.jpg');
    });
  });

  group('cleanHtml', () {
    test('menghapus tag dan entitas HTML', () {
      expect(
        cleanHtml(
          'A <span class="searchmatch">classic</span> &quot;bike&quot; &amp; more',
        ),
        'A classic "bike" & more',
      );
    });
  });
}
