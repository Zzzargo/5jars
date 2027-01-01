import 'package:five_jars_ultra/features/dashboard/models/jar_color.dart';
import 'package:five_jars_ultra/shared/palette.dart';
import 'package:material_ui/material_ui.dart';

/// All jar colors as circles, in two rows. One is always selected
class JarColorField extends StatelessWidget {
  static const int _perRow = 4;

  final JarColor selected;
  final ValueChanged<JarColor> onChanged;

  const JarColorField({
    super.key,
    required this.selected,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    const colors = JarColor.values;
    final theme = Theme.of(context);

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          'Color',
          style: theme.textTheme.bodyMedium?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 4),
        for (var start = 0; start < colors.length; start += _perRow)
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              for (final color in colors.skip(start).take(_perRow))
                _ColorOption(
                  color: color,
                  isSelected: color == selected,
                  onTap: () => onChanged(color),
                ),
            ],
          ),
      ],
    );
  }
}

class _ColorOption extends StatelessWidget {
  final JarColor color;
  final bool isSelected;
  final VoidCallback onTap;

  const _ColorOption({
    required this.color,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Semantics(
      inMutuallyExclusiveGroup: true,
      checked: isSelected,
      child: Tooltip(
        message: color.displayName,
        child: InkResponse(
          onTap: onTap,
          radius: 24,
          // Bigger than the circle, so it's easy to tap
          child: SizedBox.square(
            dimension: 48,
            child: Center(
              child: Container(
                width: 36,
                height: 36,
                padding: const EdgeInsets.all(3),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: isSelected ? color.shade : Colors.transparent,
                    width: 2,
                  ),
                ),
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: color.shade,
                  ),
                  child: isSelected
                      ? const Icon(
                          Icons.check_rounded,
                          size: 18,
                          color: Palette.onJar,
                        )
                      : null,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
