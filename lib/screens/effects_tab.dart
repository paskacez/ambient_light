import 'package:flutter/material.dart';

import '../widgets/glass_card.dart';

class EffectsTab extends StatelessWidget {
  const EffectsTab({super.key});

  @override
  Widget build(BuildContext context) => ListView(
        padding: const EdgeInsets.all(16),
        children: [
          GlassCard(
            child:
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('Efekty dynamiczne',
                  style: Theme.of(context).textTheme.titleLarge),
              const SizedBox(height: 8),
              const Text(
                  'Efekty są niedostępne: nie podano identyfikatorów trybów sterownika.'),
              const SizedBox(height: 16),
              GridView.count(
                crossAxisCount: 2,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                crossAxisSpacing: 10,
                mainAxisSpacing: 10,
                childAspectRatio: 1.8,
                children: [
                  for (final name in [
                    'Pulsowanie',
                    'Tęcza',
                    'Stroboskop',
                    'Oddech',
                    'Fala',
                    'Rytm Muzyki'
                  ])
                    Card(
                      color: Colors.white.withOpacity(0.04),
                      child: Center(
                          child: Text(name,
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                  color: Colors.white.withOpacity(0.5)))),
                    ),
                ],
              ),
              const SizedBox(height: 16),
              const Text('Prędkość Animacji'),
              const Slider(value: 50, min: 0, max: 100, onChanged: null),
            ]),
          ),
        ],
      );
}
