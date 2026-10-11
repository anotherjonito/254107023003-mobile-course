import 'json_read.dart';

class Comment {
  const Comment({
    required this.postId,
    required this.id,
    required this.name,
    required this.email,
    required this.body,
  });

  final int postId;
  final int id;
  final String name;
  final String email;
  final String body;

  factory Comment.fromJson(Map<String, dynamic> json) {
    return Comment(
      postId: readInt(json['postId']),
      id: readInt(json['id']),
      name: readString(json['name']),
      email: readString(json['email']),
      body: readString(json['body']),
    );
  }
}
