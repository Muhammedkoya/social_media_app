import 'package:cloud_firestore/cloud_firestore.dart';

class UserProfile {

  String uId;
  String name;
  String email;
  String userName;
  String bio;

  UserProfile({
    required this.uId,
    required this.name,
    required this.email,
    required this.userName,
    required this.bio
  });

  factory UserProfile.fromDocument(DocumentSnapshot doc){
    return UserProfile(name: doc['name'], email: doc['email'], uId: doc['uId'], userName: doc['userName'], bio: doc['bio']);
  }

  Map<String, dynamic> toMap () {
    return {
      'name': name,
      'email': email,
      'uId': uId,
      'userName': userName,
      'bio': bio,
    };
  }

  UserProfile mapToUserProfile (Map<String, dynamic> userMap){
    return UserProfile(name: userMap['name'], email: userMap['email'],  uId: userMap['uId'], userName: userMap['userName'], bio: userMap['bio']);
  }

}
