import 'glyphs.dart';

class Page {
  Page._(this.width, this.height, this.lines, this.spawnX, this.spawnY);

  final int width;
  final int height;
  final List<String> lines;
  final int spawnX;
  final int spawnY;

  static const int maxWidth = 28;
  static const int maxHeight = 14;

  static const Set<String> _shiftedForms = {
    'A',
    'X',
    'O',
    '=',
    '!',
    'N',
    'S',
    'U',
    'T',
  };

  factory Page.parse(List<String> lines) {
    if (lines.isEmpty) {
      throw ArgumentError('page is empty');
    }
    final height = lines.length;
    if (height > maxHeight) {
      throw ArgumentError('page has $height rows, max is $maxHeight');
    }
    final width = lines.first.length;
    if (width == 0) {
      throw ArgumentError('page row 0 is empty');
    }
    if (width > maxWidth) {
      throw ArgumentError('page width $width, max is $maxWidth');
    }

    var spawnCount = 0;
    var goalCount = 0;
    var dashCount = 0;
    var spawnX = 0;
    var spawnY = 0;

    for (var y = 0; y < height; y++) {
      final row = lines[y];
      if (row.length != width) {
        throw ArgumentError('row $y has length ${row.length}, expected $width');
      }
      for (var x = 0; x < width; x++) {
        final char = row[x];
        if (!glyphs.containsKey(char)) {
          throw ArgumentError('row $y col $x: unknown character "$char"');
        }
        if (_shiftedForms.contains(char)) {
          throw ArgumentError(
            'row $y col $x: author lowercase forms only, found "$char"',
          );
        }
        switch (char) {
          case '@':
            spawnCount++;
            spawnX = x;
            spawnY = y;
          case '¶':
            goalCount++;
          case '-':
            dashCount++;
        }
      }
    }

    if (spawnCount != 1) {
      throw ArgumentError('page must have exactly one @, found $spawnCount');
    }
    if (goalCount > 1) {
      throw ArgumentError('page has $goalCount ¶, at most one is allowed');
    }
    if (dashCount.isOdd) {
      throw ArgumentError('page has an odd number of - ($dashCount)');
    }

    return Page._(
      width,
      height,
      List<String>.unmodifiable(lines),
      spawnX,
      spawnY,
    );
  }

  String charAt(int x, int y) => lines[y][x];
}

enum SegmentTier { t1, t2, t3 }

enum SegmentDifficulty { easy, medium, hard }

class Segment {
  const Segment({
    required this.lines,
    required this.solution,
    required this.tier,
    required this.difficulty,
    this.title,
    this.hint,
    this.variantGroup,
  });

  final List<String> lines;
  final String solution;
  final SegmentTier tier;
  final SegmentDifficulty difficulty;
  final String? title;
  final String? hint;

  final String? variantGroup;
}

