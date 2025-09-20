import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:twitter_clone/models/comment.dart';
import 'package:twitter_clone/services/database/database_provider.dart';

class MyCommentTile extends StatelessWidget {

  Comment comment;
  void Function ()? userTapped;

  MyCommentTile({super.key, required this.comment, required this.userTapped});

  FirebaseAuth _auth = FirebaseAuth.instance;

void showMoreOptions(BuildContext context) {
    bool isOwnPost = comment.uId == _auth.currentUser!.uid;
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
                    await Provider.of<DatabaseProvider>(context,listen: false,).deleteComment(comment.id,comment.postId);
                    //await Provider.of<DatabaseProvider>(context,listen: false,).loadAllComments(comment.postId);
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





  @override
  Widget build(BuildContext context) {
    return Container(
      //height: MediaQuery.of(context).size.height*.15,
      //margin: EdgeInsets.only(bottom: 5),
      padding: EdgeInsets.only(left: 10, right: 10, ),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.tertiary,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Column(
        children: [
          // heading container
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
                        comment.name,
                        style: TextStyle(
                          color: Theme.of(context).colorScheme.primary,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      GestureDetector(
                        onTap: userTapped,
                        child: Text(
                          '@' + comment.userName,
                          style: TextStyle(
                            color: Theme.of(context).colorScheme.primary,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                GestureDetector(
                 onTap: (){
                  showMoreOptions(context);
                 },
                  child: Icon(
                    Icons.more_horiz,
                    color: Theme.of(context).colorScheme.primary,
                  ),
                ),
              ],
            ),
          ),

          //message container
          Container(
            //margin: EdgeInsets.only(top: 0),
            child: Row(
              children: [
                Expanded(
                  child: GestureDetector(
                    //onTap: widget.postTapped,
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
                        comment.message,
                        //overflow: TextOverflow.ellipsis,
                        //maxLines: widget.isPostPage ? null : 2,
                        //style: TextStyle(fontFamily: "BadScript"),
                      ),
                    ),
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