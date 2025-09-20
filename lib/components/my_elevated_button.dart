import 'package:flutter/material.dart';

class MyElevatedButton extends StatelessWidget {

  final String title;
  void Function () onTap;

  MyElevatedButton({super.key, required this.title,required this.onTap});

  @override
  Widget build(BuildContext context) {
    return ElevatedButton(
              style: ButtonStyle(
                minimumSize: WidgetStatePropertyAll(Size(400, 70)),
                backgroundColor: WidgetStatePropertyAll(Theme.of(context).colorScheme.secondary),
                foregroundColor: WidgetStatePropertyAll(Theme.of(context).colorScheme.inversePrimary),
                shape: WidgetStatePropertyAll(RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ))
              ),
              onPressed: (){
                onTap();
              }, 
              child: Text(title, style: TextStyle(fontSize: 20),));
  }
}