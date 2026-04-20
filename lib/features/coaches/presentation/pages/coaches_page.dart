import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/coach.dart';
import '../cubit/coaches_cubit.dart';
import '../cubit/coaches_state.dart';
import '../widgets/coach_card.dart';

class CoachesPage extends StatelessWidget {
  const CoachesPage({super.key, required this.onCoachTap});

  final ValueChanged<Coach> onCoachTap;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: LayoutBuilder(
        builder: (context, constraints) {
          final isTight = constraints.maxHeight < 760;

          return BlocBuilder<CoachesCubit, CoachesState>(
            builder: (context, state) {
              return Padding(
                padding: EdgeInsets.fromLTRB(
                  20,
                  isTight ? 14 : 20,
                  20,
                  isTight ? 14 : 16,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      padding: EdgeInsets.symmetric(
                        horizontal: isTight ? 12 : 14,
                        vertical: isTight ? 8 : 10,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFFE7EFE8),
                        borderRadius: BorderRadius.circular(18),
                        border: Border.all(color: const Color(0xFFD9E6DB)),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.auto_awesome_rounded,
                            size: isTight ? 14 : 16,
                            color: const Color(0xFF2E6A5A),
                          ),
                          const SizedBox(width: 8),
                          Text(
                            '4 specialists ready',
                            style: TextStyle(
                              fontSize: isTight ? 12 : 13,
                              fontWeight: FontWeight.w700,
                              color: const Color(0xFF2E6A5A),
                            ),
                          ),
                        ],
                      ),
                    ),
                    SizedBox(height: isTight ? 14 : 18),
                    Text(
                      'Choose your coach',
                      style: Theme.of(context).textTheme.headlineMedium
                          ?.copyWith(fontSize: isTight ? 26 : null),
                    ),
                    SizedBox(height: isTight ? 8 : 10),
                    Text(
                      'Each assistant has a dedicated persona, and the prompt mapping is prepared through the Remote Config layer.',
                      maxLines: isTight ? 2 : 3,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                        fontSize: isTight ? 15 : null,
                        height: isTight ? 1.35 : null,
                      ),
                    ),
                    SizedBox(height: isTight ? 14 : 20),
                    Expanded(
                      child: switch (state.status) {
                        CoachesStatus.loading ||
                        CoachesStatus.initial => const Center(
                          child: CircularProgressIndicator(),
                        ),
                        CoachesStatus.failure => Center(
                          child: Text(
                            state.errorMessage ?? 'Something went wrong.',
                          ),
                        ),
                        CoachesStatus.loaded => LayoutBuilder(
                          builder: (context, gridConstraints) {
                            final itemHeight =
                                (gridConstraints.maxHeight - 16) / 2;
                            final itemWidth =
                                (gridConstraints.maxWidth - 16) / 2;
                            final childAspectRatio = itemWidth / itemHeight;

                            return GridView.builder(
                              physics: const NeverScrollableScrollPhysics(),
                              padding: EdgeInsets.zero,
                              itemCount: state.coaches.length,
                              gridDelegate:
                                  SliverGridDelegateWithFixedCrossAxisCount(
                                    crossAxisCount: 2,
                                    mainAxisSpacing: 16,
                                    crossAxisSpacing: 16,
                                    childAspectRatio: childAspectRatio,
                                  ),
                              itemBuilder: (context, index) {
                                final coach = state.coaches[index];
                                return CoachCard(
                                  coach: coach,
                                  compact: isTight,
                                  tight: isTight,
                                  onTap: () => onCoachTap(coach),
                                );
                              },
                            );
                          },
                        ),
                      },
                    ),
                  ],
                ),
              );
            },
          );
        },
      ),
    );
  }
}
