import 'package:five_jars_ultra/features/auth/presentation/manager/session/auth_session_bloc.dart';
import 'package:five_jars_ultra/features/auth/presentation/manager/session/auth_session_state.dart';
import 'package:five_jars_ultra/features/dashboard/presentation/manager/jars_view.dart';
import 'package:five_jars_ultra/features/dashboard/presentation/manager/total_balance_view.dart';
import 'package:five_jars_ultra/shared/adaptive_screen.dart';
import 'package:five_jars_ultra/shared/app_text_styles.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return AdaptiveScreen(desktop: _buildDesktop, mobile: _buildMobile);
  }

  Widget _buildDesktop(BuildContext context, bool isDesktop) {
    final cs = Theme.of(context).colorScheme;
    return Scaffold(
      backgroundColor: cs.surface,
      body: Row(
        children: [
          Expanded(
            child: CustomScrollView(
              slivers: [
                _buildHeader(context),
                const SliverToBoxAdapter(
                  child: Padding(
                    padding: EdgeInsets.symmetric(horizontal: 32),
                    child: TotalBalanceView(),
                  ),
                ),
                SliverPadding(
                  padding: const EdgeInsets.all(32),
                  sliver: JarsView(),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMobile(BuildContext context, bool isDesktop) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final tt = theme.textTheme;

    return Scaffold(
      appBar: AppBar(
        backgroundColor: cs.surface,
        elevation: 0,
        title: Text(
          'My Jars',
          style: tt.headlineMedium?.copyWith(color: cs.onSurface),
        ),
        leading: IconButton(
          icon: const Icon(Icons.menu),
          onPressed: () => Scaffold.of(context).openDrawer(),
        ),
      ),
      body: CustomScrollView(
        slivers: [
          SliverToBoxAdapter(
            child: Padding(
              padding: EdgeInsets.all(16.0),
              child: TotalBalanceView(),
            ),
          ),
          SliverPadding(
            padding: EdgeInsets.all(16),
            sliver: JarsView(), // Mobile List
          ),
        ],
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    final state = context.watch<AuthSessionBloc>().state;
    final String? nickname = switch (state) {
      AuthSessionAuthenticated(:final user) => user.nickname,
      _ => null,
    };

    final cs = Theme.of(context).colorScheme;

    return SliverToBoxAdapter(
      child: Padding(
        padding: const EdgeInsets.all(32.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Welcome back,',
              style: TextStyle(color: cs.onSurfaceVariant, fontSize: 16),
            ),
            Text(
              nickname ?? 'Unknown User',
              style: TextStyle(
                color: cs.onSurface,
                fontFamily: AppTextStyles.titleFont,
                fontSize: 28,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
