import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:file_picker/file_picker.dart';
import 'dart:io';
import 'dart:convert';
import '../../utils/download_helper.dart';
import '../../models/email_template.dart';
import '../../services/email_service.dart';
import '../../config/app_icons.dart';
import 'widgets/email_template_card.dart';

/// Email Template Sender page
class EmailTemplatePage extends StatefulWidget {
  const EmailTemplatePage({super.key});

  @override
  State<EmailTemplatePage> createState() => _EmailTemplatePageState();
}

class _EmailTemplatePageState extends State<EmailTemplatePage> {
  // ============================================================================
  // STATE VARIABLES
  // ============================================================================
  
  final EmailService _emailService = EmailService();
  List<EmailTemplate> _templates = [];
  bool _isLoading = true;
  String _searchQuery = '';

  // ============================================================================
  // LIFECYCLE METHODS
  // ============================================================================
  
  @override
  void initState() {
    super.initState();
    _loadTemplates();
  }

  // ============================================================================
  // DATA MANAGEMENT
  // ============================================================================
  
  /// Load templates using EmailService
  Future<void> _loadTemplates() async {
    setState(() {
      _isLoading = true;
    });

    try {
      final templates = await _emailService.loadTemplates();
      
      setState(() {
        if (templates.isEmpty) {
          // Create default templates if none exist
          _templates = _getDefaultTemplates();
          _emailService.saveTemplates(_templates);
        } else {
          _templates = templates;
        }
      });
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error loading templates: $e')),
        );
      }
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  /// Save templates using EmailService
  Future<void> _saveTemplates() async {
    try {
      await _emailService.saveTemplates(_templates);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error saving templates: $e')),
        );
      }
    }
  }

  /// Export templates as JSON file
  Future<void> _exportTemplates() async {
    try {
      final jsonString = await _emailService.exportTemplates(_templates);
      
      // Use the centralized download helper
      final filePath = await DownloadHelper.downloadTextFile(
        fileName: 'email_templates_export.json',
        content: jsonString,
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
            content: Text('Export failed: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  /// Import templates from JSON file
  Future<void> _importTemplates() async {
    try {
      // Use file picker to select a JSON file
      FilePickerResult? result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['json'],
        allowMultiple: false,
      );

      if (result != null && result.files.single.path != null) {
        final file = File(result.files.single.path!);
        final content = await file.readAsString();
        
        // Parse JSON
        final List<dynamic> jsonList = jsonDecode(content);
        final importedTemplates = jsonList.map((json) {
          return EmailTemplate(
            id: json['id'] ?? DateTime.now().millisecondsSinceEpoch.toString(),
            name: json['name'] ?? 'Untitled',
            subject: json['subject'] ?? '',
            body: json['body'] ?? '',
            placeholders: List<String>.from(json['placeholders'] ?? []),
          );
        }).toList();

        setState(() {
          _templates.addAll(importedTemplates);
        });

        await _saveTemplates();

        if (mounted && context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Imported ${importedTemplates.length} template(s) successfully'),
              backgroundColor: const Color(0xFF4CAF50),
              duration: const Duration(seconds: 2),
            ),
          );
        }
      } else {
        // User cancelled
        if (mounted && context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Import cancelled'),
              duration: Duration(seconds: 2),
            ),
          );
        }
      }
    } catch (e) {
      if (mounted && context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Import failed: ${e.toString()}'),
            backgroundColor: Colors.red,
            duration: const Duration(seconds: 4),
          ),
        );
      }
    }
  }

  /// Get default templates
  List<EmailTemplate> _getDefaultTemplates() {
    return [
      EmailTemplate(
        id: '1',
        name: 'Meeting Request',
        subject: 'Meeting Request: {{topic}}',
        body: '''Hello {{name}},

I hope this email finds you well. I would like to schedule a meeting to discuss {{topic}}.

Would you be available on {{date}} at {{time}}?

Please let me know if this works for you, or suggest an alternative time.

Best regards,
{{sender}}''',
        placeholders: ['name', 'topic', 'date', 'time', 'sender'],
      ),
      EmailTemplate(
        id: '2',
        name: 'Follow Up',
        subject: 'Following up on {{subject}}',
        body: '''Hi {{name}},

I wanted to follow up on our previous conversation regarding {{subject}}.

{{message}}

Looking forward to hearing from you.

Best,
{{sender}}''',
        placeholders: ['name', 'subject', 'message', 'sender'],
      ),
    ];
  }

  /// Create new template
  Future<void> _createTemplate() async {
    final TextEditingController nameController = TextEditingController();
    final TextEditingController subjectController = TextEditingController();
    final TextEditingController bodyController = TextEditingController();
    
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Create Template'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                TextField(
                  controller: nameController,
                  decoration: const InputDecoration(
                    labelText: 'Template Name',
                    hintText: 'Enter template name...',
                    hintStyle: TextStyle(color: Colors.grey),
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: subjectController,
                  decoration: const InputDecoration(
                    labelText: 'Email Subject',
                    hintText: 'Use {{placeholder}} for variables',
                    hintStyle: TextStyle(color: Colors.grey),
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: bodyController,
                  decoration: const InputDecoration(
                    labelText: 'Email Body',
                    hintText: 'Use {{placeholder}} for variables',
                    hintStyle: TextStyle(color: Colors.grey),
                    border: OutlineInputBorder(),
                  ),
                  maxLines: 12,
                ),
                const SizedBox(height: 12),
                Text(
                  'Tip: Use {{placeholder}} format for variables',
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.grey[400],
                    fontStyle: FontStyle.italic,
                  ),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () {
                final name = nameController.text.trim();
                final subject = subjectController.text.trim();
                final body = bodyController.text.trim();
                
                if (name.isNotEmpty && subject.isNotEmpty && body.isNotEmpty) {
                  final placeholders = <String>{
                    ...EmailTemplate.extractPlaceholders(subject),
                    ...EmailTemplate.extractPlaceholders(body),
                  }.toList();

                  final template = EmailTemplate(
                    id: DateTime.now().millisecondsSinceEpoch.toString(),
                    name: name,
                    subject: subject,
                    body: body,
                    placeholders: placeholders,
                  );

                  setState(() {
                    _templates.add(template);
                  });
                  _saveTemplates();
                  Navigator.pop(context);

                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Template created successfully')),
                  );
                }
              },
              child: const Text('Create'),
            ),
          ],
        );
      },
    );
  }

  /// Edit template
  Future<void> _editTemplate(EmailTemplate template) async {
    final TextEditingController nameController = TextEditingController(text: template.name);
    final TextEditingController subjectController = TextEditingController(text: template.subject);
    final TextEditingController bodyController = TextEditingController(text: template.body);
    
    final result = await showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Edit Template'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                TextField(
                  controller: nameController,
                  decoration: const InputDecoration(
                    labelText: 'Template Name',
                    hintText: 'Enter template name...',
                    hintStyle: TextStyle(color: Colors.grey),
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: subjectController,
                  decoration: const InputDecoration(
                    labelText: 'Email Subject',
                    hintText: 'Use {{placeholder}} for variables',
                    hintStyle: TextStyle(color: Colors.grey),
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: bodyController,
                  decoration: const InputDecoration(
                    labelText: 'Email Body',
                    hintText: 'Use {{placeholder}} for variables',
                    hintStyle: TextStyle(color: Colors.grey),
                    border: OutlineInputBorder(),
                  ),
                  maxLines: 12,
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
      final index = _templates.indexOf(template);
      if (index != -1) {
        final placeholders = <String>{
          ...EmailTemplate.extractPlaceholders(subjectController.text),
          ...EmailTemplate.extractPlaceholders(bodyController.text),
        }.toList();

        setState(() {
          _templates[index] = EmailTemplate(
            id: template.id,
            name: nameController.text.trim(),
            subject: subjectController.text.trim(),
            body: bodyController.text.trim(),
            placeholders: placeholders,
          );
        });
        await _saveTemplates();

        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Template updated')),
          );
        }
      }
    }
  }

  /// Delete template
  Future<void> _deleteTemplate(EmailTemplate template) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Delete Template'),
          content: Text('Are you sure you want to delete "${template.name}"?'),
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
      setState(() {
        _templates.remove(template);
      });
      await _saveTemplates();

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Template deleted')),
        );
      }
    }
  }

  /// Use template - fill placeholders and send email
  Future<void> _useTemplate(EmailTemplate template) async {
    final Map<String, TextEditingController> controllers = {};
    final recipientController = TextEditingController();
    final ccController = TextEditingController();
    final bccController = TextEditingController();
    
    // Load saved values from EmailService
    final formFields = await _emailService.loadFormFields(template.id);
    recipientController.text = formFields['recipient'] ?? '';
    ccController.text = formFields['cc'] ?? '';
    bccController.text = formFields['bcc'] ?? '';
    
    final placeholderValues = await _emailService.loadPlaceholderValues(template.id, template.placeholders);
    for (final placeholder in template.placeholders) {
      final controller = TextEditingController();
      controller.text = placeholderValues[placeholder] ?? '';
      controllers[placeholder] = controller;
    }

    // Function to save all field values
    Future<void> saveFieldValues() async {
      await _emailService.saveFormFields(
        template.id,
        recipient: recipientController.text,
        cc: ccController.text,
        bcc: bccController.text,
      );
      
      final values = <String, String>{};
      for (final entry in controllers.entries) {
        values[entry.key] = entry.value.text;
      }
      await _emailService.savePlaceholderValues(template.id, values);
    }

    if (!mounted) return;
    
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text('Use "${template.name}"'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Recipient email
                TextField(
                  controller: recipientController,
                  decoration: const InputDecoration(
                    labelText: 'To (Recipient Email) *',
                    hintText: 'Enter recipient email...',
                    hintStyle: TextStyle(color: Colors.grey),
                    border: OutlineInputBorder(),
                    prefixIcon: Icon(AppIcons.email),
                  ),
                  keyboardType: TextInputType.emailAddress,
                  onChanged: (_) => saveFieldValues(),
                ),
                const SizedBox(height: 12),
                
                // CC email
                TextField(
                  controller: ccController,
                  decoration: const InputDecoration(
                    labelText: 'CC (Carbon Copy)',
                    hintText: 'Enter CC emails (comma-separated)...',
                    hintStyle: TextStyle(color: Colors.grey),
                    border: OutlineInputBorder(),
                    prefixIcon: Icon(AppIcons.emailOutlined),
                  ),
                  keyboardType: TextInputType.emailAddress,
                  onChanged: (_) => saveFieldValues(),
                ),
                const SizedBox(height: 12),
                
                // BCC email
                TextField(
                  controller: bccController,
                  decoration: const InputDecoration(
                    labelText: 'BCC (Blind Carbon Copy)',
                    hintText: 'Enter BCC emails (comma-separated)...',
                    hintStyle: TextStyle(color: Colors.grey),
                    border: OutlineInputBorder(),
                    prefixIcon: Icon(AppIcons.emailOutlined),
                  ),
                  keyboardType: TextInputType.emailAddress,
                  onChanged: (_) => saveFieldValues(),
                ),
                const SizedBox(height: 16),
                const Divider(),
                const SizedBox(height: 8),
                Text(
                  'Fill in the template variables:',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: Colors.grey[300],
                  ),
                ),
                const SizedBox(height: 12),
                
                // Placeholder fields
                ...controllers.entries.map((entry) {
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 12.0),
                    child: TextField(
                      controller: entry.value,
                      decoration: InputDecoration(
                        labelText: entry.key,
                        hintText: 'Enter ${entry.key}',
                        hintStyle: const TextStyle(color: Colors.grey),
                        border: const OutlineInputBorder(),
                      ),
                      onChanged: (_) => saveFieldValues(),
                    ),
                  );
                }),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () {
                saveFieldValues(); // Save before closing
                Navigator.pop(context);
              },
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () {
                final recipient = recipientController.text.trim();
                if (recipient.isEmpty) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Please enter recipient email')),
                  );
                  return;
                }

                final values = <String, String>{};
                for (final entry in controllers.entries) {
                  values[entry.key] = entry.value.text.trim();
                }

                saveFieldValues(); // Save before sending
                Navigator.pop(context);
                _sendEmail(
                  recipient,
                  ccController.text.trim(),
                  bccController.text.trim(),
                  template,
                  values,
                );
              },
              child: const Text('Send Email'),
            ),
          ],
        );
      },
    );
  }

  /// Send email using mailto
  Future<void> _sendEmail(
    String recipient,
    String cc,
    String bcc,
    EmailTemplate template,
    Map<String, String> placeholderValues,
  ) async {
    try {
      final subject = Uri.encodeComponent(template.fillSubjectPlaceholders(placeholderValues));
      final body = Uri.encodeComponent(template.fillPlaceholders(placeholderValues));
      
      // Build mailto URL with CC and BCC if provided
      String mailtoUrl = 'mailto:$recipient?subject=$subject&body=$body';
      
      if (cc.isNotEmpty) {
        mailtoUrl += '&cc=$cc';
      }
      
      if (bcc.isNotEmpty) {
        mailtoUrl += '&bcc=$bcc';
      }
      
      final Uri emailUri = Uri.parse(mailtoUrl);
      
      if (await canLaunchUrl(emailUri)) {
        await launchUrl(emailUri);
      } else {
        throw 'Could not launch email client';
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error sending email: $e')),
        );
      }
    }
  }

  /// Get filtered templates based on search
  List<EmailTemplate> get _filteredTemplates {
    if (_searchQuery.isEmpty) {
      return _templates;
    }
    
    return _templates.where((template) {
      return template.name.toLowerCase().contains(_searchQuery.toLowerCase()) ||
          template.subject.toLowerCase().contains(_searchQuery.toLowerCase());
    }).toList();
  }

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
        title: const Text('Email Templates'),
        actions: [
          // Create template button
          IconButton(
            icon: const Icon(AppIcons.add),
            onPressed: _createTemplate,
            tooltip: 'Create Template',
          ),
          PopupMenuButton(
            icon: const Icon(AppIcons.moreVert),
            onSelected: (value) {
              if (value == 'export') {
                _exportTemplates();
              } else if (value == 'import') {
                _importTemplates();
              }
            },
            itemBuilder: (context) => [
              const PopupMenuItem(
                value: 'export',
                child: Row(
                  children: [
                    Icon(AppIcons.download, size: 18),
                    SizedBox(width: 8),
                    Text('Export Templates'),
                  ],
                ),
              ),
              const PopupMenuItem(
                value: 'import',
                child: Row(
                  children: [
                    Icon(AppIcons.upload, size: 18),
                    SizedBox(width: 8),
                    Text('Import Info'),
                  ],
                ),
              ),
            ],
          ),
          // Settings button
          IconButton(
            icon: const Icon(AppIcons.settings),
            onPressed: () {
              Navigator.pushNamed(context, '/settings');
            },
            tooltip: 'Settings',
          ),
        ],
      ),
      
      // ========================================================================
      // MAIN CONTENT
      // ========================================================================
      body: Column(
        children: [
          // Search bar
          if (_templates.isNotEmpty)
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: TextField(
                onChanged: (value) {
                  setState(() {
                    _searchQuery = value;
                  });
                },
                decoration: InputDecoration(
                  hintText: 'Search templates...',
                  prefixIcon: const Icon(AppIcons.search),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  filled: true,
                  fillColor: Colors.grey.withValues(alpha: 0.1),
                ),
              ),
            ),
          
          // Templates list
          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator())
                : _filteredTemplates.isEmpty
                    ? _buildEmptyState()
                    : RefreshIndicator(
                        onRefresh: _loadTemplates,
                        child: ListView.builder(
                          padding: const EdgeInsets.all(16.0),
                          itemCount: _filteredTemplates.length,
                          itemBuilder: (context, index) {
                            return _buildTemplateCard(_filteredTemplates[index]);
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
      //   onPressed: _createTemplate,
      //   tooltip: 'Create Template',
      //   child: const Icon(Icons.add),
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
            AppIcons.emailOutlined,
            size: 64,
            color: Colors.grey[600],
          ),
          const SizedBox(height: 16),
          Text(
            _searchQuery.isEmpty ? 'No templates yet' : 'No templates found',
            style: TextStyle(
              fontSize: 18,
              color: Colors.grey[400],
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            _searchQuery.isEmpty
                ? 'Create your first email template'
                : 'Try a different search term',
            style: TextStyle(
              fontSize: 14,
              color: Colors.grey[500],
            ),
          ),
          const SizedBox(height: 24),
          ElevatedButton.icon(
            onPressed: _createTemplate,
            icon: const Icon(AppIcons.add),
            label: const Text('Create Template'),
            style: ElevatedButton.styleFrom(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
            ),
          ),
        ],
      ),
    );
  }

  /// Build template card widget
  Widget _buildTemplateCard(EmailTemplate template) {
    return EmailTemplateCard(
      template: template,
      onUse: () => _useTemplate(template),
      onEdit: () => _editTemplate(template),
      onDelete: () => _deleteTemplate(template),
    );
  }
}
