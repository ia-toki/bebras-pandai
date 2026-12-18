import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../../constants/assets.dart';
import '../../../theme/base_colors.dart';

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
            // b-logo.svg has a dark background rectangle under its white
            // fill; scaling up slightly inside a clip hides its edge lines.
            child: ClipRect(
              child: Transform.scale(
                scale: 1.04,
                child: SvgPicture.asset(
                  Assets.bLogo,
                  semanticsLabel: 'Logo Bebras Pandai',
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
