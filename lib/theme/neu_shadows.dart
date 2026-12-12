import 'package:material_ui/material_ui.dart';

import 'app_colors.dart';

/// Tingkat kedalaman bayangan. Satu sumber cahaya: kiri-atas.
enum NeuDepth { flat, sm, md, lg, insetSm, insetMd }

extension NeuDepthSpec on NeuDepth {
  double get offset => switch (this) {
    NeuDepth.flat => 0,
    NeuDepth.sm => 3,
    NeuDepth.md => 6,
    NeuDepth.lg => 10,
    NeuDepth.insetSm => 2,
    NeuDepth.insetMd => 4,
  };

  double get blur => switch (this) {
    NeuDepth.flat => 0,
    NeuDepth.sm => 6,
    NeuDepth.md => 14,
    NeuDepth.lg => 24,
    NeuDepth.insetSm => 4,
    NeuDepth.insetMd => 8,
  };

  bool get isInset => this == NeuDepth.insetSm || this == NeuDepth.insetMd;
}

/// Bayangan raised (luar). Spread selalu 0.
List<BoxShadow> raised(NeuPalette palette, NeuDepth depth) {
  if (depth == NeuDepth.flat || depth.isInset) return const <BoxShadow>[];
  final offset = depth.offset;
  final blur = depth.blur;
  return <BoxShadow>[
    BoxShadow(
      color: palette.shadowDark,
      offset: Offset(offset, offset),
      blurRadius: blur,
    ),
    BoxShadow(
      color: palette.shadowLight,
      offset: Offset(-offset, -offset),
      blurRadius: blur,
    ),
  ];
}
