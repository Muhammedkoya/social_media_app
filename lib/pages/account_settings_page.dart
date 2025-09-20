import 'package:flutter/material.dart';
import 'package:twitter_clone/services/auth/auth_service.dart';

class AccountSettingsPage extends StatelessWidget {
  const AccountSettingsPage({super.key});


   void _openDeleteConfirmationBox(BuildContext context) {
    showDialog(context: context, builder: (context)=>AlertDialog(
      title: Text("Delete Account"),
      content: Text("Are you sure you want to delete your account?"),
      actions: [
        TextButton(onPressed: (){
          Navigator.of(context).pop();
        }, child: Text("Cancel")),
        TextButton(onPressed: () async {
           await AuthService().deleteAccount();
           Navigator.pushNamedAndRemoveUntil(context, '/', (route)=>false);
        }, child: Text("Delete"))
      ],
    ));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("A C O U N T"),
        centerTitle: true,
      ),
      body: GestureDetector(
        onTap: (){
          _openDeleteConfirmationBox(context);
        },
        child: Container(
          height: 70,
          width: MediaQuery.of(context).size.width,
          margin: EdgeInsets.only(left: 10,right: 10,top: 20),
          decoration: BoxDecoration(
            color: Colors.red,
            borderRadius: BorderRadius.circular(5)
          ),
          child: Center(child: Text("DELETE", style: TextStyle(color: Theme.of(context).colorScheme.secondary,fontSize: 18,fontWeight: FontWeight.bold),)),
        ),
      ),
    );
  }
}