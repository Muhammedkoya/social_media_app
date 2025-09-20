import 'package:flutter/material.dart';

class MyFollowButton extends StatelessWidget {


  bool isFollowing;
  final void Function()? pressed;

  MyFollowButton({super.key, required this.isFollowing, required this.pressed});

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(5),
      child: MaterialButton(
        height: 60,
        color: isFollowing ?Theme.of(context).colorScheme.primary :Colors.blue,
        onPressed: pressed,
        child: Text(
          isFollowing?"Unfollow":"Follow", 
          style: TextStyle(
            fontSize: 18,
            color: isFollowing?Theme.of(context).colorScheme.secondary:Colors.white
            ),),),
    );
  }
}