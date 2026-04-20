import 'package:flutter/material.dart';

import '../../domain/coach.dart';

class CoachCard extends StatelessWidget {
  const CoachCard({
    super.key,
    required this.coach,
    required this.onTap,
    this.compact = false,
    this.tight = false,
  });

  final Coach coach;
  final VoidCallback onTap;
  final bool compact;
  final bool tight;

  @override
  Widget build(BuildContext context) {
    return Card(
      clipBehavior: Clip.antiAlias,
      child: DecoratedBox(
        decoration: BoxDecoration(
          boxShadow: [
            BoxShadow(
              color: coach.accentColor.withValues(alpha: 0.18),
              blurRadius: 26,
              offset: const Offset(0, 14),
            ),
          ],
        ),
        child: InkWell(
          onTap: onTap,
          child: Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  coach.accentColor.withValues(alpha: 0.96),
                  coach.accentColor.withValues(alpha: 0.76),
                ],
              ),
            ),
            child: Stack(
              children: [
                Positioned(
                  right: -26,
                  top: -18,
                  child: Container(
                    height: 96,
                    width: 96,
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.08),
                      shape: BoxShape.circle,
                    ),
                  ),
                ),
                Padding(
                  padding: EdgeInsets.fromLTRB(
                    compact ? 14 : 16,
                    compact ? 12 : 16,
                    compact ? 14 : 16,
                    compact ? 10 : 14,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      DecoratedBox(
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.18),
                          borderRadius: BorderRadius.circular(18),
                        ),
                        child: Padding(
                          padding: EdgeInsets.all(compact ? 10 : 12),
                          child: Icon(
                            coach.iconData,
                            color: Colors.white,
                            size: compact ? 22 : 26,
                          ),
                        ),
                      ),
                      SizedBox(height: compact ? 12 : 18),
                      Text(
                        coach.name,
                        maxLines: tight ? 1 : 2,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: tight ? 13.5 : (compact ? 15 : 18),
                          fontWeight: FontWeight.w800,
                          height: 1.12,
                        ),
                      ),
                      SizedBox(height: compact ? 5 : 8),
                      Text(
                        coach.title,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: tight ? 9.6 : (compact ? 10.5 : 12),
                          fontWeight: FontWeight.w700,
                          height: 1.22,
                        ),
                      ),
                      SizedBox(height: tight ? 4 : (compact ? 6 : 10)),
                      Text(
                        coach.summary,
                        maxLines: tight ? 2 : (compact ? 2 : 3),
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: Colors.white.withValues(alpha: 0.92),
                          fontSize: tight ? 9.4 : (compact ? 10.2 : 11.6),
                          height: tight ? 1.15 : (compact ? 1.2 : 1.3),
                        ),
                      ),
                      const Spacer(),
                      SizedBox(height: tight ? 3 : (compact ? 4 : 8)),
                      Container(
                        padding: EdgeInsets.symmetric(
                          horizontal: tight ? 9 : 10,
                          vertical: tight ? 5 : 6,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.16),
                          borderRadius: BorderRadius.circular(999),
                          border: Border.all(
                            color: Colors.white.withValues(alpha: 0.14),
                          ),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              'Tap to chat',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: tight ? 9.2 : 10,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            SizedBox(width: tight ? 4 : 6),
                            Icon(
                              Icons.arrow_forward_rounded,
                              size: tight ? 12 : 14,
                              color: Colors.white,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
