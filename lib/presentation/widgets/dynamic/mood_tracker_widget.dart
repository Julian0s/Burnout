import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/constants/app_constants.dart';
import '../../../data/models/mood_entry.dart';
import '../../../data/services/storage_service.dart';

class MoodTrackerWidget extends ConsumerStatefulWidget {
  final Function(int level)? onSubmit;

  const MoodTrackerWidget({
    super.key,
    this.onSubmit,
  });

  @override
  ConsumerState<MoodTrackerWidget> createState() => _MoodTrackerWidgetState();
}

class _MoodTrackerWidgetState extends ConsumerState<MoodTrackerWidget> {
  int _selectedMood = 5;
  bool _isSubmitted = false;

  Future<void> _submitMood() async {
    final entry = MoodEntry(level: _selectedMood);
    await StorageService.saveMoodEntry(entry);

    setState(() {
      _isSubmitted = true;
    });

    widget.onSubmit?.call(_selectedMood);
  }

  String _getMoodLabel(AppLocalizations l10n, int level) {
    if (level <= 2) return l10n.moodTrackerVeryBad;
    if (level <= 4) return l10n.moodTrackerBad;
    if (level <= 6) return l10n.moodTrackerNeutral;
    if (level <= 8) return l10n.moodTrackerGood;
    return l10n.moodTrackerVeryGood;
  }

  IconData _getMoodIcon(int level) {
    if (level <= 2) return Icons.sentiment_very_dissatisfied;
    if (level <= 4) return Icons.sentiment_dissatisfied;
    if (level <= 6) return Icons.sentiment_neutral;
    if (level <= 8) return Icons.sentiment_satisfied;
    return Icons.sentiment_very_satisfied;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    if (_isSubmitted) {
      return Card(
        margin: const EdgeInsets.symmetric(vertical: 8),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            children: [
              Icon(
                Icons.check_circle,
                size: 48,
                color: AppTheme.moodVeryGood,
              ),
              const SizedBox(height: 12),
              Text(
                'Thank you for sharing!',
                style: Theme.of(context).textTheme.titleMedium,
              ),
            ],
          ),
        ),
      );
    }

    return Card(
      margin: const EdgeInsets.symmetric(vertical: 8),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            Text(
              l10n.moodTrackerTitle,
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 8),
            Text(
              l10n.moodTrackerSubtitle,
              style: Theme.of(context).textTheme.bodyMedium,
            ),
            const SizedBox(height: 24),
            Icon(
              _getMoodIcon(_selectedMood),
              size: 64,
              color: AppTheme.getMoodColor(_selectedMood),
            ),
            const SizedBox(height: 12),
            Text(
              _getMoodLabel(l10n, _selectedMood),
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    color: AppTheme.getMoodColor(_selectedMood),
                    fontWeight: FontWeight.w600,
                  ),
            ),
            const SizedBox(height: 24),
            Row(
              children: [
                Text(
                  '1',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
                Expanded(
                  child: Slider(
                    value: _selectedMood.toDouble(),
                    min: AppConstants.minMoodLevel.toDouble(),
                    max: AppConstants.maxMoodLevel.toDouble(),
                    divisions: 9,
                    activeColor: AppTheme.getMoodColor(_selectedMood),
                    onChanged: (value) {
                      setState(() {
                        _selectedMood = value.round();
                      });
                    },
                  ),
                ),
                Text(
                  '10',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ],
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: _submitMood,
              child: Text(l10n.moodTrackerSubmit),
            ),
          ],
        ),
      ),
    );
  }
}
