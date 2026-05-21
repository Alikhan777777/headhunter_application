import '../models/models.dart';

List<MapEntry<Company, JobPosition>> filterJobs({
  required List<Company> companies,
  String? selectedCategory,
  String searchQuery = '',
}) {
  final allJobs = <MapEntry<Company, JobPosition>>[];
  for (final company in companies) {
    for (final job in company.jobs) {
      allJobs.add(MapEntry(company, job));
    }
  }

  var filtered = allJobs;

  if (selectedCategory != null) {
    final categoryFilter = selectedCategory.toLowerCase();
    filtered = filtered.where((entry) {
      final jobText =
          '${entry.value.name} ${entry.value.description}'.toLowerCase();
      return jobText.contains(categoryFilter);
    }).toList();
  }

  if (searchQuery.trim().isNotEmpty) {
    final query = searchQuery.trim().toLowerCase();
    filtered = filtered.where((entry) {
      final haystack =
          '${entry.value.name} ${entry.value.description} ${entry.key.name}'
              .toLowerCase();
      return haystack.contains(query);
    }).toList();
  }

  return filtered;
}
