import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_html/flutter_html.dart';
import 'package:flutter_html_svg/flutter_html_svg.dart';
import 'package:flutter_svg/flutter_svg.dart';

class HtmlWithCachedImages extends StatelessWidget {
  final String data;

  /// Base text size in logical pixels. Uses the default size when null.
  final double? fontSize;

  /// Show SVG figures at their natural `width` and scroll sideways when they
  /// are wider than the screen, instead of shrinking them. Not for use inside
  /// dialogs, which measure their content's intrinsic size.
  final bool scrollWideFigures;

  const HtmlWithCachedImages({
    required this.data,
    super.key,
    this.fontSize,
    this.scrollWideFigures = false,
  });

  @override
  Widget build(BuildContext context) {
    return Html(
      data: data,
      style: {
        if (fontSize != null) 'body': Style(fontSize: FontSize(fontSize!)),
      },
      extensions: <HtmlExtension>[
        if (scrollWideFigures) const _WideFigureExtension(),
        const SvgHtmlExtension(),
        ImageExtension(
          builder: (ExtensionContext extensionContext) {
            final element = extensionContext.styledElement!;
            return CachedNetworkImage(
              imageUrl: element.attributes['src']!,
              fit: BoxFit.cover,
            );
          },
        ),
      ],
    );
  }
}

/// Block figures (`<img style="max-width: 100%" width="…" src="….svg">`) at
/// their natural width in a horizontal scroller.
class _WideFigureExtension extends HtmlExtension {
  const _WideFigureExtension();

  @override
  Set<String> get supportedTags => {'img'};

  @override
  bool matches(ExtensionContext context) {
    final attributes = context.attributes;
    final src = attributes['src'] ?? '';
    return context.elementName == 'img' &&
        int.tryParse(attributes['width'] ?? '') != null &&
        (attributes['style'] ?? '').contains('max-width') &&
        (Uri.tryParse(src)?.path.toLowerCase().endsWith('.svg') ?? false);
  }

  @override
  InlineSpan build(ExtensionContext context) {
    final width = double.parse(context.attributes['width']!);
    return WidgetSpan(
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: SvgPicture.network(context.attributes['src']!, width: width),
      ),
    );
  }
}
