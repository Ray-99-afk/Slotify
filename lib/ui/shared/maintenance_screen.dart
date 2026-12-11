import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class MaintenanceScreen extends StatelessWidget {
  const MaintenanceScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(32.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(
                Icons.build_circle_outlined,
                size: 100,
                color: Color(0xFF3B82F6),
              ),
              const SizedBox(height: 32),
              Text(
                'We\'ll be back soon!',
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
              ),
              const SizedBox(height: 16),
              Text(
                'Slotify is currently undergoing scheduled maintenance. We expect to be back online shortly. Thank you for your patience.',
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                      height: 1.5,
                      color: Theme.of(context).colorScheme.onSurface.withOpacity(0.7),
                    ),
              ),
              const SizedBox(height: 48),
              const CircularProgressIndicator(strokeWidth: 3),
              const SizedBox(height: 48),
              // Secret admin bypass
              GestureDetector(
                onLongPress: () {
                  context.go('/admin');
                },
                child: const Opacity(
                  opacity: 0.1,
                  child: Icon(Icons.admin_panel_settings),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
