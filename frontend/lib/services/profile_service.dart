import '../core/api/api_client.dart';
import '../core/api/api_parsing.dart';
import '../models/user_model.dart';
import 'session_store.dart';

/// Own profile management plus the student directory.
class ProfileService {
  ProfileService({required this.api, required this.session});

  final ApiClient api;
  final SessionStore session;

  // ---------------------------------------------------------------- Directory

  Future<List<UserModel>> fetchStudents({String? search, String? skill, String? angkatan}) async {
    final response = await api.get('/students', query: {
      if (search != null && search.trim().isNotEmpty) 'search': search.trim(),
      if (skill != null && skill != 'Semua') 'skill': skill,
      if (angkatan != null && angkatan != 'Semua') 'angkatan': angkatan,
    });
    return parseDataList(response, UserModel.fromApiJson);
  }

  Future<UserModel> fetchStudent(String userId) async {
    final response = await api.get('/students/$userId');
    return parseDataItem(response, UserModel.fromApiJson, notFoundMessage: 'Mahasiswa tidak ditemukan.');
  }

  // ---------------------------------------------------------------- Own profile

  /// Reloads `/auth/me` and stores the fresh user in the session.
  Future<UserModel> refreshMe() async {
    final response = await api.get('/auth/me');
    final data = response['data'];
    final user = UserModel.fromApiJson(Map<String, dynamic>.from((data as Map)['user'] as Map));
    session.setCurrentUser(user);
    return user;
  }

  Future<UserModel> updateProfile(UserModel user) async {
    await api.put('/profile', body: user.toProfilePayload());
    return refreshMe();
  }

  Future<UserModel> syncSkills(List<SkillItem> skills) async {
    await api.put('/profile/skills', body: {
      'skills': skills.map((s) => {'name': s.name, 'level': s.level}).toList(),
    });
    return refreshMe();
  }

  Future<UserModel> savePortfolio(PortfolioProject project) async {
    final body = {
      'title': project.title,
      'description': project.description,
      'tech_stack': project.techStack,
      'project_url': project.projectUrl,
      'github_url': project.githubUrl,
    };

    if (project.id.isEmpty) {
      await api.post('/profile/portfolios', body: body);
    } else {
      await api.put('/profile/portfolios/${project.id}', body: body);
    }
    return refreshMe();
  }

  Future<UserModel> deletePortfolio(String id) async {
    await api.delete('/profile/portfolios/$id');
    return refreshMe();
  }

  /// Creates or updates a certificate. [file] (image or PDF) is optional;
  /// [removeFile] drops the current file without uploading a new one.
  Future<UserModel> saveCertificate(
    CertificateItem cert, {
    UploadFile? file,
    bool removeFile = false,
  }) async {
    final fields = <String, String>{
      'title': cert.title,
      'issuer': cert.issuer,
      'issue_date': cert.issueDate.toIso8601String().split('T').first,
      'credential_url': cert.credentialUrl ?? '',
      if (removeFile) 'remove_file': '1',
    };

    final path = cert.id.isEmpty ? '/profile/certificates' : '/profile/certificates/${cert.id}';
    await api.multipart(path, fields: fields, files: [?file]);
    return refreshMe();
  }

  Future<UserModel> deleteCertificate(String id) async {
    await api.delete('/profile/certificates/$id');
    return refreshMe();
  }
}
