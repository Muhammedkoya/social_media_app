import 'package:flutter/material.dart';
import 'package:twitter_clone/components/my_elevated_button.dart';
import 'package:twitter_clone/components/my_loading_circle.dart';
import 'package:twitter_clone/components/my_textfield.dart';
import 'package:twitter_clone/services/auth/auth_service.dart';
import 'package:twitter_clone/services/database/database_service.dart';

class RegisterPage extends StatefulWidget {

  void Function () onTap;

  RegisterPage({super.key, required this.onTap});

  @override
  State<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends State<RegisterPage> {


  final _authService = AuthService();
  final _db = DatabaseService();

  TextEditingController userController = TextEditingController();
  TextEditingController emailController = TextEditingController();
  TextEditingController passController = TextEditingController();    
  TextEditingController confirmPassController = TextEditingController();


  Future<void> register (BuildContext context) async {
    try{
      if(passController.text == confirmPassController.text){
       //showLoadingCircle(context);
       await _authService.registerUser(emailController.text, passController.text);
       await _db.saveUserInfo(userController.text,emailController.text);

       userController.clear();
       emailController.clear();
       passController.clear();
       confirmPassController.clear();
       //hideLoadingCircle(context);
      }else{
        showDialog(context: context, builder: (BuildContext context){
          return AlertDialog(
            title: Text("Error"),
            content: Text("The passwords do not match"),
            actions: [
              ElevatedButton(onPressed: (){
                Navigator.pop(context);
              }, child: Text("Close"))
            ],
          );
        });
      }  
    }catch(e){
      //hideLoadingCircle(context);
      print("error registering user ${e.toString()}");
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        margin: EdgeInsets.only(top: 150,left: 15,right: 15),
        child: Column(
          children: [
            Icon(Icons.lock_open_rounded, size: 70, color: Theme.of(context).colorScheme.primary,),
            SizedBox(height: 10,),
            Text("Welcome back, you've been missed!",style: TextStyle(color: Theme.of(context).colorScheme.primary, fontSize: 18),),
            SizedBox(height: 50,),
            MyTextfield(hintText: "name",textController: userController,),
            SizedBox(height: 10,),
            MyTextfield(hintText: "email",textController: emailController,),
            SizedBox(height: 10),
            MyTextfield(hintText: "password", isPass: true,textController: passController,),
            SizedBox(height: 10,),
            MyTextfield(hintText: "confirm password", isPass: true,textController: confirmPassController,),
            SizedBox(height: 10,),
            // Align(
            //   alignment: Alignment.centerRight,
            //   child: Text("Forgot password?",style: TextStyle(color: Theme.of(context).colorScheme.primary, fontWeight: FontWeight.bold))),
            SizedBox(height: 30,),
            MyElevatedButton(title: "Register", onTap: () {
              register(context);
            } ),
            SizedBox(height: 20,),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text("Already a member? ",style: TextStyle(color: Theme.of(context).colorScheme.primary)),
                GestureDetector(
                  onTap: (){
                    widget.onTap();
                  },
                  child: Text("Login", style: TextStyle(color: Theme.of(context).colorScheme.primary, fontWeight: FontWeight.bold, )))
              ],
            )
          ],
        ),
      ),
    ); ;
  }
}