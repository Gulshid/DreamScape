import 'dart:async';
import 'package:flutter/material.dart';
import '../core/landscape.dart';
import '../core/theme.dart';
import 'shell.dart';
class SplashScreen extends StatefulWidget {const SplashScreen({super.key});@override State<SplashScreen> createState()=>_SplashScreenState();}
class _SplashScreenState extends State<SplashScreen>{Timer? timer;@override void initState(){super.initState();timer=Timer(const Duration(milliseconds:2100),(){if(mounted)Navigator.of(context).pushReplacement(PageRouteBuilder(pageBuilder:(_,__,___)=>const Shell(),transitionsBuilder:(_,a,__,child)=>FadeTransition(opacity:a,child:child)));});}@override void dispose(){timer?.cancel();super.dispose();}@override Widget build(BuildContext context)=>Scaffold(body:Stack(fit:StackFit.expand,children:[const Landscape(),Center(child:TweenAnimationBuilder<double>(tween:Tween(begin:0,end:1),duration:const Duration(milliseconds:1400),builder:(_,v,child)=>Opacity(opacity:v,child:Transform.scale(scale:.85+.15*v,child:child)),child:const Column(mainAxisSize:MainAxisSize.min,children:[Icon(Icons.blur_circular,size:92,color:aurora),SizedBox(height:20),Text('DreamScape',style:TextStyle(fontSize:40,fontWeight:FontWeight.w300,letterSpacing:3)),Text('THE UNIVERSE WITHIN',style:TextStyle(letterSpacing:4,fontSize:10,color:aurora))])))]));}
