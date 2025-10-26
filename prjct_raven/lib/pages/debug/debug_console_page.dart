import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../services/debug_service.dart';
import '../../config/app_icons.dart';
import '../../config/theme_config.dart';

class DebugConsolePage extends StatefulWidget {
  const DebugConsolePage({super.key});

  @override
  State<DebugConsolePage> createState() => _DebugConsolePageState();
}

class _DebugConsolePageState extends State<DebugConsolePage> {
  final DebugService _debugService = DebugService();
  final TextEditingController _searchController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  
  final Set<DebugLevel> _selectedLevels = DebugLevel.values.toSet();
  List<DebugLogEntry> _filteredLogs = [];

  @override
  void initState() {
    super.initState();
    _updateFilteredLogs();
    _debugService.addListener(_onLogsUpdated);
    _searchController.addListener(_updateFilteredLogs);
  }

  @override
  void dispose() {
    _debugService.removeListener(_onLogsUpdated);
    _searchController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _onLogsUpdated() {
    if (mounted) {
      setState(() {
        _updateFilteredLogs();
      });
    }
  }

  void _updateFilteredLogs() {
    List<DebugLogEntry> logs = _debugService.logs;

    // Filter by level
    logs = logs.where((log) => _selectedLevels.contains(log.level)).toList();

    // Filter by search text
    if (_searchController.text.isNotEmpty) {
      logs = _debugService.searchLogs(_searchController.text)
          .where((log) => _selectedLevels.contains(log.level))
          .toList();
    }

    setState(() {
      _filteredLogs = logs;
    });
  }

  Color _getLevelColor(DebugLevel level) {
    switch (level) {
      case DebugLevel.info:
        return Colors.blue;
      case DebugLevel.warning:
        return Colors.orange;
      case DebugLevel.error:
        return Colors.red;
      case DebugLevel.debug:
        return Colors.green;
    }
  }

  IconData _getLevelIcon(DebugLevel level) {
    switch (level) {
      case DebugLevel.info:
        return AppIcons.info;
      case DebugLevel.warning:
        return AppIcons.warningAmber;
      case DebugLevel.error:
        return AppIcons.error;
      case DebugLevel.debug:
        return Icons.bug_report;
    }
  }

  void _exportLogs() async {
    final logs = _debugService.exportLogs();
    await Clipboard.setData(ClipboardData(text: logs));
    
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Row(
            children: [
              Icon(Icons.check, color: Colors.white),
              SizedBox(width: 12),
              Text('Logs copied to clipboard'),
            ],
          ),
          backgroundColor: Colors.green,
          duration: Duration(seconds: 2),
        ),
      );
    }
  }

  void _clearLogs() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: ThemeConfig.dialogBackgroundColor,
        title: const Text(
          'Clear All Logs',
          style: TextStyle(color: Colors.white),
        ),
        content: const Text(
          'Are you sure you want to clear all debug logs? This action cannot be undone.',
          style: TextStyle(color: Colors.white70),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              _debugService.clear();
              Navigator.pop(context);
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
            ),
            child: const Text('Clear'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: ThemeConfig.backgroundColor,
      appBar: AppBar(
        backgroundColor: ThemeConfig.backgroundColor,
        elevation: 0,
        leading: IconButton(
          icon: Icon(AppIcons.back, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          'Debug Console',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        actions: [
          IconButton(
            icon: Icon(AppIcons.download, color: Colors.white),
            onPressed: _exportLogs,
            tooltip: 'Export logs',
          ),
          IconButton(
            icon: const Icon(AppIcons.delete, color: Colors.white),
            onPressed: _clearLogs,
            tooltip: 'Clear logs',
          ),
        ],
      ),
      body: Column(
        children: [
          // Search bar
          Container(
            padding: const EdgeInsets.all(16),
            color: ThemeConfig.cardBackgroundColor,
            child: TextField(
              controller: _searchController,
              style: const TextStyle(color: Colors.white),
              decoration: InputDecoration(
                hintText: 'Search logs...',
                hintStyle: TextStyle(color: Colors.grey.withValues(alpha: 0.5)),
                prefixIcon: const Icon(AppIcons.search, color: Colors.grey),
                suffixIcon: _searchController.text.isNotEmpty
                    ? IconButton(
                        icon: const Icon(AppIcons.close, color: Colors.grey),
                        onPressed: () {
                          _searchController.clear();
                        },
                      )
                    : null,
                filled: true,
                fillColor: Colors.grey.withValues(alpha: 0.1),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
          ),

          // Level filters
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            color: ThemeConfig.cardBackgroundColor,
            child: Row(
              children: [
                const Text(
                  'Levels:',
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Wrap(
                    spacing: 8,
                    children: DebugLevel.values.map((level) {
                      final isSelected = _selectedLevels.contains(level);
                      return FilterChip(
                        label: Text(
                          level.name.toUpperCase(),
                          style: TextStyle(
                            color: isSelected ? Colors.white : Colors.grey,
                            fontSize: 12,
                          ),
                        ),
                        selected: isSelected,
                        onSelected: (selected) {
                          setState(() {
                            if (selected) {
                              _selectedLevels.add(level);
                            } else {
                              _selectedLevels.remove(level);
                            }
                            _updateFilteredLogs();
                          });
                        },
                        backgroundColor: Colors.grey.withValues(alpha: 0.1),
                        selectedColor: _getLevelColor(level).withValues(alpha: 0.3),
                        checkmarkColor: Colors.white,
                        side: BorderSide(
                          color: _getLevelColor(level),
                          width: isSelected ? 2 : 1,
                        ),
                      );
                    }).toList(),
                  ),
                ),
              ],
            ),
          ),

          const Divider(height: 1, color: Colors.grey),

          // Log count
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            color: ThemeConfig.cardBackgroundColor,
            child: Row(
              children: [
                Icon(AppIcons.info, color: Colors.grey, size: 16),
                const SizedBox(width: 8),
                Text(
                  '${_filteredLogs.length} logs (${_debugService.logs.length} total)',
                  style: TextStyle(
                    color: Colors.grey.withValues(alpha: 0.7),
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),

          const Divider(height: 1, color: Colors.grey),

          // Logs list
          Expanded(
            child: _filteredLogs.isEmpty
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          AppIcons.inbox,
                          size: 64,
                          color: Colors.grey.withValues(alpha: 0.3),
                        ),
                        const SizedBox(height: 16),
                        Text(
                          'No logs to display',
                          style: TextStyle(
                            color: Colors.grey.withValues(alpha: 0.5),
                            fontSize: 16,
                          ),
                        ),
                      ],
                    ),
                  )
                : ListView.builder(
                    controller: _scrollController,
                    padding: const EdgeInsets.all(8),
                    itemCount: _filteredLogs.length,
                    itemBuilder: (context, index) {
                      final log = _filteredLogs[index];
                      final color = _getLevelColor(log.level);
                      final icon = _getLevelIcon(log.level);

                      return Card(
                        color: ThemeConfig.cardBackgroundColor,
                        margin: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 4,
                        ),
                        child: InkWell(
                          onTap: log.stackTrace != null
                              ? () {
                                  showDialog(
                                    context: context,
                                    builder: (context) => AlertDialog(
                                      backgroundColor: ThemeConfig.dialogBackgroundColor,
                                      title: const Text(
                                        'Stack Trace',
                                        style: TextStyle(color: Colors.white),
                                      ),
                                      content: SingleChildScrollView(
                                        child: Text(
                                          log.stackTrace!,
                                          style: const TextStyle(
                                            color: Colors.white70,
                                            fontFamily: 'monospace',
                                            fontSize: 12,
                                          ),
                                        ),
                                      ),
                                      actions: [
                                        TextButton(
                                          onPressed: () {
                                            Clipboard.setData(
                                              ClipboardData(text: log.stackTrace!),
                                            );
                                            Navigator.pop(context);
                                          },
                                          child: const Text('Copy'),
                                        ),
                                        TextButton(
                                          onPressed: () => Navigator.pop(context),
                                          child: const Text('Close'),
                                        ),
                                      ],
                                    ),
                                  );
                                }
                              : null,
                          child: Padding(
                            padding: const EdgeInsets.all(12),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Icon(icon, color: color, size: 20),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Row(
                                        children: [
                                          Text(
                                            '${log.timestamp.hour.toString().padLeft(2, '0')}:'
                                            '${log.timestamp.minute.toString().padLeft(2, '0')}:'
                                            '${log.timestamp.second.toString().padLeft(2, '0')}',
                                            style: TextStyle(
                                              color: Colors.grey.withValues(alpha: 0.7),
                                              fontSize: 11,
                                              fontFamily: 'monospace',
                                            ),
                                          ),
                                          const SizedBox(width: 8),
                                          Container(
                                            padding: const EdgeInsets.symmetric(
                                              horizontal: 6,
                                              vertical: 2,
                                            ),
                                            decoration: BoxDecoration(
                                              color: color.withValues(alpha: 0.2),
                                              borderRadius: BorderRadius.circular(4),
                                              border: Border.all(
                                                color: color,
                                                width: 1,
                                              ),
                                            ),
                                            child: Text(
                                              log.source,
                                              style: TextStyle(
                                                color: color,
                                                fontSize: 10,
                                                fontWeight: FontWeight.bold,
                                              ),
                                            ),
                                          ),
                                          if (log.stackTrace != null) ...[
                                            const SizedBox(width: 8),
                                            Icon(
                                              AppIcons.code,
                                              color: Colors.grey.withValues(alpha: 0.5),
                                              size: 14,
                                            ),
                                          ],
                                        ],
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        log.message,
                                        style: const TextStyle(
                                          color: Colors.white,
                                          fontSize: 13,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}
