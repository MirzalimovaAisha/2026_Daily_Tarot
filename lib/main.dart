import 'dart:convert';

import 'package:daily_tarot/controller/app.dart';
import 'package:daily_tarot/screen/on_boarding_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'model/tarot_card.dart';

void main() async{
  WidgetsFlutterBinding.ensureInitialized();
  AppController.soulCard = jsonDecode(await rootBundle.loadString("assets/data/soul_cards_data.json")).map<TarotCard>((e)=> TarotCard.fromJson(e as Map<String, dynamic>)).toList();
  AppController.fruitCard = jsonDecode(await rootBundle.loadString("assets/data/fruit_tarot_cards_data.json")).map<TarotCard>((e) => TarotCard.fromJson(e as Map<String, dynamic>)).toList();
  AppController.lovesCard = jsonDecode(await rootBundle.loadString("assets/data/loves_tarot_cards_data.json")).map<TarotCard>((e) => TarotCard.fromJson(e as Map<String, dynamic>)).toList();

  runApp(MaterialApp(
    debugShowCheckedModeBanner: false,
    home: OnBoardingScreen(),
  ));
}






















// WidgetsFlutterBinding.ensureInitialized();
// AppController.soulCard = jsonDecode(await rootBundle.loadString("assets/data/soul_cards_data.json")).map<SoulCard>((e) => SoulCard.fromJson(e as Map<String, dynamic>)).toList();
// AppController.TarotCard = jsonDecode(await rootBundle.loadString("assets/data/fruit_tarot_cards_data.json")).map<TarotCard>((e) => TarotCard.fromJson(e as Map<String, dynamic>)).toList();
// AppController.lovesCard = jsonDecode(await rootBundle.loadString("asstes/data/loves_tarot_cards_data.json")).map((e) => LovesCard.fromJson(e as Map<String, dynamic>)).toList();