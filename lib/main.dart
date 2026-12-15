import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:geolocator/geolocator.dart';
import 'package:http/http.dart' as http;
import 'package:image_picker/image_picker.dart';
import 'package:shared_preferences/shared_preferences.dart';

final FlutterLocalNotificationsPlugin notificationsPlugin =
    FlutterLocalNotificationsPlugin();

const String savedLatitudeKey = 'farm_latitude';
const String savedLongitudeKey = 'farm_longitude';

Future<void> initializeNotifications() async {
  if (kIsWeb) return;

  const AndroidInitializationSettings androidSettings =
      AndroidInitializationSettings('@mipmap/ic_launcher');

  const InitializationSettings settings = InitializationSettings(
    android: androidSettings,
  );

  await notificationsPlugin.initialize(
    settings: settings,
  );
}

Future<void> showFarmNotification({
  required int id,
  required String title,
  required String body,
}) async {
  if (kIsWeb) return;

  const AndroidNotificationDetails androidDetails =
      AndroidNotificationDetails(
    'smart_agriculture_channel',
    'Smart Agriculture',
    channelDescription: 'Agriculture alerts and notifications',
    importance: Importance.max,
    priority: Priority.high,
  );

  const NotificationDetails notificationDetails = NotificationDetails(
    android: androidDetails,
  );

  await notificationsPlugin.show(
    id: id,
    title: title,
    body: body,
    notificationDetails: notificationDetails,
  );
}

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await initializeNotifications();

  runApp(const SmartAgricultureApp());
}

class SmartAgricultureApp extends StatelessWidget {
  const SmartAgricultureApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Smart Agriculture',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorSchemeSeed: Colors.green,
        scaffoldBackgroundColor: const Color(0xFFF5FAF5),
      ),
      home: const HomePage(),
    );
  }
}

String tr(bool kannada, String english, String kannadaText) {
  return kannada ? kannadaText : english;
}

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  bool kannada = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          tr(kannada, 'Smart Agriculture', 'ಸ್ಮಾರ್ಟ್ ಕೃಷಿ'),
        ),
        actions: [
          Row(
            children: [
              const Text('EN'),
              Switch(
                value: kannada,
                onChanged: (value) {
                  setState(() {
                    kannada = value;
                  });
                },
              ),
              const Text('ಕನ್ನಡ'),
              const SizedBox(width: 8),
            ],
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            elevation: 2,
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                children: [
                  const Icon(
                    Icons.agriculture,
                    size: 65,
                    color: Colors.green,
                  ),
                  const SizedBox(height: 10),
                  Text(
                    tr(
                      kannada,
                      'Welcome Farmer',
                      'ರೈತರಿಗೆ ಸ್ವಾಗತ',
                    ),
                    style: const TextStyle(
                      fontSize: 26,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    tr(
                      kannada,
                      'Smart information for better farming',
                      'ಉತ್ತಮ ಕೃಷಿಗಾಗಿ ಸ್ಮಾರ್ಟ್ ಮಾಹಿತಿ',
                    ),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 14),

          _homeButton(
            context,
            Icons.cloud,
            tr(kannada, 'Weather', 'ಹವಾಮಾನ'),
            () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => WeatherPage(kannada: kannada),
                ),
              );
            },
          ),

          _homeButton(
            context,
            Icons.location_on,
            tr(kannada, 'Farm Location', 'ಜಮೀನಿನ ಸ್ಥಳ'),
            () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => FarmLocationPage(kannada: kannada),
                ),
              );
            },
          ),

          _homeButton(
            context,
            Icons.currency_rupee,
            tr(kannada, 'Market Prices', 'ಮಾರುಕಟ್ಟೆ ಬೆಲೆಗಳು'),
            () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => MarketPage(kannada: kannada),
                ),
              );
            },
          ),

          _homeButton(
            context,
            Icons.eco,
            tr(kannada, 'Crop Information', 'ಬೆಳೆ ಮಾಹಿತಿ'),
            () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => CropPage(kannada: kannada),
                ),
              );
            },
          ),

          _homeButton(
            context,
            Icons.local_florist,
            tr(kannada, 'Crop Disease Check', 'ಬೆಳೆ ರೋಗ ಪರಿಶೀಲನೆ'),
            () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => DiseasePage(kannada: kannada),
                ),
              );
            },
          ),

          _homeButton(
            context,
            Icons.pest_control,
            tr(kannada, 'Pest & Animal Alerts', 'ಕೀಟ ಮತ್ತು ಪ್ರಾಣಿ ಎಚ್ಚರಿಕೆ'),
            () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => PestAnimalPage(kannada: kannada),
                ),
              );
            },
          ),

          _homeButton(
            context,
            Icons.notifications,
            tr(kannada, 'Notifications', 'ಅಧಿಸೂಚನೆಗಳು'),
            () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => NotificationPage(kannada: kannada),
                ),
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _homeButton(
    BuildContext context,
    IconData icon,
    String title,
    VoidCallback onTap,
  ) {
    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: Colors.green.shade100,
          child: Icon(icon, color: Colors.green.shade800),
        ),
        title: Text(
          title,
          style: const TextStyle(
            fontWeight: FontWeight.w600,
            fontSize: 16,
          ),
        ),
        trailing: const Icon(Icons.arrow_forward_ios, size: 18),
        onTap: onTap,
      ),
    );
  }
}

// ============================================================
// WEATHER
// ============================================================

class WeatherPage extends StatefulWidget {
  final bool kannada;

  const WeatherPage({
    super.key,
    required this.kannada,
  });

  @override
  State<WeatherPage> createState() => _WeatherPageState();
}

class _WeatherPageState extends State<WeatherPage> {
  bool loading = false;
  String message = '';
  double? temperature;
  double? windSpeed;
  int? weatherCode;
  List<int> rainProbabilities = [];

  Future<void> loadWeather() async {
    setState(() {
      loading = true;
      message = '';
    });

    try {
      final prefs = await SharedPreferences.getInstance();

      final latitude = prefs.getDouble(savedLatitudeKey);
      final longitude = prefs.getDouble(savedLongitudeKey);

      double lat;
      double lon;

      if (latitude != null && longitude != null) {
        lat = latitude;
        lon = longitude;
      } else {
        final position = await getCurrentPosition();

        lat = position.latitude;
        lon = position.longitude;
      }

      final url = Uri.parse(
        'https://api.open-meteo.com/v1/forecast'
        '?latitude=$lat'
        '&longitude=$lon'
        '&current=temperature_2m,weather_code,wind_speed_10m'
        '&hourly=precipitation_probability,precipitation'
        '&forecast_days=2',
      );

      final response = await http.get(url);

      if (response.statusCode != 200) {
        throw Exception('Weather service error');
      }

      final data = jsonDecode(response.body);

      final current = data['current'];

      final hourly = data['hourly'];
      final probabilities =
          List<dynamic>.from(hourly['precipitation_probability']);

      setState(() {
        temperature = (current['temperature_2m'] as num).toDouble();
        windSpeed = (current['wind_speed_10m'] as num).toDouble();
        weatherCode = current['weather_code'];
        rainProbabilities =
            probabilities.take(12).map((e) => (e as num).toInt()).toList();
        loading = false;
      });
    } catch (e) {
      setState(() {
        loading = false;
        message = tr(
          widget.kannada,
          'Unable to load weather. Save your farm location or allow location permission.',
          'ಹವಾಮಾನ ಮಾಹಿತಿ ಲಭ್ಯವಿಲ್ಲ. ಜಮೀನಿನ ಸ್ಥಳವನ್ನು ಉಳಿಸಿ ಅಥವಾ ಸ್ಥಳ ಅನುಮತಿ ನೀಡಿ.',
        );
      });
    }
  }

