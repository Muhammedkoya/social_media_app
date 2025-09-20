import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:twitter_clone/components/my_settings_card.dart';
import 'package:twitter_clone/helper/navigate.dart';
import 'package:twitter_clone/themes/theme_provider.dart';

class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).colorScheme.surface,
      appBar: AppBar(
        foregroundColor: Theme.of(context).colorScheme.primary,
        title: Text("S E T T I N G S", style: TextStyle(fontSize: 25),),
        centerTitle: true,
      ),
      body: Container(
        margin: EdgeInsets.only(left: 10, right: 10, top: 20),
        child: Column(
          children: [
            MySettingsCard(title: "Dark Mode", settingsPageWidget: CupertinoSwitch(value: Provider.of<ThemeProvider>(context).isDarkMode, onChanged:(value) {
                return Provider.of<ThemeProvider>(context, listen: false).toggleTheme();
              },),),

            SizedBox(height: 7),

            MySettingsCard(title: "Blocked Users", settingsPageWidget: Icon(Icons.arrow_forward_sharp), tapped: (){
              goBlockedUsersPage(context);
            }, ),

            SizedBox(height: 7,),

             MySettingsCard(title: "Account Settings", settingsPageWidget: Icon(Icons.arrow_forward_sharp), tapped: (){
              goAccountSettingsPage(context);
            }, ),

          ],
        ),
      ),
    );
  }
}
