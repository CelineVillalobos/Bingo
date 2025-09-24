import 'package:flutter/material.dart';
import '../models/bingo_carton.dart';

/// Widget que dibuja visualmente un cartón de Bingo 5x5
class BingoCardWidget extends StatelessWidget {
  final BingoCard card;
  final List<String> header = ['B', 'I', 'N', 'G', 'O'];

  BingoCardWidget({super.key, required this.card});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: header
              .map((h) => Expanded(
                    child: Container(
                      padding: const EdgeInsets.symmetric(vertical: 6),
                      alignment: Alignment.center,
                      child: Text(h, style: const TextStyle(fontWeight: FontWeight.bold)),
                    ),
                  ))
              .toList(),
        ),
        const SizedBox(height: 6),
        AspectRatio(
          aspectRatio: 1,
          child: GridView.builder(
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 5,
              mainAxisSpacing: 4,
              crossAxisSpacing: 4,
            ),
            itemCount: 25,
            itemBuilder: (context, index) {
              final row = index ~/ 5;
              final col = index % 5;
              final value = card.grid[row][col];
              final isCenter = row == 2 && col == 2;

              return Container(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(6),
                  border: Border.all(color: Colors.grey.shade400),
                ),
                alignment: Alignment.center,
                child: isCenter
                    ? Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: const [
                          Icon(Icons.star_border),
                          Text('LIBRE', style: TextStyle(fontSize: 12)),
                        ],
                      )
                    : Text('$value', style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
              );
            },
          ),
        ),
      ],
    );
  }
}
