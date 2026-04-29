import 'package:flutter/material.dart';
import 'package:flutter_application_1/utils/constants.dart';

class Secondarybutton extends StatelessWidget {
  final String? title;
  final Function? onPressed;
  const Secondarybutton({super.key, this.onPressed, this.title});

  @override
  Widget build(BuildContext context) {
    return Container(

      child: TextButton(
        onPressed: () {
          onPressed!();
        },
        child: Text(title!,
         style: TextStyle(fontSize: 18,color: primaryColor),
      ),),
    );
  }
}
