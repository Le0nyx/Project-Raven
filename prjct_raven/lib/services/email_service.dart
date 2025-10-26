import 'dart:io';
import 'dart:convert';
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/email_template.dart';

/// Service for managing email templates
/// Handles template storage, retrieval, and form field persistence
class EmailService {
  static const String _fileName = 'email_templates.json';
  
  /// Load all email templates from file storage
  Future<List<EmailTemplate>> loadTemplates() async {
    try {
      final directory = await getApplicationDocumentsDirectory();
      final file = File('${directory.path}/$_fileName');
      
      if (await file.exists()) {
        final contents = await file.readAsString();
        final List<dynamic> jsonList = json.decode(contents);
        return jsonList.map((json) => EmailTemplate.fromJson(json)).toList();
      }
      
      // Return empty list if file doesn't exist
      return [];
    } catch (e) {
      throw Exception('Error loading templates: $e');
    }
  }

  /// Save all templates to file storage
  Future<void> saveTemplates(List<EmailTemplate> templates) async {
    try {
      final directory = await getApplicationDocumentsDirectory();
      final file = File('${directory.path}/$_fileName');
      
      final jsonList = templates.map((template) => template.toJson()).toList();
      await file.writeAsString(json.encode(jsonList));
    } catch (e) {
      throw Exception('Error saving templates: $e');
    }
  }

  /// Save a single template (updates existing or adds new)
  Future<void> saveTemplate(EmailTemplate template, List<EmailTemplate> allTemplates) async {
    final index = allTemplates.indexWhere((t) => t.id == template.id);
    if (index != -1) {
      allTemplates[index] = template;
    } else {
      allTemplates.add(template);
    }
    await saveTemplates(allTemplates);
  }

  /// Delete a template by ID
  Future<void> deleteTemplate(String templateId, List<EmailTemplate> allTemplates) async {
    allTemplates.removeWhere((t) => t.id == templateId);
    await saveTemplates(allTemplates);
  }

  /// Get a template by ID
  EmailTemplate? getTemplateById(String templateId, List<EmailTemplate> templates) {
    try {
      return templates.firstWhere((t) => t.id == templateId);
    } catch (e) {
      return null;
    }
  }

  /// Export templates as JSON string
  Future<String> exportTemplates(List<EmailTemplate> templates) async {
    final jsonList = templates.map((template) => template.toJson()).toList();
    return const JsonEncoder.withIndent('  ').convert(jsonList);
  }

  /// Import templates from JSON string
  Future<int> importTemplates(String jsonString) async {
    try {
      final List<dynamic> jsonList = json.decode(jsonString);
      final newTemplates = jsonList.map((json) => EmailTemplate.fromJson(json)).toList();
      
      // Load existing templates
      final existingTemplates = await loadTemplates();
      
      // Add only templates with unique IDs
      int imported = 0;
      for (final template in newTemplates) {
        if (!existingTemplates.any((t) => t.id == template.id)) {
          existingTemplates.add(template);
          imported++;
        }
      }
      
      // Save merged list
      await saveTemplates(existingTemplates);
      return imported;
    } catch (e) {
      throw Exception('Error importing templates: $e');
    }
  }

  // ============================================================================
  // FORM FIELD PERSISTENCE (SharedPreferences)
  // ============================================================================

  /// Load saved form field values for a template
  Future<Map<String, String>> loadFormFields(String templateId) async {
    final prefs = await SharedPreferences.getInstance();
    return {
      'recipient': prefs.getString('email_recipient_$templateId') ?? '',
      'cc': prefs.getString('email_cc_$templateId') ?? '',
      'bcc': prefs.getString('email_bcc_$templateId') ?? '',
    };
  }

  /// Save form field values for a template
  Future<void> saveFormFields(String templateId, {
    required String recipient,
    required String cc,
    required String bcc,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('email_recipient_$templateId', recipient);
    await prefs.setString('email_cc_$templateId', cc);
    await prefs.setString('email_bcc_$templateId', bcc);
  }

  /// Load saved placeholder values for a template
  Future<Map<String, String>> loadPlaceholderValues(String templateId, List<String> placeholders) async {
    final prefs = await SharedPreferences.getInstance();
    final values = <String, String>{};
    
    for (final placeholder in placeholders) {
      values[placeholder] = prefs.getString('email_placeholder_${templateId}_$placeholder') ?? '';
    }
    
    return values;
  }

  /// Save placeholder values for a template
  Future<void> savePlaceholderValues(String templateId, Map<String, String> values) async {
    final prefs = await SharedPreferences.getInstance();
    
    for (final entry in values.entries) {
      await prefs.setString('email_placeholder_${templateId}_${entry.key}', entry.value);
    }
  }
}
