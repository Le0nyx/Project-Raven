import 'package:flutter/material.dart';

/// Static class for rendering markdown content to Flutter widgets
class MarkdownRenderer {
  // Private constructor to prevent instantiation
  MarkdownRenderer._();

  /// Build styled markdown content from raw markdown string
  static Widget buildMarkdownContent(String content) {
    final lines = content.split('\n');
    final List<Widget> widgets = [];
    
    for (int i = 0; i < lines.length; i++) {
      final line = lines[i];
      
      if (line.trim().isEmpty) {
        widgets.add(const SizedBox(height: 8));
        continue;
      }
      
      // Headers
      if (line.startsWith('# ')) {
        widgets.add(_buildHeader(line.substring(2), 1));
      } else if (line.startsWith('## ')) {
        widgets.add(_buildHeader(line.substring(3), 2));
      } else if (line.startsWith('### ')) {
        widgets.add(_buildHeader(line.substring(4), 3));
      } else if (line.startsWith('#### ')) {
        widgets.add(_buildHeader(line.substring(5), 4));
      } else if (line.startsWith('##### ')) {
        widgets.add(_buildHeader(line.substring(6), 5));
      } else if (line.startsWith('###### ')) {
        widgets.add(_buildHeader(line.substring(7), 6));
      }
      // Code blocks
      else if (line.trim().startsWith('```')) {
        final codeLines = <String>[];
        i++; // Skip the opening ```
        while (i < lines.length && !lines[i].trim().startsWith('```')) {
          codeLines.add(lines[i]);
          i++;
        }
        widgets.add(_buildCodeBlock(codeLines.join('\n')));
      }
      // Blockquotes
      else if (line.trim().startsWith('> ')) {
        widgets.add(_buildBlockquote(line.substring(line.indexOf('> ') + 2)));
      }
      // Lists
      else if (RegExp(r'^\s*[-*+]\s+').hasMatch(line)) {
        widgets.add(_buildListItem(line.replaceFirst(RegExp(r'^\s*[-*+]\s+'), '')));
      }
      else if (RegExp(r'^\s*\d+\.\s+').hasMatch(line)) {
        widgets.add(_buildNumberedListItem(line.replaceFirst(RegExp(r'^\s*\d+\.\s+'), '')));
      }
      // Horizontal rule
      else if (RegExp(r'^\s*[-*]{3,}\s*$').hasMatch(line)) {
        widgets.add(_buildHorizontalRule());
      }
      // Regular paragraph
      else {
        widgets.add(_buildParagraph(line));
      }
      
      widgets.add(const SizedBox(height: 8));
    }
    
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: widgets,
    );
  }
  
  static Widget _buildHeader(String text, int level) {
    final sizes = [24.0, 22.0, 20.0, 18.0, 16.0, 14.0];
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Text(
        _processInlineMarkdown(text),
        style: TextStyle(
          fontSize: sizes[level - 1],
          fontWeight: FontWeight.bold,
          color: Colors.white,
        ),
      ),
    );
  }
  
  static Widget _buildParagraph(String text) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4.0),
      child: RichText(
        text: _buildStyledText(text),
      ),
    );
  }
  
  static Widget _buildCodeBlock(String code) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.symmetric(vertical: 8.0),
      padding: const EdgeInsets.all(12.0),
      decoration: BoxDecoration(
        color: Colors.grey[800],
        borderRadius: BorderRadius.circular(8.0),
        border: Border.all(color: Colors.grey[600]!),
      ),
      child: Text(
        code,
        style: const TextStyle(
          fontFamily: 'monospace',
          fontSize: 14,
          color: Colors.white,
        ),
      ),
    );
  }
  
  static Widget _buildBlockquote(String text) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.symmetric(vertical: 8.0),
      padding: const EdgeInsets.all(12.0),
      decoration: BoxDecoration(
        color: Colors.blue[900]?.withValues(alpha: 0.3),
        border: Border(
          left: BorderSide(color: Colors.blue[400]!, width: 4),
        ),
      ),
      child: RichText(
        text: _buildStyledText(text),
      ),
    );
  }
  
  static Widget _buildListItem(String text) {
    return Padding(
      padding: const EdgeInsets.only(left: 16.0, bottom: 4.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '• ',
            style: TextStyle(
              fontSize: 16,
              color: Colors.grey[600],
              fontWeight: FontWeight.bold,
            ),
          ),
          Expanded(
            child: RichText(
              text: _buildStyledText(text),
            ),
          ),
        ],
      ),
    );
  }
  
  static Widget _buildNumberedListItem(String text) {
    return Padding(
      padding: const EdgeInsets.only(left: 16.0, bottom: 4.0),
      child: RichText(
        text: _buildStyledText(text),
      ),
    );
  }
  
  static Widget _buildHorizontalRule() {
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 16.0),
      height: 1,
      color: Colors.grey[600],
    );
  }
  
  /// Process inline markdown and return styled TextSpan
  static TextSpan _buildStyledText(String text) {
    final List<TextSpan> spans = [];
    final RegExp boldPattern = RegExp(r'\*\*(.*?)\*\*');
    final RegExp italicPattern = RegExp(r'\*(.*?)\*');
    final RegExp codePattern = RegExp(r'`([^`]+)`');
    final RegExp linkPattern = RegExp(r'\[([^\]]+)\]\([^\)]+\)');
    
    int lastEnd = 0;
    
    // Find all matches and sort by position
    final List<RegExpMatch> allMatches = [];
    allMatches.addAll(boldPattern.allMatches(text));
    allMatches.addAll(italicPattern.allMatches(text));
    allMatches.addAll(codePattern.allMatches(text));
    allMatches.addAll(linkPattern.allMatches(text));
    
    // Sort matches by start position
    allMatches.sort((a, b) => a.start.compareTo(b.start));
    
    for (final match in allMatches) {
      // Add text before match
      if (match.start > lastEnd) {
        spans.add(TextSpan(
          text: text.substring(lastEnd, match.start),
          style: const TextStyle(color: Colors.white, fontSize: 14),
        ));
      }
      
      // Add styled match
      final matchText = match.group(0)!;
      if (boldPattern.hasMatch(matchText)) {
        spans.add(TextSpan(
          text: match.group(1)!,
          style: const TextStyle(
            fontWeight: FontWeight.bold,
            color: Colors.white,
            fontSize: 14,
          ),
        ));
      } else if (italicPattern.hasMatch(matchText) && !boldPattern.hasMatch(matchText)) {
        spans.add(TextSpan(
          text: match.group(1)!,
          style: const TextStyle(
            fontStyle: FontStyle.italic,
            color: Colors.white,
            fontSize: 14,
          ),
        ));
      } else if (codePattern.hasMatch(matchText)) {
        spans.add(TextSpan(
          text: match.group(1)!,
          style: TextStyle(
            fontFamily: 'monospace',
            backgroundColor: Colors.grey[700],
            color: Colors.red[300],
            fontSize: 14,
          ),
        ));
      } else if (linkPattern.hasMatch(matchText)) {
        spans.add(TextSpan(
          text: match.group(1)!,
          style: TextStyle(
            color: Colors.blue[300],
            decoration: TextDecoration.underline,
            fontSize: 14,
          ),
        ));
      }
      
      lastEnd = match.end;
    }
    
    // Add remaining text
    if (lastEnd < text.length) {
      spans.add(TextSpan(
        text: text.substring(lastEnd),
        style: const TextStyle(color: Colors.white, fontSize: 14),
      ));
    }
    
    return TextSpan(children: spans.isEmpty ? [const TextSpan(
      text: '',
      style: TextStyle(color: Colors.white, fontSize: 14),
    )] : spans);
  }
  
  /// Process simple inline markdown for headers
  static String _processInlineMarkdown(String text) {
    return text
        .replaceAll(RegExp(r'\*\*(.*?)\*\*'), r'$1')
        .replaceAll(RegExp(r'\*(.*?)\*'), r'$1')
        .replaceAll(RegExp(r'`([^`]+)`'), r'$1');
  }
}
