import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path/path.dart' as p;

import '../../../core/constants/app_constants.dart';
import '../../../core/di/repository_providers.dart';
import '../../../core/di/usecase_providers.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/theme/brand_widgets.dart';
import '../../../domain/entities/batch_progress.dart';
import '../../../domain/entities/background_profile.dart';
import '../../../domain/entities/enums.dart';
import '../../shared/cover_image_card.dart';
import '../../shared/navigation/navigation_dialogs.dart';
import '../../shared/navigation/processing_status.dart';
import 'batch_controller.dart';
import 'batch_state.dart';

/// Batch mode — add up to 50 files, pick one profile, process them all
/// sequentially (SRS §15).
///
/// Run state lives in [batchControllerProvider], not this widget: leaving the
/// screen mid-run (back button, switching tabs) doesn't cancel the batch —
/// it keeps processing and posts a notification when it's done.
class BatchScreen extends ConsumerWidget {
  const BatchScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(batchControllerProvider);
    final profilesAsync = ref.watch(profilesProvider);
    final profiles = profilesAsync.valueOrNull ?? const <BackgroundProfile>[];

    return Scaffold(
      appBar: AppBar(title: const Text('Batch processing')),
      body: Padding(
        padding: const EdgeInsets.all(Spacing.md),
        child: state.running || state.progress != null
            ? _ProgressView(state: state)
            : _SelectionView(state: state, profiles: profiles),
      ),
    );
  }
}

class _SelectionView extends ConsumerWidget {
  const _SelectionView({required this.state, required this.profiles});

  final BatchState state;
  final List<BackgroundProfile> profiles;

  BackgroundProfile? _selected() {
    for (final pr in profiles) {
      if (pr.id == state.profileId) return pr;
    }
    return null;
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final controller = ref.read(batchControllerProvider.notifier);
    final selected = _selected();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: Text('Files (${state.files.length}/${AppConstants.maxBatchFiles})',
                  style: Theme.of(context).textTheme.titleMedium),
            ),
            TextButton.icon(
              onPressed: state.files.length >= AppConstants.maxBatchFiles ? null : controller.addFiles,
              icon: const Icon(Icons.add),
              label: const Text('Add files'),
            ),
          ],
        ),
        const SizedBox(height: Spacing.sm),
        Expanded(
          child: state.files.isEmpty
              ? const Center(child: Text('No files added yet. Tap “Add files”.'))
              : ListView.separated(
                  itemCount: state.files.length,
                  separatorBuilder: (_, _) => const Divider(height: 1),
                  itemBuilder: (context, i) => ListTile(
                    dense: true,
                    leading: const Icon(Icons.audio_file_outlined),
                    title: Text(state.files[i].name, maxLines: 1, overflow: TextOverflow.ellipsis),
                    trailing: IconButton(
                      icon: const Icon(Icons.close),
                      onPressed: () => controller.removeFileAt(i),
                    ),
                  ),
                ),
        ),
        const SizedBox(height: Spacing.md),
        DropdownButtonFormField<String>(
          initialValue: selected?.id,
          decoration: const InputDecoration(
            labelText: 'Background music profile',
            prefixIcon: Icon(Icons.tune),
          ),
          items: [
            for (final pr in profiles) DropdownMenuItem(value: pr.id, child: Text(pr.name)),
          ],
          onChanged: (id) {
            if (id != null) controller.selectProfile(id);
          },
        ),
        const SizedBox(height: Spacing.md),
        CoverImageCard(
          path: state.thumbnailPath,
          onPick: controller.pickThumbnail,
          onClear: controller.clearThumbnail,
        ),
        const SizedBox(height: Spacing.md),
        FilledButton.icon(
          onPressed: (state.files.isNotEmpty && selected != null)
              ? () {
                  if (anyEngineActive(ref)) {
                    showAlreadyRunningMessage(context);
                  } else {
                    controller.start(selected);
                  }
                }
              : null,
          icon: const Icon(Icons.auto_fix_high),
          label: Text('Apply to ${state.files.length} file${state.files.length == 1 ? '' : 's'}'),
        ),
      ],
    );
  }
}

class _ProgressView extends ConsumerWidget {
  const _ProgressView({required this.state});

  final BatchState state;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final pr = state.progress;
    if (pr == null) {
      return const Center(child: CircularProgressIndicator());
    }
    if (pr.done) return _Summary(state: state, pr: pr);

    final files = state.files;
    final fileName = pr.currentIndex < files.length ? files[pr.currentIndex].name : '';
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('${(pr.overall * 100).toStringAsFixed(0)}% overall',
            style: Theme.of(context).textTheme.headlineSmall),
        const SizedBox(height: Spacing.sm),
        LinearProgressIndicator(value: pr.overall),
        const SizedBox(height: Spacing.lg),
        Text('File ${pr.currentIndex + 1} of ${pr.total}',
            style: Theme.of(context).textTheme.titleSmall),
        const SizedBox(height: Spacing.xs),
        Text(fileName, maxLines: 1, overflow: TextOverflow.ellipsis),
        const SizedBox(height: Spacing.xs),
        Text(pr.currentStage.label,
            style: TextStyle(color: Theme.of(context).colorScheme.primary)),
        const SizedBox(height: Spacing.sm),
        LinearProgressIndicator(
            value: pr.currentFileProgress == 0 ? null : pr.currentFileProgress),
        const SizedBox(height: Spacing.lg),
        Expanded(child: _ResultsList(pr: pr)),
        Center(
          child: TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Continue in background'),
          ),
        ),
      ],
    );
  }
}

class _Summary extends ConsumerWidget {
  const _Summary({required this.state, required this.pr});

  final BatchState state;
  final BatchProgress pr;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        GlassCard(
          child: Padding(
            padding: const EdgeInsets.all(Spacing.md),
            child: Row(
              children: [
                Icon(Icons.task_alt, color: Theme.of(context).colorScheme.primary),
                const SizedBox(width: Spacing.md),
                Expanded(
                  child: Text(
                    'Done — ${pr.successCount} succeeded'
                    '${pr.failureCount > 0 ? ', ${pr.failureCount} failed' : ''}',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: Spacing.md),
        Expanded(child: _ResultsList(pr: pr)),
        const SizedBox(height: Spacing.md),
        FilledButton(
          onPressed: () {
            ref.read(batchControllerProvider.notifier).reset();
            Navigator.of(context).pop();
          },
          child: const Text('Done'),
        ),
      ],
    );
  }
}

class _ResultsList extends ConsumerWidget {
  const _ResultsList({required this.pr});

  final BatchProgress pr;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final scheme = Theme.of(context).colorScheme;
    return ListView(
      children: [
        for (final r in pr.completed)
          ListTile(
            dense: true,
            leading: Icon(
              r.status == JobStatus.success ? Icons.check_circle : Icons.error,
              color: r.status == JobStatus.success ? scheme.primary : scheme.error,
            ),
            title: Text(r.file.name, maxLines: 1, overflow: TextOverflow.ellipsis),
            subtitle: r.status == JobStatus.success
                ? Text(p.basename(r.outputPath ?? ''))
                : Text(r.error ?? 'Failed', style: TextStyle(color: scheme.error)),
            trailing: r.status == JobStatus.success && r.outputPath != null
                ? IconButton(
                    icon: const Icon(Icons.open_in_new),
                    onPressed: () => ref.read(openFileServiceProvider).open(r.outputPath!),
                  )
                : null,
          ),
      ],
    );
  }
}
