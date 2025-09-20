import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:twitter_clone/components/my_elevated_button.dart';
import 'package:twitter_clone/components/my_loading_circle.dart';
import 'package:twitter_clone/components/my_textfield.dart';
import 'package:twitter_clone/services/auth/auth_service.dart';

class LoginPage extends StatefulWidget {
   
  void Function () onTap;
  
  LoginPage({super.key, required this.onTap});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {

  final  _authService = AuthService();

  TextEditingController emailController = TextEditingController();
  TextEditingController passController = TextEditingController();

  Future<void> login (BuildContext context) async {
    // showLoadingCircle(context);
    try{
      await _authService.loginUser(emailController.text, passController.text);
      print("i am in login");
      emailController.clear();
      passController.clear();
      //hideLoadingCircle(context);
    }catch(e){
      // if(mounted){
      // hideLoadingCircle(context);
      // }
      showDialog(context: context, builder: (context){
        return AlertDialog(
          title: Text("error"),
          content: Text(e.toString()),
           actions: [
              ElevatedButton(onPressed: (){
                Navigator.pop(context);
              }, child: Text("Close"),
              style: ButtonStyle(
                backgroundColor: WidgetStatePropertyAll(Theme.of(context).colorScheme.secondary),
                foregroundColor: WidgetStatePropertyAll(Theme.of(context).colorScheme.inversePrimary)
              ),
              )
            ],
        );
      });
     print(e.toString());  
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        margin: EdgeInsets.only(top: 190,left: 15,right: 15),
        child: Column(
          children: [
            Icon(Icons.lock_open_rounded, size: 70, color: Theme.of(context).colorScheme.primary,),
            SizedBox(height: 10,),
            Text("Welcome back, you've been missed!",style: TextStyle(color: Theme.of(context).colorScheme.primary, fontSize: 18),),
            SizedBox(height: 50,),
            MyTextfield(hintText: "email",textController: emailController,),
            SizedBox(height: 10),
            MyTextfield(hintText: "password", isPass: true,textController: passController,),
            SizedBox(height: 10,),
            Align(
              alignment: Alignment.centerRight,
              child: Text("Forgot password?",style: TextStyle(color: Theme.of(context).colorScheme.primary, fontWeight: FontWeight.bold))),
            SizedBox(height: 30,),
            MyElevatedButton(title: "Login",onTap: () {
              login(context);
            },),
            SizedBox(height: 20,),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text("Not a member? ",style: TextStyle(color: Theme.of(context).colorScheme.primary)),
                GestureDetector(
                  onTap: () {
                    widget.onTap();
                  },
                  child: Text("Register Now", style: TextStyle(color: Theme.of(context).colorScheme.primary, fontWeight: FontWeight.bold, )))
              ],
            )
          ],
        ),
      ),
    );
  }
}