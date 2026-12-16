import 'dart:convert';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../domain/dream.dart';
final prefsProvider=Provider<SharedPreferences>((ref)=>throw StateError('Preferences not initialized'));
final dreamsProvider=NotifierProvider<DreamStore,List<Dream>>(DreamStore.new);
class DreamStore extends Notifier<List<Dream>> {
  static const key='dreamscape.dreams.v1';
  @override List<Dream> build(){final raw=ref.watch(prefsProvider).getString(key); if(raw==null)return []; return (jsonDecode(raw) as List).map((j)=>Dream.fromJson(Map<String,dynamic>.from(j))).toList();}
  Future<void> _commit(List<Dream> next) async {final ok=await ref.read(prefsProvider).setString(key,jsonEncode(next.map((d)=>d.toJson()).toList())); if(!ok)throw StateError('Could not save dreams'); state=next;}
  Future<void> _pending = Future<void>.value();
  Future<void> _enqueue(Future<void> Function() action) {
    final result = _pending.then((_) => action());
    _pending = result.then<void>((_) {}, onError: (Object _, StackTrace __) {});
    return result;
  }
  Future<void> save(Dream d)=>_enqueue(() => _commit([d,...state.where((x)=>x.id!=d.id)]..sort((a,b)=>b.date.compareTo(a.date))));
  Future<void> remove(String id)=>_enqueue(() => _commit(state.where((d)=>d.id!=id).map((d)=>d.withPortals(d.portals.where((p)=>p!=id).toList())).toList()));
  Future<void> togglePortal(String a,String b)=>_enqueue(() async {if(a==b||!state.any((d)=>d.id==a)||!state.any((d)=>d.id==b))return; final linked=state.firstWhere((d)=>d.id==a).portals.contains(b);await _commit(state.map((d){if(d.id!=a&&d.id!=b)return d;final other=d.id==a?b:a;return d.withPortals(linked?d.portals.where((p)=>p!=other).toList():{...d.portals,other}.toList());}).toList());});
}
