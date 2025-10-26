import 'package:flutter/material.dart';
import '../../config/theme_config.dart';

/// Template page - serves as a placeholder and example page structure
class MainPageTemplate extends StatelessWidget {
  const MainPageTemplate({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // ========================================================================
      // APP BAR WITH SETTINGS BUTTON
      // ========================================================================
      appBar: AppBar(
        title: const Text('Project Raven'),
        actions: [
          // Settings button in top-right corner
          IconButton(
            icon: const Icon(Icons.settings),
            onPressed: () {
              Navigator.pushNamed(context, '/settings');
            },
          ),
        ],
      ),
      // ========================================================================
      // MAIN CONTENT AREA
      // ========================================================================
      body: Center(
        child: SingleChildScrollView(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: <Widget>[
              // ================================================================
              // WELCOME SECTION
              // ================================================================

              // App icon/logo
              const Icon(
                Icons.science,
                size: 100,
                color: ThemeConfig.accentColor,
              ),
              const SizedBox(height: 20),

              // Main welcome title
              const Text(
                'Welcome to Project Raven',
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: ThemeConfig.textColor,
                ),
              ),
              const SizedBox(height: 10),

              // Page description
              const Text(
                'First Time Setup',
                style: TextStyle(
                  fontSize: 18,
                  color: ThemeConfig.orangeAccent,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: 40),

              // ================================================================
              // FIRST-TIME SETUP CARD
              // ================================================================
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(20.0),
                  child: Column(
                    children: [
                      // First-time message
                      const Icon(
                        Icons.info_outline,
                        size: 40,
                        color: ThemeConfig.orangeAccent,
                      ),
                      const SizedBox(height: 12),
                      const Text(
                        'Welcome! This is your first time here.',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 8),
                      const Text(
                        'Please go to Settings and choose your preferred starting page.',
                        style: TextStyle(fontSize: 14, color: ThemeConfig.secondaryTextColor),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 16),

                      // Quick settings button
                      ElevatedButton.icon(
                        onPressed: () {
                          Navigator.pushNamed(context, '/settings');
                        },
                        icon: const Icon(Icons.settings),
                        label: const Text('Go to Settings'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: ThemeConfig.accentColor,
                          foregroundColor: ThemeConfig.backgroundColor,
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 20),

              // ================================================================
              // AVAILABLE PAGES INFO
              // ================================================================
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    children: [
                      const Text(
                        'Available Pages:',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                          color: ThemeConfig.accentColor,
                        ),
                      ),
                      const SizedBox(height: 8),
                      const Text(
                        '• Template Page (this page)\n'
                        '• Markdown Editor (for writing docs)\n'
                        '• Daily Goals (track gym, duolingo, etc.)',
                        style: TextStyle(fontSize: 12, color: ThemeConfig.secondaryTextColor),
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
