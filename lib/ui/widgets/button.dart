 import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_to_do_app/ui/theme.dart';

class MyButton extends StatelessWidget {
  final String label;
  final Function()? onTap;
   const MyButton({super.key, required this.label, required this.onTap});
 
   @override
   Widget build(BuildContext context) {
     return GestureDetector (
       onTap:onTap,
       child:Container(
width:120 ,
         height: 60,
         decoration: BoxDecoration(
           borderRadius: BorderRadius.circular(10),
           color: primaryClr
         ),
child: Text(label,
  style: TextStyle(
    color: Colors.white,
  ),
),
       ),
     );
   }
 }
 