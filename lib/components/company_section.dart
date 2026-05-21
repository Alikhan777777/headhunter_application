import 'package:flutter/material.dart';
import '../models/models.dart';
import 'company_landscape_card.dart';

class CompanySection extends StatelessWidget {
  const CompanySection({
    super.key,
    required this.companies,
    required this.onCompanyTap,
  });

  final List<Company> companies;
  final ValueChanged<String> onCompanyTap;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Row(
        children: [
          const SizedBox(width: 4),
          ...companies.map(
                (company) => Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8),
              child: SizedBox(
                width: 200,
                child: CompanyCard(
                  company: company,
                  onTap: () {
                    onCompanyTap(company.id);
                  },
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}