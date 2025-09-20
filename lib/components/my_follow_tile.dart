import 'package:flutter/material.dart';
import 'package:twitter_clone/models/user_profile.dart';

class MyFollowTile extends StatelessWidget {
  UserProfile user;
  void Function()? onTap;
  MyFollowTile({super.key, required this.user,required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: EdgeInsets.only(left: 15,right: 15,top: 5,bottom: 5),
      padding: EdgeInsets.symmetric(horizontal: 10),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.secondary,
        borderRadius: BorderRadius.circular(10)
      ),
      child: ListTile(
        leading: Icon(Icons.person),
        title: Text(user.name),
        subtitle: Text("@"+user.userName),
        titleTextStyle: TextStyle(
           color: Theme.of(context).colorScheme.inversePrimary,
           fontSize: 16,
           fontWeight: FontWeight.bold
        ),
      subtitleTextStyle: TextStyle(
        color: Theme.of(context).colorScheme.primary
      ),
      onTap: onTap,
      ),
    );
  }
}