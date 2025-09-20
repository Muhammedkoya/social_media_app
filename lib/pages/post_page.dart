import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:twitter_clone/components/my_comment_tile.dart';
import 'package:twitter_clone/components/my_post_tile.dart';
import 'package:twitter_clone/helper/navigate.dart';
import 'package:twitter_clone/models/post.dart';
import 'package:twitter_clone/services/database/database_provider.dart';

class PostPage extends StatefulWidget {
  Post post;
  void Function()? tapped;
  PostPage({super.key, required this.post,this.tapped=null});

  @override
  State<PostPage> createState() => _PostPageState();
}

class _PostPageState extends State<PostPage> {
  late final _databaseProvider = Provider.of<DatabaseProvider>(
    context,
    listen: false,
  );
  late final _databaseProviderListener = Provider.of<DatabaseProvider>(context);
  FirebaseAuth _auth = FirebaseAuth.instance;

  Future<void> _toggleLike() async {
    try {
      await _databaseProvider.toggleLike(widget.post.id);
    } catch (e) {
      print(e);
    }
  }

  @override
  Widget build(BuildContext context) {
    // bool isPostLikedByCurrentUser = _databaseProviderListener.isPostLikedByUser(
    //   widget.post.id,
    // );
  //  int likeCount = _databaseProviderListener.getPostLikeCount(widget.post.id);
   // int commentCount = _databaseProviderListener.getComments(widget.post.id).length;
   final allComments = _databaseProviderListener.getComments(widget.post.id);
    return Scaffold(
      appBar: AppBar(
        title: Text("P O S T"),
        centerTitle: true,
      ),
      body: Column(
        children: [
          Container(
            //margin: EdgeInsets.only(left: 10,right: 10),
            child: MyPostTile(post: widget.post, isPostPage: true,userTapped: (){
              return goUserPage(context, widget.post.uId);
            },
            postTapped: (){
              return goPostPage(context, widget.post);
            },
            ),
          ),

          Container(
            padding: EdgeInsets.symmetric(vertical: 13),
            width: MediaQuery.of(context).size.width,
            child: Center(child: Text("Comments",style: TextStyle(fontSize: 17, color: Theme.of(context).colorScheme.primary),)),
             decoration: BoxDecoration(
                //borderRadius: BorderRadius.only(topLeft: Radius.circular(5),topRight: Radius.circular(5)),
                 color: Theme.of(context).colorScheme.tertiary,
              ),
          ),
          
          Expanded(
            child: Container(
              //height: MediaQuery.of(context).size.height*.6,
              //margin: EdgeInsets.only(left: 10,right: 10),
              decoration: BoxDecoration(
                //borderRadius: BorderRadius.only(topLeft: Radius.circular(5),topRight: Radius.circular(5)),
                 color: Theme.of(context).colorScheme.tertiary,
              ),
             
              child: allComments.isEmpty? Center(child: Text("No Comments Yet"),):
            ListView.builder(
              // physics: NeverScrollableScrollPhysics(),
              // shrinkWrap: true,
              itemCount: allComments.length,
              itemBuilder: (context,index){
                final comment = allComments[index];
                return Container(
                  margin: EdgeInsets.all(10),
                  //color: Theme.of(context).colorScheme.secondary,
                  child: MyCommentTile(comment: comment, userTapped: (){
                    return goUserPage(context, comment.uId);
                  })
                );
            }),
            ),
          )
         
        ],
      )
    );
  }
}




// Column(
//         children: [
//           Container(
//             //height: MediaQuery.of(context).size.height*.15,
//             margin: EdgeInsets.only(bottom: 10, left: 5, right: 5),
//             padding: EdgeInsets.only(left: 10, right: 10, top: 10),
//             decoration: BoxDecoration(
//               color: Theme.of(context).colorScheme.tertiary,
//               //borderRadius: BorderRadius.circular(10)
//             ),
//             child: Column(
//               children: [
//                 Container(
//                   child: Row(
//                     children: [
//                       Container(
//                         child: Row(
//                           children: [
// Icon(Icons.person, size: 25),
//                       SizedBox(width: 15),
//                       Text(
//                         widget.post.name,
//                         style: TextStyle(
//                           color: Theme.of(context).colorScheme.primary,
//                           fontWeight: FontWeight.bold,
//                         ),
//                       ),
//                       Text(
//                         '@' + widget.post.userName,
//                         style: TextStyle(
//                           color: Theme.of(context).colorScheme.primary,
//                         ),
//                       ),
//                           ],
//                         ),
//                       )
//                       ,
//                       SizedBox(width: 175),
//                       GestureDetector(
//             onTap:widget.tapped,
//             child: Icon(Icons.more_horiz,color: Theme.of(context).colorScheme.primary,))
//                     ],
//                   ),
//                 ),
//                 Container(
//                   width: MediaQuery.of(context).size.height * .7,
//                   decoration: BoxDecoration(
//                     color: Theme.of(context).colorScheme.secondary,
//                     //borderRadius: BorderRadius.circular(10),
//                   ),
//                   margin: EdgeInsets.only(top: 5),
//                   padding: EdgeInsets.only(
//                     left: 10,
//                     right: 10,
//                     top: 15,
//                     bottom: 15,
//                   ),
//                   child: Text(
//                     widget.post.message,
//                     // overflow: TextOverflow.ellipsis,
//                     //maxLines: 2,
//                     style: TextStyle(
//                       fontFamily: "BadScript",
//                       fontSize: 18,
//                       wordSpacing: 3,
//                     ),
//                   ),
//                 ),

//                 Container(
//                   margin: EdgeInsets.only(top: 10, bottom: 15),
//                   //alignment: Alignment.centerLeft,
//                   child: Row(
//                     children: [
//                       GestureDetector(
//                         onTap: _toggleLike,
//                         child:
//                             isPostLikedByCurrentUser
//                                 ? Icon(Icons.favorite, color: Colors.red)
//                                 : Icon(
//                                   Icons.favorite_border,
//                                   color: Theme.of(context).colorScheme.primary,
//                                 ),
//                       ),
//                       SizedBox(width: 4),
//                       Text(
//                         likeCount!=0? likeCount.toString(): '',
//                         style: TextStyle(
//                           fontSize: 16,
//                           color: Theme.of(context).colorScheme.primary,
//                         ),
//                       ),

//                       SizedBox(width: 10),
//                       Icon(
//                         Icons.comment_outlined,
//                         color: Theme.of(context).colorScheme.primary,
//                       ),
//                       SizedBox(width: 4),
//                       Text(
//                         commentCount!=0? commentCount.toString():'',
//                         style: TextStyle(
//                           fontSize: 16,
//                           color: Theme.of(context).colorScheme.primary,
//                         ),
//                       ),
//                       SizedBox(width: 255),
//                       Text(
//                         DateFormat.jm().format(widget.post.time.toDate()),
//                         style: TextStyle(
//                           color: Theme.of(context).colorScheme.primary,
//                         ),
//                       ),
//                     ],
//                   ),
//                 ),
//               ],
//             ),
//           ),
//         ],
//       ),