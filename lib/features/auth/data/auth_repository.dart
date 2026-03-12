import 'user_model.dart';

class AuthRepository {
  Future<UserModel> login(String username, String password) async {
    await Future.delayed(const Duration(seconds: 1));

    return UserModel(
      id: "AG001",
      name: "Agent One",
      floatBalance: 100000,
      agentId: "AGENT_001",
      companyId: "COMPANY_001",
    );
  }
}
