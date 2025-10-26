import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../models/saved_link.dart';
import '../../services/link_service.dart';
import '../../services/preferences_service.dart';
import '../../config/theme_config.dart';
import '../../config/app_config.dart';
import '../../config/app_icons.dart';
import '../../utils/download_helper.dart';
import '../main_widgets/link_card.dart';

/// Link Manager Page - Save and organize web links
class LinkManagerPage extends StatefulWidget {
  const LinkManagerPage({super.key});

  @override
  State<LinkManagerPage> createState() => _LinkManagerPageState();
}

class _LinkManagerPageState extends State<LinkManagerPage> {
  // ============================================================================
  // STATE VARIABLES & SERVICES
  // ============================================================================

  final LinkService _linkService = LinkService();
  final PreferencesService _prefs = PreferencesService();

  List<SavedLink> _links = [];
  bool _isLoading = true;
  String _searchQuery = '';

  // ============================================================================
  // LIFECYCLE METHODS
  // ============================================================================

  @override
  void initState() {
    super.initState();
    _checkForSharedText();
    _loadLinks();
  }

  /// Check for text/URL shared when app was opened
  Future<void> _checkForSharedText() async {
    try {
      final sharedText = _prefs.getString(AppConfig.pendingSharedTextKey);
      final timestamp = _prefs.getInt(AppConfig.sharedTextTimestampKey);

      if (sharedText != null && timestamp != null) {
        final sharedTime = DateTime.fromMillisecondsSinceEpoch(timestamp);
        final difference = DateTime.now().difference(sharedTime);

        if (difference.inMinutes < 5) {
          _handleSharedText(sharedText);
        }

        // Clear the pending shared text
        await _prefs.remove(AppConfig.pendingSharedTextKey);
        await _prefs.remove(AppConfig.sharedTextTimestampKey);
      }
    } catch (e) {
      debugPrint("Error checking for shared text: $e");
    }
  }

  /// Handle shared text/URL
  Future<void> _handleSharedText(String text) async {
    if (!mounted) return;

    // Check if it's a URL
    if (_linkService.containsUrl(text)) {
      final url = _linkService.extractUrl(text);
      if (url != null) {
        // Automatically add the URL
        await _addLinkFromUrl(url);
        return;
      }
    }

    // Show dialog for non-URL shared text
    _showSharedTextDialog(text);
  }
  