  Future<Position> getCurrentPosition() async {
    bool serviceEnabled = await Geolocator.isLocationServiceEnabled();

    if (!serviceEnabled) {
      throw Exception('Location service disabled');
    }

    LocationPermission permission = await Geolocator.checkPermission();

    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }

    if (permission == LocationPermission.denied ||
        permission == LocationPermission.deniedForever) {
      throw Exception('Location permission denied');
    }

    return Geolocator.getCurrentPosition();
  }

  String weatherDescription(int? code) {
    if (code == null) return '';

    if (code == 0) return tr(widget.kannada, 'Clear sky', 'ಸ್ಪಷ್ಟ ಆಕಾಶ');
    if (code <= 3) {
      return tr(widget.kannada, 'Cloudy', 'ಮೋಡ ಕವಿದ ವಾತಾವರಣ');
    }
    if (code <= 48) {
      return tr(widget.kannada, 'Fog', 'ಮಂಜು');
    }
    if (code <= 67) {
      return tr(widget.kannada, 'Rain', 'ಮಳೆ');
    }
    if (code <= 77) {
      return tr(widget.kannada, 'Snow', 'ಹಿಮ');
    }
    if (code <= 82) {
      return tr(widget.kannada, 'Rain showers', 'ಮಳೆ ಜೋರಾಗುವ ಸಾಧ್ಯತೆ');
    }

    return tr(widget.kannada, 'Thunderstorm', 'ಗುಡುಗು ಸಹಿತ ಮಳೆ');
  }

  @override
  void initState() {
    super.initState();
    loadWeather();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          tr(widget.kannada, 'Weather', 'ಹವಾಮಾನ'),
        ),
      ),
      body: loading
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: loadWeather,
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  if (message.isNotEmpty)
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Text(message),
                      ),
                    ),

                  if (temperature != null)
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(20),
                        child: Column(
                          children: [
                            const Icon(
                              Icons.wb_sunny,
                              size: 65,
                              color: Colors.orange,
                            ),
                            const SizedBox(height: 10),
                            Text(
                              '${temperature!.toStringAsFixed(1)} °C',
                              style: const TextStyle(
                                fontSize: 32,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 5),
                            Text(weatherDescription(weatherCode)),
                            const SizedBox(height: 8),
                            Text(
                              '${tr(widget.kannada, 'Wind', 'ಗಾಳಿ')}: '
                              '${windSpeed!.toStringAsFixed(1)} km/h',
                            ),
                          ],
                        ),
                      ),
                    ),

                  const SizedBox(height: 10),

                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            tr(
                              widget.kannada,
                              'Rain probability - next hours',
                              'ಮುಂದಿನ ಗಂಟೆಗಳ ಮಳೆಯ ಸಾಧ್ಯತೆ',
                            ),
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 12),
                          ...rainProbabilities.asMap().entries.map(
                            (entry) {
                              final hour = entry.key + 1;
                              final probability = entry.value;

                              return Padding(
                                padding:
                                    const EdgeInsets.symmetric(vertical: 4),
                                child: Row(
                                  children: [
                                    SizedBox(
                                      width: 80,
                                      child: Text(
                                        '${tr(widget.kannada, 'Hour', 'ಗಂಟೆ')} $hour',
                                      ),
                                    ),
                                    Expanded(
                                      child: LinearProgressIndicator(
                                        value: probability / 100,
                                        minHeight: 10,
                                      ),
                                    ),
                                    const SizedBox(width: 10),
                                    Text('$probability%'),
                                  ],
                                ),
                              );
                            },
                          ),
                        ],
                      ),
                    ),
                  ),

                  const SizedBox(height: 10),

                  ElevatedButton.icon(
                    onPressed: loadWeather,
                    icon: const Icon(Icons.refresh),
                    label: Text(
                      tr(widget.kannada, 'Refresh Weather', 'ಹವಾಮಾನ ನವೀಕರಿಸಿ'),
                    ),
                  ),
                ],
              ),
            ),
    );
  }
}

// ============================================================
// FARM LOCATION
// ============================================================

class FarmLocationPage extends StatefulWidget {
  final bool kannada;

  const FarmLocationPage({
    super.key,
    required this.kannada,
  });

  @override
  State<FarmLocationPage> createState() => _FarmLocationPageState();
}

class _FarmLocationPageState extends State<FarmLocationPage> {
  double? latitude;
  double? longitude;
  bool loading = false;
  String status = '';

  @override
  void initState() {
    super.initState();
    loadSavedLocation();
  }

  Future<void> loadSavedLocation() async {
    final prefs = await SharedPreferences.getInstance();

    setState(() {
      latitude = prefs.getDouble(savedLatitudeKey);
      longitude = prefs.getDouble(savedLongitudeKey);
    });
  }

