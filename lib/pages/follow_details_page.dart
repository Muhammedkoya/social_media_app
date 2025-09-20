import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:twitter_clone/components/my_follow_tile.dart';
import 'package:twitter_clone/helper/navigate.dart';
import 'package:twitter_clone/models/user_profile.dart';
import 'package:twitter_clone/services/database/database_provider.dart';

class FollowDetailsPage extends StatefulWidget {
  String uId;
  FollowDetailsPage({super.key,required this.uId});

  @override
  State<FollowDetailsPage> createState() => _FollowDetailsPageState();
}

class _FollowDetailsPageState extends State<FollowDetailsPage> {

  late final _databaseProvider = Provider.of<DatabaseProvider>(
    context,
    listen: false,
  );
  late final _databaseProviderListener = Provider.of<DatabaseProvider>(context);


  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    loadUserFollowers();
    loadUserFollowing();
  }

  Future<void> loadUserFollowers() async {
    await _databaseProvider.loadUserFollowers(widget.uId);
  }

  Future<void> loadUserFollowing() async {
    await _databaseProvider.loadUserFollowing(widget.uId);
  }

  @override
  Widget build(BuildContext context) {

    final followers = _databaseProviderListener.getUserFollowers(widget.uId);
    final following = _databaseProviderListener.getUserFollowing(widget.uId);

    return DefaultTabController(
      length: 2, 
      child: Scaffold(
        appBar: AppBar(
          bottom: TabBar(
            padding: EdgeInsets.only(bottom: 20),
            dividerColor: Colors.transparent,
            unselectedLabelColor: Theme.of(context).colorScheme.primary,
            labelColor: Theme.of(context).colorScheme.inversePrimary,
            indicatorColor: Theme.of(context).colorScheme.secondary,
            tabs: [
              Tab(text: "Followers",),
              Tab(text: "Following",),
            ]),
        ),
        body: TabBarView(children: [
          _buildListTile(followers, "No followers"),
          _buildListTile(following, "No followings")
        ])
      )  
      );
  }

  Widget _buildListTile(List<UserProfile> users, String message){
    return users.isEmpty?Container(
      child: Center(child: Text(message)),
    ):ListView.builder(
      itemCount: users.length,
      itemBuilder: (context,index){
      UserProfile user = users[index];
      return MyFollowTile(user: user,onTap: (){
        goUserPage(context,user.uId);
        },);
    });
  }
}