  /// Show dialog for non-URL shared text
  void _showSharedTextDialog(String text) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Shared Text'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Received text:'),
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.grey.withValues(alpha: 0.2),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                text,
                maxLines: 5,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'This doesn\'t appear to be a URL. Would you like to add it as a link anyway?',
              style: TextStyle(fontSize: 12, color: Colors.grey),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Ignore'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              _addLink();
            },
            child: const Text('Add Link'),
          ),
        ],
      ),
    );
  }
  
  /// Add link from URL automatically
  Future<void> _addLinkFromUrl(String url) async {
    // Show loading
    if (!mounted) return;
    
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Adding shared link...'),
        duration: Duration(seconds: 1),
      ),
    );
    
      try {
        // Fetch metadata
        final metadata = await _linkService.fetchMetadata(url);

        final newLink = SavedLink(
          id: DateTime.now().millisecondsSinceEpoch.toString(),
          url: url,
          title: metadata['title'] ?? 'Untitled',
          description: metadata['description'] ?? '',
          faviconUrl: metadata['faviconUrl'],
          createdAt: DateTime.now(),
        );      await _linkService.addLink(_links, newLink);
      
      setState(() {
        _links = List.from(_links); // Trigger rebuild
      });
      
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Link saved: ${newLink.title}'),
            backgroundColor: Colors.green,
            duration: const Duration(seconds: 2),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error adding link: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  // ============================================================================
  // DATA MANAGEMENT
  // ============================================================================
  
  /// Load links from storage
  Future<void> _loadLinks() async {
    setState(() {
      _isLoading = true;
    });

    try {
      final links = await _linkService.loadLinks();
      setState(() {
        _links = links;
      });
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error loading links: $e')),
        );
      }
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  /// Export links as markdown file
  Future<void> _exportAsMarkdown() async {
    try {
      final markdown = _linkService.exportAsMarkdown(_links);

      final filePath = await DownloadHelper.downloadTextFile(
        fileName: 'exported_links.md',
        content: markdown,
      );

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Downloaded to Downloads folder:\n${filePath.split('/').last}'),
            backgroundColor: Colors.green,
            duration: const Duration(seconds: 4),
            action: SnackBarAction(
              label: 'OK',
              textColor: Colors.white,
              onPressed: () {
                ScaffoldMessenger.of(context).hideCurrentSnackBar();
              },
            ),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error exporting: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  /// Add new link
  Future<void> _addLink() async {
    // TODO(leonyx): THis is a Memory Leak, if the app gets laggy after long usage fix it
    // Refactor the Dialog to its own StatefulWidget and create the TextEditingController as State, init it in the @override initState and dispose it in @override dispose
    final TextEditingController urlController = TextEditingController();
    
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Add New Link'),
          content: TextField(
            controller: urlController,
            decoration: const InputDecoration(
              labelText: 'URL',
              hintText: 'Enter URL...',
              hintStyle: TextStyle(color: Colors.grey),
              border: OutlineInputBorder(),
            ),
            keyboardType: TextInputType.url,
            autofocus: true,
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () async {
                final url = urlController.text.trim();
                if (url.isNotEmpty) {
                  Navigator.pop(context);
                  await _fetchAndSaveLink(url);
                }
              },
              child: const Text('Add'),
            ),
          ],
        );
      },
    );
  }

  /// Fetch metadata and save link
  Future<void> _fetchAndSaveLink(String url) async {
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Row(
            children: [
              SizedBox(
                width: 16,
                height: 16,
                child: CircularProgressIndicator(strokeWidth: 2),
              ),
              SizedBox(width: 16),
              Text('Fetching link metadata...'),
            ],
          ),
          duration: Duration(seconds: 2),
        ),
      );
    }

    try {
      final metadata = await _linkService.fetchMetadata(url);

      final newLink = SavedLink(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        url: url,
        title: metadata['title'] ?? 'Untitled',
        description: metadata['description'] ?? '',
        faviconUrl: metadata['faviconUrl']?.isNotEmpty == true ? metadata['faviconUrl'] : null,
        createdAt: DateTime.now(),
      );

      await _linkService.addLink(_links, newLink);
      
      setState(() {
        _links = List.from(_links); // Trigger rebuild
      });

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Link saved successfully!'),
            duration: Duration(seconds: 2),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error saving link: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  /// Delete link
  Future<void> _deleteLink(SavedLink link) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Delete Link'),
          content: Text('Are you sure you want to delete "${link.title}"?'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text('Delete', style: TextStyle(color: Colors.red)),
            ),
          ],
        );
      },
    );

    if (confirmed == true) {
      await _linkService.deleteLink(_links, link);
      
      setState(() {
        _links = List.from(_links); // Trigger rebuild
      });

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Link deleted')),
        );
      }
    }
  }

  /// Edit link
  Future<void> _editLink(SavedLink link) async {
    final TextEditingController titleController = TextEditingController(text: link.title);
    final TextEditingController descController = TextEditingController(text: link.description);
    final TextEditingController urlController = TextEditingController(text: link.url);
    
    final result = await showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Edit Link'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: titleController,
                  decoration: const InputDecoration(
                    labelText: 'Title',
                    hintText: 'Enter title...',
                    hintStyle: TextStyle(color: Colors.grey),
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: urlController,
                  decoration: const InputDecoration(
                    labelText: 'URL',
                    hintText: 'Enter URL...',
                    hintStyle: TextStyle(color: Colors.grey),
                    border: OutlineInputBorder(),
                  ),
                  keyboardType: TextInputType.url,
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: descController,
                  decoration: const InputDecoration(
                    labelText: 'Description',
                    hintText: 'Enter description...',
                    hintStyle: TextStyle(color: Colors.grey),
                    border: OutlineInputBorder(),
                  ),
                  maxLines: 3,
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text('Save'),
            ),
          ],
        );
      },
    );

    if (result == true) {
      final updatedLink = link.copyWith(
        url: urlController.text.trim(),
        title: titleController.text.trim(),
        description: descController.text.trim(),
      );

      await _linkService.updateLink(_links, link, updatedLink);
      
      setState(() {
        //Trigger Rebuild
      });

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Link updated')),
        );
      }
    }
  }

  /// Open link in browser
  Future<void> _openLink(String url) async {
    try {
      final normalized = _linkService.normalizeUrl(url);
      final uri = Uri.parse(normalized);

      final launched = await launchUrl(
        uri,
        mode: LaunchMode.externalApplication,
      );

      if (!launched) {
        throw 'Could not launch $url';
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error opening link: $e'),
            backgroundColor: Colors.red,
            action: SnackBarAction(
              label: 'Copy URL',
              textColor: Colors.white,
              onPressed: () {
                Clipboard.setData(ClipboardData(text: url));
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('URL copied to clipboard')),
                );
              },
            ),
          ),
        );
      }
    }
  }

  /// Get filtered links based on search
  List<SavedLink> get _filteredLinks => _linkService.filterLinks(_links, _searchQuery);

  // ============================================================================
  // UI BUILD METHOD
  // ============================================================================
  
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // ========================================================================
      // APP BAR
      // ========================================================================
      appBar: AppBar(
        title: const Text('Link Manager'),
        actions: [
          if (_links.isNotEmpty)
            IconButton(
              icon: const Icon(AppIcons.download),
              tooltip: 'Export as Markdown',
              onPressed: _exportAsMarkdown,
            ),
          IconButton(
            icon: const Icon(AppIcons.add),
            tooltip: 'Add Link',
            onPressed: _addLink,
          ),
          IconButton(
            icon: const Icon(AppIcons.settings),
            tooltip: 'Settings',
            onPressed: () {
              Navigator.pushNamed(context, '/settings');
            },
          ),
        ],
      ),
      
      // ========================================================================
      // MAIN CONTENT
      // ========================================================================
      body: Column(
        children: [
          // Search bar
          if (_links.isNotEmpty)
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: TextField(
                onChanged: (value) {
                  setState(() {
                    _searchQuery = value;
                  });
                },
                decoration: InputDecoration(
                  hintText: 'Search links...',
                  prefixIcon: const Icon(AppIcons.search),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(ThemeConfig.cardBorderRadius),
                  ),
                  filled: true,
                  fillColor: ThemeConfig.inputBackgroundColor,
                ),
              ),
            ),
          
          // Links list
          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator())
                : _filteredLinks.isEmpty
                    ? _buildEmptyState()
                    : RefreshIndicator(
                        onRefresh: _loadLinks,
                        child: ListView.builder(
                          padding: const EdgeInsets.all(16.0),
                          itemCount: _filteredLinks.length,
                          itemBuilder: (context, index) {
                            final link = _filteredLinks[index];
                            return LinkCard(
                              link: link,
                              onTap: () => _openLink(link.url),
                              onEdit: () => _editLink(link),
                              onDelete: () => _deleteLink(link),
                              onCopy: () {
                                Clipboard.setData(ClipboardData(text: link.url));
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(content: Text('URL copied to clipboard')),
                                );
                              },
                            );
                          },
                        ),
                      ),
          ),
        ],
      ),
      
      // ========================================================================
      // FLOATING ACTION BUTTON - Removed (using NavigationWrapper FAB)
      // ========================================================================
      // Uncomment if you want a separate add button:
      // floatingActionButton: FloatingActionButton(
      //   onPressed: _addLink,
      //   tooltip: 'Add Link',
      //   child: const Icon(AppIcons.add),
      // ),
    );
  }

  // ============================================================================
  // HELPER WIDGETS
  // ============================================================================

  /// Build empty state widget
  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            AppIcons.linkOff,
            size: 64,
            color: Colors.grey[600],
          ),
          const SizedBox(height: 16),
          Text(
            _searchQuery.isEmpty ? 'No links saved yet' : 'No links found',
            style: TextStyle(
              fontSize: 18,
              color: Colors.grey[400],
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            _searchQuery.isEmpty
                ? 'Tap the + button to add your first link'
                : 'Try a different search term',
            style: TextStyle(
              fontSize: 14,
              color: Colors.grey[500],
            ),
          ),
        ],
      ),
    );
  }
}
