import 'package:flutter/material.dart';

class MySettingsCard extends StatelessWidget {

  final String title;
  final Widget settingsPageWidget;
  void Function()? tapped;

  MySettingsCard({super.key, required this.title, required this.settingsPageWidget, this.tapped=null});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(13),
        color: Theme.of(context).colorScheme.tertiary,
      ),
      height: 80,
      padding: EdgeInsets.only(left: 18,right: 18),
      margin: EdgeInsets.only(left: 10,right: 10),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(title,style: TextStyle(fontSize: 18),),
          GestureDetector(
            onTap: tapped,
            child: settingsPageWidget),
        ],
      ),
    );
  }
}