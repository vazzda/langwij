import 'package:flutter/material.dart';
import 'package:flessel/flessel.dart';

import 'package:langwij/shared/app/layout/layout.dart';
import 'answer_tile.dart';

/// The answers offered in a pick round, laid out in two columns. All the
/// tiles share one ground of the promo surface: it is spread over the whole
/// grid, so the first tile shows where it begins and the last where it ends,
/// and each tile shows the part that lies under it.
class LangwijAnswerGrid extends StatelessWidget {
  const LangwijAnswerGrid({
    super.key,
    required this.labels,
    required this.onAnswerSelected,
  });

  static const int _columnCount = 2;

  /// The mood of the promo surface whose ground, text colour and border the
  /// tiles take.
  static const FlesselVariant _groundVariant = FlesselVariant.success;

  /// The texts of the answers, in the order they are offered.
  final List<String> labels;

  /// Told the place of the tapped answer in [labels].
  final ValueChanged<int> onAnswerSelected;

  @override
  Widget build(BuildContext context) {
    if (labels.isEmpty) return const SizedBox.shrink();

    return LayoutBuilder(
      builder: (context, constraints) {
        const gap = FlesselLayout.gapS;
        final tileWidth =
            (constraints.maxWidth - gap * (_columnCount - 1)) / _columnCount;
        final tileHeight = tileWidth / LangwijLayout.roundOptionTileAspectRatio;
        final rowCount = (labels.length / _columnCount).ceil();
        final gridSize = Size(
          constraints.maxWidth,
          tileHeight * rowCount + gap * (rowCount - 1),
        );

        return SizedBox(
          width: gridSize.width,
          height: gridSize.height,
          child: Stack(
            children: [
              for (final (index, label) in labels.indexed)
                _buildTileAtItsPlace(
                  index: index,
                  label: label,
                  tileSize: Size(tileWidth, tileHeight),
                  gap: gap,
                  gridSize: gridSize,
                ),
            ],
          ),
        );
      },
    );
  }

  /// The tile of one answer at its place in the grid, told where the whole
  /// grid lies around it so that it can paint its part of the shared ground.
  Widget _buildTileAtItsPlace({
    required int index,
    required String label,
    required Size tileSize,
    required double gap,
    required Size gridSize,
  }) {
    final column = index % _columnCount;
    final row = index ~/ _columnCount;
    final left = column * (tileSize.width + gap);
    final top = row * (tileSize.height + gap);

    return Positioned(
      left: left,
      top: top,
      width: tileSize.width,
      height: tileSize.height,
      child: LangwijAnswerTile(
        label: label,
        variant: _groundVariant,
        sharedGroundRect: Rect.fromLTWH(
          -left,
          -top,
          gridSize.width,
          gridSize.height,
        ),
        onTap: () => onAnswerSelected(index),
      ),
    );
  }
}
