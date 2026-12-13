import 'package:flutter_svg/flutter_svg.dart';
import 'package:material_ui/material_ui.dart';

/// The user's own icons (design/icons-provided), tinted like an [Icon].
class AppIcon extends StatelessWidget {
  const AppIcon._(this._asset, {this.color, this.size = 22});

  /// Delete / remove.
  const AppIcon.bin({Color? color, double size = 22})
    : this._('assets/icons/bin.svg', color: color, size: size);

  /// Edit.
  const AppIcon.pen({Color? color, double size = 22})
    : this._('assets/icons/pen.svg', color: color, size: size);

  /// The ribbon (runeicons documents-book-bookmark); [on]: the ribbon is here.
  const AppIcon.ribbon({bool on = false, Color? color, double size = 22})
    : this._(
        on ? 'assets/icons/ribbon_on.svg' : 'assets/icons/ribbon.svg',
        color: color,
        size: size,
      );

  final String _asset;
  final Color? color;
  final double size;

  @override
  Widget build(BuildContext context) {
    final tint =
        color ?? IconTheme.of(context).color ?? const Color(0xFF000000);
    return SvgPicture.asset(
      _asset,
      width: size,
      height: size,
      colorFilter: ColorFilter.mode(tint, BlendMode.srcIn),
    );
  }
}
