class Dream {
  final String id, title, story, mood, realm;
  final DateTime date;
  final List<String> tags, portals;
  final bool lucid;
  final int clarity;
  const Dream({required this.id, required this.title, required this.story, required this.mood, required this.realm, required this.date, required this.tags, this.portals = const [], this.lucid = false, this.clarity = 3});
  Dream withPortals(List<String> links) => Dream(id:id,title:title,story:story,mood:mood,realm:realm,date:date,tags:tags,portals:links,lucid:lucid,clarity:clarity);
  Map<String,dynamic> toJson()=> {'id':id,'title':title,'story':story,'mood':mood,'realm':realm,'date':date.toIso8601String(),'tags':tags,'portals':portals,'lucid':lucid,'clarity':clarity};
  factory Dream.fromJson(Map<String,dynamic> j)=>Dream(id:j['id'],title:j['title'],story:j['story'],mood:j['mood'],realm:j['realm'],date:DateTime.parse(j['date']),tags:List<String>.from(j['tags']),portals:List<String>.from(j['portals']??[]),lucid:j['lucid']??false,clarity:j['clarity']??3);
}
const moods=['Peaceful','Curious','Joyful','Anxious','Mysterious','Sad'];
const realms=['Nebula','Ocean','Forest','Desert','Moon'];
Map<String,int> recurringTags(Iterable<Dream> dreams){
  final result=<String,int>{};
  for(final dream in dreams){for(final tag in dream.tags.map((t)=>t.trim().toLowerCase()).where((t)=>t.isNotEmpty).toSet()){result.update(tag,(n)=>n+1,ifAbsent:()=>1);}}
  return result;
}
