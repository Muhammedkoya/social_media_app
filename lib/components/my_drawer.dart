import 'package:flutter/material.dart';
import 'package:twitter_clone/components/my_drawer_list.dart';
import 'package:twitter_clone/pages/profile_page.dart';
import 'package:twitter_clone/pages/search_page.dart';
import 'package:twitter_clone/pages/settings_page.dart';
import 'package:twitter_clone/services/auth/auth_service.dart';

class MyDrawer extends StatelessWidget {
  MyDrawer({super.key});

  final _authService = AuthService();

  Future<void> logOut () async {
    try{
      await _authService.logOutUser();
    }catch (e){
      print("error logging out ${e.toString()}");
    }
  }

  @override
  Widget build(BuildContext context) {
    return Drawer(
      backgroundColor: Theme.of(context).colorScheme.surface,
      child: Container(
        padding: EdgeInsets.only(top: 130,left: 30,right: 30),
        child: Column(
          children: [
            Icon(Icons.message,color: Theme.of(context).colorScheme.primary, size: 70,),
            SizedBox(height: 50,),
            Divider(
              // indent: 20,
              // endIndent: 20,
              //thickness: 2,
              color: Theme.of(context).colorScheme.secondary,
            ),
            SizedBox(height: 50,),
            MyDrawerList(iconData: Icons.home,text: "H O M E",onTap: (){Navigator.pop(context);},),
            MyDrawerList(iconData: Icons.person,text: "P R O F I L E",onTap: (){
              Navigator.pop(context);
              Navigator.push(context, MaterialPageRoute(builder: (context){
                return ProfilePage(uId: _authService.currentUid());
              }
              ));
              },),
            MyDrawerList(iconData: Icons.search,text: "S E A R C H",onTap: (){
              Navigator.pop(context);
              Navigator.push(context, MaterialPageRoute(builder: (context){
                return SearchPage();
              }));
            },),
            MyDrawerList(iconData: Icons.settings,text: "S E T T I N G S",onTap: (){
              Navigator.pop(context);
              Navigator.push(context, MaterialPageRoute(builder: (context){
                return SettingsPage();
              }));
            },),
            SizedBox(height: 150,),
            MyDrawerList(iconData: Icons.logout,text: "L O G  O U T",onTap: () async {
             await logOut();
            },),
          ],
        ),
      ),
    );
  }
}