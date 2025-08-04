import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:google_fonts/google_fonts.dart';

void main() => runApp(MyWeatherApp());

class MyWeatherApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Weather App',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        textTheme: GoogleFonts.poppinsTextTheme(),
      ),
      home: WeatherPage(),
    );
  }
}

class WeatherPage extends StatefulWidget {
  @override
  _WeatherPageState createState() => _WeatherPageState();
}

class _WeatherPageState extends State<WeatherPage> {
  String city = "Kathmandu";
  String apiKey = "1d937691bf8d011eb910bca63d3e2025";
  final TextEditingController _controller = TextEditingController();

  Future<Map<String, dynamic>> fetchWeather(String cityName) async {
    final url =
        "https://api.openweathermap.org/data/2.5/weather?q=$cityName&appid=$apiKey&units=metric";

    try {
      final response = await http.get(Uri.parse(url)).timeout(Duration(seconds: 10));

      if (response.statusCode == 200) {
        return json.decode(response.body);
      } else {
        throw Exception("City not found");
      }
    } catch (e) {
      throw Exception("Failed to load weather");
    }
  }

  late Future<Map<String, dynamic>> weatherFuture;

  @override
  void initState() {
    super.initState();
    weatherFuture = fetchWeather(city);
  }

  void _search() {
    final input = _controller.text.trim();
    if (input.isNotEmpty) {
      setState(() {
        city = input;
        weatherFuture = fetchWeather(city);
      });
      FocusScope.of(context).unfocus(); // Hide keyboard
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF1e3c72),
      body: SafeArea(
        child: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [Color(0xFF2a5298), Color(0xFF1e3c72)],
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
            ),
          ),
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.all(16.0),
                child: _buildSearchBar(),
              ),
              Expanded(
                child: FutureBuilder<Map<String, dynamic>>(
                  future: weatherFuture,
                  builder: (context, snapshot) {
                    if (snapshot.connectionState == ConnectionState.waiting) {
                      return Center(child: CircularProgressIndicator(color: Colors.white));
                    } else if (snapshot.hasError) {
                      return Center(
                        child: Text(
                          snapshot.error.toString().replaceAll('Exception: ', ''),
                          style: TextStyle(color: Colors.redAccent, fontSize: 18),
                        ),
                      );
                    } else if (snapshot.hasData) {
                      return _buildWeatherCard(snapshot.data!);
                    } else {
                      return Center(child: Text('No data', style: TextStyle(color: Colors.white)));
                    }
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSearchBar() {
    return Row(
      children: [
        Expanded(
          child: TextField(
            controller: _controller,
            onSubmitted: (_) => _search(),
            style: TextStyle(color: Colors.white),
            decoration: InputDecoration(
              hintText: 'Search city...',
              hintStyle: TextStyle(color: Colors.white54),
              filled: true,
              fillColor: Colors.white.withOpacity(0.2),
              prefixIcon: Icon(Icons.search, color: Colors.white),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16),
                borderSide: BorderSide.none,
              ),
            ),
          ),
        ),
        SizedBox(width: 10),
        ElevatedButton(
          onPressed: _search,
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.white,
            foregroundColor: Colors.blue.shade800,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
          ),
          child: Icon(Icons.search),
        ),
      ],
    );
  }

  Widget _buildWeatherCard(Map<String, dynamic> data) {
    final iconCode = data['weather'][0]['icon'];
    final iconUrl = "https://openweathermap.org/img/wn/$iconCode@2x.png";

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24.0),
      child: Card(
        color: Colors.white.withOpacity(0.1),
        elevation: 10,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        child: Container(
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(24),
            gradient: LinearGradient(
              colors: [Colors.white.withOpacity(0.2), Colors.white.withOpacity(0.05)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Image.network(
                iconUrl,
                width: 100,
                loadingBuilder: (context, child, progress) =>
                    progress == null ? child : CircularProgressIndicator(color: Colors.white),
                errorBuilder: (context, error, stackTrace) => Icon(Icons.error, size: 100, color: Colors.white),
              ),
              SizedBox(height: 10),
              Text(
                city,
                style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: Colors.white),
              ),
              Text(
                data['weather'][0]['main'],
                style: TextStyle(fontSize: 20, color: Colors.white70),
              ),
              SizedBox(height: 16),
              Text(
                "${data['main']['temp']}°C",
                style: TextStyle(fontSize: 60, color: Colors.white),
              ),
              SizedBox(height: 20),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  _infoTile(Icons.water_drop, "Humidity", "${data['main']['humidity']}%"),
                  _infoTile(Icons.air, "Wind", "${data['wind']['speed']} m/s"),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _infoTile(IconData icon, String label, String value) {
    return Column(
      children: [
        Icon(icon, color: Colors.white70, size: 28),
        SizedBox(height: 6),
        Text(label, style: TextStyle(color: Colors.white70)),
        Text(value,
            style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16)),
      ],
    );
  }
}
