import 'package:dream_scope/data/store.dart';
import 'package:dream_scope/domain/dream.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
Dream sample(String id)=>Dream(id:id,title:'Stars',story:'Flying',mood:'Peaceful',realm:'Nebula',date:DateTime(2026),tags:['Stars',' stars ']);
void main(){test('Round trip and normalized symbols',(){final d=sample('a');expect(Dream.fromJson(d.toJson()).title,d.title);expect(recurringTags([d,sample('b')]),{'stars':2});});test('Persistent bidirectional links and deletion',()async{SharedPreferences.setMockInitialValues({});final prefs=await SharedPreferences.getInstance();final c=ProviderContainer(overrides:[prefsProvider.overrideWithValue(prefs)]);addTearDown(c.dispose);final store=c.read(dreamsProvider.notifier);await store.save(sample('a'));await store.save(sample('b'));await store.togglePortal('a','b');expect(c.read(dreamsProvider).every((d)=>d.portals.length==1),true);final restored=ProviderContainer(overrides:[prefsProvider.overrideWithValue(prefs)]);addTearDown(restored.dispose);expect(restored.read(dreamsProvider).length,2);await store.remove('a');expect(c.read(dreamsProvider).single.portals,isEmpty);});}
