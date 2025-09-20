

import 'package:flutter/material.dart';
import 'package:twitter_clone/models/post.dart';
import 'package:twitter_clone/pages/account_settings_page.dart';
import 'package:twitter_clone/pages/blocked_users_page.dart';
import 'package:twitter_clone/pages/follow_details_page.dart';
import 'package:twitter_clone/pages/home_page.dart';
import 'package:twitter_clone/pages/post_page.dart';
import 'package:twitter_clone/pages/profile_page.dart';

void goPostPage(BuildContext context, Post post){
   Navigator.push(context,MaterialPageRoute(builder: (context)
              => PostPage(post: post,)
            ));
}


void goUserPage(BuildContext context, String uId){
  Navigator.push(context,MaterialPageRoute(builder: (context)
              => ProfilePage(uId: uId)
            ));
}


void goBlockedUsersPage(BuildContext context){
  Navigator.push(context,MaterialPageRoute(builder: (context){
    return BlockedUsersPage();
  }));
}

void goAccountSettingsPage(BuildContext context){
  Navigator.push(context, MaterialPageRoute(builder: (context){
    return AccountSettingsPage();
  }));
}

void gofollowDetailsPage(BuildContext context,String uId){
  Navigator.push(context, MaterialPageRoute(builder: (context){
    return FollowDetailsPage(uId: uId,);
  }));
}

void goHomePage(BuildContext context){
  Navigator.pushAndRemoveUntil(context, MaterialPageRoute(builder: (context){
    return HomePage();
  }), (Route)=>Route.isFirst);
}