const List<Segment> segments = [
  Segment(
    tier: SegmentTier.t1,
    title: '01 a/A',
    difficulty: SegmentDifficulty.easy,
    hint: 'HOLD SHIFT AND THE FLOOR BITES',
    lines: [
      '#####################',
      '#####################',
      '##@.a.####.....¶#####',
      '#####.####.##########',
      '#####.####.##########',
      '#####.####.##########',
      '#####...a..##########',
      '#####################',
      '#####################',
    ],
    solution: 'RRRDDDDRRRRRUUUURRRRR',
  ),
  Segment(
    tier: SegmentTier.t1,
    title: '02 x/X',
    difficulty: SegmentDifficulty.medium,
    hint: 'HOLD SHIFT TO CROSS THE GRID',
    lines: [
      '#####################',
      '#####################',
      '#######a.x..a.#######',
      '#######.#####.#######',
      '##..x...#####.#######',
      '##.##########.#######',
      '##.##########...a.¶##',
      '##@##################',
      '#####################',
    ],
    solution: 'UUUR[RRRR]UUR[RRR]RRDDDDRRRRR',
  ),
  Segment(
    tier: SegmentTier.t1,
    title: '03 o/O',
    difficulty: SegmentDifficulty.medium,
    hint: 'RELEASE SHIFT OR o BLOCKS YOU',
    lines: [
      '#####################',
      '#####################',
      '##@.x..##############',
      '######.##############',
      '######.##############',
      '######..o..x.########',
      '############.########',
      '############...o.¶###',
      '#####################',
    ],
    solution: 'R[RRR]DDDRRRR[RR]DDRRRRR',
  ),
  Segment(
    tier: SegmentTier.t1,
    title: '04 -/=',
    difficulty: SegmentDifficulty.medium,
    hint: 'HOLD SHIFT TO OPEN THE GATES',
    lines: [
      '######################',
      '######################',
      '##...a.-#####-########',
      '##.##########.########',
      '##.##########.########',
      '##.##########o########',
      '##.##########.########',
      '##@##########-####-.¶#',
      '######################',
    ],
    solution: 'UUUUURRRR[R]DDDD[D]RR',
  ),
  Segment(
    tier: SegmentTier.t1,
    title: '05 1/!',
    difficulty: SegmentDifficulty.hard,
    lines: [
      '#####################',
      '#####################',
      '##...1#..a###########',
      '##.######.###########',
      '##.######.###########',
      '##.######...1...xa¶##',
      '##.##################',
      '##@##################',
      '#####################',
    ],
    solution: 'UUUUUR[,,,,,,,,,,,,,,,,]RRRRRRDDDRRRRRR[R]RR',
  ),
  Segment(
    tier: SegmentTier.t1,
    title: '06 n/N',
    difficulty: SegmentDifficulty.easy,
    lines: [
      '#####################',
      '#####################',
      '#####################',
      '#############...a.¶##',
      '#######..a..n########',
      '##....n##############',
      '##.##################',
      '##@##################',
      '#####################',
    ],
    solution: 'UURRR[R]RRRR[R]RRRRR',
  ),
  Segment(
    tier: SegmentTier.t1,
    title: '07 s/S',
    difficulty: SegmentDifficulty.medium,
    lines: [
      '#####################',
      '#####################',
      '#####################',
      '##...s...a###########',
      '##.######.###########',
      '##.######...s..a.¶###',
      '##.##################',
      '##@##################',
      '#####################',
    ],
    solution: 'UUUURR[R]RRRDDRR[R]RRRR',
  ),
  Segment(
    tier: SegmentTier.t1,
    title: '08 u/U',
    difficulty: SegmentDifficulty.medium,
    lines: [
      '#####################',
      '#####################',
      '#####################',
      '##..u.a...a..########',
      '##.########..########',
      '##.########......¶###',
      '##.##################',
      '##@##################',
      '#####################',
    ],
    solution: 'UUUUR[R]R[R]RRRRRRDDRRRRRR',
  ),
  Segment(
    tier: SegmentTier.t1,
    title: '09 t/T',
    difficulty: SegmentDifficulty.medium,
    lines: [
      '#####################',
      '#####################',
      '##@..t..a.###########',
      '#########.###########',
      '#########.###########',
      '#########.###########',
      '#########...t.a..¶###',
      '#####################',
      '#####################',
    ],
    solution: 'RR[R]RRRRDDDDRR[R]RRRRR',
  ),
  Segment(
    tier: SegmentTier.t2,
    title: '10 teleport+x',
    difficulty: SegmentDifficulty.medium,
    lines: [
      '#####################',
      '#####################',
      '##..x.-#####-########',
      '##.#########.########',
      '##.#########o########',
      '##.#########..a.x.¶##',
      '##.##################',
      '##@##################',
      '#####################',
    ],
    solution: 'UUUUUR[RRR]DDDRRR[R]RR',
  ),
  Segment(
    tier: SegmentTier.t2,
    title: '11 n+s',
    difficulty: SegmentDifficulty.medium,
    lines: [
      '#####################',
      '#####################',
      '######..a.###########',
      '##...n###.###########',
      '##.######.###########',
      '##.######..t.s.a.¶###',
      '##.##################',
      '##@##################',
      '#####################',
    ],
    solution: 'UUUURR[R]RRRDDDR[R]R[R]RRR',
  ),
  Segment(
    tier: SegmentTier.t3,
    title: '12 ALL',
    difficulty: SegmentDifficulty.hard,
    lines: [
      '########################',
      '########################',
      '#######...1#-#####-#####',
      '#######.##########.#####',
      '#######a##########.#####',
      '#######.##########a#####',
      '##...x..##########.#####',
      '##.###############.#####',
      '##.###############..ta¶#',
      '##@#####################',
      '########################',
    ],
    solution: 'UUURR[RR]RUUUUR[,,,,,,,,,,,,,,,,]RRR[R]DDDDDDR[R]RR',
  ),


  Segment(
    tier: SegmentTier.t2,
    title: 'T2-01 a+-',
    difficulty: SegmentDifficulty.medium,
    lines: [
      '######################',
      '##@..a..-#-##.....####',
      '##########.###########',
      '##########.###########',
      '##########.###########',
      '##########.###########',
      '####-..a..a...####-.a¶',
      '######################',
      '######################',
    ],
    solution: 'RRRRR[R]DDDDDLLLLL[LR]RR',
  ),

  Segment(
    tier: SegmentTier.t2,
    title: 'T2-02 x+1',
    difficulty: SegmentDifficulty.hard,
    lines: [
      '######################',
      '######################',
      '######################',
      '######################',
      '##.a.xx.1...1#..axx..¶',
      '##.###################',
      '##.###################',
      '##@###################',
      '######################',
    ],
    solution: 'UUURR[RR]RRRR[,,,,,,,,,,,,,,,]RRRRRR[RR]RRR',
  ),

  Segment(
    tier: SegmentTier.t2,
    title: 'T2-03 o+u',
    difficulty: SegmentDifficulty.medium,
    lines: [
      '####################',
      '##.tu.o.tu.o.#...¶##',
      '##.#########...#####',
      '##.#################',
      '##.#################',
      '##.#################',
      '##.#################',
      '##@#################',
      '####################',
    ],
    solution: 'UUUUUU[RRR]RR[R]RRRRDRRURRR',
  ),

  Segment(
    tier: SegmentTier.t2,
    title: 'T2-04 n+x',
    difficulty: SegmentDifficulty.medium,
    lines: [
      '####################',
      '###########..xxa..¶#',
      '###########.########',
      '###########.########',
      '###########.########',
      '###########.########',
      '##...xxa..n#########',
      '##.#################',
      '##@#################',
      '####################',
    ],
    solution: 'UURR[RR]RRR[R]UUUUR[RR]RRRR',
  ),

  Segment(
    tier: SegmentTier.t2,
    title: 'T2-05 s+a',
    difficulty: SegmentDifficulty.medium,
    lines: [
      '####################',
      '#############......¶',
      '#############.######',
      '##.ta.s.ats.a.######',
      '##.#################',
      '##.#################',
      '##.#################',
      '##@#################',
      '####################',
    ],
    solution: 'UUUU[R]RR[R]R[RR]RRUURRRRRR',
  ),

  Segment(
    tier: SegmentTier.t2,
    title: 'T2-06 t+1',
    difficulty: SegmentDifficulty.hard,
    lines: [
      '####################',
      '#############......¶',
      '#############.######',
      '#############.######',
      '##..tta..1#.ta######',
      '##.#################',
      '##.#################',
      '##@#################',
      '####################',
    ],
    solution: 'UUUR[RR]RR[,,,,,,,,,,,,,,,,]RRRR[R]RUUURRRRRR',
  ),

  Segment(
    tier: SegmentTier.t2,
    title: 'T2-07 a+x',
    variantGroup: 'T2-07 a+x',
    difficulty: SegmentDifficulty.medium,
    lines: [
      '####################',
      '##.a.x.a.x..¶#######',
      '##.#################',
      '##.#################',
      '##.#################',
      '##.#################',
      '##.#################',
      '##@#################',
    ],
    solution: 'UUUUUURR[RR]RR[RRRR]',
  ),

  Segment(
    tier: SegmentTier.t2,
    title: 'T2-08 a+n',
    difficulty: SegmentDifficulty.easy,
    lines: [
      '####################',
      '####################',
      '####################',
      '####################',
      '##############.¶####',
      '########..a..n######',
      '##..a..n############',
      '##.#################',
      '##@#################',
      '####################',
    ],
    solution: 'UURRRR[R]RRRR[RR]',
  ),

  Segment(
    tier: SegmentTier.t2,
    title: 'T2-09 x+o',
    difficulty: SegmentDifficulty.easy,
    lines: [
      '####################',
      '####################',
      '##......¶###########',
      '##o#################',
      '##x#################',
      '##o#################',
      '##x#################',
      '##@#################',
    ],
    solution: '[U]U[U]UURRRRRR',
  ),

  Segment(
    tier: SegmentTier.t2,
    title: 'T2-10 o+n',
    variantGroup: 'T2-10 o+n',
    difficulty: SegmentDifficulty.medium,
    lines: [
      '################',
      '################',
      '################',
      '################',
      '################',
      '################',
      '############¶###',
      '#######..o.n####',
      '######n.o..#####',
      '#####..o.n######',
      '####n.o..#######',
      '##@.o..n########',
      '################',
      '################',
    ],
    solution: 'RRRR[RL]LL[LR]RR[RL]LL[LR]RR[R]',
  ),

  Segment(
    tier: SegmentTier.t2,
    title: 'T2-11 o+s',
    variantGroup: 'T2-11 o+s',
    difficulty: SegmentDifficulty.medium,
    lines: [
      '################',
      '################',
      '#######¶########',
      '#######o########',
      '#######.########',
      '#######s########',
      '#######.o.s.####',
      '###########s####',
      '######..o.s.####',
      '######o#########',
      '######.#########',
      '######s#########',
      '##@.o..#########',
      '################',
    ],
    solution: 'RRRR[U]UURRR[RUL]LL[U]UU',
  ),

  Segment(
    tier: SegmentTier.t2,
    title: 'T2-12 o+-',
    variantGroup: 'T2-12 o+-',
    difficulty: SegmentDifficulty.medium,
    lines: [
      '################',
      '#######...-#####',
      '###.....########',
      '###¶############',
      '#####-##########',
      '#####.##########',
      '#####....o-#####',
      '################',
      '################',
      '################',
      '################',
      '######-#########',
      '@...o..#########',
      '################',
    ],
    solution: 'RRRRRR[U]LLLLLU[U]LLLDLLLLD',
  ),


  Segment(
    tier: SegmentTier.t3,
    title: 'T3-07 x+o+-',
    difficulty: SegmentDifficulty.medium,
    lines: [
      '####################',
      '###################¶',
      '###################.',
      '##.o.xx.-..-.o.x.o..',
      '##.#################',
      '##.#################',
      '##.#################',
      '##@#################',
      '####################',
    ],
    solution: 'UUUURR[RRRR]RRR[RR]RRRUU',
  ),

  Segment(
    tier: SegmentTier.t3,
    title: 'T3-08 a+n+s',
    difficulty: SegmentDifficulty.medium,
    lines: [
      '########################',
      '####################.¶##',
      '###########..a.s.a.n####',
      '##.a.s..a.n#############',
      '##.#####################',
      '##.#####################',
      '##.#####################',
      '##.#####################',
      '##@#####################',
    ],
    solution: 'UUUUURR[R]RRR[R]RRR[R]RR[R]R',
  ),

  Segment(
    tier: SegmentTier.t3,
    title: 'T3-09 1+t+u',
    variantGroup: 'T3-09 1+t+u',
    difficulty: SegmentDifficulty.hard,
    lines: [
      '####################',
      '################...¶',
      '################.###',
      '##.at.u..1#.tau..###',
      '##.#################',
      '##.#################',
      '##.#################',
      '##@#################',
      '####################',
    ],
    solution: 'UUUUR[RRR]R[,,,,,,,,,,,,,,,,]RRRR[R]RRRRUURRR',
  ),

  Segment(
    tier: SegmentTier.t3,
    title: 'T3-10 x+1+n',
    difficulty: SegmentDifficulty.hard,
    lines: [
      '####################',
      '################...¶',
      '################.###',
      '############.xxa.###',
      '##.axx..1#.n########',
      '##.#################',
      '##.#################',
      '##@#################',
      '####################',
    ],
    solution: 'UUUR[RR]R[,,,,,,,,,,,,,,,,]RRRR[RRR]RRUURRR',
  ),

  Segment(
    tier: SegmentTier.t3,
    title: 'T3-11 a+o+s+u',
    difficulty: SegmentDifficulty.hard,
    lines: [
      '####################',
      '##################¶#',
      '##################.#',
      '##################.#',
      '##.ato.s.u.ato.s...#',
      '##.#################',
      '##.#################',
      '##@#################',
      '####################',
    ],
    solution: 'UUUR[R]RR[RRR]R[R]RR[RRR]UUU',
  ),

  Segment(
    tier: SegmentTier.t3,
    title: 'T3-12 a+x+o+t',
    variantGroup: 'T3-12 a+x+o+t',
    difficulty: SegmentDifficulty.medium,
    lines: [
      '##############',
      '##############',
      '##############',
      '##############',
      '#.axxota....¶#',
      '#.############',
      '#.############',
      '#@############',
      '##############',
    ],
    solution: 'UUUR[RR]R[R]RRRRRR',
  ),

  Segment(
    tier: SegmentTier.t3,
    title: 'T3-13 a+x+t+-',
    variantGroup: 'T3-13 a+x+t+-',
    difficulty: SegmentDifficulty.medium,
    lines: [
      '####################',
      '####################',
      '####################',
      '####################',
      '#.ax-#####-ota...¶##',
      '#.##################',
      '#.##################',
      '#@##################',
      '####################',
    ],
    solution: 'UUUR[RR]R[R]RRRRR',
  ),

  Segment(
    tier: SegmentTier.t3,
    title: 'T3-14 a+x+n+t',
    difficulty: SegmentDifficulty.medium,
    lines: [
      '####################',
      '####################',
      '####################',
      '#######.ata..¶######',
      '#.ax..n#############',
      '#.##################',
      '#.##################',
      '#@##################',
      '####################',
    ],
    solution: 'UUUR[RRRR]R[R]RRRR',
  ),

  Segment(
    tier: SegmentTier.t3,
    title: 'T3-15 a+x+o+s',
    variantGroup: 'T3-15 a+x+o+s',
    difficulty: SegmentDifficulty.medium,
    lines: [
      '######################',
      '######################',
      '######################',
      '######################',
      '#a.sx.o.a.sx.o.a.x..¶#',
      '#.####################',
      '#.####################',
      '#@####################',
    ],
    solution: 'UUUR[R]RRRRR[R]RRRRR[RRRR]',
  ),

  Segment(
    tier: SegmentTier.t3,
    title: 'T3-16 x+n+o',
    variantGroup: 'T3-16 x+n+o',
    difficulty: SegmentDifficulty.medium,
    lines: [
      '######################',
      '######################',
      '######################',
      '######################',
      '######################',
      '######.x..o.x..o.x.¶##',
      '#.x..n################',
      '#.####################',
      '#@####################',
    ],
    solution: '[UURRRRR]RRR[RR]RRR[RRRR]',
  ),

  Segment(
    tier: SegmentTier.t3,
    title: 'T3-17 a+x+-',
    variantGroup: 'T3-17 a+x+-',
    difficulty: SegmentDifficulty.medium,
    lines: [
      '########################',
      '########################',
      '########################',
      '########################',
      '########################',
      '#.a.x.a.-#######-.a.x.¶#',
      '#.######################',
      '#@######################',
    ],
    solution: 'UURR[R]RRR[R]RRR[RRR]',
  ),


  Segment(
    tier: SegmentTier.t2,
    title: 'V01 a+n ladder',
    variantGroup: 'T2-10 o+n',
    difficulty: SegmentDifficulty.medium,
    lines: [
      '################',
      '################',
      '################',
      '################',
      '################',
      '################',
      '############¶###',
      '#######..a.n####',
      '######n.a..#####',
      '#####..a.n######',
      '####n.a..#######',
      '##@.a..n########',
      '################',
      '################',
    ],
    solution: 'RR[URU]RR[RR]',
  ),

  Segment(
    tier: SegmentTier.t2,
    title: 'V02 a+s switchback',
    variantGroup: 'T2-11 o+s',
    difficulty: SegmentDifficulty.medium,
    lines: [
      '################',
      '################',
      '#######¶########',
      '#######a########',
      '#######.########',
      '#######s########',
      '#######.a.s.####',
      '###########s####',
      '######..a.s.####',
      '######a#########',
      '######.#########',
      '######s#########',
      '##@.a..#########',
      '################',
    ],
    solution: 'RR[RRU]UURR[RRUL]L[LU]UU',
  ),

  Segment(
    tier: SegmentTier.t2,
    title: 'V03 a+- teleport',
    variantGroup: 'T2-12 o+-',
    difficulty: SegmentDifficulty.medium,
    lines: [
      '################',
      '#######...-#####',
      '###.....########',
      '###¶############',
      '#####-##########',
      '#####.##########',
      '#####....a-#####',
      '################',
      '################',
      '################',
      '################',
      '######-#########',
      '@...a..#########',
      '################',
    ],
    solution: 'RRRR[RRU]L[LLLLUU]LLLDLLLLD',
  ),

  Segment(
    tier: SegmentTier.t3,
    title: 'V04 o+t+o+s corridor',
    variantGroup: 'T3-15 a+x+o+s',
    difficulty: SegmentDifficulty.medium,
    lines: [
      '######################',
      '######################',
      '######################',
      '######################',
      '#o.st.o.o.st.o.o.t..¶#',
      '#.####################',
      '#.####################',
      '#@####################',
    ],
    solution: 'UUURR[RR]RRRR[RR]RRRR[RRRR]',
  ),

  Segment(
    tier: SegmentTier.t3,
    title: 'V05 t+n+a corridor',
    variantGroup: 'T3-16 x+n+o',
    difficulty: SegmentDifficulty.medium,
    lines: [
      '######################',
      '######################',
      '######################',
      '######################',
      '######################',
      '######.t..a.t..a.t.¶##',
      '#.t..n################',
      '#.####################',
      '#@####################',
    ],
    solution: '[UURRRRR]RRRR[RR]RR[RRRR]',
  ),

  Segment(
    tier: SegmentTier.t2,
    title: 'V06 t+o corridor',
    variantGroup: 'T2-07 a+x',
    difficulty: SegmentDifficulty.medium,
    lines: [
      '####################',
      '##.t.o.t.o..¶#######',
      '##.#################',
      '##.#################',
      '##.#################',
      '##.#################',
      '##.#################',
      '##@#################',
    ],
    solution: 'UUUUUU[RR]RR[RR]RRRR',
  ),

  Segment(
    tier: SegmentTier.t3,
    title: 'V07 t+o warp',
    variantGroup: 'T3-13 a+x+t+-',
    difficulty: SegmentDifficulty.medium,
    lines: [
      '####################',
      '####################',
      '####################',
      '####################',
      '#.to-#####-axt...¶##',
      '#.##################',
      '#.##################',
      '#@##################',
      '####################',
    ],
    solution: 'UUU[R]R[R]R[RR]RRRR',
  ),

  Segment(
    tier: SegmentTier.t3,
    title: 'V08 1+x+u corridor',
    variantGroup: 'T3-09 1+t+u',
    difficulty: SegmentDifficulty.hard,
    lines: [
      '####################',
      '################...¶',
      '################.###',
      '##.xa.u..1#.axu..###',
      '##.#################',
      '##.#################',
      '##.#################',
      '##@#################',
      '####################',
    ],
    solution: 'UUUU[R]RRRR[,,,,,,,,,,,,,,,,]RRRRR[R]RRRUURRR',
  ),

  Segment(
    tier: SegmentTier.t3,
    title: 'V09 t+o+a+x tight',
    variantGroup: 'T3-12 a+x+o+t',
    difficulty: SegmentDifficulty.medium,
    lines: [
      '##############',
      '##############',
      '##############',
      '##############',
      '#.tooaxt....¶#',
      '#.############',
      '#.############',
      '#@############',
      '##############',
    ],
    solution: 'UUU[R]RRR[RR]RRRRR',
  ),

  Segment(
    tier: SegmentTier.t3,
    title: 'V10 t+o teleport',
    variantGroup: 'T3-17 a+x+-',
    difficulty: SegmentDifficulty.medium,
    lines: [
      '########################',
      '########################',
      '########################',
      '########################',
      '########################',
      '#.t.o.t.-#######-.t.o.¶#',
      '#.######################',
      '#@######################',
    ],
    solution: 'UU[R]RRR[RRR]R[RR]RRR',
  ),
];

Segment? findSegment(String query) {
  final needle = query.trim().toLowerCase();
  if (needle.isEmpty) {
    return null;
  }
  Segment? match;
  for (final segment in segments) {
    final title = segment.title?.toLowerCase();
    if (title == null) {
      continue;
    }
    final id = title.split(' ').first;
    if (title == needle || id == needle) {
      if (match != null) {
        return null;
      }
      match = segment;
    }
  }
  return match;
}

final List<Page> testPages = [
  Page.parse(const ['#######', '#@....#', '#.###.#', '#....¶#', '#######']),
  Page.parse(const [
    '#########',
    '#.......#',
    '#..@....#',
    '#.......#',
    '#......¶#',
    '#########',
  ]),
  Page.parse(const [
    '##########',
    '#@.......#',
    '#..#a..x.#',
    '#..-..-..#',
    '#.......¶#',
    '##########',
  ]),
];
