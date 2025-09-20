import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:twitter_clone/services/database/database_provider.dart';

class BlockedUsersPage extends StatefulWidget {
  const BlockedUsersPage({super.key});

  @override
  State<BlockedUsersPage> createState() => _BlockedUsersPageState();
}

class _BlockedUsersPageState extends State<BlockedUsersPage> {


  late final _databaseProvider = Provider.of<DatabaseProvider>(
    context,
    listen: false,
  );

  late final _databaseListeningProvider = Provider.of<DatabaseProvider>(
    context,
  );

  @override
  void initState() {
    // TODO: implement initState
    super.initState();

    loadAllBlockedUsers();
  }

  Future<void> loadAllBlockedUsers() async {
    await _databaseProvider.loadBlockedUser();
  }

  void _openUnblockConfirmationBox(String blockedUserId) {
    showDialog(context: context, builder: (context)=>AlertDialog(
      title: Text("Unblock"),
      content: Text("Are you sure you want to unblock this user?"),
      actions: [
        TextButton(onPressed: (){
          Navigator.of(context).pop();
        }, child: Text("Cancel")),
        TextButton(onPressed: () async {
          await _databaseProvider.unBlockUser(blockedUserId);
          Navigator.pop(context);
          ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("User Unblocked!"), backgroundColor: Theme.of(context).colorScheme.inversePrimary,));
        }, child: Text("Unblock"))
      ],
    ));
  }



  @override
  Widget build(BuildContext context) {
    final blockedUsers = _databaseListeningProvider.blockedUsers;
    return Scaffold(
      appBar: AppBar(
        title: Text("B L O C K E D  U S E R S"),
        centerTitle: true,
      ),
      body: blockedUsers.isEmpty?
      Center(child: Text("No blocked users"),):
      ListView.builder(
        itemCount: blockedUsers.length,
        itemBuilder: (context,index){
          final user = blockedUsers[index];
         
          return Container(
            padding: EdgeInsets.only(left: 10,right: 10,top: 5),
            // decoration: BoxDecoration(
            //   color: Theme.of(context).colorScheme.secondary
            // ),
            child: ListTile(
              title: Text(user.name),
              subtitle: Text("@${user.userName}"),
              trailing: IconButton(
                splashRadius: 10,
                onPressed: (){
                  _openUnblockConfirmationBox(user.uId);
                }, icon: Icon(Icons.block)),
            ),
          );
      }),
    );
  }
}