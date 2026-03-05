import 'package:flutter/material.dart';
import '../helpers/suit_utils.dart';

class PlayingCardWidget extends StatelessWidget {
  final String rank;
  final String suit;
  final String? imageUrl;
  final double width;
  final double height;
  final VoidCallback? onTap;
  final VoidCallback? onEdit;
  final VoidCallback? onDelete;

  const PlayingCardWidget({
    super.key,
    required this.rank,
    required this.suit,
    this.imageUrl,
    this.width = 100,
    this.height = 140,
    this.onTap,
    this.onEdit,
    this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final suitColor = SuitUtils.colorFor(suit);
    final symbol = SuitUtils.symbolFor(suit);
    final shortRank = SuitUtils.shortRank(rank);

    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: width,
        height: height,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.15),
              blurRadius: 8,
              offset: const Offset(2, 4),
            ),
          ],
          border: Border.all(color: Colors.grey.shade200, width: 1),
        ),
        child: Stack(
          children: [
            // Top-left rank + suit
            Positioned(
              top: 6,
              left: 8,
              child: Column(
                children: [
                  Text(
                    shortRank,
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      color: suitColor,
                    ),
                  ),
                  Text(symbol,
                      style: TextStyle(fontSize: 12, color: suitColor)),
                ],
              ),
            ),
            // Bottom-right rank + suit (rotated)
            Positioned(
              bottom: 6,
              right: 8,
              child: RotatedBox(
                quarterTurns: 2,
                child: Column(
                  children: [
                    Text(
                      shortRank,
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                        color: suitColor,
                      ),
                    ),
                    Text(symbol,
                        style: TextStyle(fontSize: 12, color: suitColor)),
                  ],
                ),
              ),
            ),
            // Center symbol
            Center(
              child: imageUrl != null && imageUrl!.isNotEmpty
                  ? ClipRRect(
                      borderRadius: BorderRadius.circular(6),
                      child: Image.network(
                        imageUrl!,
                        width: width * 0.55,
                        height: height * 0.45,
                        fit: BoxFit.cover,
                        errorBuilder: (_, __, ___) => _centerSymbol(
                            symbol, suitColor),
                      ),
                    )
                  : _centerSymbol(symbol, suitColor),
            ),
            // Action buttons overlay
            if (onEdit != null || onDelete != null)
              Positioned(
                bottom: 0,
                left: 0,
                right: 0,
                child: Container(
                  decoration: BoxDecoration(
                    color: Colors.black.withOpacity(0.05),
                    borderRadius: const BorderRadius.only(
                      bottomLeft: Radius.circular(12),
                      bottomRight: Radius.circular(12),
                    ),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      if (onEdit != null)
                        IconButton(
                          iconSize: 16,
                          padding: const EdgeInsets.all(4),
                          constraints: const BoxConstraints(),
                          icon: const Icon(Icons.edit, color: Colors.blue),
                          onPressed: onEdit,
                          tooltip: 'Edit',
                        ),
                      if (onDelete != null)
                        IconButton(
                          iconSize: 16,
                          padding: const EdgeInsets.all(4),
                          constraints: const BoxConstraints(),
                          icon: const Icon(Icons.delete, color: Colors.red),
                          onPressed: onDelete,
                          tooltip: 'Delete',
                        ),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _centerSymbol(String symbol, Color color) {
    return Text(
      symbol,
      style: TextStyle(
        fontSize: 36,
        color: color,
      ),
    );
  }
}
