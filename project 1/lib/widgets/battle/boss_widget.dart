import 'package:flutter/material.dart';
import 'package:microfit_app/core/models/battle_model.dart';

class BossWidget extends StatelessWidget {
  final BossModel boss;
  final int userDamage;

  const BossWidget({
    super.key,
    required this.boss,
    this.userDamage = 0,
  });

  @override
  Widget build(BuildContext context) {
    final hpPercent = boss.maxHp > 0 ? boss.currentHp / boss.maxHp : 1.0;
    final bossEmoji = _getBossEmoji(hpPercent);

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            const Color(0xFFFF6B6B),
            const Color(0xFF8B0000),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.3),
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        children: [
          Row(
            children: [
              Container(
                width: 60,
                height: 60,
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.2),
                  shape: BoxShape.circle,
                ),
                child: Center(
                  child: Text(bossEmoji, style: const TextStyle(fontSize: 32)),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      boss.name,
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      boss.description,
                      style: const TextStyle(
                        fontSize: 13,
                        color: Colors.white70,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text('Boss HP', style: TextStyle(color: Colors.white70, fontSize: 14)),
                  Text(
                    '${boss.currentHp} / ${boss.maxHp}',
                    style: const TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.bold),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              ClipRRect(
                borderRadius: BorderRadius.circular(10),
                child: LinearProgressIndicator(
                  value: hpPercent,
                  backgroundColor: Colors.white24,
                  valueColor: AlwaysStoppedAnimation<Color>(
                    hpPercent > 0.5 ? Colors.greenAccent : hpPercent > 0.25 ? Colors.orangeAccent : Colors.redAccent,
                  ),
                  minHeight: 20,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Your Damage: $userDamage',
                style: const TextStyle(color: Colors.white70, fontSize: 13),
              ),
              hpPercent <= 0
                  ? Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                      decoration: BoxDecoration(
                        color: const Color(0xFF4CAF50),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: const Text('DEFEATED!', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 12)),
                    )
                  : Text(
                      '${(hpPercent * 100).round()}% remaining',
                      style: TextStyle(
                        color: hpPercent > 0.5 ? Colors.greenAccent : Colors.orangeAccent,
                        fontSize: 13,
                      ),
                    ),
            ],
          ),
        ],
      ),
    );
  }

  String _getBossEmoji(double hpPercent) {
    if (hpPercent > 0.75) return '😤';
    if (hpPercent > 0.5) return '😰';
    if (hpPercent > 0.25) return '😨';
    if (hpPercent > 0.1) return '😱';
    if (hpPercent > 0) return '💀';
    return '😵';
  }
}
