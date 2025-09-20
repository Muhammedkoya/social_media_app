import 'package:flutter/material.dart';

class MyTextfield extends StatelessWidget {

  final String hintText;
  final bool isPass;
  final TextEditingController textController;

  const MyTextfield({super.key, required this.hintText, required this.textController, this.isPass=false});

  @override
  Widget build(BuildContext context) {
    return TextField(
              controller: textController,
              obscureText: isPass,
              decoration: InputDecoration(
                fillColor: Theme.of(context).colorScheme.secondary,
                filled: true,
                hintText: hintText,
                hintStyle: TextStyle(color: Theme.of(context).colorScheme.primary),
                //hintText: "enter your username",
                enabledBorder: OutlineInputBorder(
                  borderSide: BorderSide(
                    color: Theme.of(context).colorScheme.tertiary
                  ),
                  borderRadius: BorderRadius.circular(10),
                ),
                focusedBorder: OutlineInputBorder(
                  borderSide: BorderSide(
                    color: Theme.of(context).colorScheme.primary
                  ),
                  borderRadius: BorderRadius.circular(10)
                )
              ),
            );
  }
}