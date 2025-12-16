import 'package:flutter/material.dart';
import 'dart:async';
import 'package:weatherapp/weather.dart'; 

void main() {
  runApp(const WeatherApp());
}

class WeatherApp extends StatelessWidget {
  const WeatherApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Weather App',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
        useMaterial3: true,
      ),
      home: SplashScreen(),
    );
  }
}

class SplashScreen extends StatefulWidget {
  @override
  State<SplashScreen> createState() => SplashScreenState();
}

class SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    Timer(const Duration(seconds: 4), () {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => const HomeScreen()),
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        width: double.infinity,
        height: double.infinity,
        color: Colors.black,
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Image.asset('assets/logo2.png'),
              const Text("Forecast IQ", style: TextStyle(color: Colors.white, fontSize: 40, fontFamily: 'Ubuntu')),
              const Text("Your weather update companion", style: TextStyle(color: Colors.grey,fontSize: 20, fontFamily: 'Ubuntu')),
            ],
          ),
        ),
      ),
    );
  }
}

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});
  @override
  State<HomeScreen> createState() => HomeScreenState();
}

class HomeScreenState extends State<HomeScreen> {
  final WeatherServices weatherServices = WeatherServices();
  bool isLoading = false;
  Weather? _weather;
  final TextEditingController city = TextEditingController();

  void _getWeather() async {
    setState(() {
      isLoading = true;
    });

    try {
      final cityName = city.text.trim();
      if (cityName.isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Please enter a city name.', style: TextStyle(fontFamily: 'Ubuntu', fontStyle: FontStyle.italic))),
        );
        setState(() => isLoading = false);
        return;
      }

      final weather = await weatherServices.fetchWeather(cityName);

      setState(() {
        _weather = weather;
        isLoading = false;
      });
    } catch (e) {
      setState(() => isLoading = false);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Oops! Error finding weather', style: TextStyle(fontFamily: 'Ubuntu', fontWeight: FontWeight.w500))),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    Gradient backgroundGradient;
   
     backgroundGradient = const LinearGradient(
        colors: [Color.fromARGB(255, 79, 79, 79), Color.fromARGB(255, 0, 0, 0)],
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
      );
   
     if (_weather != null && _weather!.description.toLowerCase().contains('rain')) {
      backgroundGradient = const LinearGradient(
        colors: [Colors.grey, Color.fromARGB(255, 76, 119, 141)],
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
      );
    } else if (_weather != null && _weather!.description.toLowerCase().contains('clear')) {
      backgroundGradient = const LinearGradient(
        colors: [Color.fromARGB(255, 217, 140, 23), Color.fromARGB(255, 241, 230, 5)],
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
      );
      
    }
    else if(_weather != null && _weather!.temperature<0){
       backgroundGradient = const LinearGradient(
        colors: [Color.fromARGB(255, 200, 198, 198), Color.fromARGB(255, 255, 249, 249)],
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
      );
    }
     else if(_weather != null) {
      backgroundGradient = LinearGradient(
        colors: [const Color.fromARGB(255, 7, 62, 203),  Colors.lightBlue],
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
      );
    }

    return Scaffold(
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: BoxDecoration(gradient: backgroundGradient),
        child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              children: [
                const SizedBox(height: 25),
                Center(
               child: Row(
                 mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.center,
                 children:[
                   Image.asset('assets/logo2.png', height: 70,),
                  
                  Text(
                  'ForecastIQ',
                  style: TextStyle(
                    fontSize: 42,
                    fontWeight: FontWeight.bold,
                  
                     fontFamily: 'Ubuntu',
                    color: Color.fromARGB(220, 0, 0, 0),
                  ),
                ),]),),
                const SizedBox(height: 25),
                TextField(
                  controller: city,
                  style: const TextStyle(color: Color.fromARGB(232, 239, 236, 236)),
                  decoration: const InputDecoration(
                    hintText: 'Enter your city!',
                    hintStyle: TextStyle(
                      color: Colors.grey,
                      fontSize: 16,
                      fontStyle: FontStyle.italic,
                      fontFamily: 'Ubuntu', 
                    ),
                  ),
                ),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children:[ElevatedButton(
                  onPressed: _getWeather,
                  
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.white,
                    foregroundColor: Colors.black,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(25)),
                  ),
                  child: const Text('Get Forecast', style: TextStyle(fontFamily: 'Ubuntu', )),
                ),
            
                ]),
                if (isLoading)
                  const Padding(
                    padding: EdgeInsets.all(20),
                    child: CircularProgressIndicator.adaptive(
                      valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                    ),
                  ),
                if (_weather != null) WeatherCard(weather: _weather!),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
