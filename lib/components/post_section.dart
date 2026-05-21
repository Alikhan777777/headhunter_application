import 'package:flutter/material.dart';
import '../models/models.dart';
import 'post_card.dart';

class CandidateSection extends StatelessWidget {
  const CandidateSection({
    super.key,
    required this.candidates,
    required this.onCandidateTap,
  });

  final List<Candidate> candidates;
  final ValueChanged<String> onCandidateTap;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Text(
            'Top Candidates',
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
        const SizedBox(height: 12),
        ...candidates.map((candidate) {
          return CandidateCard(
            candidate: candidate,
            onTap: () => onCandidateTap(candidate.id),
          );
        }),
      ],
    );
  }
}