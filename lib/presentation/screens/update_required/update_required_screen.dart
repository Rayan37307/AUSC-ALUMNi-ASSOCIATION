import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../core/theme/app_colors.dart';
import '../../../data/services/version_gate_service.dart';

/// Full-screen blocker shown when the installed build is below the
/// minimum in the `app_version` table. There is no way past it except
/// updating; a patched copy that removes the gate is still served by the
/// backend, which is why this is a soft block.
class UpdateRequiredScreen extends StatelessWidget {
  const UpdateRequiredScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final gate = VersionGateService.instance;
    final textTheme = Theme.of(context).textTheme;
    return Scaffold(
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 420),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.system_update_rounded, size: 64, color: AppColors.primary),
                const SizedBox(height: 16),
                Text(
                  'Update required',
                  style: textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w700),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 8),
                const Text(
                  'This version of the app is no longer supported. '
                  'Please update to the latest version to continue.',
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 16),
                Text(
                  'Your version: ${gate.currentVersionCode} · '
                  'Minimum required: ${gate.minimumVersionCode}',
                  style: textTheme.bodySmall,
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 24),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton.icon(
                    onPressed: () => launchUrl(
                      Uri.parse(VersionGateService.playUrl),
                      mode: LaunchMode.externalApplication,
                    ),
                    icon: const Icon(Icons.play_circle_outline_rounded),
                    label: const Text('Update on Google Play'),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
