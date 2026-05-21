import '../models/models.dart';

class HeadHunterService {
  static Future<List<Company>> getAllCompanies() async {
    await Future.delayed(const Duration(milliseconds: 200));
    return companies;
  }

  static Future<List<Candidate>> getAllCandidates() async {
    await Future.delayed(const Duration(milliseconds: 200));
    return candidates;
  }

  static Future<Company> getCompanyById(String id) async {
    await Future.delayed(const Duration(milliseconds: 200));
    return companies.firstWhere((company) => company.id == id);
  }

  static Future<Candidate> getCandidateById(String id) async {
    await Future.delayed(const Duration(milliseconds: 200));
    return candidates.firstWhere((candidate) => candidate.id == id);
  }
}