
import 'package:flutter/material.dart';

class GameCard {
  final int id;
  final Color color;
  final IconData icon;
  bool isOpened;
  bool isMatched;

  GameCard({
    required this.id,
    required this.color,
    required this.icon,
    this.isOpened = false,
    this.isMatched = false
  });
}