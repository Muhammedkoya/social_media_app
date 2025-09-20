import 'package:flutter/material.dart';

class MyProfileStats extends StatelessWidget {

  int noOfPost;
  int noOfFollowers;
  int noOfFollowing;
  void Function ()? onTap;

  MyProfileStats ({super.key, required this.noOfPost,required this.noOfFollowers,required this.noOfFollowing, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          SizedBox(
            width: 100,
            child: Column(
              children: [
                Text("$noOfFollowers",style: TextStyle(fontSize: 17),),
                Text("Followers",style: TextStyle(color: Theme.of(context).colorScheme.primary,fontSize: 15)),
              ],
            ),
          ),
          SizedBox(
             width: 100,
            child: Column(
              children: [
                Text("$noOfPost",style: TextStyle(fontSize: 17)),
                Text("Post",style: TextStyle(color: Theme.of(context).colorScheme.primary,fontSize: 15)),
              ],
            ),
          ),
           
           SizedBox(
             width: 100,
            child: Column(
              children: [
                Text("$noOfFollowing",style: TextStyle(fontSize: 17)),
                Text("Following",style: TextStyle(color: Theme.of(context).colorScheme.primary,fontSize: 15)),
              ],
            ),
          )
        ],
      ),
    );
  }
}