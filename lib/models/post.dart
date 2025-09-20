import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';

class Post {

  final String id;
  final String uId;
  final String name;
  final String userName;
  final String message;
  final Timestamp time;
  final int likeCount;
  final List<String> likedBy;

  Post({
    required this.id,
    required this.uId,
    required this.name,
    required this.userName,
    required this.message,
    required this.time,
    required this.likeCount,
    required this.likedBy
  });

  factory Post.fromDocument(DocumentSnapshot doc){
    return Post(
      id: doc.id, 
      uId: doc['uId'], 
      name: doc['name'], 
      userName: doc['userName'], 
      message: doc['message'], 
      time: doc['time'], 
      likeCount: doc['likeCount'], 
      likedBy: List<String>.from(doc['likedBy']??[]),
      );
  }

  Map<String,dynamic> toMap (){
    return {
      'uId':uId,
      'name':name,
      'userName':userName,
      'message':message,
      'time':time,
      'likeCount':likeCount,
      'likedBy':likedBy,
    };
  }

   

}