import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:syncfusion_flutter_gauges/gauges.dart';

enum WeightType {kg, ib}
enum HeightType {m,cm ,feetInch}

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {

    WeightType weightType = WeightType.kg;
    HeightType heightType = HeightType.m;

    final kgCtrl = TextEditingController();
    final ibCtrl = TextEditingController();
    final mCtrl = TextEditingController();
    final cmCtrl = TextEditingController();
    final feetCtrl = TextEditingController();
    final inchCtrl = TextEditingController();

    double? result;
    String category = "";
    Color categoryColor = Colors.green;

    void showSnackBar(String message) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(message),
          behavior: SnackBarBehavior.floating,
          backgroundColor: Colors.redAccent,
        ),
      );
    }



    num ibToKg(){
     num ib = double.parse(ibCtrl.text);
     return ib * 0.45359237;
   }

   num cmToM(){
     num cm = double.parse(cmCtrl.text);
     return cm/100;
   }
   
   num feetInchToM(){
     num feet = double.parse(feetCtrl.text);
     num inch = double.parse(inchCtrl.text);
     
     num totalInches = (feet * 12 ) + inch;
     num metar = totalInches * 0.0254;
     return metar;
   }

   void calculateBmi(){
     try{
       num weight = weightType == WeightType.kg
           ? num.parse(kgCtrl.text)
           : ibToKg();
       num height = heightType == HeightType.cm
       ? cmToM()
           : heightType == HeightType.feetInch
       ? feetInchToM()
           : num.parse(mCtrl.text);

       if (weight <= 0 || height <= 0) {
         showSnackBar("Please enter valid input");
         return;
       }
       setState(() {
         result = weight /(height* height);
         if(result! < 18.5){
           category = "UnderWeight";
           categoryColor = Colors.blue.shade200;
         } else if(result! < 25) {
           category = "Normal";
           categoryColor = Colors.blue.shade200;
         }else if(result! < 30){
           category = "Overweight";
           categoryColor = Colors.orange.shade200;
         }else{
           category = "Obese";
           categoryColor = Colors.red.shade200;
         }
       });
       kgCtrl.clear();
       ibCtrl.clear();
       mCtrl.clear();
       cmCtrl.clear();
       feetCtrl.clear();
       inchCtrl.clear();

     }catch(e){
       showSnackBar('Enter a valid int');
     }
   }

   Widget radialGauge(){
      return SfRadialGauge(
        axes:<RadialAxis>[
          RadialAxis(
            ranges: <GaugeRange>[
              GaugeRange(startValue: 0, endValue: 18.5, color: Colors.blue),
              GaugeRange(startValue: 18.5, endValue: 25, color: Colors.green),
              GaugeRange(startValue: 25, endValue: 30, color: Colors.orange),
              GaugeRange(startValue: 30, endValue: 50, color: Colors.red),
            ],
            pointers: [NeedlePointer(value: result ?? 0,)],
            annotations: [
              GaugeAnnotation(widget: Text(
                result!.toStringAsFixed(1),style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 25,
              ),
              ),
                angle: 90,
                positionFactor: 0.5,
              ),
            ],
          ),
        ],
      );
   }


@override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('BMI Calculator',style: TextStyle(
          color: Colors.black87,
        ),),
        centerTitle: true,
      ),
       body: ListView(
         padding: EdgeInsets.all(12),
         children: [
           Text('Weight Unit',style: TextStyle(
             fontSize: 20,
           ),),
           SegmentedButton(
             segments: [
             ButtonSegment<WeightType>(value: WeightType.kg, label:Text('Width(KG)'),),
             ButtonSegment<WeightType>(value: WeightType.ib,label: Text('Pound'),),
           ],selected: {weightType},
             onSelectionChanged: (value) => setState(() {
               weightType = value.first;
             }),
           ),
           const SizedBox(height: 10,),
           if(weightType == WeightType.kg)...[
             TextField(
               controller: kgCtrl,
               decoration: InputDecoration(
                 labelText: "Weight(KG)",
                 border: OutlineInputBorder(),
               ),
             ),
           ]else...[
             TextField(
               controller: ibCtrl,
               decoration: InputDecoration(
                 labelText: "Weight(Pound)",
                 border: OutlineInputBorder(),
               ),
             ),
           ],

           const SizedBox(height: 15,),
           Text('Height Unit',style: TextStyle(
             fontSize: 20,
           ),),
           SegmentedButton(
             segments: [
               ButtonSegment<HeightType>(value: HeightType.m,label: Text('Height(M)')),
             ButtonSegment<HeightType>(value: HeightType.cm,label: Text('Height(CM)')),
             ButtonSegment(value: HeightType.feetInch,label: Text('FeetInch')),
           ], selected: {heightType},
           onSelectionChanged: (value) => setState(() {
             heightType = value.first;
           }),
           ),
           SizedBox(height: 7,),
           if(heightType == HeightType.m)...[
             TextField(
               controller: mCtrl,
               decoration: InputDecoration(
                 labelText: "Height(M)",
                 border: OutlineInputBorder(),
               ),
             ),
           ]else if(heightType == HeightType.cm)...[
             TextField(
               controller: cmCtrl,
               decoration: InputDecoration(
                 labelText: "Height(CM)",
                 border: OutlineInputBorder(),
               ),
             ),
           ]

           else...[
             Row(
               children: [
                 Expanded(
                   child: TextField(
                     controller: feetCtrl,
                     decoration: InputDecoration(
                       labelText: "Feet",
                       border: OutlineInputBorder(),
                     ),
                   ),
                 ),
                 SizedBox(width: 10,),
                 Expanded(
                   child: TextField(
                     controller: inchCtrl,
                     decoration: InputDecoration(
                       labelText: "Inch",
                       border: OutlineInputBorder(),
                     ),
                   ),
                 ),
               ],
             ),
           ],
           const SizedBox(height: 12,),

           SizedBox(
             height: 50,
             child: ElevatedButton(
                 style: ElevatedButton.styleFrom(
             backgroundColor: Colors.deepPurple[400],
             ),
                 onPressed: calculateBmi, child: Text('Search Result',style: TextStyle(
               color: Colors.white,
             ),)),
           ),
           const SizedBox(height: 15,),
            if(result != null)  Center(
                 child: Container(
                   height: 290,
                   width: 230,
                   decoration: BoxDecoration(
                     borderRadius: BorderRadius.circular(14),
                     color: categoryColor,
                   ),
                   padding: EdgeInsets.all(20),
                   child: Column(
                     children: [
                       SizedBox(
                         height: 220,
                         child: radialGauge(),
                       ),
                       Text(category,style: TextStyle(
                         fontWeight: FontWeight.bold,
                         fontSize: 20,
                         color: Colors.white,
                       ),),
                     ],
                   ),
                 ),
               )

         ],
       ),
    );
  }
}

