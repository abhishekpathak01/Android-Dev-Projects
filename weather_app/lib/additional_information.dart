import 'package:flutter/material.dart';

class AdditionalInformation extends StatelessWidget {
  final IconData icon;
  final String label;
  final String data;
   const AdditionalInformation({
    super.key,
    required this.icon,
    required this.label,
    required this.data,
    });

  @override
  Widget build(BuildContext context){
    return Column(
                      children: [
                        
                        Icon(
                          icon,size: 34,
                           ),
                        SizedBox(height: 10,),
                        Text(label,
                         style: TextStyle(fontSize: 20),),
                        Text(data, style: TextStyle(fontSize: 19),
                        ),
                      ],


                    );
                  
                  
  }
}