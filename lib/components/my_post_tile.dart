import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:twitter_clone/components/my_alert_box.dart';
import 'package:twitter_clone/components/my_post_card.dart';
import 'package:twitter_clone/helper/navigate.dart';
import 'package:twitter_clone/models/comment.dart';
import 'package:twitter_clone/models/post.dart';
import 'package:intl/intl.dart';
import 'package:twitter_clone/pages/post_page.dart';
import 'package:twitter_clone/services/database/database_provider.dart';
import 'package:twitter_clone/services/database/database_service.dart';

class MyPostTile extends StatefulWidget {
  Post post;
  bool isProfilePostTile;
  void Function()? userTapped;
  void Function()? postTapped;
  bool isPostPage;
  MyPostTile({
    super.key,
    required this.post,
    this.isProfilePostTile = false,
    required this.userTapped,
    required this.postTapped,
    this.isPostPage = false,
  });

  @override
  State<MyPostTile> createState() => _MyPostTileState();
}

class _MyPostTileState extends State<MyPostTile> {
  late final _databaseProvider = Provider.of<DatabaseProvider>(
    context,
    listen: false,
  );
  late final _databaseProviderListener = Provider.of<DatabaseProvider>(context);
  FirebaseAuth _auth = FirebaseAuth.instance;

  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    _loadAllComments();
  }

  void showPost() {
    showDialog(
      context: context,
      builder: (context) {
        return MyPostCard(post: widget.post);
      },
    );
  }

  Future<void> _toggleLike() async {
    try {
      await _databaseProvider.toggleLike(widget.post.id);
    } catch (e) {
      print(e);
    }
  }

  /////
  ///
  ///

  void showMoreOptions() {
    bool isOwnPost = widget.post.uId == _auth.currentUser!.uid;
    showModalBottomSheet(
      context: context,
      builder: (context) {
        return SafeArea(
          child: Wrap(
            children: [
              if (isOwnPost)
                ListTile(
                  onTap: () async {
                    Navigator.pop(context);
                    await _databaseProvider.deletePost(widget.post.id);
                    await _databaseProvider.loadAllPost();
                  },
                  leading: Icon(Icons.delete),
                  title: Text(
                    "Delete",
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 17),
                  ),
                )
              else ...[
                ListTile(
                  onTap: () {
                    Navigator.pop(context);
                    _openReportConfirmationBox();
                  },
                  leading: GestureDetector(child: Icon(Icons.flag)),
                  title: Text(
                    "Report",
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 17),
                  ),
                ),

                ListTile(
                  onTap: () {
                    Navigator.pop(context);
                    _openBlockConfirmationBox();
                  },
                  title: Text(
                    "Block",
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 17),
                  ),
                  leading: Icon(Icons.block),
                ),
              ],

              ListTile(
                onTap: () {
                  Navigator.pop(context);
                },
                title: Text(
                  "Cancel",
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 17),
                ),
                leading: GestureDetector(child: Icon(Icons.close)),
              ),
            ],
          ),
        );
      },
    );
  }

  void _openReportConfirmationBox() {
    print("in open");
    showDialog(context: context, builder: (context)=>AlertDialog(
      title: Text("Report Message"),
      content: Text("Are you sure you want to report this message?"),
      actions: [
        TextButton(onPressed: (){
          Navigator.of(context).pop();
        }, child: Text("Cancel")),
        TextButton(onPressed: () async {
          await _databaseProvider.reportUser(widget.post.uId, widget.post.id);
           Navigator.pop(context);
          ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Message reported!"), backgroundColor: Theme.of(context).colorScheme.inversePrimary,));
        }, child: Text("Report"))
      ],
    ));
  }


    void _openBlockConfirmationBox() {
    print("in open");
    showDialog(context: context, builder: (context)=>AlertDialog(
      title: Text("Block User"),
      content: Text("Are you sure you want to block this user?"),
      actions: [
        TextButton(onPressed: (){
          Navigator.of(context).pop();
        }, child: Text("Cancel")),
        TextButton(onPressed: () async {
          await _databaseProvider.blockUser(widget.post.uId);
           Navigator.pop(context);
          ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("User blocked!"), backgroundColor: Theme.of(context).colorScheme.inversePrimary,));
        }, child: Text("Block"))
      ],
    ));
  }


  /////

  final _commentController = TextEditingController();

  void _openCommentBox() {
    showDialog(
      context: context,
      builder:
          (context) => MyAlertBox(
            pressed: () async {
              await _addComment();
            },
            textController: _commentController,
            pressedText: "Comment",
            hintText: "leave a comment...",
          ),
    );
  }

  Future<void> _addComment() async {
    if (_commentController.text.trim().isEmpty) return;

    try {
      await _databaseProvider.addComment(
        widget.post.id,
        _commentController.text.trim(),
      );
    } catch (e) {
      print(e);
    }
  }

  Future<void> _loadAllComments() async {
    try {
      await _databaseProvider.loadAllComments(widget.post.id);
    } catch (e) {
      print(e);
    }
  }

  @override
  Widget build(BuildContext context) {
    bool isPostLikedByCurrentUser = _databaseProviderListener.isPostLikedByUser(
      widget.post.id,
    );
    int likeCount = _databaseProviderListener.getPostLikeCount(widget.post.id);
    int commentCount =
        _databaseProviderListener.getComments(widget.post.id).length;

    return Container(
      //height: MediaQuery.of(context).size.height*.15,
      margin: EdgeInsets.only(bottom: 5),
      padding: EdgeInsets.only(left: 10, right: 10, top: 10, bottom: 20),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.tertiary,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Column(
        children: [
          Container(
            width: double.infinity,
            margin: EdgeInsets.only(top: 5, bottom: 5),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Container(
                  child: Row(
                    children: [
                      Icon(Icons.person, size: 25),
                      SizedBox(width: 15),
                      Text(
                        widget.post.name,
                        style: TextStyle(
                          color: Theme.of(context).colorScheme.primary,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      GestureDetector(
                        onTap: widget.userTapped,
                        child: Text(
                          '@' + widget.post.userName,
                          style: TextStyle(
                            color: Theme.of(context).colorScheme.primary,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                GestureDetector(
                  onTap: showMoreOptions,
                  child: Icon(
                    Icons.more_horiz,
                    color: Theme.of(context).colorScheme.primary,
                  ),
                ),
              ],
            ),
          ),
          Container(
            //margin: EdgeInsets.only(top: 0),
            child: Row(
              children: [
                Expanded(
                  child: GestureDetector(
                    onTap: widget.postTapped,
                    child: Container(
                      // height: MediaQuery.of(context).size.height * .06,
                      // decoration: BoxDecoration(
                      //   color: Theme.of(context).colorScheme.secondary,
                      //   borderRadius: BorderRadius.circular(10),
                      // ),
                      // margin: EdgeInsets.only(left: 10, right: 10),
                      padding: EdgeInsets.only(
                        left: 10,
                        right: 10,
                        top: 5,
                        bottom: 5,
                      ),
                      child: Text(
                        widget.post.message,
                        //overflow: TextOverflow.ellipsis,
                        maxLines: widget.isPostPage ? null : 2,
                        //style: TextStyle(fontFamily: "BadScript"),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          Container(
            padding: EdgeInsets.only(left: 10, top: 10),
            alignment: Alignment.centerLeft,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [

                /// like comment container
                Container(
                  //width: 100,
                 // color: Colors.amber,
                  child: Row(
                    children: [
                      Container(
                        width: 40,
                        //color: Colors.amber,
                        child: Row(
                          children: [
                            GestureDetector(
                              onTap: _toggleLike,
                              child:
                                  isPostLikedByCurrentUser
                                      ? Icon(Icons.favorite, color: Colors.red)
                                      : Icon(
                                        Icons.favorite_border,
                                        color:
                                            Theme.of(
                                              context,
                                            ).colorScheme.primary,
                                      ),
                            ),
                            SizedBox(width: 4),
                            Text(
                              likeCount != 0 ? likeCount.toString() : '',
                              style: TextStyle(
                                fontSize: 16,
                                color: Theme.of(context).colorScheme.primary,
                              ),
                            ),
                          ],
                        ),
                      ),

                      SizedBox(width: 15),
                      GestureDetector(
                        onTap: _openCommentBox,
                        child: Icon(
                          Icons.comment_outlined,
                          color: Theme.of(context).colorScheme.primary,
                        ),
                      ),
                      SizedBox(width: 4),
                      Text(
                        commentCount != 0 ? commentCount.toString() : '',
                        style: TextStyle(
                          fontSize: 16,
                          color: Theme.of(context).colorScheme.primary,
                        ),
                      ),
                    ],
                  ),
                ),


                //time container

                Container(
                  //color: Colors.yellow,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        DateFormat.jm().format(widget.post.time.toDate()),
                        style: TextStyle(
                          color: Theme.of(context).colorScheme.primary,
                            fontSize: 13,
                        ),
                      ),
                      Text(
                        DateFormat.yMMMd().format(widget.post.time.toDate()),
                        style: TextStyle(
                          color: Theme.of(context).colorScheme.primary,
                          fontSize: 13,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
