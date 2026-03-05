import 'package:flutter/material.dart';

class SuitUtils {
  static const List<String> allSuits = [
    'Hearts',
    'Diamonds',
    'Clubs',
    'Spades',
  ];

  static const List<String> allRanks = [
    'Ace', '2', '3', '4', '5', '6', '7',
    '8', '9', '10', 'Jack', 'Queen', 'King',
  ];

  static IconData iconFor(String suit) {
    switch (suit) {
      case 'Hearts':
        return Icons.favorite;
      case 'Diamonds':
        return Icons.diamond;
      case 'Clubs':
        return Icons.filter_vintage;
      case 'Spades':
        return Icons.spa;
      default:
        return Icons.help_outline;
    }
  }

  static Color colorFor(String suit) {
    switch (suit) {
      case 'Hearts':
        return const Color(0xFFE53935);
      case 'Diamonds':
        return const Color(0xFFE53935);
      case 'Clubs':
        return const Color(0xFF212121);
      case 'Spades':
        return const Color(0xFF212121);
      default:
        return Colors.grey;
    }
  }

  static Color backgroundFor(String suit) {
    switch (suit) {
      case 'Hearts':
        return const Color(0xFFFFEBEE);
      case 'Diamonds':
        return const Color(0xFFFFF3E0);
      case 'Clubs':
        return const Color(0xFFE8F5E9);
      case 'Spades':
        return const Color(0xFFE3F2FD);
      default:
        return const Color(0xFFF5F5F5);
    }
  }

  static String symbolFor(String suit) {
    switch (suit) {
      case 'Hearts':
        return '♥';
      case 'Diamonds':
        return '♦';
      case 'Clubs':
        return '♣';
      case 'Spades':
        return '♠';
      default:
        return '?';
    }
  }

  static String shortRank(String rank) {
    switch (rank) {
      case 'Ace':
        return 'A';
      case 'Jack':
        return 'J';
      case 'Queen':
        return 'Q';
      case 'King':
        return 'K';
      default:
        return rank;
    }
  }
}
