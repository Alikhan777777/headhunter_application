import '../data/models/application_test.dart' as application_test;
import '../data/models/candidate_test.dart' as candidate_test;
import '../data/models/company_test.dart' as company_test;
import '../data/models/job_appointment_test.dart' as job_appointment_test;
import '../data/models/job_category_test.dart' as job_category_test;
import '../data/models/job_position_test.dart' as job_position_test;
import '../data/models/job_test.dart' as job_test;
import '../data/repositories/headhunter_repository_test.dart'
    as headhunter_repository_test;

void main() {
  application_test.main();
  candidate_test.main();
  company_test.main();
  job_appointment_test.main();
  job_category_test.main();
  job_position_test.main();
  job_test.main();
  headhunter_repository_test.main();
}
