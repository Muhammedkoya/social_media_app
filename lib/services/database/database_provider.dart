import 'dart:collection';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:twitter_clone/models/comment.dart';
import 'package:twitter_clone/models/post.dart';
import 'package:twitter_clone/models/user_profile.dart';
import 'package:twitter_clone/services/database/database_service.dart';

class DatabaseProvider extends ChangeNotifier {
  final _dataService = DatabaseService();
  final _auth = FirebaseAuth.instance;

  Future<UserProfile?> userProfile(String uId) async {
    return await _dataService.getUserInfo(uId);
  }

  Future<void> updateBio(String bio) async {
    await _dataService.updateUserBioInFirebase(bio);
  }

  /*

  post

  */

  List<Post> _allPost = [];

  List<Post> get allPost => _allPost;

  List<Post> _followPost = [];

  List<Post> get followPost => _followPost;

  Future<void> loadFollowPost() async {
    final String currentUid = _auth.currentUser!.uid;
    final followIds =await _dataService.getFollowingFromFirebase(currentUid);
    final followPost = allPost.where((post)=> followIds.contains(post.uId)).toList();
    _followPost=followPost;
    notifyListeners();
  }

  Future<void> postMessage(String message) async {
    await _dataService.postMessageInFirebase(message);
    await loadAllPost();
  }

  Future<void> loadAllPost() async {
    final allPost = await _dataService.getAllPostFromFirebase();

    final blockedUserIds = await _dataService.getBlockedUsersFromFirebase();

    _allPost =
        allPost.where((post) => !blockedUserIds.contains(post.uId)).toList();

    loadFollowPost();

    initializeLikeMap();

    notifyListeners();
  }

  List<Post> fetchUserPosts(String uId) {
    return _allPost.where((post) => post.uId == uId).toList();
  }

  Future<void> deletePost(String postId) async {
    await _dataService.deletePostFromFirebase(postId);
  }

  Map<String, dynamic> _likeCountMap = {};

  bool isPostLikedByUser(String postId) => _likedList.contains(postId);

  int getPostLikeCount(String postId) => _likeCountMap[postId] ?? 0;

  List<String> _likedList = [];

  void initializeLikeMap() {
    String currentUserId = _auth.currentUser!.uid;

    //to clear when a new user logs in
    _likedList.clear();

    for (var post in _allPost) {
      _likeCountMap[post.id] = post.likeCount;
      if (post.likedBy.contains(currentUserId)) {
        _likedList.add(post.id);
      }
    }
  }

  Future<void> toggleLike(String postId) async {
    var originalLikeCountMap = _likeCountMap;
    var originalLikedList = _likedList;

    if (_likedList.contains(postId)) {
      _likedList.remove(postId);
      _likeCountMap[postId] = (_likeCountMap[postId] ?? 0) - 1;
    } else {
      _likedList.add(postId);
      _likeCountMap[postId] = (_likeCountMap[postId] ?? 0) + 1;
    }

    notifyListeners();

    try {
      await _dataService.toggoleLikeInFirebase(postId);
    } catch (e) {
      print(e);
      _likedList = originalLikedList;
      _likeCountMap = originalLikeCountMap;
      notifyListeners();
    }
  }

  Map<String, List<Comment>> _allcomments = {
    // this stores a postId and the comments related to a postId
  };

  List<Comment> getComments(String postId) => _allcomments[postId] ?? [];

  Future<void> loadAllComments(String postId) async {
    List<Comment> comments = await _dataService.fetchCommentsFromFirebase(
      postId,
    );
    _allcomments[postId] = comments;
    notifyListeners();
  }

  Future<void> addComment(String postId, String message) async {
    await _dataService.saveCommentInFirebase(postId, message);
    await loadAllComments(postId);
  }

  Future<void> deleteComment(String commentId, String postId) async {
    await _dataService.deleteCommentFromFirebase(commentId);
    await loadAllComments(postId);
  }

  List<UserProfile> _blockedUsers = [];

  List<UserProfile> get blockedUsers => _blockedUsers;

  Future<void> loadBlockedUser() async {
    final currentUserId = _auth.currentUser!.uid;

    final blockedUsersIds = await _dataService.getBlockedUsersFromFirebase();

    final blockedUserDatas = await Future.wait(
      blockedUsersIds.map((uId) => _dataService.getUserInfo(uId)),
    );

    _blockedUsers = blockedUserDatas.whereType<UserProfile>().toList();

    notifyListeners();
  }

  Future<void> blockUser(String userId) async {
    await _dataService.blockUserInFirebase(userId);
    await loadBlockedUser();
    await loadAllPost();
    notifyListeners();
  }

  Future<void> unBlockUser(String blockedUserId) async {
    await _dataService.unBlockUserFromFirebase(blockedUserId);
    await loadBlockedUser();
    await loadAllPost();
    notifyListeners();
  }

  Future<void> reportUser(String userId, String postId) async {
    await _dataService.reportUserInFirebase(userId, postId);
  }

  final Map<String, List<String>> _mapOfFollowers = {};

