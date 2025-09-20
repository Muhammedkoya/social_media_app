import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';

class Comment {
  String id;
  String uId;
  String postId;
  String message;
  String name;
  String userName;
  Timestamp time;

  Comment({
    required this.id,
    required this.uId,
    required this.postId,
    required this.name,
    required this.userName,
    required this.message,
    required this.time,
  });

  factory Comment.fromDocument(DocumentSnapshot doc) {
    return Comment(
      id: doc.id,
      uId: doc['uId'],
      postId: doc['postId'],
      name: doc['name'],
      userName: doc['userName'],
      message: doc['message'],
      time: doc['time'],
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'uId': uId,
      'postId': postId,
      'name': name,
      'userName': userName,
      'message': message,
      'time': Timestamp.now(),
    };
  }
}
