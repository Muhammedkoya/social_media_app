

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:twitter_clone/models/comment.dart';
import 'package:twitter_clone/models/post.dart';
import 'package:twitter_clone/models/user_profile.dart';

class DatabaseService {
  final FirebaseFirestore _firebase = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  Future<void> saveUserInfo(String name, String email) async {
    User? currentUser = _auth.currentUser;
    String uId = currentUser!.uid;
    String userName = email.split('@')[0];

    UserProfile user = UserProfile(
      uId: uId,
      name: name,
      email: email,
      userName: userName,
      bio: "",
    );

    await _firebase.collection("Users").doc(uId).set(user.toMap());
  }

  Future<UserProfile?> getUserInfo(String uId) async {
    try {
      DocumentSnapshot doc = await _firebase.collection("Users").doc(uId).get();
      return UserProfile.fromDocument(doc);
    } catch (e) {
      print(e.toString());
      return null;
    }
  }

  Future<void> updateUserBioInFirebase(String bio) async {
    String currentUid = _auth.currentUser!.uid;

    try {
      await _firebase.collection('Users').doc(currentUid).update({'bio': bio});
    } catch (e) {
      print("unable to update bio ${e.toString()}");
    }
  }


 

Future<void> deleteUserInfoInFirebase(String userId) async {
  WriteBatch batch = _firebase.batch();


  DocumentReference userReference = _firebase.collection("Users").doc(userId);
  batch.delete(userReference);

  QuerySnapshot userPosts = await _firebase.collection("Posts").where('uId', isEqualTo: userId).get();
  Set<String> postsBeingDeleted = {}; 
  for (var post in userPosts.docs) {
    batch.delete(post.reference);
    postsBeingDeleted.add(post.id);
  }

  QuerySnapshot userComments = await _firebase.collection("Comments").where('uId', isEqualTo: userId).get();
  for (var comment in userComments.docs) {
    batch.delete(comment.reference);
  }


  QuerySnapshot posts = await _firebase.collection('Posts').get();
  for (QueryDocumentSnapshot post in posts.docs) {
    if (postsBeingDeleted.contains(post.id)) {

      continue;
    }

    Map<String, dynamic> postData = post.data() as Map<String, dynamic>;
    var likedBy = postData['likedBy'] as List<dynamic>? ?? [];

    if (likedBy.contains(userId)) {
      batch.update(post.reference, {
        'likedBy': FieldValue.arrayRemove([userId]),
        'likeCount': FieldValue.increment(-1),
      });
    }
  }

  try {
    await batch.commit();
  } catch (e, stackTrace) {
    print("Batch commit failed: $e");
    print("Stacktrace: $stackTrace");
  }
}




  Future<void> postMessageInFirebase(String message) async {
    try {
      String uId = _auth.currentUser!.uid;

      UserProfile? user = await getUserInfo(uId);

      Post newPost = Post(
        id: '',
        uId: uId,
        name: user!.name,
        userName: user.userName,
        message: message,
        time: Timestamp.now(),
        likeCount: 0,
        likedBy: [],
      );

      Map<String, dynamic> newPostMap = newPost.toMap();

      await _firebase.collection("Posts").add(newPostMap);
    } catch (e) {
      print(e.toString());
    }
  }

  Future<List<Post>> getAllPostFromFirebase() async {
    try {
      QuerySnapshot snapshot =
          await _firebase
              .collection("Posts")
              .orderBy('time', descending: true)
              .get();
      print("returning lists");
      return snapshot.docs.map((doc) => Post.fromDocument(doc)).toList();
    } catch (e) {
      print(e.toString());
      print("in catch");
      return [];
    }
  }

  Future<void> deletePostFromFirebase(String postId) async {
    try {
      await _firebase.collection("Posts").doc(postId).delete();
    } catch (e) {
      print("unable to delete");
    }
  }

  Future<void> toggoleLikeInFirebase(String postId) async {
    try {
      String uId = _auth.currentUser!.uid;
      DocumentReference postDoc = _firebase.collection("Posts").doc(postId);
      await _firebase.runTransaction((transaction) async {
        DocumentSnapshot postSnapshot = await transaction.get(postDoc);

        // if(postSnapshot.exists){
        List<String> likedByInFirebasse = List<String>.from(
          postSnapshot["likedBy"] ?? [],
        );

        int likeCountInFirebase = postSnapshot["likeCount"];

        if (!likedByInFirebasse.contains(uId)) {
          likedByInFirebasse.add(uId);
          likeCountInFirebase++;
        } else {
          likedByInFirebasse.remove(uId);
          likeCountInFirebase--;
        }

        await transaction.update(postDoc, {
          'likeCount': likeCountInFirebase,
          'likedBy': likedByInFirebasse,
        });
        // }else{

        //   print("document does not exits");
        //     print(postId);

        // }
      });
    } catch (e) {
      print(e);
    }
  }



