import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import 'package:html/parser.dart' as html_parser;
import 'package:path_provider/path_provider.dart';
import '../models/saved_link.dart';

/// Service for managing saved links and fetching metadata
class LinkService {
  // Singleton pattern
  LinkService._();
  static final LinkService _instance = LinkService._();
  factory LinkService() => _instance;

  static const String _linksFileName = 'saved_links.json';

  // ============================================================================
  // DATA PERSISTENCE
  // ============================================================================

  /// Load links from JSON file
  Future<List<SavedLink>> loadLinks() async {
    try {
      final directory = await getApplicationDocumentsDirectory();
      final file = File('${directory.path}/$_linksFileName');

      if (await file.exists()) {
        final contents = await file.readAsString();
        final List<dynamic> jsonList = json.decode(contents);

        final links =
            jsonList.map((json) => SavedLink.fromJson(json)).toList();
        // Sort by most recent first
        links.sort((a, b) => b.savedAt.compareTo(a.savedAt));
        return links;
      }
    } catch (e) {
      throw Exception('Error loading links: $e');
    }

    return [];
  }

  /// Save links to JSON file
  Future<void> saveLinks(List<SavedLink> links) async {
    try {
      final directory = await getApplicationDocumentsDirectory();
      final file = File('${directory.path}/$_linksFileName');

      final jsonList = links.map((link) => link.toJson()).toList();
      await file.writeAsString(json.encode(jsonList));
    } catch (e) {
      throw Exception('Error saving links: $e');
    }
  }

  /// Add a new link
  Future<void> addLink(List<SavedLink> links, SavedLink newLink) async {
    links.insert(0, newLink); // Add to top
    await saveLinks(links);
  }

  /// Update an existing link
  Future<void> updateLink(
      List<SavedLink> links, SavedLink oldLink, SavedLink newLink) async {
    final index = links.indexOf(oldLink);
    if (index != -1) {
      links[index] = newLink;
      await saveLinks(links);
    }
  }

  /// Delete a link
  Future<void> deleteLink(List<SavedLink> links, SavedLink link) async {
    links.remove(link);
    await saveLinks(links);
  }

  /// Export links as markdown string
  String exportAsMarkdown(List<SavedLink> links) {
    final buffer = StringBuffer();
    buffer.writeln('# Saved Links\n');
    buffer.writeln('Exported on ${DateTime.now()}\n');

    for (final link in links) {
      buffer.writeln(link.toMarkdown());
    }

    return buffer.toString();
  }

  // ============================================================================
  // METADATA FETCHING
  // ============================================================================

  /// Fetch metadata from a URL
  Future<Map<String, String>> fetchMetadata(String url) async {
    try {
      // Add http/https if missing
      if (!url.startsWith('http://') && !url.startsWith('https://')) {
        url = 'https://$url';
      }

      final response = await http.get(Uri.parse(url)).timeout(
            const Duration(seconds: 10),
          );

      if (response.statusCode == 200) {
        final document = html_parser.parse(response.body);

        // Extract title
        String title = document.querySelector('title')?.text ?? '';

        // Try Open Graph title first
        final ogTitle = document.querySelector('meta[property="og:title"]');
        if (ogTitle != null) {
          title = ogTitle.attributes['content'] ?? title;
        }

        // Extract description
        String description = '';
        final metaDesc = document.querySelector('meta[name="description"]');
        if (metaDesc != null) {
          description = metaDesc.attributes['content'] ?? '';
        }

        // Try Open Graph description
        final ogDesc =
            document.querySelector('meta[property="og:description"]');
        if (ogDesc != null) {
          description = ogDesc.attributes['content'] ?? description;
        }

        // Extract favicon
        String? faviconUrl;
        final favicon = document.querySelector('link[rel="icon"]') ??
            document.querySelector('link[rel="shortcut icon"]');
        if (favicon != null) {
          faviconUrl = favicon.attributes['href'];
          // Make absolute URL if relative
          if (faviconUrl != null && !faviconUrl.startsWith('http')) {
            faviconUrl = _makeAbsoluteUrl(url, faviconUrl);
          }
        }

        return {
          'title': title.isNotEmpty ? title : url,
          'description':
              description.isNotEmpty ? description : 'No description available',
          'faviconUrl': faviconUrl ?? '',
        };
      }
    } catch (e) {
      // Error fetching metadata, return defaults
    }

    return {
      'title': url,
      'description': 'No description available',
      'faviconUrl': '',
    };
  }

  /// Make absolute URL from relative path
  String _makeAbsoluteUrl(String baseUrl, String relativePath) {
    try {
      final uri = Uri.parse(baseUrl);
      if (relativePath.startsWith('/')) {
        return '${uri.scheme}://${uri.host}$relativePath';
      } else {
        return '${uri.scheme}://${uri.host}/$relativePath';
      }
    } catch (e) {
      return relativePath;
    }
  }

  // ============================================================================
  // URL VALIDATION
  // ============================================================================

  /// Check if text contains a valid URL
  bool containsUrl(String text) {
    final urlPattern = RegExp(r'https?://[^\s]+');
    return urlPattern.hasMatch(text);
  }

  /// Extract URL from text
  String? extractUrl(String text) {
    final urlPattern = RegExp(r'https?://[^\s]+');
    final match = urlPattern.firstMatch(text);
    return match?.group(0);
  }

  /// Validate and normalize URL
  String normalizeUrl(String url) {
    if (!url.startsWith('http://') && !url.startsWith('https://')) {
      return 'https://$url';
    }
    return url;
  }

  // ============================================================================
  // SEARCH & FILTER
  // ============================================================================

  /// Filter links based on search query
  List<SavedLink> filterLinks(List<SavedLink> links, String query) {
    if (query.isEmpty) {
      return links;
    }

    final lowerQuery = query.toLowerCase();
    return links.where((link) {
      return link.title.toLowerCase().contains(lowerQuery) ||
          link.url.toLowerCase().contains(lowerQuery) ||
          link.description.toLowerCase().contains(lowerQuery);
    }).toList();
  }
}
