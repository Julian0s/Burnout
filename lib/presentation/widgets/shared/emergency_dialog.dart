import 'package:flutter/material.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../core/constants/app_constants.dart';

class EmergencyDialog extends StatelessWidget {
  const EmergencyDialog({super.key});

  Future<void> _launchUrl(String url) async {
    final uri = Uri.parse(url);
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return AlertDialog(
      title: Row(
        children: [
          const Icon(Icons.emergency, color: Colors.red),
          const SizedBox(width: 12),
          Expanded(child: Text(l10n.emergencyTitle)),
        ],
      ),
      content: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              l10n.emergencySubtitle,
              style: Theme.of(context).textTheme.bodyLarge,
            ),
            const SizedBox(height: 20),
            _HotlineItem(
              country: 'USA',
              number: '988',
              description: 'Suicide & Crisis Lifeline',
              onTap: () => _launchUrl('tel:988'),
            ),
            const SizedBox(height: 12),
            _HotlineItem(
              country: 'Brazil',
              number: '188',
              description: 'CVV - Centro de Valorização da Vida',
              onTap: () => _launchUrl('tel:188'),
            ),
            const SizedBox(height: 12),
            _HotlineItem(
              country: 'UK',
              number: '116 123',
              description: 'Samaritans',
              onTap: () => _launchUrl('tel:116123'),
            ),
            const SizedBox(height: 12),
            _HotlineItem(
              country: 'International',
              number: 'findahelpline.com',
              description: 'Find local resources',
              onTap: () => _launchUrl('https://findahelpline.com'),
            ),
            const SizedBox(height: 20),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.blue.withOpacity(0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                'You are not alone. Professional help is available 24/7.',
                style: TextStyle(
                  color: Colors.blue.shade700,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(l10n.emergencyClose),
        ),
      ],
    );
  }
}

class _HotlineItem extends StatelessWidget {
  final String country;
  final String number;
  final String description;
  final VoidCallback onTap;

  const _HotlineItem({
    required this.country,
    required this.number,
    required this.description,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          border: Border.all(color: Colors.grey.withOpacity(0.3)),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    country,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 14,
                    ),
                  ),
                  Text(
                    description,
                    style: TextStyle(
                      fontSize: 12,
                      color: Colors.grey.shade600,
                    ),
                  ),
                ],
              ),
            ),
            Text(
              number,
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 16,
                color: Colors.red,
              ),
            ),
            const SizedBox(width: 8),
            const Icon(Icons.phone, color: Colors.red, size: 20),
          ],
        ),
      ),
    );
  }
}
