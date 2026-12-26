import 'package:flutter/material.dart';
import 'recipes.dart';

class FoodSettings extends StatefulWidget{
  final Map prefs;
  final bool plus;
  const FoodSettings(this.prefs,this.plus,{super.key});
  @override
  State<FoodSettings> createState()=>_FoodSettingsState();
}
class _FoodSettingsState extends State<FoodSettings>{
  late final draft=Map<String,dynamic>.from(widget.prefs);
  late final selected=Set<String>.from(draft['avoid']??[]);
  String search='';
  @override
  Widget build(BuildContext context){
    Widget toggle(String key,String title,String note,{bool paid=true}){
      final locked=paid&&!widget.plus;
      return SwitchListTile(title:Text(title),subtitle:Text(locked?'茶々プレミアム限定 ・ $note':note),
        value:!locked&&draft[key]==true,onChanged:locked?null:(v)=>setState(()=>draft[key]=v));
    }
    return Scaffold(appBar:AppBar(title:const Text('献立の設定')),body:SafeArea(child:Column(children:[
      Expanded(child:ListView(padding:const EdgeInsets.all(14),children:[
        const Text('設定を変更すると献立と買い物リストを再計算します。買い物を済ませた週も変わります。'),
        const SizedBox(height:12),
        const Text('魚介類の頻度',style:TextStyle(fontWeight:FontWeight.bold)),
        Wrap(spacing:6,children:[for(final f in fishChoices)ChoiceChip(label:Text(f),selected:(draft['fish']??fishChoices.first)==f,onSelected:(_)=>setState(()=>draft['fish']=f))]),
        toggle('season','季節の食材を優先','季節に合わせて副菜と間食を選びます。',paid:false),
        toggle('budget','節約重視','豆腐・卵・鶏むね肉などを優先。価格は地域や季節で異なります。'),
        toggle('fast','時短重視','炊飯を除き、1人分約15分以内が目安。十分に加熱してください。'),
        toggle('reuse','食材を使い回す','同じ週の主な食材と野菜を絞り、味付けを変えます。'),
        const Divider(),
        Text('苦手な食材を除く（${selected.length}件）',style:const TextStyle(fontWeight:FontWeight.bold)),
        const Text('登録された食材名で絞り込みます。加工品の原材料や外食の詳細は判定できません。アレルギーには対応していません。'),
        TextField(decoration:const InputDecoration(prefixIcon:Icon(Icons.search),hintText:'食材を検索'),onChanged:(v)=>setState(()=>search=v.trim())),
        Wrap(spacing:5,children:[
          for(final food in {...selected,...filters,...(allFoods.toList()..sort())})
            if(food.contains(search))FilterChip(label:Text(food),selected:selected.contains(food),onSelected:(v)=>setState((){
              if(v){selected.add(food);}else{selected.remove(food);}
            })),
        ]),
      ])),
      FilledButton(onPressed:()=>Navigator.pop(context,{...draft,'avoid':selected.toList()}),child:const Text('献立に反映する')),
    ])));
  }
}
