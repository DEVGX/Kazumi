import 'dart:convert';
import 'dart:io';

import 'package:kazumi/modules/bangumi/bangumi_item.dart';
import 'package:kazumi/services/logging/logger.dart';

/// Fetches widescreen anime hero banner artwork from public no-key APIs
/// (AniList GraphQL `bannerImage`, falling back to Kitsu `coverImage`).
///
/// Results are cached in memory for the session and in-flight requests are
/// deduplicated per Bangumi subject ID.
class AnimeBannerService {
  AnimeBannerService._();

  static final AnimeBannerService instance = AnimeBannerService._();

  final Map<int, String?> _cache = {};
  final Map<int, Future<String?>> _inFlight = {};

  /// Returns a cached banner URL synchronously if already resolved.
  String? getCached(int bangumiId) => _cache[bangumiId];

  /// Fetches (or returns cached) widescreen banner URL for [item].
  Future<String?> fetchBannerUrl(BangumiItem item) {
    final id = item.id;
    if (_cache.containsKey(id)) {
      return Future.value(_cache[id]);
    }
    return _inFlight.putIfAbsent(id, () async {
      try {
        final queries = _candidateQueries(item);
        for (final q in queries) {
          final anilist = await _fetchFromAniList(q);
          if (anilist != null && anilist.isNotEmpty) {
            _cache[id] = anilist;
            return anilist;
          }
        }
        for (final q in queries) {
          final kitsu = await _fetchFromKitsu(q);
          if (kitsu != null && kitsu.isNotEmpty) {
            _cache[id] = kitsu;
            return kitsu;
          }
        }
        _cache[id] = null;
        return null;
      } catch (e) {
        KazumiLogger().w('AnimeBannerService: fetch failed for $id', error: e);
        _cache[id] = null;
        return null;
      } finally {
        _inFlight.remove(id);
      }
    });
  }

  List<String> _candidateQueries(BangumiItem item) {
    final seen = <String>{};
    final out = <String>[];
    for (final raw in [item.name, item.nameCn]) {
      final cleaned = raw.trim();
      if (cleaned.isNotEmpty && seen.add(cleaned)) {
        out.add(cleaned);
      }
    }
    return out;
  }

  Future<String?> _fetchFromAniList(String search) async {
    const query = r'''
query ($search: String) {
  Media(search: $search, type: ANIME, sort: [SEARCH_MATCH, POPULARITY_DESC]) {
    bannerImage
    title {
      native
      romaji
      english
    }
  }
}
''';
    HttpClient? client;
    try {
      client = HttpClient()..connectionTimeout = const Duration(seconds: 4);
      final req = await client.postUrl(Uri.parse('https://graphql.anilist.co'));
      req.headers.contentType = ContentType.json;
      req.headers.set(HttpHeaders.userAgentHeader, 'Kazumi/2.5');
      req.add(
        utf8.encode(jsonEncode({
          'query': query,
          'variables': {'search': search},
        })),
      );
      final resp = await req.close().timeout(const Duration(seconds: 5));
      if (resp.statusCode != 200) return null;
      final body = await resp.transform(utf8.decoder).join();
      final decoded = jsonDecode(body) as Map<String, dynamic>;
      final media = decoded['data']?['Media'] as Map<String, dynamic>?;
      if (media == null) return null;
      final banner = media['bannerImage'] as String?;
      if (banner == null || !banner.startsWith('https://')) return null;
      if (!_isPlausibleMatch(search, media['title'] as Map<String, dynamic>?)) {
        return null;
      }
      return banner;
    } catch (_) {
      return null;
    } finally {
      client?.close(force: true);
    }
  }

  Future<String?> _fetchFromKitsu(String search) async {
    HttpClient? client;
    try {
      client = HttpClient()..connectionTimeout = const Duration(seconds: 4);
      final uri = Uri.https('kitsu.io', '/api/edge/anime', {
        'filter[text]': search,
        'page[limit]': '1',
      });
      final req = await client.getUrl(uri);
      req.headers.set(HttpHeaders.acceptHeader, 'application/vnd.api+json');
      req.headers.set(HttpHeaders.userAgentHeader, 'Kazumi/2.5');
      final resp = await req.close().timeout(const Duration(seconds: 5));
      if (resp.statusCode != 200) return null;
      final body = await resp.transform(utf8.decoder).join();
      final decoded = jsonDecode(body) as Map<String, dynamic>;
      final list = decoded['data'] as List<dynamic>?;
      if (list == null || list.isEmpty) return null;
      final attrs =
          (list.first as Map<String, dynamic>)['attributes'] as Map<String, dynamic>?;
      if (attrs == null) return null;
      final titles = attrs['titles'] as Map<String, dynamic>?;
      final canonical = attrs['canonicalTitle'] as String?;
      final merged = <String, dynamic>{
        if (titles != null) ...titles,
        if (canonical != null) 'canonical': canonical,
      };
      if (!_isPlausibleMatch(search, merged)) return null;
      final cover = attrs['coverImage'] as Map<String, dynamic>?;
      if (cover == null) return null;
      // Reject small or non-panoramic images so hero banners stay sharp & unified.
      final dims = (cover['meta'] as Map<String, dynamic>?)?['dimensions']
          as Map<String, dynamic>?;
      final largeDim = dims?['large'] as Map<String, dynamic>?;
      if (largeDim != null) {
        final w = (largeDim['width'] as num?)?.toDouble() ?? 0;
        final h = (largeDim['height'] as num?)?.toDouble() ?? 0;
        if (w < 1000 || h <= 0 || (w / h) < 1.8) {
          return null;
        }
      }
      final url =
          (cover['large'] ?? cover['original'] ?? cover['small']) as String?;
      if (url == null || !url.startsWith('https://')) return null;
      return url;
    } catch (_) {
      return null;
    } finally {
      client?.close(force: true);
    }
  }

  bool _isPlausibleMatch(String query, Map<String, dynamic>? titles) {
    if (titles == null) return true;
    final normQ = _normalize(query);
    if (normQ.length < 2) return true;
    for (final value in titles.values) {
      if (value is! String || value.trim().isEmpty) continue;
      final normT = _normalize(value);
      if (normT == normQ ||
          normT.contains(normQ) ||
          normQ.contains(normT)) {
        return true;
      }
    }
    return false;
  }

  String _normalize(String s) {
    return s
        .toLowerCase()
        .replaceAll(RegExp(r'[\s\-_:：·・、。,.!！?？~～「」『』（）()\[\]【】]'), '');
  }
}
