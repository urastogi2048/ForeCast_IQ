import 'dart:convert';
import 'package:lottie/lottie.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:intl/intl.dart';


class Weather {
  final String cityName;
  final double temperature;
  final String description;
  final int humidity;
  final double windSpeed;
  final int sunrise;
  final int sunset;

  Weather({
    required this.cityName,
    required this.temperature,
    required this.description,
    required this.humidity,
    required this.windSpeed,
    required this.sunrise,
    required this.sunset,
  });

  factory Weather.fromJson(Map<String, dynamic> json) {
    return Weather(
      cityName: json['name'],
      temperature: json['main']['temp'] - 273.15,
      description: json['weather'][0]['description'],
      humidity: json['main']['humidity'],
      windSpeed: json['wind']['speed'],
      sunrise: json['sys']['sunrise'],
      sunset: json['sys']['sunset'],
    );
  }
}

class WeatherServices {
  final String apiKey = '0d9d4b3fa54c715e2a2355f3e1da5361';

  Future<Weather> fetchWeather(String cityName) async {
    print('Fetching weather for: $cityName');
    final url = Uri.parse(
        'https://api.openweathermap.org/data/2.5/weather?q=$cityName&appid=$apiKey');
    final response = await http.get(url);

    print('Weather response code: ${response.statusCode}');
    print('Weather response body: ${response.body}');

    if (response.statusCode != 200) {
      throw Exception('Failed to load city weather');
    }

    final cityData = json.decode(response.body);
    return Weather.fromJson(cityData);
  }
}

class WeatherCard extends StatelessWidget {
  final Weather weather;
  const WeatherCard({super.key, required this.weather});

  String formatTime(int timestamp) {
    final date = DateTime.fromMillisecondsSinceEpoch(timestamp * 1000);
    return DateFormat('hh:mm a').format(date);
  }

  @override
  Widget build(BuildContext context) {
    
    String animationAsset;
    final desc = weather.description.toLowerCase();
    if (desc.contains('rain')) {
      animationAsset = 'assets/Rainy.json';
    } else if (desc.contains('clear')) {
      animationAsset = 'assets/Summer Vibes.json';
    } else if(weather.temperature<0){
        animationAsset='assets/aa.json';
    } 
    else {
      animationAsset = 'assets/Foggy.json';
    }

    return Stack(
      children: [
        Container(
          margin: const EdgeInsets.all(16),
          padding: const EdgeInsets.all(16),
          decoration: const BoxDecoration(
            color: Color.fromARGB(93, 255, 255, 255),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.start,
            children: [
              Lottie.asset(
                animationAsset,
                height: 150,
                width: 150,
              ),
              Text(
              weather.cityName,
              style: Theme.of(context).textTheme.bodyLarge!.copyWith(
                fontFamily: 'Ubuntu',
                fontWeight: FontWeight.w500, 
              ),
              ),

              const SizedBox(height: 10),
              Text(
                '${weather.temperature.toStringAsFixed(1)}°C',
                style: Theme.of(context)
                    .textTheme
                    .displaySmall
                    ?.copyWith( fontFamily: 'Ubuntu',
                fontWeight: FontWeight.w700, ),
              ),
              const SizedBox(height: 10),
              Text(
                weather.description,
                style: Theme.of(context).textTheme.titleMedium!.copyWith(
                   fontFamily: 'Ubuntu',
                 
                ),
              ),
              const SizedBox(height: 20),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  Column(
                 children: [
                  Icon(Icons.water_drop_sharp, color: Colors.blueGrey),
                   Text(
                    'Humidity: ${weather.humidity}%',
                    style: Theme.of(context).textTheme.bodyMedium!.copyWith( fontFamily: 'Ubuntu',
             fontWeight: FontWeight.w500,  ),
                  ),]),
                  Column(
                  children:[
                    Icon(Icons.air_sharp,color: Colors.grey),
                    Text(
                    'Wind: ${weather.windSpeed} m/s',
                    style: Theme.of(context).textTheme.bodyMedium!.copyWith( fontFamily: 'Ubuntu',
                fontWeight: FontWeight.w500, ),
                  ),])
                ],
              ),
              const SizedBox(height: 20),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  Column(
                    children: [
                      const Icon(Icons.wb_sunny_rounded, color: Colors.orange),
                      Text(
                        'Sunrise',
                        style: Theme.of(context).textTheme.bodyMedium!.copyWith( fontFamily: 'Ubuntu',
                fontWeight: FontWeight.w500, ),
                      ),
                      Text(
                        formatTime(weather.sunrise),
                        style: Theme.of(context).textTheme.bodyMedium!.copyWith( fontFamily: 'Ubuntu',
                fontWeight: FontWeight.w500,
                 ),
                      ),
                    ],
                  ),
                  Column(
                    children: [
                      const Icon(Icons.nights_stay_rounded,
                          color: Color.fromARGB(255, 255, 0, 251)),
                      Text(
                        'Sunset',
                        style: Theme.of(context).textTheme.bodyMedium!.copyWith( fontFamily: 'Ubuntu',
                fontWeight: FontWeight.w500, ),
                      ),
                      Text(
                        formatTime(weather.sunset),
                        style: Theme.of(context).textTheme.bodyMedium!.copyWith( fontFamily: 'Ubuntu',
                fontWeight: FontWeight.w500, ),
                      ),
                    ],
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }
}
