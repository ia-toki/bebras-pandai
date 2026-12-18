import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../../constants/assets.dart';
import '../../../theme/base_colors.dart';

/// The white practice panel starts halfway down the home logo.
class BebrasHomeHeader extends StatelessWidget {
  const BebrasHomeHeader({super.key});

  static const _logoSize = 112.0;

  @override
  Widget build(BuildContext context) {
    return const ColoredBox(
      color: BaseColors.brightBlue,
      child: Stack(
        alignment: Alignment.topCenter,
        children: [
          Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            height: _logoSize / 2,
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.vertical(top: Radius.circular(42)),
              ),
            ),
          ),
          Padding(
            // The centered padding shifts the logo 3 px to the right.
            padding: EdgeInsets.only(top: 60, left: 6),
            child: SizedBox.square(
              dimension: _logoSize,
              child: _BebrasLogo(),
            ),
          ),
        ],
      ),
    );
  }
}

/// Full-width blue header with the "B" logo tile overlapping its bottom edge.
class BebrasBrandHeader extends StatelessWidget {
  const BebrasBrandHeader({super.key});

  static const _tileSize = 120.0;

  @override
  Widget build(BuildContext context) {
    final blueHeight = MediaQuery.paddingOf(context).top + 110;
    return SizedBox(
      width: double.infinity,
      height: blueHeight + _tileSize / 2,
      child: Stack(
        alignment: Alignment.bottomCenter,
        children: [
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            height: blueHeight,
            child: const DecoratedBox(
              decoration: BoxDecoration(
                color: BaseColors.brightBlue,
                borderRadius: BorderRadius.vertical(
                  bottom: Radius.circular(32),
                ),
              ),
            ),
          ),
          Container(
            width: _tileSize,
            height: _tileSize,
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(28),
              boxShadow: const [
                BoxShadow(
                  color: Color(0x1F000000),
                  blurRadius: 18,
                  offset: Offset(0, 6),
                ),
              ],
            ),
            child: const _BebrasLogo(),
          ),
        ],
      ),
    );
  }
}

class _BebrasLogo extends StatelessWidget {
  const _BebrasLogo();

  @override
  Widget build(BuildContext context) {
    // Hide the dark edge of the background rectangle in b-logo.svg.
    return ClipRect(
      child: Transform.scale(
        scale: 1.04,
        child: SvgPicture.asset(
          Assets.bLogo,
          semanticsLabel: 'Logo Bebras Pandai',
        ),
      ),
    );
  }
}