  final Map<String, List<String>> _mapOfFollowing = {};

  final Map<String, int> _followersCount = {};

  final Map<String, int> _followingCount = {};

  int getFollowersCount(String uId) => _followersCount[uId] ?? 0;

  int getFollowingCount(String uId) => _followingCount[uId] ?? 0;

  Future<void> loadFollowers(String uId) async {
    final listOfFollowers = await _dataService.getFollowersFromFirebase(uId);
    _mapOfFollowers[uId] = listOfFollowers;
    _followersCount[uId] = listOfFollowers.length;
    notifyListeners();
  }

  Future<void> loadFollowing(String uId) async {
    final listOfFollowing = await _dataService.getFollowingFromFirebase(uId);
    _mapOfFollowing[uId] = listOfFollowing;
    _followingCount[uId] = listOfFollowing.length;
    notifyListeners();
  }

  Future<void> followUser(String targetId) async {
    final currentId = _auth.currentUser!.uid;

    _mapOfFollowers.putIfAbsent(targetId, () => []);
    _mapOfFollowing.putIfAbsent(currentId, () => []);

    if (!_mapOfFollowers[targetId]!.contains(currentId)) {
      _mapOfFollowers[targetId]?.add(currentId);
      _followersCount[targetId] = (_followersCount[targetId] ?? 0) + 1;

      print("sdfnkjfndsk");
      print(_mapOfFollowers[targetId]);
      _mapOfFollowing[currentId]?.add(targetId);
      _followingCount[currentId] = (_followersCount[currentId] ?? 0) + 1;
    }

    notifyListeners();

    try {
      await _dataService.followUserInFirebase(targetId);
      await loadFollowers(currentId);
      await loadFollowing(currentId);
    } catch (e) {
      _mapOfFollowers[targetId]?.remove(currentId);
      _followersCount[targetId] = (_followersCount[targetId] ?? 0) - 1;

      _mapOfFollowing[currentId]?.remove(targetId);
      _followingCount[currentId] = (_followersCount[currentId] ?? 0) - 1;

      notifyListeners();
      print(e);
    }
  }

  Future<void> unFollowUser(String targetId) async {
    final currentId = _auth.currentUser!.uid;

    _mapOfFollowers.putIfAbsent(targetId, () => []);
    _mapOfFollowing.putIfAbsent(currentId, () => []);

    if (_mapOfFollowers[targetId]!.contains(currentId)) {
      _mapOfFollowers[targetId]?.remove(currentId);
      _followersCount[targetId] = (_followersCount[targetId] ?? 1) - 1;

      _mapOfFollowing[currentId]?.remove(targetId);
      _followingCount[currentId] = (_followersCount[currentId] ?? 1) - 1;
    }

    notifyListeners();

    try {
      await _dataService.unFollowUserInFirebase(targetId);
      await loadFollowers(currentId);
      await loadFollowing(currentId);
    } catch (e) {
      _mapOfFollowers[targetId]?.add(currentId);
      _followersCount[targetId] = (_followersCount[targetId] ?? 0) + 1;

      _mapOfFollowing[currentId]?.add(targetId);
      _followingCount[currentId] = (_followersCount[currentId] ?? 0) + 1;

      notifyListeners();
      print(e);
    }
  }

  bool isFollowing(String uId) {
    String currentId = _auth.currentUser!.uid;
    return _mapOfFollowers[uId]?.contains(currentId) ?? false;
  }

  Map<String, List<UserProfile>> userFollowers = {};

  Map<String, List<UserProfile>> userFollowing = {};

  List<UserProfile> getUserFollowers(String uId) => userFollowers[uId] ?? [];

  List<UserProfile> getUserFollowing(String uId) => userFollowing[uId] ?? [];

  Future<void> loadUserFollowers(String uId) async {
    List<UserProfile> followersProfiles = [];
    
    final userFollowersId = await _dataService.getFollowersFromFirebase(uId);

    for (String followerId in userFollowersId) {
      final followerProfile = await _dataService.getUserInfo(followerId);
      if(followerProfile!=null){
        followersProfiles.add(followerProfile);
      }  
    }

    userFollowers[uId]=followersProfiles;  
    notifyListeners();
  }


  Future<void> loadUserFollowing(String uId) async {
    List<UserProfile> followingProfiles = [];
    
    final userFollowingId = await _dataService.getFollowingFromFirebase(uId);

    for (String followingId in userFollowingId) {
      final followingProfile = await _dataService.getUserInfo(followingId);
      if(followingProfile!=null){
        followingProfiles.add(followingProfile);
      }  
    }

    userFollowing[uId]=followingProfiles;  
    notifyListeners();
  }



  List<UserProfile> _searchResults = [];

  List<UserProfile> get searchResults => _searchResults;

  void setSearchResults() {
    _searchResults=[];
  }

  Future<void> loadSearchResults (String searchText) async {
    try{
      final userProfiles = await _dataService.getSearchResults(searchText);
      _searchResults=userProfiles;
      notifyListeners();
    }catch(e){
      print(e);
    }
  }


}
