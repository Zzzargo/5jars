import 'package:five_jars_ultra/shared/widgets/branding.dart';
import 'package:five_jars_ultra/shared/widgets/branding_background.dart';
import 'package:material_ui/material_ui.dart';

/// The purple card next to the login and register forms, on desktop. The splash
/// screen shrinks into it
class BrandingPanel extends StatelessWidget {
  const BrandingPanel({super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Hero(
        tag: 'branding_bkgr',
        child: BrandingBackground(
          // Same as the form's card
          borderRadius: BorderRadius.circular(22),
          child: const Center(
            child: Material(type: MaterialType.transparency, child: Branding()),
          ),
        ),
      ),
    );
  }
}
