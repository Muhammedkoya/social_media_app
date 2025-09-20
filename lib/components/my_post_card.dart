import 'package:flutter/material.dart';
import 'package:twitter_clone/models/post.dart';

class MyPostCard extends StatelessWidget {

  Post post;

  MyPostCard({super.key, required this.post});

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      backgroundColor: Theme.of(context).colorScheme.tertiary,
      title: Row(
        children: [
          Text(post.name,style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: Theme.of(context).colorScheme.primary)),
          Text('@'+post.userName, style: TextStyle(fontSize: 15, color: Theme.of(context).colorScheme.primary),)
        ],
      ),
      content: Container(
        padding: EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.secondary,
          borderRadius: BorderRadius.circular(5)        ),
        child: Text(post.message, style: TextStyle(fontFamily: "BadScript",fontSize: 20),),),
      actions: [
        TextButton(onPressed: (){
          Navigator.pop(context);
        }, child: Text("close"))
      ],
    );
  }
}