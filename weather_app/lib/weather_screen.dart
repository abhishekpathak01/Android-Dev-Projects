import 'dart:convert';
import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:weather_app/additional_information.dart';
import 'package:weather_app/appid.dart';
import 'hourlycard.dart';
import 'package:http/http.dart' as http;

class WeatherScreen extends StatefulWidget {
  const WeatherScreen({super.key});

  @override
  
  State<WeatherScreen> createState() => _WeatherScreenState();
}

class _WeatherScreenState extends State<WeatherScreen> {
  late double temp;
  String viewSky= 'late';
  bool isLoading=false;
  late int pressure;
  late int humidity;
  late double windspeed;
  Map<String, dynamic>? weatherData;

  IconData getDayNightIcon(String dateTime) {
      int hour = int.parse(dateTime.substring(11, 13));

      if (hour >= 6 && hour < 18) {
        return Icons.sunny; // DAY
      } else {
        return Icons.nightlight_round; // NIGHT
    }
  }


  Widget locationTile() {
  return Card(
    elevation: 6,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(16),
    ),
    child: Padding(
      padding: const EdgeInsets.all(16.0),
      child: Row(
        children: [
          const Icon(
            Icons.location_on,
            size: 30,
            color: Colors.redAccent,
          ),
          const SizedBox(width: 12),
          Text(
            '${weatherData!['city']['name']}, ${weatherData!['city']['country']}',
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    ),
  );
}


  


  @override
  void initState(){


    super.initState();
    getCurrentWeather();
  }
  
  Future getCurrentWeather() async{
    try {
      setState(() {
        isLoading =true;
      });
      String cityname='Lucknow';

    final result = await http.get(
      Uri.parse(
        'https://api.openweathermap.org/data/2.5/forecast?q=$cityname&APPID=$id'
      ),
    );

    final data= jsonDecode(result.body);
    if(data['cod'] != '200'){
      throw 'An unexpected Error Occured';
    }


    setState(() {

      weatherData = data;

      temp=data['list'][0]['main']['temp'];
      viewSky=(data['list'][0]['weather'][0]['main']);
      pressure=(data['list'][0]['main']['pressure']);
      humidity=(data['list'][0]['main']['humidity']);
      windspeed=(data['list'][0]['wind']['speed']);


      isLoading= false;

    

    });
      

    } catch(e){
      throw e.toString();
    };
    
  }

  @override
  Widget build(BuildContext context){
    return Scaffold(
        appBar:AppBar(
          title:Text("Weather App",
            style: TextStyle(
              fontWeight: FontWeight.bold,
            ),
          ),
          centerTitle: true,
          actions: [
            IconButton(onPressed: (){},
                icon: Icon(Icons.refresh))
          ],
        ),
      
        
        body: isLoading
        ?Center(child: const CircularProgressIndicator())
        :Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
              children:[
                //main card
                SizedBox(

                  width: double.infinity,
                  // color: Color.fromRGBO(48, 60, 90, 1),
                  child: Card(
                    elevation: 10,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),




                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(16),
                      child: BackdropFilter(
                        filter: ImageFilter.blur(
                          sigmaX: 10,
                          sigmaY: 10,

                        ),
                        child: Padding(
                          padding: EdgeInsets.all(16.0),
                          child: Column(
                            children: [
                              Text('$temp K',
                                style: TextStyle(fontSize: 40, fontWeight: FontWeight.bold
                                ),
                              ),

                              SizedBox(height: 10,
                              ),

                              Icon(
                                weatherData == null
                                    ? Icons.sunny
                                    : getDayNightIcon(
                                        weatherData!['list'][0]['dt_txt'],
                                      ),
                                size: 64,
                              ),

                              SizedBox(height: 10,
                              ),

                              Text(viewSky, style: TextStyle(fontSize:25,
                              ),
                              ),

                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ),



                const SizedBox(height: 20),

                Align(
                  alignment: Alignment.centerLeft,
                  child: const Text("Hourly Forecast", style: TextStyle(
                    fontSize: 35,
                    fontWeight: FontWeight.bold,
                  )
                  ),
                ),

                weatherData == null
                ? const SizedBox()
                : SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: [
                        for (int i = 1; i < 8; i++)
                          hourlycard(
                            time: (weatherData!['list'][i]['dt_txt']).substring(11,16),
                            icon: getDayNightIcon(
                                 weatherData!['list'][i]['dt_txt'],
                            ),

                            value: (weatherData!['list'][i]['main']['temp'])
                                .toStringAsFixed(1) +"K",
                          ),
                      ],
                    ),
                  ),

              

                SizedBox(height: 25,),

                Container(
                  alignment: Alignment.bottomLeft,
                  child: const Text("Additional Information",
                    style: TextStyle(
                      fontSize: 30,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),

                const SizedBox(height: 20,),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    AdditionalInformation(icon: Icons.water_drop, label: "Humidity", data: humidity.toString()  ),
                    AdditionalInformation(icon: Icons.air, label: "Wind Speed", data: windspeed.toString()),
                    AdditionalInformation(icon: Icons.beach_access, label: "pressure", data: pressure.toString())
                  ],

                ),

                const SizedBox(height: 20),

                weatherData == null
                  ? const SizedBox()
                  : locationTile(),

              ]
          ),
        )
    );
  }
}

