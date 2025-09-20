import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:twitter_clone/components/my_alert_box.dart';
import 'package:twitter_clone/components/my_bio_box.dart';
import 'package:twitter_clone/components/my_follow_button.dart';
import 'package:twitter_clone/components/my_post_tile.dart';
import 'package:twitter_clone/components/my_profile_stats.dart';
import 'package:twitter_clone/helper/navigate.dart';
import 'package:twitter_clone/models/post.dart';
import 'package:twitter_clone/models/user_profile.dart';
import 'package:twitter_clone/pages/follow_details_page.dart';
import 'package:twitter_clone/services/database/database_provider.dart';
import 'package:twitter_clone/services/database/database_service.dart';

class ProfilePage extends StatefulWidget {
  final String uId;
  const ProfilePage({super.key, required this.uId});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {

  late final _databaseProvider = Provider.of<DatabaseProvider>(
    context,
    listen: false,
  );

  late final _databaseProviderListener = Provider.of<DatabaseProvider>(context);
  final _auth = FirebaseAuth.instance;

  UserProfile? user;

  bool _isloading = true;
  //bool _isBioUpdate = true;
  bool _isFollowing = false;

  TextEditingController bioController = TextEditingController();

  @override
  void initState() {
    super.initState();
    loadUser();
  }

  Future<void> loadUser() async {
    user = await _databaseProvider.userProfile(widget.uId);

    await _databaseProvider.loadFollowers(widget.uId);
    await _databaseProvider.loadFollowing(widget.uId);

    _isFollowing = _databaseProvider.isFollowing(widget.uId);

    setState(() {
      // if (_isBioUpdate && _isloading) {
      //   _isloading = false;
      //   _isBioUpdate = false;
      // } else if (_isBioUpdate) {
      //   _isBioUpdate = false;
      // } else if (_isloading) {
      //   _isloading = false;
      // }
      _isloading=false;
    });
  }

  Future<void> _toggleFollow() async {
    if (_isFollowing) {
      showDialog(
        context: context,
        builder:
            (context) => AlertDialog(
              title: Text("Unfollow"),
              content: Text("Are you sure you want to unfollow this user"),
              actions: [
                TextButton(
                  onPressed: () {
                    Navigator.pop(context);
                  },
                  child: Text("cancel"),
                ),

                TextButton(
                  onPressed: () async {
                    Navigator.pop(context);
                    await _databaseProvider.unFollowUser(widget.uId);
                  },
                  child: Text("yes"),
                ),
              ],
            ),
      );
    } else {
      await _databaseProvider.followUser(widget.uId);
    }

    await loadUser();

    //_isFollowing = !_isFollowing;

    // setState(() {
    //   _isFollowing = !_isFollowing;
    // });
  }

  void showEditDialog() {
    showDialog(
      context: context,
      builder: (context) {
        return MyAlertBox(
          pressed: updateBio,
          textController: bioController,
          alertText: user!.bio,
          hintText: "write your bio",
          pressedText: "save",
        );
      },
    );
  }

  Future<void> updateBio() async {
    // setState(() {
    //   //_isloading = true;
    //   _isBioUpdate = true;
    // });

    await DatabaseProvider().updateBio(bioController.text);

    await loadUser();

    // setState(() {
    //   _isloading=false;
    // });
  }

  Future<void> deletePost(String postId) async {
    setState(() {
      _isloading = true;
    });

    await _databaseProvider.deletePost(postId);
    await _databaseProvider.loadAllPost();
    setState(() {
      _isloading = false;
      //print("in set state");
    });
  }

  void showDeleteDialog(String postId) {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text(
            "delete this post?",
            style: TextStyle(
              fontSize: 20,
              color: Theme.of(context).colorScheme.primary,
            ),
          ),
          actions: [
            TextButton(
              onPressed: () async {
                Navigator.pop(context);
                deletePost(postId);
              },
              child: Text("Yes"),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final allUserPosts = _databaseProvider.fetchUserPosts(widget.uId);

    _isFollowing = _databaseProviderListener.isFollowing(widget.uId);

    final noOfFollowers = _databaseProviderListener.getFollowersCount(widget.uId);
    final noOfFollowing = _databaseProviderListener.getFollowingCount(widget.uId);
    print(noOfFollowers);

    return Scaffold(
      appBar: AppBar(
        title: Text(_isloading ? 'Loading...' : user!.name),
        centerTitle: true,
        foregroundColor: Theme.of(context).colorScheme.primary,
        leading: IconButton(onPressed: (){
          return goHomePage(context);
        }, icon: Icon(Icons.arrow_back)),
      ),
      body: Container(
        margin: EdgeInsets.only(left: 20, right: 20),
        child: ListView(
          children: [
            Align(
              alignment: Alignment.center,
              child: Text(
                _isloading ? 'Loading...' : '@' + user!.userName,
                style: TextStyle(
                  color: Theme.of(context).colorScheme.primary,
                  fontSize: 18,
                ),
              ),
            ),
            Container(
              margin: EdgeInsets.only(left: 130, right: 130, top: 30),
              padding: EdgeInsets.only(top: 20, bottom: 20),
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.secondary,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Icon(
                Icons.person,
                size: 70,
                color: Theme.of(context).colorScheme.primary,
              ),
            ),

            SizedBox(height: 25),

            MyProfileStats(
              noOfFollowers: noOfFollowers,
              noOfFollowing: noOfFollowing,
              noOfPost: allUserPosts.length,
              onTap: (){
                gofollowDetailsPage(context,widget.uId);
              }
            ),

            SizedBox(height: 25),

            (_auth.currentUser!.uid != widget.uId)
                ? MyFollowButton(
                  isFollowing: _isFollowing,
                  pressed: _toggleFollow,
                )
                : SizedBox(),

            Container(
              margin: EdgeInsets.only(top: 40),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    "BIO",
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.primary,
                    ),
                  ),
                  (_isloading
                      ? Text("...")
                      : ((_auth.currentUser!.uid == user!.uId)
                          ? GestureDetector(
                            onTap: () {
                              showEditDialog();
                            },
                            child: Icon(
                              Icons.edit,
                              color: Theme.of(context).colorScheme.primary,
                            ),
                          )
                          : SizedBox()
                      //
                      )),
                ],
              ),
            ),

            MyBioBox(bio: _isloading?"...": user!.bio),

            SizedBox(height: 25),

            Text(
              "POSTS",
              style: TextStyle(color: Theme.of(context).colorScheme.primary),
            ),

            SizedBox(height: 10),

            _isloading
                ? Center(child: CircularProgressIndicator())
                : (allUserPosts.isEmpty
                    ? Center(child: Text("No Post Yet..."))
                    : Container(
                      child: ListView.builder(
                        shrinkWrap: true,
                        physics: NeverScrollableScrollPhysics(),
                        itemCount: allUserPosts.length,
                        itemBuilder: (context, index) {
                          final post = allUserPosts[index];
                          return MyPostTile(
                            post: post,
                            userTapped: () {
                              return goUserPage(context, post.uId);
                            },
                            postTapped: () {
                              return goPostPage(context, post);
                            },
                          );
                        },
                      ),
                    )),
          ],
        ),
      ),
    );
  }
}
