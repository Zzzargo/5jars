import 'package:five_jars_ultra/features/settings/presentation/widgets/nickname_form.dart';
import 'package:five_jars_ultra/features/settings/presentation/widgets/password_form.dart';
import 'package:five_jars_ultra/shared/adaptive_screen.dart';
import 'package:material_ui/material_ui.dart';

class SettingsScreen extends StatelessWidget {
  /// On wide windows, keeps the fields from getting too long
  static const double _maxContentWidth = 560;

  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return AdaptiveScreen(desktop: _buildDesktop, mobile: _buildMobile);
  }

  Widget _buildDesktop(BuildContext context, bool isDesktop) {
    final theme = Theme.of(context);

    return Scaffold(
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(32),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Settings',
              style: theme.textTheme.displayMedium?.copyWith(
                color: theme.colorScheme.onSurface,
              ),
            ),
            const SizedBox(height: 24),
            ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: _maxContentWidth),
              child: _buildForms(),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMobile(BuildContext context, bool isDesktop) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;

    return Scaffold(
      appBar: AppBar(
        backgroundColor: cs.surface,
        elevation: 0,
        title: Text(
          'Settings',
          style: theme.textTheme.headlineMedium?.copyWith(color: cs.onSurface),
        ),
        leading: IconButton(
          icon: const Icon(Icons.menu),
          onPressed: () => Scaffold.of(context).openDrawer(),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: _buildForms(),
      ),
    );
  }

  Widget _buildForms() {
    return const Column(
      children: [NicknameForm(), SizedBox(height: 16), PasswordForm()],
    );
  }
}