  Future<void> saveCommentInFirebase(String postId, String message) async {
    try {
      String uId = _auth.currentUser!.uid;
      UserProfile? user = await getUserInfo(uId);
      String name = user!.name;
      String userName = user.userName;
      Timestamp time = Timestamp.now();

      Comment newComment = Comment(
        id: '',
        uId: uId,
        postId: postId,
        name: name,
        userName: userName,
        message: message,
        time: time,
      );

      Map<String , dynamic> newCommentMap = newComment.toMap();

      await _firebase.collection('Comments').add(newCommentMap);
    } catch (e) {
      print(e);
    }
  }

  Future<void> deleteCommentFromFirebase (String commentId) async {
    try{
    await _firebase.collection('Comments').doc(commentId).delete();
    }catch(e){
      print(e);
    }
  }

  Future<List<Comment>> fetchCommentsFromFirebase (String postId) async {
    try{
      QuerySnapshot snapshot = await _firebase.collection('Comments').where('postId',isEqualTo: postId).get();
      return snapshot.docs.map((doc)=> Comment.fromDocument(doc)).toList();
    }catch(e){
      print(e);
      return [];
    }
  }



  Future<void> reportUserInFirebase(String userId, String postId) async {

    final currentUserId = _auth.currentUser!.uid;

    final report = {
      'reportedBy' : currentUserId,
      'messageId' : postId,
      'messageOwnerId' : userId,
      'time' : Timestamp.now(),
    };

    await _firebase.collection("Reports").add(report);
  }

  Future<void> blockUserInFirebase(String userId) async {
    
    final currentUserId = _auth.currentUser!.uid;

    await _firebase.collection("Users").doc(currentUserId).collection("BlockedUsers").doc(userId).set({});
  }

  Future<void> unBlockUserFromFirebase(String blockedUserId) async {
    
    final currentUserId = _auth.currentUser!.uid;

    await _firebase.collection("Users").doc(currentUserId).collection("BlockedUsers").doc(blockedUserId).delete();
  }

  Future<List<String>> getBlockedUsersFromFirebase () async {

    final currentUserId = _auth.currentUser!.uid;

    final QuerySnapshot snapshot = await _firebase.collection("Users").doc(currentUserId).collection('BlockedUsers').get();

    return snapshot.docs.map((doc)=>doc.id).toList();
  }


  Future<void> followUserInFirebase(String uId) async {
    String currentUid = _auth.currentUser!.uid;
    await _firebase.collection("Users").doc(currentUid).collection("Following").doc(uId).set({});
    await _firebase.collection("Users").doc(uId).collection("Followers").doc(currentUid).set({});
  }

  Future<void> unFollowUserInFirebase(String uId) async {
    String currentUid = _auth.currentUser!.uid;
    await _firebase.collection("Users").doc(currentUid).collection("Following").doc(uId).delete();
    await _firebase.collection("Users").doc(uId).collection("Followers").doc(currentUid).delete();
  }

  Future<List<String>> getFollowersFromFirebase (String uId) async {
    QuerySnapshot snapshot = await _firebase.collection("Users").doc(uId).collection("Followers").get();
    return snapshot.docs.map((doc)=>doc.id).toList();
  }

  Future<List<String>> getFollowingFromFirebase (String uId) async {
    QuerySnapshot snapshot = await _firebase.collection("Users").doc(uId).collection("Following").get();
    return snapshot.docs.map((doc)=>doc.id).toList();
  }


  Future<List<UserProfile>> getSearchResults(String searchText) async {
    try{
      QuerySnapshot snapshot= await _firebase.collection("Users").where('userName',isGreaterThanOrEqualTo: searchText).where('userName',isLessThanOrEqualTo: '$searchText\uf8ff').get();
      return snapshot.docs.map((doc)=>UserProfile.fromDocument(doc)).toList();
    }catch(e){
      print(e);
      return [];
    }
  }



}
