import 'package:five_jars_ultra/features/auth/presentation/manager/session/auth_session_bloc.dart';
import 'package:five_jars_ultra/features/auth/presentation/manager/session/auth_session_state.dart';
import 'package:five_jars_ultra/features/dashboard/presentation/manager/jars_view.dart';
import 'package:five_jars_ultra/features/dashboard/presentation/manager/total_balance_view.dart';
import 'package:five_jars_ultra/features/transactions/presentation/manager/latest_transactions_view.dart';
import 'package:five_jars_ultra/shared/adaptive_screen.dart';
import 'package:five_jars_ultra/shared/app_text_styles.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class DashboardScreen extends StatelessWidget {
  /// From this width, without the sidebar, the latest transactions fit next to
  /// the total
  static const double _wideContent = 860;

  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return AdaptiveScreen(desktop: _buildDesktop, mobile: _buildMobile);
  }

  Widget _buildDesktop(BuildContext context, bool isDesktop) {
    final cs = Theme.of(context).colorScheme;
    return Scaffold(
      backgroundColor: cs.surface,
      body: LayoutBuilder(
        builder: (context, constraints) {
          final isWide = constraints.maxWidth >= _wideContent;

          return CustomScrollView(
            slivers: [
              _buildHeader(context),
              SliverPadding(
                padding: const EdgeInsets.symmetric(horizontal: 32),
                sliver: SliverToBoxAdapter(
                  child: isWide ? _buildWideTop() : const TotalBalanceView(),
                ),
              ),
              const SliverPadding(
                padding: EdgeInsets.all(32),
                sliver: JarsView(),
              ),
              if (!isWide)
                const SliverPadding(
                  padding: EdgeInsets.fromLTRB(32, 0, 32, 32),
                  sliver: SliverToBoxAdapter(child: LatestTransactionsView()),
                ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildWideTop() {
    // Both cards get the height of the taller one
    return const IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(flex: 3, child: TotalBalanceView()),
          SizedBox(width: 16),
          Expanded(flex: 2, child: LatestTransactionsView()),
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
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
              child: _buildMobileGreeting(context),
            ),
          ),
          const SliverToBoxAdapter(
            child: Padding(
              padding: EdgeInsets.all(16.0),
              child: TotalBalanceView(),
            ),
          ),
          SliverPadding(
            padding: EdgeInsets.all(16),
            sliver: JarsView(), // Mobile List
          ),
          SliverPadding(
            padding: EdgeInsets.all(16),
            sliver: SliverToBoxAdapter(child: LatestTransactionsView()),
          ),
        ],
      ),
    );
  }

  String _watchNickname(BuildContext context) {
    return switch (context.watch<AuthSessionBloc>().state) {
      AuthSessionAuthenticated(:final user) => user.nickname,
      _ => 'Unknown User',
    };
  }

  /// The welcome message on phones, smaller to leave room for the jars
  Widget _buildMobileGreeting(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;

    return Text.rich(
      TextSpan(
        text: 'Welcome back, ',
        children: [
          TextSpan(
            text: _watchNickname(context),
            style: TextStyle(color: cs.onSurface, fontWeight: FontWeight.w600),
          ),
        ],
      ),
      style: theme.textTheme.bodyLarge?.copyWith(color: cs.onSurfaceVariant),
    );
  }

  Widget _buildHeader(BuildContext context) {
    final nickname = _watchNickname(context);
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
              nickname,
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