  Future<void> saveCurrentLocation() async {
    setState(() {
      loading = true;
      status = '';
    });

    try {
      bool serviceEnabled = await Geolocator.isLocationServiceEnabled();

      if (!serviceEnabled) {
        throw Exception('Location service disabled');
      }

      LocationPermission permission = await Geolocator.checkPermission();

      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }

      if (permission == LocationPermission.denied ||
          permission == LocationPermission.deniedForever) {
        throw Exception('Permission denied');
      }

      final position = await Geolocator.getCurrentPosition();

      final prefs = await SharedPreferences.getInstance();

      await prefs.setDouble(
        savedLatitudeKey,
        position.latitude,
      );

      await prefs.setDouble(
        savedLongitudeKey,
        position.longitude,
      );

      setState(() {
        latitude = position.latitude;
        longitude = position.longitude;
        loading = false;
        status = tr(
          widget.kannada,
          'Farm location saved successfully.',
          'ಜಮೀನಿನ ಸ್ಥಳವನ್ನು ಯಶಸ್ವಿಯಾಗಿ ಉಳಿಸಲಾಗಿದೆ.',
        );
      });
    } catch (e) {
      setState(() {
        loading = false;
        status = tr(
          widget.kannada,
          'Unable to get location.',
          'ಸ್ಥಳವನ್ನು ಪಡೆಯಲು ಸಾಧ್ಯವಾಗಲಿಲ್ಲ.',
        );
      });
    }
  }

  Future<void> removeLocation() async {
    final prefs = await SharedPreferences.getInstance();

    await prefs.remove(savedLatitudeKey);
    await prefs.remove(savedLongitudeKey);

    setState(() {
      latitude = null;
      longitude = null;
      status = tr(
        widget.kannada,
        'Farm location removed.',
        'ಜಮೀನಿನ ಸ್ಥಳವನ್ನು ತೆಗೆದುಹಾಕಲಾಗಿದೆ.',
      );
    });
  }

  Future<void> checkRain() async {
    if (latitude == null || longitude == null) {
      setState(() {
        status = tr(
          widget.kannada,
          'Save your farm location first.',
          'ಮೊದಲು ಜಮೀನಿನ ಸ್ಥಳವನ್ನು ಉಳಿಸಿ.',
        );
      });
      return;
    }

    setState(() {
      loading = true;
    });

    try {
      final url = Uri.parse(
        'https://api.open-meteo.com/v1/forecast'
        '?latitude=$latitude'
        '&longitude=$longitude'
        '&hourly=precipitation_probability,precipitation'
        '&forecast_days=2',
      );

      final response = await http.get(url);

      if (response.statusCode != 200) {
        throw Exception();
      }

      final data = jsonDecode(response.body);

      final probabilities = List<dynamic>.from(
        data['hourly']['precipitation_probability'],
      );

      final nextHours =
          probabilities.take(2).map((e) => (e as num).toInt()).toList();

      final maxProbability =
          nextHours.isEmpty ? 0 : nextHours.reduce((a, b) => a > b ? a : b);

      if (maxProbability >= 60) {
        await showFarmNotification(
          id: 101,
          title: tr(
            widget.kannada,
            'Rain Alert',
            'ಮಳೆ ಎಚ್ಚರಿಕೆ',
          ),
          body: tr(
            widget.kannada,
            'Rain may occur at your farm soon. Check your field.',
            'ನಿಮ್ಮ ಜಮೀನಿನಲ್ಲಿ ಶೀಘ್ರದಲ್ಲೇ ಮಳೆಯಾಗುವ ಸಾಧ್ಯತೆ ಇದೆ. ಜಮೀನನ್ನು ಪರಿಶೀಲಿಸಿ.',
          ),
        );

        setState(() {
          status = tr(
            widget.kannada,
            'Rain may occur soon. Probability: $maxProbability%',
            'ಶೀಘ್ರದಲ್ಲೇ ಮಳೆಯಾಗುವ ಸಾಧ್ಯತೆ ಇದೆ. ಸಾಧ್ಯತೆ: $maxProbability%',
          );
        });
      } else {
        setState(() {
          status = tr(
            widget.kannada,
            'No high rain probability in the next few hours. Maximum: $maxProbability%',
            'ಮುಂದಿನ ಕೆಲವು ಗಂಟೆಗಳಲ್ಲಿ ಹೆಚ್ಚಿನ ಮಳೆಯ ಸಾಧ್ಯತೆ ಇಲ್ಲ. ಗರಿಷ್ಠ: $maxProbability%',
          );
        });
      }
    } catch (e) {
      setState(() {
        status = tr(
          widget.kannada,
          'Could not check rain.',
          'ಮಳೆಯ ಮಾಹಿತಿಯನ್ನು ಪರಿಶೀಲಿಸಲು ಸಾಧ್ಯವಾಗಲಿಲ್ಲ.',
        );
      });
    }

    setState(() {
      loading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          tr(widget.kannada, 'Farm Location', 'ಜಮೀನಿನ ಸ್ಥಳ'),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(18),
              child: Column(
                children: [
                  const Icon(
                    Icons.location_on,
                    size: 65,
                    color: Colors.red,
                  ),
                  const SizedBox(height: 10),
                  Text(
                    tr(
                      widget.kannada,
                      'Saved Farm Location',
                      'ಉಳಿಸಿದ ಜಮೀನಿನ ಸ್ಥಳ',
                    ),
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 15),
                  if (latitude != null && longitude != null) ...[
                    Text('Latitude: ${latitude!.toStringAsFixed(6)}'),
                    Text('Longitude: ${longitude!.toStringAsFixed(6)}'),
                  ] else
                    Text(
                      tr(
                        widget.kannada,
                        'No farm location saved.',
                        'ಯಾವುದೇ ಜಮೀನಿನ ಸ್ಥಳ ಉಳಿಸಲಾಗಿಲ್ಲ.',
                      ),
                    ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 12),

          ElevatedButton.icon(
            onPressed: loading ? null : saveCurrentLocation,
            icon: const Icon(Icons.my_location),
            label: Text(
              tr(
                widget.kannada,
                'Save Current Location',
                'ಪ್ರಸ್ತುತ ಸ್ಥಳ ಉಳಿಸಿ',
              ),
            ),
          ),

          ElevatedButton.icon(
            onPressed: loading ? null : checkRain,
            icon: const Icon(Icons.umbrella),
            label: Text(
              tr(
                widget.kannada,
                'Check Rain',
                'ಮಳೆ ಪರಿಶೀಲಿಸಿ',
              ),
            ),
          ),

          OutlinedButton.icon(
            onPressed: removeLocation,
            icon: const Icon(Icons.delete_outline),
            label: Text(
              tr(
                widget.kannada,
                'Remove Location',
                'ಸ್ಥಳ ತೆಗೆದುಹಾಕಿ',
              ),
            ),
          ),

          if (loading)
            const Padding(
              padding: EdgeInsets.all(20),
              child: Center(
                child: CircularProgressIndicator(),
              ),
            ),

          if (status.isNotEmpty)
            Card(
              color: Colors.green.shade50,
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Text(status),
              ),
            ),
        ],
      ),
    );
  }
}

// ============================================================
// MARKET DATA
// ============================================================

class MarketPrice {
  final String crop;
  final String cropKannada;
  final String market;
  final String marketKannada;
  final String district;
  final String price;
  final String unit;
  final String note;

  const MarketPrice({
    required this.crop,
    required this.cropKannada,
    required this.market,
    required this.marketKannada,
    required this.district,
    required this.price,
    required this.unit,
    required this.note,
  });
}

