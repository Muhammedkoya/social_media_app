import 'package:flutter/material.dart';

class MyBioBox extends StatelessWidget {
  final String bio;
  const MyBioBox({super.key, this.bio=''});

  @override
  Widget build(BuildContext context) {
    return  Container(
            padding: EdgeInsets.only(top: 20,bottom: 20,right: 20,left: 20),
            margin: EdgeInsets.only(top: 5),
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.secondary,
              borderRadius: BorderRadius.circular(8)
            ),
            child: Text(bio.isNotEmpty?bio:"Empty bio...",style: TextStyle(fontFamily: "BadScript", fontSize: 17),),
          );
  }
}