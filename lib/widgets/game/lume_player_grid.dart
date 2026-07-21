import 'package:flutter/material.dart';

import 'lume_player_chip.dart';

class LumePlayerGrid extends StatelessWidget {
  final List<String> players;
  final ValueChanged<String>? onSelected;
  final String? selectedPlayer;
  final ValueChanged<int>? onRemove;

  const LumePlayerGrid({
    super.key,
    required this.players,
    this.onSelected,
    this.selectedPlayer,
    this.onRemove,
  });

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 10,
      runSpacing: 10,
      children: [
        for (var i = 0; i < players.length; i++)
          LumePlayerChip(
            name: players[i],
            index: i,
            selected: selectedPlayer == players[i],
            onTap: onSelected == null ? null : () => onSelected!(players[i]),
            onRemove: onRemove == null ? null : () => onRemove!(i),
          ),
      ],
    );
  }
}
