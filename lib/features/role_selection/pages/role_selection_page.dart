import 'package:flutter/material.dart';

import '../../../shared/constants/routes.dart';
import '../../../shared/widgets/app_card.dart';

class RoleSelectionPage extends StatelessWidget {
  const RoleSelectionPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        actions: [
          IconButton(
            tooltip: 'Einstellungen',
            onPressed: () => Navigator.pushNamed(context, Routes.settings),
            icon: const Icon(Icons.settings_outlined),
          ),
        ],
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 520),
            child: Padding(
              padding: const EdgeInsets.all(10),
              child: AppCard(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Image.asset(
                      'assets/images/orderflow_logo.png',
                      height: 160,
                      fit: BoxFit.contain,
                    ),
                    Text(
                      'Arbeitsbereich auswaehlen',
                      style: Theme.of(context).textTheme.headlineSmall,
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Wo arbeitest du?',
                      style: Theme.of(context).textTheme.bodyMedium,
                      textAlign: TextAlign.center,
                    ),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        FilledButton.icon(
                          onPressed: () {
                            Navigator.pushReplacementNamed(
                              context,
                              Routes.cashRegisterStartup,
                            );
                          },
                          icon: const Icon(Icons.point_of_sale_outlined),
                          label: const Text('Kassa'),
                        ),
                        const SizedBox(width: 12),
                        FilledButton.tonalIcon(
                          onPressed: () {
                            Navigator.pushReplacementNamed(
                              context,
                              Routes.cocktailBar,
                            );
                          },
                          icon: const Icon(Icons.local_bar_outlined),
                          label: const Text('Bar'),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
