import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_application_1/utils/quote.dart';

class CustAppbar extends StatelessWidget {
  final Function? onTap;
  final int? quoIdx;

  const CustAppbar({super.key, this.onTap, this.quoIdx});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => onTap?.call(),
      child: Container(
        child: Text(
          quotes[quoIdx ?? 0],
          style: TextStyle(fontSize: 22),
        ),
      ),
    );
  }
}