import 'package:flutter/material.dart';

import '../models/app_tour_step.dart';

class AppTourCoachCard extends StatelessWidget {
  final AppTourStep step;
  final int currentStepIndex;
  final int totalSteps;
  final VoidCallback onNext;
  final VoidCallback onBack;
  final VoidCallback onSkip;

  const AppTourCoachCard({
    super.key,
    required this.step,
    required this.currentStepIndex,
    required this.totalSteps,
    required this.onNext,
    required this.onBack,
    required this.onSkip,
  });

  bool get isFirstStep {
    return currentStepIndex == 0;
  }

  bool get shouldMoveAboveMainAction {
    return step.requiresUserAction;
  }

  String get primaryButtonText {
    if (step.requiresUserAction) {
      return 'Thao tác trên app';
    }

    return step.primaryActionLabel;
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Positioned(
      left: 16,
      right: 16,
      top: shouldMoveAboveMainAction ? 88 : null,
      bottom: shouldMoveAboveMainAction ? null : 92,
      child: SafeArea(
        top: false,
        bottom: !shouldMoveAboveMainAction,
        child: Material(
          type: MaterialType.transparency,
          child: DecoratedBox(
            key: const Key('app_tour_coach_card_surface'),
            decoration: BoxDecoration(
              color: colorScheme.surface,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: colorScheme.outlineVariant),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.20),
                  blurRadius: 18,
                  offset: const Offset(0, 8),
                ),
              ],
            ),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    children: [
                      CircleAvatar(
                        backgroundColor: colorScheme.primaryContainer,
                        foregroundColor: colorScheme.onPrimaryContainer,
                        child: Icon(step.icon),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          step.title,
                          style: TextStyle(
                            color: colorScheme.onSurface,
                            fontSize: 17,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      Text(
                        '${currentStepIndex + 1}/$totalSteps',
                        style: TextStyle(
                          fontWeight: FontWeight.w700,
                          color: colorScheme.primary,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Text(
                    step.message,
                    style: TextStyle(
                      height: 1.45,
                      color: colorScheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 14),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(999),
                    child: LinearProgressIndicator(
                      value: (currentStepIndex + 1) / totalSteps,
                      minHeight: 6,
                    ),
                  ),
                  const SizedBox(height: 14),
                  Row(
                    children: [
                      TextButton(
                        onPressed: onSkip,
                        child: const Text('Bỏ qua'),
                      ),
                      const Spacer(),
                      if (!isFirstStep)
                        TextButton(
                          onPressed: onBack,
                          child: const Text('Quay lại'),
                        ),
                      const SizedBox(width: 8),
                      FilledButton(
                        onPressed: step.requiresUserAction ? null : onNext,
                        child: Text(
                          primaryButtonText,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
