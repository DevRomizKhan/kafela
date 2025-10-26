class UserModel {
  final String uid;
  final String email;
  final String role;
  final bool approved;

  UserModel({
    required this.uid,
    required this.email,
    required this.role,
    required this.approved,
  });

  Map<String, dynamic> toMap() => {
    'uid': uid,
    'email': email,
    'role': role,
    'approved': approved,
  };

  factory UserModel.fromMap(Map<String, dynamic> map) => UserModel(
    uid: map['uid'],
    email: map['email'],
    role: map['role'],
    approved: map['approved'],
  );
}
