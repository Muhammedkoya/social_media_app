import 'package:flutter/material.dart';

class MyDrawerList extends StatelessWidget {

  IconData iconData ;
  String text;
  void Function () onTap;

  MyDrawerList({super.key,required this.iconData, required this.text, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: Icon(iconData , color: Theme.of(context).colorScheme.primary,size: 26,),
      title: Text(text,style: TextStyle(color: Theme.of(context).colorScheme.inversePrimary, fontSize: 18),),
      onTap: onTap,
    );
  }
}