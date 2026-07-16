class UserModel {
  final int id;
  final String email;
  final String name;
  final String grade;

  UserModel({
    required this.id,
    required this.email,
    required this.name,
    required this.grade,
  });

  factory UserModel.fromJson(Map json) => UserModel(
    id: json['id'],
    email: json['email'],
    name: json['name'],
    grade: json['grade'],
  );
}

/*

"user": { "id": 1, "email": "user001@mad.co.kr", "name": "홍길동", "grade": "VIP" }*/
