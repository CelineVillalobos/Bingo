import 'dart:math';

/// Representa un cartón de Bingo 5x5
class BingoCard {
  final List<List<int?>> grid;

  BingoCard(this.grid);

  /// Genera un cartón aleatorio usando un generador de números [rng].
  factory BingoCard.generate(Random rng) {
    // Rangos por columna: B 1-15, I 16-30, N 31-45, G 46-60, O 61-75
    final ranges = List.generate(5, (col) => List.generate(15, (i) => i + 1 + col * 15));

    final grid = List.generate(5, (_) => List<int?>.filled(5, null));

    for (int col = 0; col < 5; col++) {
      final pool = List<int>.from(ranges[col])..shuffle(rng);
      for (int row = 0; row < 5; row++) {
        grid[row][col] = (col == 2 && row == 2) ? null : pool.removeLast();
      }
    }
    return BingoCard(grid);
  }
}

