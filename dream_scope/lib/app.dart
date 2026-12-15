import 'package:flutter/material.dart';
import 'core/theme.dart';
import 'features/splash.dart';
class DreamScape extends StatelessWidget {const DreamScape({super.key});@override Widget build(BuildContext context)=>MaterialApp(title:'DreamScape',debugShowCheckedModeBanner:false,theme:dreamTheme(),home:const SplashScreen());}
