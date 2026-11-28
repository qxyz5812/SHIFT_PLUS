enum GlyphRole {
  floor,
  wall,
  start,
  goal,
  hazard,
  teleport,
  bomb,
  push,
  dash,
  shield,
  blocker,
}

class GlyphDef {
  const GlyphDef({
    required this.passableLower,
    required this.lethalLower,
    required this.passableUpper,
    required this.lethalUpper,
    required this.role,
  });

  final bool passableLower;
  final bool lethalLower;
  final bool passableUpper;
  final bool lethalUpper;
  final GlyphRole role;
}

const Map<String, GlyphDef> glyphs = {
  '.': GlyphDef(
    passableLower: true,
    lethalLower: false,
    passableUpper: true,
    lethalUpper: false,
    role: GlyphRole.floor,
  ),
  '#': GlyphDef(
    passableLower: false,
    lethalLower: false,
    passableUpper: false,
    lethalUpper: false,
    role: GlyphRole.wall,
  ),
  '@': GlyphDef(
    passableLower: true,
    lethalLower: false,
    passableUpper: true,
    lethalUpper: false,
    role: GlyphRole.start,
  ),
  '¶': GlyphDef(
    passableLower: true,
    lethalLower: false,
    passableUpper: true,
    lethalUpper: false,
    role: GlyphRole.goal,
  ),
  'a': GlyphDef(
    passableLower: true,
    lethalLower: false,
    passableUpper: true,
    lethalUpper: false,
    role: GlyphRole.floor,
  ),
  'A': GlyphDef(
    passableLower: true,
    lethalLower: false,
    passableUpper: false,
    lethalUpper: true,
    role: GlyphRole.hazard,
  ),
  'x': GlyphDef(
    passableLower: false,
    lethalLower: true,
    passableUpper: true,
    lethalUpper: false,
    role: GlyphRole.hazard,
  ),
  'X': GlyphDef(
    passableLower: true,
    lethalLower: false,
    passableUpper: true,
    lethalUpper: false,
    role: GlyphRole.floor,
  ),
  'o': GlyphDef(
    passableLower: true,
    lethalLower: false,
    passableUpper: true,
    lethalUpper: false,
    role: GlyphRole.floor,
  ),
  'O': GlyphDef(
    passableLower: true,
    lethalLower: false,
    passableUpper: false,
    lethalUpper: false,
    role: GlyphRole.blocker,
  ),
  '-': GlyphDef(
    passableLower: true,
    lethalLower: false,
    passableUpper: true,
    lethalUpper: false,
    role: GlyphRole.floor,
  ),
  '=': GlyphDef(
    passableLower: true,
    lethalLower: false,
    passableUpper: true,
    lethalUpper: false,
    role: GlyphRole.teleport,
  ),
  '1': GlyphDef(
    passableLower: true,
    lethalLower: false,
    passableUpper: true,
    lethalUpper: false,
    role: GlyphRole.floor,
  ),
  '!': GlyphDef(
    passableLower: true,
    lethalLower: false,
    passableUpper: true,
    lethalUpper: false,
    role: GlyphRole.bomb,
  ),
  'n': GlyphDef(
    passableLower: true,
    lethalLower: false,
    passableUpper: true,
    lethalUpper: false,
    role: GlyphRole.floor,
  ),
  'N': GlyphDef(
    passableLower: true,
    lethalLower: false,
    passableUpper: true,
    lethalUpper: false,
    role: GlyphRole.push,
  ),
  's': GlyphDef(
    passableLower: true,
    lethalLower: false,
    passableUpper: true,
    lethalUpper: false,
    role: GlyphRole.floor,
  ),
  'S': GlyphDef(
    passableLower: true,
    lethalLower: false,
    passableUpper: true,
    lethalUpper: false,
    role: GlyphRole.dash,
  ),
  'u': GlyphDef(
    passableLower: true,
    lethalLower: false,
    passableUpper: true,
    lethalUpper: false,
    role: GlyphRole.floor,
  ),
  'U': GlyphDef(
    passableLower: true,
    lethalLower: false,
    passableUpper: true,
    lethalUpper: false,
    role: GlyphRole.shield,
  ),
  't': GlyphDef(
    passableLower: false,
    lethalLower: false,
    passableUpper: true,
    lethalUpper: false,
    role: GlyphRole.blocker,
  ),
  'T': GlyphDef(
    passableLower: false,
    lethalLower: false,
    passableUpper: true,
    lethalUpper: false,
    role: GlyphRole.floor,
  ),
};
