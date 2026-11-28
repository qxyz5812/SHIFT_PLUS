import 'dart:ui';

abstract final class Config {
  static const int cellSize = 40;
  static const double moveDuration = 0.10;
  static const double moveRepeatDelay = 0.18;
  static const double moveRepeatInterval = 0.12;

  static const double shiftTransition = 0.12;

  static const double deathLock = 0.25;
  static const double hazardBlinkHz = 0.4;
  static const double shieldInvuln =
      0.5;

  static const double bombFuse = 1.5;
  static const int bombRadius = 1;
  static const int bombArmRadius = 3;
  static const double bombTrembleWindow = 0.4;
  static const double bombTrembleOffset = 1.0;

  static const double fxScanlineSpacing = 3;
  static const double fxScanlineAlpha = 0.18;
  static const double fxScanlineJitter = 1;
  static const double fxScanlineJitterHz = 2;
  static const double fxShiftFlashDuration = 0.18;
  static const double fxShiftFlashAlpha = 0.12;
  static const double fxDeathFlashDuration = 0.15;
  static const double fxDeathFlashAlpha = 0.22;

  static const double chaseIncomingBarWidth = 3;
  static const double chaseIncomingBreathHz = 1.1;
  static const double chaseIncomingBarAlpha = 0.85;
  static const double chaseWarnShakePx = 1.5;
  static const double chaseWarnShakeHz = 14;
  static const double fxWarnEdgeWidth = 6;
  static const double fxWarnEdgeAlpha = 0.22;
  static const double fxWarnEdgePulseHz = 3;
  static const double fxPageFlashDuration = 0.30;
  static const double fxPageFlashAlpha = 0.10;

  static const String gameTitle = 'SHIFT+';

  static const int connectorWidth = 6;
  static const double cameraAnchor = 0.33;
  static const double cameraLerp = 8.0;
  static const int appendLookahead = 40;
  static const int prebuiltBlocks = 2;

  static const double chaseStartDelay = 3.0;
  static const double chaseLeadStart = 8.0;
  static const double chaseLeadEnd = 8.0;
  static const double chaseSpeedStart = 2.6;
  static const double chaseSpeedEnd = 4.6;
  static const int chaseRampSectors = 20;
  static const double chaseShieldRewind = 5.0;
  static const double chaseWarnDistance = 5.0;

  static const double chaseMaxGap = 22.0;
  static const double chaseMaxGapStart = 24.0;
  static const double chaseMaxGapEnd = 10.0;

  static double _chaseRamp(int sector) =>
      ((sector - 1) / chaseRampSectors).clamp(0.0, 1.0);

  static double chaseLeadAt(int sector) {
    final t = _chaseRamp(sector);
    return chaseLeadStart + (chaseLeadEnd - chaseLeadStart) * t;
  }

  static double chaseSpeedAt(int sector) {
    final t = _chaseRamp(sector);
    return chaseSpeedStart + (chaseSpeedEnd - chaseSpeedStart) * t;
  }

  static double chaseMaxGapAt(int sector) {
    final t = _chaseRamp(sector);
    return chaseMaxGapStart + (chaseMaxGapEnd - chaseMaxGapStart) * t;
  }

  static const double titleFontSize = 72;
  static const double subtitleFontSize = 26;
  static const double uiFontSize = 22;
  static const double uiSmallFontSize = 18;
  static const double hudFontSize = 22;
  static const double uiPadding = 12;
  static const double uiLineGap = 10;
  static const double hudFpsSmoothing = 0.1;

  static const double tutorialRowHeight = 52;
  static const double tutorialGlyphSize = 34;
  static const double tutorialArrowWidth = 30;
  static const double tutorialLabelSize = 20;

  static const int amberBg = 0xFF0A0A0A;
  static const int amberDim = 0xFF3A2A00;
  static const int amberBase = 0xFFFFB000;
  static const int amberHot = 0xFFFFE9A8;
  static const int amberHazard = 0xFFFF4D00;

  static const int greenBg = 0xFF030B05;
  static const int greenDim = 0xFF0E3A1C;
  static const int greenBase = 0xFF33FF66;
  static const int greenHot = 0xFFCFFFD9;
  static const int greenHazard = 0xFFFF3B3B;

  static const int c64Bg = 0xFF2B2B7A;
  static const int c64Dim = 0xFF4A48A8;
  static const int c64Base = 0xFF8C8CFF;
  static const int c64Hot = 0xFFE6E6FF;
  static const int c64Hazard = 0xFFFF6B6B;

  static const int solarizedBg = 0xFF002B36;
  static const int solarizedDim = 0xFF073642;
  static const int solarizedBase = 0xFF839496;
  static const int solarizedHot = 0xFFEEE8D5;
  static const int solarizedHazard = 0xFFDC322F;

  static const int synthBg = 0xFF0A0014;
  static const int synthDim = 0xFF3A0A2A;
  static const int synthBase = 0xFFFF2FB3;
  static const int synthHot = 0xFF7DF9FF;
  static const int synthHazard = 0xFFFFD400;

  static const int paperBg = 0xFFF4F1E8;
  static const int paperDim = 0xFF6F6A5C;
  static const int paperBase = 0xFF2A2A2A;
  static const int paperHot = 0xFF000000;
  static const int paperHazard = 0xFFB02A00;

  static const Map<ThemeId, Palette> palettes = {
    ThemeId.amber: Palette(
      name: 'AMBER CRT',
      bg: Color(amberBg),
      dim: Color(amberDim),
      base: Color(amberBase),
      hot: Color(amberHot),
      hazard: Color(amberHazard),
    ),
    ThemeId.green: Palette(
      name: 'VT100 GREEN',
      bg: Color(greenBg),
      dim: Color(greenDim),
      base: Color(greenBase),
      hot: Color(greenHot),
      hazard: Color(greenHazard),
    ),
    ThemeId.c64: Palette(
      name: 'C64 BLUE',
      bg: Color(c64Bg),
      dim: Color(c64Dim),
      base: Color(c64Base),
      hot: Color(c64Hot),
      hazard: Color(c64Hazard),
    ),
    ThemeId.solarized: Palette(
      name: 'SOLARIZED',
      bg: Color(solarizedBg),
      dim: Color(solarizedDim),
      base: Color(solarizedBase),
      hot: Color(solarizedHot),
      hazard: Color(solarizedHazard),
    ),
    ThemeId.synth: Palette(
      name: 'SYNTHWAVE',
      bg: Color(synthBg),
      dim: Color(synthDim),
      base: Color(synthBase),
      hot: Color(synthHot),
      hazard: Color(synthHazard),
    ),
    ThemeId.paper: Palette(
      name: 'PAPER',
      bg: Color(paperBg),
      dim: Color(paperDim),
      base: Color(paperBase),
      hot: Color(paperHot),
      hazard: Color(paperHazard),
    ),
  };

  static ThemeId nextTheme(ThemeId current) {
    final values = ThemeId.values;
    return values[(current.index + 1) % values.length];
  }
}

class Palette {
  const Palette({
    required this.name,
    required this.bg,
    required this.dim,
    required this.base,
    required this.hot,
    required this.hazard,
  });

  final String name;
  final Color bg;
  final Color dim;
  final Color base;
  final Color hot;
  final Color hazard;
}

enum ThemeId { amber, green, c64, solarized, synth, paper }
