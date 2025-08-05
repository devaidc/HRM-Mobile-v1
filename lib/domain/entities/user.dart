class User {
  final String id;
  final String username;
  final String? email;
  final String? name;
  final String? companyId;
  final Company? company;

  User({
    required this.id,
    required this.username,
    this.email,
    this.name,
    this.companyId,
    this.company,
  });
}

class Company {
  final String id;
  final String name;

  Company({
    required this.id,
    required this.name,
  });
} 