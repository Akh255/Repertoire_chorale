class AdminAccount {
  AdminAccount({
    required this.id,
    required this.name,
    required this.passwordHash,
  });

  final String id;
  final String name;
  final String passwordHash;

  Map<String, Object?> toMap() => {
    'id': id,
    'name': name,
    'passwordHash': passwordHash,
  };

  factory AdminAccount.fromMap(Map map) {
    return AdminAccount(
      id: map['id'] as String,
      name: map['name'] as String? ?? '',
      passwordHash: map['passwordHash'] as String? ?? '',
    );
  }
}
