import 'package:flutter/material.dart';
import 'package:portfolio/data/portfolio_content.dart';

/// Container paint. Every product has one colour, used for its container in
/// the yard and its mark everywhere else, so the colour identifies the
/// product rather than decorating the page.
class Freight {
  static const orange = Color(0xFFE8652B);

  static const _paints = {
    'Supply Chain Control Layer': orange,
    'CodeContext CLI': Color(0xFF1F7A80),
    'Vorizon': Color(0xFFE0A22E),
    'MindMark': Color(0xFFB23F31),
    'PortfolioHub': Color(0xFF3A6EA8),
    'Bird — Quick Commerce': Color(0xFF3B7A4B),
    'Grape — Healthcare Platform': Color(0xFF7D4B7E),
    'APKMaker': Color(0xFF53656E),
  };

  static Color of(ProjectEntry project) =>
      _paints[project.title] ?? const Color(0xFF53656E);

  /// Lettering that reads on [paint]: dark on light containers, pale on dark.
  static Color lettering(Color paint) => paint.computeLuminance() > 0.24
      ? const Color(0xFF12201F)
      : const Color(0xFFF6F3EA);
}

/// A product's container seen from the side, as a small colour mark.
class FreightMark extends StatelessWidget {
  final ProjectEntry project;

  const FreightMark(this.project, {super.key});

  @override
  Widget build(BuildContext context) {
    final paint = Freight.of(project);
    return Container(
      width: 20,
      height: 12,
      decoration: BoxDecoration(
        color: paint,
        borderRadius: BorderRadius.circular(2),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          for (var i = 0; i < 4; i++)
            Container(
              width: 1,
              height: 8,
              color: Colors.black.withValues(alpha: 0.22),
            ),
        ],
      ),
    );
  }
}
