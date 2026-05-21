import '../models/models.dart';

List<Candidate> filterCandidates({
  required List<Candidate> source,
  String searchQuery = '',
  Set<String> excludedIds = const {},
}) {
  var result = source.where((c) => !excludedIds.contains(c.id));

  final query = searchQuery.trim().toLowerCase();
  if (query.isEmpty) {
    return result.toList();
  }

  return result.where((candidate) {
    final haystack = [
      candidate.getFullName(),
      candidate.headline,
      candidate.bio,
      ...candidate.skills,
    ].join(' ').toLowerCase();
    return haystack.contains(query);
  }).toList();
}