const List<MarketPrice> marketPrices = [
  MarketPrice(
    crop: 'Paddy / Rice',
    cropKannada: 'ಭತ್ತ / ಅಕ್ಕಿ',
    market: 'Sindhanur APMC',
    marketKannada: 'ಸಿಂಧನೂರು ಎಪಿಎಂಸಿ',
    district: 'Raichur',
    price: '₹5,200',
    unit: 'quintal',
    note: 'Indicative example price',
  ),
  MarketPrice(
    crop: 'Paddy / Rice',
    cropKannada: 'ಭತ್ತ / ಅಕ್ಕಿ',
    market: 'Raichur APMC',
    marketKannada: 'ರಾಯಚೂರು ಎಪಿಎಂಸಿ',
    district: 'Raichur',
    price: '₹5,200',
    unit: 'quintal',
    note: 'Indicative example price',
  ),
  MarketPrice(
    crop: 'Jowar / Sorghum',
    cropKannada: 'ಜೋಳ',
    market: 'Manvi APMC',
    marketKannada: 'ಮಾನ್ವಿ ಎಪಿಎಂಸಿ',
    district: 'Raichur',
    price: '₹4,000',
    unit: 'quintal',
    note: 'Indicative example price',
  ),
  MarketPrice(
    crop: 'Jowar / Sorghum',
    cropKannada: 'ಜೋಳ',
    market: 'Sindhanur APMC',
    marketKannada: 'ಸಿಂಧನೂರು ಎಪಿಎಂಸಿ',
    district: 'Raichur',
    price: '₹4,100',
    unit: 'quintal',
    note: 'Indicative example price',
  ),
  MarketPrice(
    crop: 'Jowar / Sorghum',
    cropKannada: 'ಜೋಳ',
    market: 'Gangavathi APMC',
    marketKannada: 'ಗಂಗಾವತಿ ಎಪಿಎಂಸಿ',
    district: 'Koppal',
    price: '₹4,050',
    unit: 'quintal',
    note: 'Indicative example price',
  ),
  MarketPrice(
    crop: 'Jowar / Sorghum',
    cropKannada: 'ಜೋಳ',
    market: 'Maski APMC',
    marketKannada: 'ಮಸ್ಕಿ ಎಪಿಎಂಸಿ',
    district: 'Raichur',
    price: '₹3,950',
    unit: 'quintal',
    note: 'Indicative example price',
  ),
  MarketPrice(
    crop: 'Jowar / Sorghum',
    cropKannada: 'ಜೋಳ',
    market: 'Sirwar APMC',
    marketKannada: 'ಸಿರವಾರ ಎಪಿಎಂಸಿ',
    district: 'Raichur',
    price: '₹4,000',
    unit: 'quintal',
    note: 'Indicative example price',
  ),
  MarketPrice(
    crop: 'Maize',
    cropKannada: 'ಮೆಕ್ಕೆಜೋಳ',
    market: 'Sindhanur APMC',
    marketKannada: 'ಸಿಂಧನೂರು ಎಪಿಎಂಸಿ',
    district: 'Raichur',
    price: '₹2,200',
    unit: 'quintal',
    note: 'Indicative example price',
  ),
  MarketPrice(
    crop: 'Maize',
    cropKannada: 'ಮೆಕ್ಕೆಜೋಳ',
    market: 'Gangavathi APMC',
    marketKannada: 'ಗಂಗಾವತಿ ಎಪಿಎಂಸಿ',
    district: 'Koppal',
    price: '₹2,250',
    unit: 'quintal',
    note: 'Indicative example price',
  ),
  MarketPrice(
    crop: 'Groundnut',
    cropKannada: 'ಕಡಲೆಕಾಯಿ',
    market: 'Manvi APMC',
    marketKannada: 'ಮಾನ್ವಿ ಎಪಿಎಂಸಿ',
    district: 'Raichur',
    price: '₹5,800',
    unit: 'quintal',
    note: 'Indicative example price',
  ),
  MarketPrice(
    crop: 'Tur / Red Gram',
    cropKannada: 'ತೊಗರಿ',
    market: 'Raichur APMC',
    marketKannada: 'ರಾಯಚೂರು ಎಪಿಎಂಸಿ',
    district: 'Raichur',
    price: '₹7,000',
    unit: 'quintal',
    note: 'Indicative example price',
  ),
  MarketPrice(
    crop: 'Tur / Red Gram',
    cropKannada: 'ತೊಗರಿ',
    market: 'Manvi APMC',
    marketKannada: 'ಮಾನ್ವಿ ಎಪಿಎಂಸಿ',
    district: 'Raichur',
    price: '₹6,900',
    unit: 'quintal',
    note: 'Indicative example price',
  ),
  MarketPrice(
    crop: 'Bengal Gram / Chickpea',
    cropKannada: 'ಕಡಲೆ',
    market: 'Raichur APMC',
    marketKannada: 'ರಾಯಚೂರು ಎಪಿಎಂಸಿ',
    district: 'Raichur',
    price: '₹5,400',
    unit: 'quintal',
    note: 'Indicative example price',
  ),
  MarketPrice(
    crop: 'Green Gram',
    cropKannada: 'ಹೆಸರುಕಾಳು',
    market: 'Manvi APMC',
    marketKannada: 'ಮಾನ್ವಿ ಎಪಿಎಂಸಿ',
    district: 'Raichur',
    price: '₹7,000',
    unit: 'quintal',
    note: 'Indicative example price',
  ),
  MarketPrice(
    crop: 'Black Gram',
    cropKannada: 'ಉದ್ದಿನಕಾಳು',
    market: 'Sindhanur APMC',
    marketKannada: 'ಸಿಂಧನೂರು ಎಪಿಎಂಸಿ',
    district: 'Raichur',
    price: '₹7,200',
    unit: 'quintal',
    note: 'Indicative example price',
  ),
  MarketPrice(
    crop: 'Ragi',
    cropKannada: 'ರಾಗಿ',
    market: 'Raichur APMC',
    marketKannada: 'ರಾಯಚೂರು ಎಪಿಎಂಸಿ',
    district: 'Raichur',
    price: '₹3,800',
    unit: 'quintal',
    note: 'Indicative example price',
  ),
  MarketPrice(
    crop: 'Cotton',
    cropKannada: 'ಹತ್ತಿ',
    market: 'Raichur APMC',
    marketKannada: 'ರಾಯಚೂರು ಎಪಿಎಂಸಿ',
    district: 'Raichur',
    price: '₹7,000',
    unit: 'quintal',
    note: 'Indicative example price',
  ),
  MarketPrice(
    crop: 'Sunflower',
    cropKannada: 'ಸೂರ್ಯಕಾಂತಿ',
    market: 'Manvi APMC',
    marketKannada: 'ಮಾನ್ವಿ ಎಪಿಎಂಸಿ',
    district: 'Raichur',
    price: '₹5,200',
    unit: 'quintal',
    note: 'Indicative example price',
  ),
  MarketPrice(
    crop: 'Sugarcane',
    cropKannada: 'ಕಬ್ಬು',
    market: 'Sindhanur Area',
    marketKannada: 'ಸಿಂಧನೂರು ಪ್ರದೇಶ',
    district: 'Raichur',
    price: '₹3,400',
    unit: 'tonne',
    note: 'Indicative example price',
  ),
  MarketPrice(
    crop: 'Chilli',
    cropKannada: 'ಮೆಣಸಿನಕಾಯಿ',
    market: 'Gangavathi APMC',
    marketKannada: 'ಗಂಗಾವತಿ ಎಪಿಎಂಸಿ',
    district: 'Koppal',
    price: '₹12,000',
    unit: 'quintal',
    note: 'Indicative example price',
  ),
  MarketPrice(
    crop: 'Onion',
    cropKannada: 'ಈರುಳ್ಳಿ',
    market: 'Raichur APMC',
    marketKannada: 'ರಾಯಚೂರು ಎಪಿಎಂಸಿ',
    district: 'Raichur',
    price: '₹2,500',
    unit: 'quintal',
    note: 'Indicative example price',
  ),
  MarketPrice(
    crop: 'Potato',
    cropKannada: 'ಆಲೂಗಡ್ಡೆ',
    market: 'Raichur APMC',
    marketKannada: 'ರಾಯಚೂರು ಎಪಿಎಂಸಿ',
    district: 'Raichur',
    price: '₹2,200',
    unit: 'quintal',
    note: 'Indicative example price',
  ),
  MarketPrice(
    crop: 'Tomato',
    cropKannada: 'ಟೊಮ್ಯಾಟೊ',
    market: 'Raichur APMC',
    marketKannada: 'ರಾಯಚೂರು ಎಪಿಎಂಸಿ',
    district: 'Raichur',
    price: '₹2,800',
    unit: 'quintal',
    note: 'Indicative example price',
  ),
];

// ============================================================
// MARKET PAGE
// ============================================================

class MarketPage extends StatefulWidget {
  final bool kannada;

  const MarketPage({
    super.key,
    required this.kannada,
  });

  @override
  State<MarketPage> createState() => _MarketPageState();
}

