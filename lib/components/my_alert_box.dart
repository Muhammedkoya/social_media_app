import 'package:flutter/material.dart';
import 'package:twitter_clone/services/database/database_provider.dart';
import 'package:twitter_clone/services/database/database_service.dart';

class MyAlertBox extends StatelessWidget {

  TextEditingController textController;
  String? alertText;
  String hintText;
  String pressedText;
  Future<void> Function () pressed;
  MyAlertBox({super.key,required this.pressed, required this.textController,  this.alertText, this.hintText="", required this.pressedText});



  @override
  Widget build(BuildContext context) {
   if (alertText != null) {
  textController.text = alertText!;
   }

    return AlertDialog(
        backgroundColor: Theme.of(context).colorScheme.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
        ),
        content: TextField(
          controller: textController,
          decoration: InputDecoration(
            fillColor: Theme.of(context).colorScheme.secondary,
            filled: true,
            hintText: hintText,
            hintStyle: TextStyle(
              color: Theme.of(context).colorScheme.primary,
            ),
            counterStyle: TextStyle(color: Theme.of(context).colorScheme.primary),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: BorderSide(
                width: 1,
                color: Theme.of(context).colorScheme.secondary
              )
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: BorderSide(
                width: 1,
                color: Theme.of(context).colorScheme.primary
              )
            ),
          ),
          maxLength: 80,
          maxLines: 4,
        ),
        actions: [
          TextButton(onPressed: (){
              Navigator.pop(context);
              pressed();
              textController.clear();
          },
           child: Text(pressedText)),
          TextButton(onPressed: (){
            Navigator.pop(context);
            textController.clear();
          }, child: Text("Cancel"))
        ],
      );;
  }
}