class _MarketPageState extends State<MarketPage> {
  String selectedMarket = 'All Markets';
  String selectedCrop = 'All Crops';

  List<String> get markets {
    final list = <String>{'All Markets'};
    for (final item in marketPrices) {
      list.add(item.market);
    }
    return list.toList();
  }

  List<String> get crops {
    final list = <String>{'All Crops'};
    for (final item in marketPrices) {
      list.add(item.crop);
    }
    return list.toList();
  }

  List<MarketPrice> get filteredPrices {
    return marketPrices.where((item) {
      final marketMatch =
          selectedMarket == 'All Markets' || item.market == selectedMarket;

      final cropMatch =
          selectedCrop == 'All Crops' || item.crop == selectedCrop;

      return marketMatch && cropMatch;
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          tr(widget.kannada, 'Market Prices', 'ಮಾರುಕಟ್ಟೆ ಬೆಲೆಗಳು'),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            color: Colors.orange.shade50,
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Text(
                tr(
                  widget.kannada,
                  'Prices shown here are indicative/sample values for the project. Connect a live APMC data source later for current prices.',
                  'ಇಲ್ಲಿ ತೋರಿಸಿರುವ ಬೆಲೆಗಳು ಯೋಜನೆಗಾಗಿ ಸೂಚಕ/ಮಾದರಿ ಬೆಲೆಗಳು. ಪ್ರಸ್ತುತ ಬೆಲೆಗಳಿಗಾಗಿ ನಂತರ ಲೈವ್ ಎಪಿಎಂಸಿ ಡೇಟಾ ಮೂಲವನ್ನು ಸಂಪರ್ಕಿಸಬಹುದು.',
                ),
              ),
            ),
          ),

          const SizedBox(height: 12),

          DropdownButtonFormField<String>(
            initialValue: selectedMarket,
            decoration: InputDecoration(
              labelText: tr(widget.kannada, 'Select APMC', 'ಎಪಿಎಂಸಿ ಆಯ್ಕೆಮಾಡಿ'),
              border: const OutlineInputBorder(),
            ),
            items: markets.map((market) {
              return DropdownMenuItem(
                value: market,
                child: Text(
                  market == 'All Markets'
                      ? tr(widget.kannada, 'All Markets', 'ಎಲ್ಲಾ ಮಾರುಕಟ್ಟೆಗಳು')
                      : market,
                ),
              );
            }).toList(),
            onChanged: (value) {
              if (value == null) return;

              setState(() {
                selectedMarket = value;
              });
            },
          ),

          const SizedBox(height: 12),

          DropdownButtonFormField<String>(
            initialValue: selectedCrop,
            decoration: InputDecoration(
              labelText: tr(widget.kannada, 'Select Crop', 'ಬೆಳೆ ಆಯ್ಕೆಮಾಡಿ'),
              border: const OutlineInputBorder(),
            ),
            items: crops.map((crop) {
              return DropdownMenuItem(
                value: crop,
                child: Text(
                  crop == 'All Crops'
                      ? tr(widget.kannada, 'All Crops', 'ಎಲ್ಲಾ ಬೆಳೆಗಳು')
                      : crop,
                ),
              );
            }).toList(),
            onChanged: (value) {
              if (value == null) return;

              setState(() {
                selectedCrop = value;
              });
            },
          ),

          const SizedBox(height: 15),

          Text(
            tr(
              widget.kannada,
              '${filteredPrices.length} market entries',
              '${filteredPrices.length} ಮಾರುಕಟ್ಟೆ ದಾಖಲೆಗಳು',
            ),
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),

          const SizedBox(height: 10),

          ...filteredPrices.map(
            (item) {
              return Card(
                child: Padding(
                  padding: const EdgeInsets.all(15),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        widget.kannada
                            ? item.cropKannada
                            : item.crop,
                        style: const TextStyle(
                          fontSize: 19,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 7),
                      Row(
                        children: [
                          const Icon(Icons.location_on, size: 18),
                          const SizedBox(width: 5),
                          Expanded(
                            child: Text(
                              widget.kannada
                                  ? item.marketKannada
                                  : item.market,
                            ),
                          ),
                        ],
                      ),
                      Text(
                        '${tr(widget.kannada, 'District', 'ಜಿಲ್ಲೆ')}: ${item.district}',
                      ),
                      const SizedBox(height: 8),
                      Text(
                        item.price,
                        style: const TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                          color: Colors.green,
                        ),
                      ),
                      Text(
                        'per ${item.unit}',
                      ),
                      const SizedBox(height: 5),
                      Text(
                        item.note,
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.grey.shade700,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}

// ============================================================
// CROP DATA
// ============================================================

class CropInfo {
  final String name;
  final String kannadaName;
  final String season;
  final String soil;
  final String sowing;
  final String water;
  final String fertilizer;
  final String diseases;
  final String harvest;
  final String tips;

  const CropInfo({
    required this.name,
    required this.kannadaName,
    required this.season,
    required this.soil,
    required this.sowing,
    required this.water,
    required this.fertilizer,
    required this.diseases,
    required this.harvest,
    required this.tips,
  });
}

const List<CropInfo> cropsInfo = [
  CropInfo(
    name: 'Rice / Paddy',
    kannadaName: 'ಭತ್ತ',
    season: 'Rainy / Irrigated',
    soil: 'Clay loam and fertile soils',
    sowing: 'Use healthy seed and suitable local variety.',
    water: 'Needs regular water, especially during active growth.',
    fertilizer: 'Use soil-test-based nitrogen, phosphorus and potassium.',
    diseases: 'Blast, bacterial leaf blight and sheath blight.',
    harvest: 'Harvest when grains are mature and moisture is suitable.',
    tips: 'Keep weeds controlled and monitor water carefully.',
  ),
  CropInfo(
    name: 'Jowar / Sorghum',
    kannadaName: 'ಜೋಳ',
    season: 'Rainy / Winter',
    soil: 'Well-drained black or loamy soil',
    sowing: 'Use quality seed at recommended spacing.',
    water: 'Moderate water requirement.',
    fertilizer: 'Apply balanced fertilizer according to soil condition.',
    diseases: 'Downy mildew, grain mold and shoot fly.',
    harvest: 'Harvest after panicles and grains mature.',
    tips: 'Good crop for food grain and fodder.',
  ),
  CropInfo(
    name: 'Maize',
    kannadaName: 'ಮೆಕ್ಕೆಜೋಳ',
    season: 'Rainy / Irrigated',
    soil: 'Well-drained fertile loam',
    sowing: 'Use quality hybrid or suitable variety.',
    water: 'Avoid both drought and waterlogging.',
    fertilizer: 'Nitrogen is important during vegetative growth.',
    diseases: 'Leaf blight, stem rot and downy mildew.',
    harvest: 'Harvest when cobs and grains mature.',
    tips: 'Control weeds early for better growth.',
  ),
  CropInfo(
    name: 'Ragi',
    kannadaName: 'ರಾಗಿ',
    season: 'Rainy / Winter',
    soil: 'Red loam and well-drained soil',
    sowing: 'Use healthy seed and proper spacing.',
    water: 'Moderate water requirement.',
    fertilizer: 'Apply nutrients based on soil test.',
    diseases: 'Blast and finger millet diseases.',
    harvest: 'Harvest when fingers become mature.',
    tips: 'Suitable for dryland farming.',
  ),
  CropInfo(
    name: 'Groundnut',
    kannadaName: 'ಕಡಲೆಕಾಯಿ',
    season: 'Rainy / Summer',
    soil: 'Sandy loam and well-drained soil',
    sowing: 'Use good-quality treated seed.',
    water: 'Avoid waterlogging during pod development.',
    fertilizer: 'Gypsum and balanced nutrients may be required.',
    diseases: 'Tikka leaf spot, rust and collar rot.',
    harvest: 'Harvest when most pods are mature.',
    tips: 'Good drainage is very important.',
  ),
  CropInfo(
    name: 'Tur / Red Gram',
    kannadaName: 'ತೊಗರಿ',
    season: 'Rainy',
    soil: 'Deep black and well-drained soil',
    sowing: 'Use suitable variety and correct spacing.',
    water: 'Generally drought tolerant but benefits from timely moisture.',
    fertilizer: 'Use phosphorus and other nutrients according to soil test.',
    diseases: 'Wilt and sterility mosaic disease.',
    harvest: 'Harvest when pods turn brown and mature.',
    tips: 'Monitor plants regularly for pod pests.',
  ),
  CropInfo(
    name: 'Bengal Gram / Chickpea',
    kannadaName: 'ಕಡಲೆ',
    season: 'Winter',
    soil: 'Black soil and well-drained loam',
    sowing: 'Use quality seed and proper seed treatment.',
    water: 'Requires limited but timely irrigation.',
    fertilizer: 'Phosphorus is important for root development.',
    diseases: 'Wilt, root rot and blight.',
    harvest: 'Harvest when plants dry and pods mature.',
    tips: 'Avoid excess irrigation.',
  ),
  CropInfo(
    name: 'Green Gram',
    kannadaName: 'ಹೆಸರುಕಾಳು',
    season: 'Rainy / Summer',
    soil: 'Light to medium well-drained soil',
    sowing: 'Use good-quality seed.',
    water: 'Avoid waterlogging.',
    fertilizer: 'Use balanced nutrients based on soil test.',
    diseases: 'Yellow mosaic and powdery mildew.',
    harvest: 'Pick mature pods in stages.',
    tips: 'Regular pest monitoring is useful.',
  ),
  CropInfo(
    name: 'Black Gram',
    kannadaName: 'ಉದ್ದಿನಕಾಳು',
    season: 'Rainy / Summer',
    soil: 'Loamy and well-drained soil',
    sowing: 'Use healthy seed.',
    water: 'Moderate water requirement.',
    fertilizer: 'Use balanced fertilizer.',
    diseases: 'Yellow mosaic, powdery mildew and leaf spots.',
    harvest: 'Harvest mature pods before excessive shattering.',
    tips: 'Control weeds during early crop growth.',
  ),
  CropInfo(
    name: 'Cotton',
    kannadaName: 'ಹತ್ತಿ',
    season: 'Rainy',
    soil: 'Deep black soil',
    sowing: 'Use approved variety suitable for the region.',
    water: 'Requires moisture during important growth stages.',
    fertilizer: 'Balanced nutrients are essential.',
    diseases: 'Wilt, boll rot and leaf spots.',
    harvest: 'Pick fully opened cotton bolls.',
    tips: 'Monitor bollworms and sucking pests.',
  ),
  CropInfo(
    name: 'Sunflower',
    kannadaName: 'ಸೂರ್ಯಕಾಂತಿ',
    season: 'Winter / Summer',
    soil: 'Well-drained loamy soil',
    sowing: 'Use healthy seed and suitable spacing.',
    water: 'Critical irrigation is important at flowering.',
    fertilizer: 'Balanced fertilizer based on soil test.',
    diseases: 'Downy mildew and Alternaria leaf spot.',
    harvest: 'Harvest when back of head changes colour and seeds mature.',
    tips: 'Protect crop from bird damage near maturity.',
  ),
  CropInfo(
    name: 'Sugarcane',
    kannadaName: 'ಕಬ್ಬು',
    season: 'Year-round irrigated',
    soil: 'Deep fertile loam or black soil',
    sowing: 'Use healthy disease-free setts.',
    water: 'High water requirement.',
    fertilizer: 'Requires balanced major and micronutrients.',
    diseases: 'Red rot, smut and wilt.',
    harvest: 'Harvest according to maturity and factory schedule.',
    tips: 'Good irrigation and weed control are important.',
  ),
  CropInfo(
    name: 'Chilli',
    kannadaName: 'ಮೆಣಸಿನಕಾಯಿ',
    season: 'Rainy / Winter',
    soil: 'Well-drained fertile soil',
    sowing: 'Use healthy nursery seedlings.',
    water: 'Regular but controlled irrigation.',
    fertilizer: 'Apply nutrients according to soil test.',
    diseases: 'Leaf curl, damping off and fruit rot.',
    harvest: 'Harvest according to green or dry chilli requirement.',
    tips: 'Monitor thrips, mites and viral symptoms.',
  ),
  CropInfo(
    name: 'Onion',
    kannadaName: 'ಈರುಳ್ಳಿ',
    season: 'Winter / Summer',
    soil: 'Loose well-drained soil',
    sowing: 'Use healthy seedlings or suitable seed.',
    water: 'Regular light irrigation.',
    fertilizer: 'Balanced nutrients support bulb formation.',
    diseases: 'Purple blotch and basal rot.',
    harvest: 'Harvest after tops fall and bulbs mature.',
    tips: 'Avoid excess water near harvest.',
  ),
  CropInfo(
    name: 'Potato',
    kannadaName: 'ಆಲೂಗಡ್ಡೆ',
    season: 'Winter',
    soil: 'Loose sandy loam',
    sowing: 'Use healthy certified seed tubers.',
    water: 'Regular moisture without waterlogging.',
    fertilizer: 'Needs balanced nutrients.',
    diseases: 'Late blight and bacterial wilt.',
    harvest: 'Harvest after foliage dries and tubers mature.',
    tips: 'Proper earthing up supports tuber development.',
  ),
  CropInfo(
    name: 'Tomato',
    kannadaName: 'ಟೊಮ್ಯಾಟೊ',
    season: 'Multiple seasons',
    soil: 'Well-drained fertile loam',
    sowing: 'Use healthy nursery seedlings.',
    water: 'Regular irrigation is important.',
    fertilizer: 'Balanced nutrients, especially during fruiting.',
    diseases: 'Early blight, bacterial wilt and viral diseases.',
    harvest: 'Harvest according to market and maturity stage.',
    tips: 'Use staking where required and monitor pests.',
  ),
  CropInfo(
    name: 'Wheat',
    kannadaName: 'ಗೋಧಿ',
    season: 'Winter',
    soil: 'Fertile well-drained loam',
    sowing: 'Use suitable certified seed.',
    water: 'Timely irrigation at critical stages.',
    fertilizer: 'Nitrogen and phosphorus are important.',
    diseases: 'Rust and powdery mildew.',
    harvest: 'Harvest when grains are mature and crop dries.',
    tips: 'Timely sowing improves yield.',
  ),
];

// ============================================================
// CROP PAGE
// ============================================================

class CropPage extends StatefulWidget {
  final bool kannada;

  const CropPage({
    super.key,
    required this.kannada,
  });

  @override
  State<CropPage> createState() => _CropPageState();
}

class _CropPageState extends State<CropPage> {
  String search = '';

  List<CropInfo> get filtered {
    final query = search.trim().toLowerCase();

    if (query.isEmpty) {
      return cropsInfo;
    }

    return cropsInfo.where((crop) {
      return crop.name.toLowerCase().contains(query) ||
          crop.kannadaName.contains(search);
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          tr(widget.kannada, 'Crop Information', 'ಬೆಳೆ ಮಾಹಿತಿ'),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          TextField(
            decoration: InputDecoration(
              prefixIcon: const Icon(Icons.search),
              hintText: tr(
                widget.kannada,
                'Search crop',
                'ಬೆಳೆ ಹುಡುಕಿ',
              ),
              border: const OutlineInputBorder(),
            ),
            onChanged: (value) {
              setState(() {
                search = value;
              });
            },
          ),

          const SizedBox(height: 15),

          Text(
            tr(
              widget.kannada,
              '${filtered.length} crops available',
              '${filtered.length} ಬೆಳೆಗಳು ಲಭ್ಯವಿವೆ',
            ),
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),

          const SizedBox(height: 10),

          ...filtered.map(
            (crop) {
              return Card(
                child: ExpansionTile(
                  leading: const Icon(
                    Icons.eco,
                    color: Colors.green,
                  ),
                  title: Text(
                    widget.kannada
                        ? crop.kannadaName
                        : crop.name,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  subtitle: Text(
                    crop.season,
                  ),
                  childrenPadding: const EdgeInsets.fromLTRB(
                    16,
                    0,
                    16,
                    16,
                  ),
                  children: [
                    _infoRow(
                      tr(widget.kannada, 'Season', 'ಋತು'),
                      crop.season,
                    ),
                    _infoRow(
                      tr(widget.kannada, 'Soil', 'ಮಣ್ಣು'),
                      crop.soil,
                    ),
                    _infoRow(
                      tr(widget.kannada, 'Sowing', 'ಬಿತ್ತನೆ'),
                      crop.sowing,
                    ),
                    _infoRow(
                      tr(widget.kannada, 'Water', 'ನೀರು'),
                      crop.water,
                    ),
                    _infoRow(
                      tr(widget.kannada, 'Fertilizer', 'ಗೊಬ್ಬರ'),
                      crop.fertilizer,
                    ),
                    _infoRow(
                      tr(widget.kannada, 'Diseases', 'ರೋಗಗಳು'),
                      crop.diseases,
                    ),
                    _infoRow(
                      tr(widget.kannada, 'Harvest', 'ಕೊಯ್ಲು'),
                      crop.harvest,
                    ),
                    _infoRow(
                      tr(widget.kannada, 'Tips', 'ಸಲಹೆಗಳು'),
                      crop.tips,
                    ),
                  ],
                ),
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _infoRow(String title, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Align(
        alignment: Alignment.centerLeft,
        child: RichText(
          text: TextSpan(
            style: const TextStyle(
              color: Colors.black87,
              fontSize: 14,
            ),
            children: [
              TextSpan(
                text: '$title: ',
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                ),
              ),
              TextSpan(text: value),
            ],
          ),
        ),
      ),
    );
  }
}

// ============================================================
// DISEASE PAGE
// ============================================================

class DiseasePage extends StatefulWidget {
  final bool kannada;

  const DiseasePage({
    super.key,
    required this.kannada,
  });

  @override
  State<DiseasePage> createState() => _DiseasePageState();
}

class _DiseasePageState extends State<DiseasePage> {
  final ImagePicker picker = ImagePicker();

  Uint8List? imageBytes;
  String result = '';

  Future<void> selectImage(ImageSource source) async {
    try {
      final image = await picker.pickImage(
        source: source,
        imageQuality: 80,
      );

      if (image == null) return;

      final bytes = await image.readAsBytes();

      setState(() {
        imageBytes = bytes;
        result = tr(
          widget.kannada,
          'Photo selected. AI disease detection model can be connected here.',
          'ಫೋಟೋ ಆಯ್ಕೆ ಮಾಡಲಾಗಿದೆ. ಇಲ್ಲಿ AI ಬೆಳೆ ರೋಗ ಪತ್ತೆ ಮಾದರಿಯನ್ನು ಸಂಪರ್ಕಿಸಬಹುದು.',
        );
      });
    } catch (e) {
      setState(() {
        result = tr(
          widget.kannada,
          'Unable to select image.',
          'ಚಿತ್ರವನ್ನು ಆಯ್ಕೆ ಮಾಡಲು ಸಾಧ್ಯವಾಗಲಿಲ್ಲ.',
        );
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          tr(
            widget.kannada,
            'Crop Disease Check',
            'ಬೆಳೆ ರೋಗ ಪರಿಶೀಲನೆ',
          ),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(18),
              child: Column(
                children: [
                  const Icon(
                    Icons.local_florist,
                    size: 65,
                    color: Colors.green,
                  ),
                  const SizedBox(height: 10),
                  Text(
                    tr(
                      widget.kannada,
                      'Take or select a crop photo',
                      'ಬೆಳೆಯ ಫೋಟೋ ತೆಗೆದುಕೊಳ್ಳಿ ಅಥವಾ ಆಯ್ಕೆಮಾಡಿ',
                    ),
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 19,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 15),

          Row(
            children: [
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: () {
                    selectImage(ImageSource.camera);
                  },
                  icon: const Icon(Icons.camera_alt),
                  label: Text(
                    tr(widget.kannada, 'Camera', 'ಕ್ಯಾಮೆರಾ'),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () {
                    selectImage(ImageSource.gallery);
                  },
                  icon: const Icon(Icons.photo),
                  label: Text(
                    tr(widget.kannada, 'Gallery', 'ಗ್ಯಾಲರಿ'),
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 15),

          if (imageBytes != null)
            Card(
              child: Padding(
                padding: const EdgeInsets.all(10),
                child: Image.memory(
                  imageBytes!,
                  height: 280,
                  fit: BoxFit.contain,
                ),
              ),
            ),

          if (result.isNotEmpty)
            Card(
              color: Colors.green.shade50,
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Text(result),
              ),
            ),

          const SizedBox(height: 10),

          Card(
            color: Colors.orange.shade50,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Text(
                tr(
                  widget.kannada,
                  'Important: photo selection is working, but actual AI disease classification requires a trained TensorFlow Lite model. This version does not falsely claim a disease diagnosis.',
                  'ಮುಖ್ಯ: ಫೋಟೋ ಆಯ್ಕೆ ಕಾರ್ಯನಿರ್ವಹಿಸುತ್ತದೆ. ಆದರೆ ನಿಜವಾದ AI ರೋಗ ಪತ್ತೆಗೆ ತರಬೇತಿ ಪಡೆದ TensorFlow Lite ಮಾದರಿ ಅಗತ್ಯವಿದೆ. ಈ ಆವೃತ್ತಿ ತಪ್ಪು ರೋಗದ ಫಲಿತಾಂಶವನ್ನು ನೀಡುವುದಿಲ್ಲ.',
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ============================================================
// PEST AND ANIMAL PAGE
// ============================================================

class PestAnimalPage extends StatelessWidget {
  final bool kannada;

  const PestAnimalPage({
    super.key,
    required this.kannada,
  });

  @override
  Widget build(BuildContext context) {
    final alerts = [
      (
        'Mosquitoes / Insects',
        'ಸೊಳ್ಳೆ / ಕೀಟಗಳು',
        Icons.bug_report,
        'Check crops after rain and during humid conditions.',
        'ಮಳೆಯ ನಂತರ ಮತ್ತು ತೇವಾಂಶ ಹೆಚ್ಚಿರುವ ಸಮಯದಲ್ಲಿ ಬೆಳೆಗಳನ್ನು ಪರಿಶೀಲಿಸಿ.'
      ),
      (
        'Locust / Grasshopper',
        'ಮಿಡತೆ',
        Icons.pest_control,
        'Inspect leaves and report unusual large groups.',
        'ಎಲೆಗಳನ್ನು ಪರಿಶೀಲಿಸಿ ಮತ್ತು ಹೆಚ್ಚಿನ ಸಂಖ್ಯೆಯಲ್ಲಿ ಕಂಡುಬಂದರೆ ಗಮನಿಸಿ.'
      ),
      (
        'Wild Boar',
        'ಕಾಡುಹಂದಿ',
        Icons.pets,
        'Check field boundaries, especially at night.',
        'ವಿಶೇಷವಾಗಿ ರಾತ್ರಿ ಜಮೀನಿನ ಗಡಿಯನ್ನು ಪರಿಶೀಲಿಸಿ.'
      ),
      (
        'Cattle / Animals',
        'ಜಾನುವಾರು / ಪ್ರಾಣಿಗಳು',
        Icons.pets,
        'Keep crop boundaries protected where needed.',
        'ಅಗತ್ಯವಿದ್ದಲ್ಲಿ ಜಮೀನಿನ ಗಡಿಯನ್ನು ರಕ್ಷಿಸಿ.'
      ),
      (
        'Rodents',
        'ಇಲಿ',
        Icons.pest_control,
        'Check holes, crop damage and stored grain.',
        'ಬಿಲಗಳು, ಬೆಳೆ ಹಾನಿ ಮತ್ತು ಸಂಗ್ರಹಿಸಿದ ಧಾನ್ಯವನ್ನು ಪರಿಶೀಲಿಸಿ.'
      ),
    ];

    return Scaffold(
      appBar: AppBar(
        title: Text(
          tr(
            kannada,
            'Pest & Animal Alerts',
            'ಕೀಟ ಮತ್ತು ಪ್ರಾಣಿ ಎಚ್ಚರಿಕೆ',
          ),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            color: Colors.green.shade50,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Text(
                tr(
                  kannada,
                  'Useful field-safety information for farmers, especially during night visits.',
                  'ರೈತರಿಗೆ, ವಿಶೇಷವಾಗಿ ರಾತ್ರಿ ಜಮೀನಿಗೆ ಹೋಗುವಾಗ ಉಪಯುಕ್ತ ಮಾಹಿತಿ.',
                ),
              ),
            ),
          ),
          const SizedBox(height: 12),
          ...alerts.map(
            (item) {
              return Card(
                child: ListTile(
                  leading: CircleAvatar(
                    child: Icon(item.$3),
                  ),
                  title: Text(
                    kannada ? item.$2 : item.$1,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  subtitle: Padding(
                    padding: const EdgeInsets.only(top: 6),
                    child: Text(
                      kannada ? item.$5 : item.$4,
                    ),
                  ),
                ),
              );
            },
          ),
          const SizedBox(height: 10),
          Card(
            color: Colors.orange.shade50,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Text(
                tr(
                  kannada,
                  'Automatic live animal detection requires a suitable camera/sensor or external alert data source. This screen currently provides the agriculture alert information layer.',
                  'ಸ್ವಯಂಚಾಲಿತ ನೇರ ಪ್ರಾಣಿ ಪತ್ತೆಗೆ ಸೂಕ್ತ ಕ್ಯಾಮೆರಾ/ಸೆನ್ಸರ್ ಅಥವಾ ಬಾಹ್ಯ ಎಚ್ಚರಿಕೆ ಡೇಟಾ ಮೂಲ ಅಗತ್ಯವಿದೆ. ಈ ಪರದೆ ಪ್ರಸ್ತುತ ಕೃಷಿ ಎಚ್ಚರಿಕೆ ಮಾಹಿತಿಯನ್ನು ಒದಗಿಸುತ್ತದೆ.',
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ============================================================
// NOTIFICATION PAGE
// ============================================================

class NotificationPage extends StatelessWidget {
  final bool kannada;

  const NotificationPage({
    super.key,
    required this.kannada,
  });

  Future<void> sendTestNotification() async {
    await showFarmNotification(
      id: 500,
      title: tr(
        kannada,
        'Smart Agriculture',
        'ಸ್ಮಾರ್ಟ್ ಕೃಷಿ',
      ),
      body: tr(
        kannada,
        'Test notification is working.',
        'ಪರೀಕ್ಷಾ ಅಧಿಸೂಚನೆ ಕಾರ್ಯನಿರ್ವಹಿಸುತ್ತಿದೆ.',
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          tr(kannada, 'Notifications', 'ಅಧಿಸೂಚನೆಗಳು'),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                children: [
                  const Icon(
                    Icons.notifications_active,
                    size: 65,
                    color: Colors.green,
                  ),
                  const SizedBox(height: 12),
                  Text(
                    tr(
                      kannada,
                      'Agriculture Alerts',
                      'ಕೃಷಿ ಎಚ್ಚರಿಕೆಗಳು',
                    ),
                    style: const TextStyle(
                      fontSize: 21,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    tr(
                      kannada,
                      'Rain alerts and important farmer notifications can appear here.',
                      'ಮಳೆ ಎಚ್ಚರಿಕೆಗಳು ಮತ್ತು ರೈತರಿಗೆ ಅಗತ್ಯವಾದ ಅಧಿಸೂಚನೆಗಳು ಇಲ್ಲಿ ಕಾಣಿಸಬಹುದು.',
                    ),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 15),

          ElevatedButton.icon(
            onPressed: kIsWeb ? null : sendTestNotification,
            icon: const Icon(Icons.send),
            label: Text(
              tr(
                kannada,
                'Test Notification',
                'ಪರೀಕ್ಷಾ ಅಧಿಸೂಚನೆ',
              ),
            ),
          ),

          if (kIsWeb)
            Padding(
              padding: const EdgeInsets.only(top: 15),
              child: Text(
                tr(
                  kannada,
                  'Browser notifications are disabled in this web version. Test notifications work on supported mobile platforms.',
                  'ಈ ವೆಬ್ ಆವೃತ್ತಿಯಲ್ಲಿ ಬ್ರೌಸರ್ ಅಧಿಸೂಚನೆಗಳನ್ನು ನಿಷ್ಕ್ರಿಯಗೊಳಿಸಲಾಗಿದೆ. ಬೆಂಬಲಿತ ಮೊಬೈಲ್ ಪ್ಲಾಟ್‌ಫಾರ್ಮ್‌ಗಳಲ್ಲಿ ಪರೀಕ್ಷಾ ಅಧಿಸೂಚನೆಗಳು ಕಾರ್ಯನಿರ್ವಹಿಸುತ್ತವೆ.',
                ),
                textAlign: TextAlign.center,
              ),
            ),
        ],
      ),
    );
  }
}