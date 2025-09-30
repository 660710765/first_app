import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

void main() {
  runApp(const MaterialApp(
    home: AirQualityScreen(),
    debugShowCheckedModeBanner: false,
  ));
}

class AirQualityScreen extends StatefulWidget {
  const AirQualityScreen({super.key});

  @override
  State<AirQualityScreen> createState() => _AirQualityScreenState();
}

class _AirQualityScreenState extends State<AirQualityScreen> {
  int? aqi;
  String? city;
  double? temp;
  double? humidity;
  double? pressure;
  bool isLoading = true;
  String? errorMessage;

  final String token = "d44fa55ef0fbd79599148b8dda620972066e6de7";
  
  // Dropdown สำหรับเลือกเมือง
  String selectedCity = "bangkok";
  final List<Map<String, String>> cities = [
    {"name": "กรุงเทพฯ", "value": "bangkok"},
    {"name": "เชียงใหม่", "value": "chiang-mai"},
    {"name": "ภูเก็ต", "value": "phuket"},
    {"name": "ขอนแก่น", "value": "khon-kaen"},
  ];

  // ฟังก์ชันหาสีตาม AQI
  Color getAQIColor(int? aqiValue) {
    if (aqiValue == null) return Colors.grey;
    if (aqiValue <= 50) return Colors.green;
    if (aqiValue <= 100) return Colors.yellow.shade700;
    if (aqiValue <= 150) return Colors.orange;
    if (aqiValue <= 200) return Colors.red;
    if (aqiValue <= 300) return Colors.purple;
    return Colors.brown.shade900;
  }

  // ฟังก์ชันหาข้อความสถานะ
  String getAQIStatus(int? aqiValue) {
    if (aqiValue == null) return "Unknown";
    if (aqiValue <= 50) return "ดีมาก";
    if (aqiValue <= 100) return "ปานกลาง";
    if (aqiValue <= 150) return "ไม่ดีสำหรับกลุ่มเสี่ยง";
    if (aqiValue <= 200) return "ไม่ดี";
    if (aqiValue <= 300) return "แย่มาก";
    return "อันตราย";
  }

  // ฟังก์ชันหา icon ตาม AQI
  IconData getAQIIcon(int? aqiValue) {
    if (aqiValue == null) return Icons.help_outline;
    if (aqiValue <= 50) return Icons.sentiment_very_satisfied;
    if (aqiValue <= 100) return Icons.sentiment_satisfied;
    if (aqiValue <= 150) return Icons.sentiment_neutral;
    if (aqiValue <= 200) return Icons.sentiment_dissatisfied;
    return Icons.sentiment_very_dissatisfied;
  }

  Future<void> fetchData() async {
    setState(() {
      isLoading = true;
      errorMessage = null;
    });

    try {
      final url = "https://api.waqi.info/feed/$selectedCity/?token=$token";
      final response = await http.get(Uri.parse(url));

      if (response.statusCode == 200) {
        final data = json.decode(response.body);

        if (data["status"] == "ok") {
          setState(() {
            aqi = data["data"]["aqi"];
            city = data["data"]["city"]["name"];
            temp = data["data"]["iaqi"]["t"]?["v"]?.toDouble();
            humidity = data["data"]["iaqi"]["h"]?["v"]?.toDouble();
            pressure = data["data"]["iaqi"]["p"]?["v"]?.toDouble();
            isLoading = false;
          });
        } else {
          setState(() {
            errorMessage = "ไม่สามารถดึงข้อมูลได้";
            isLoading = false;
          });
        }
      } else {
        setState(() {
          errorMessage = "เกิดข้อผิดพลาด: ${response.statusCode}";
          isLoading = false;
        });
      }
    } catch (e) {
      setState(() {
        errorMessage = "ไม่สามารถเชื่อมต่อได้";
        isLoading = false;
      });
    }
  }

  @override
  void initState() {
    super.initState();
    fetchData();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Color(0xFF0D47A1), // น้ำเงินเข้ม
              Color(0xFF2196F3), // ฟ้า
              Colors.white,
            ],
          ),
        ),
        child: SafeArea(
          child: RefreshIndicator(
            onRefresh: fetchData,
            child: SingleChildScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              child: Padding(
                padding: const EdgeInsets.all(20.0),
                child: Column(
                  children: [
                    const SizedBox(height: 20),
                    // Header
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              "คุณภาพอากาศ",
                              style: TextStyle(
                                fontSize: 32,
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              city ?? "กำลังโหลด...",
                              style: TextStyle(
                                fontSize: 18,
                                color: Colors.white.withOpacity(0.9),
                              ),
                            ),
                          ],
                        ),
                        IconButton(
                          onPressed: fetchData,
                          icon: Icon(
                            Icons.refresh,
                            size: 32,
                            color: Colors.white,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 30),

                    // Dropdown เลือกเมือง
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(15),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.1),
                            blurRadius: 10,
                            offset: const Offset(0, 5),
                          ),
                        ],
                      ),
                      child: DropdownButtonFormField<String>(
                        value: selectedCity,
                        decoration: InputDecoration(
                          labelText: "เลือกเมือง",
                          labelStyle: TextStyle(color: Color(0xFF0D47A1)),
                          border: InputBorder.none,
                          icon: Icon(Icons.location_city, color: Color(0xFF2196F3)),
                        ),
                        dropdownColor: Colors.white,
                        items: cities.map((city) {
                          return DropdownMenuItem<String>(
                            value: city["value"],
                            child: Text(
                              city["name"]!,
                              style: TextStyle(
                                fontSize: 16,
                                color: Color(0xFF0D47A1),
                              ),
                            ),
                          );
                        }).toList(),
                        onChanged: (value) {
                          setState(() {
                            selectedCity = value!;
                          });
                          fetchData();
                        },
                      ),
                    ),
                    const SizedBox(height: 40),

                    // Main AQI Card
                    if (isLoading)
                      const Center(
                        child: CircularProgressIndicator(color: Colors.white),
                      )
                    else if (errorMessage != null)
                      Container(
                        padding: const EdgeInsets.all(20),
                        decoration: BoxDecoration(
                          color: Colors.red.shade50,
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Column(
                          children: [
                            Icon(
                              Icons.error_outline,
                              size: 60,
                              color: Colors.red.shade400,
                            ),
                            const SizedBox(height: 16),
                            Text(
                              errorMessage!,
                              style: TextStyle(
                                fontSize: 18,
                                color: Colors.red.shade700,
                              ),
                            ),
                          ],
                        ),
                      )
                    else
                      Column(
                        children: [
                          // AQI Main Display
                          Container(
                            width: double.infinity,
                            padding: const EdgeInsets.all(32),
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                colors: [
                                  getAQIColor(aqi),
                                  getAQIColor(aqi).withOpacity(0.7),
                                ],
                              ),
                              borderRadius: BorderRadius.circular(30),
                              boxShadow: [
                                BoxShadow(
                                  color: getAQIColor(aqi).withOpacity(0.3),
                                  blurRadius: 20,
                                  offset: const Offset(0, 10),
                                ),
                              ],
                            ),
                            child: Column(
                              children: [
                                Icon(
                                  getAQIIcon(aqi),
                                  size: 80,
                                  color: Colors.white,
                                ),
                                const SizedBox(height: 20),
                                Text(
                                  "$aqi",
                                  style: const TextStyle(
                                    fontSize: 80,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.white,
                                  ),
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  "AQI",
                                  style: TextStyle(
                                    fontSize: 20,
                                    color: Colors.white.withOpacity(0.9),
                                    letterSpacing: 2,
                                  ),
                                ),
                                const SizedBox(height: 12),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 20,
                                    vertical: 8,
                                  ),
                                  decoration: BoxDecoration(
                                    color: Colors.white.withOpacity(0.3),
                                    borderRadius: BorderRadius.circular(20),
                                  ),
                                  child: Text(
                                    getAQIStatus(aqi),
                                    style: const TextStyle(
                                      fontSize: 18,
                                      fontWeight: FontWeight.bold,
                                      color: Colors.white,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 30),

                          // Weather Info Cards
                          Row(
                            children: [
                              Expanded(
                                child: _buildInfoCard(
                                  icon: Icons.thermostat,
                                  label: "อุณหภูมิ",
                                  value: temp != null ? "${temp!.toStringAsFixed(1)}°C" : "-",
                                  color: Colors.orange,
                                ),
                              ),
                              const SizedBox(width: 16),
                              Expanded(
                                child: _buildInfoCard(
                                  icon: Icons.water_drop,
                                  label: "ความชื้น",
                                  value: humidity != null ? "${humidity!.toStringAsFixed(0)}%" : "-",
                                  color: Color(0xFF2196F3),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 16),
                          
                          if (pressure != null)
                            _buildInfoCard(
                              icon: Icons.speed,
                              label: "ความกดอากาศ",
                              value: "${pressure!.toStringAsFixed(0)} hPa",
                              color: Color(0xFF9575CD),
                            ),

                          const SizedBox(height: 30),

                          // AQI Scale Guide
                          Container(
                            padding: const EdgeInsets.all(20),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(20),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.grey.withOpacity(0.1),
                                  blurRadius: 10,
                                  offset: const Offset(0, 5),
                                ),
                              ],
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  "มาตรฐาน AQI",
                                  style: TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.bold,
                                    color: Color(0xFF0D47A1),
                                  ),
                                ),
                                const SizedBox(height: 16),
                                _buildAQILegend("0-50", "ดีมาก", Colors.green),
                                _buildAQILegend("51-100", "ปานกลาง", Colors.yellow.shade700),
                                _buildAQILegend("101-150", "ไม่ดีสำหรับกลุ่มเสี่ยง", Colors.orange),
                                _buildAQILegend("151-200", "ไม่ดี", Colors.red),
                                _buildAQILegend("201-300", "แย่มาก", Colors.purple),
                                _buildAQILegend("301+", "อันตราย", Colors.brown.shade900),
                              ],
                            ),
                          ),
                        ],
                      ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildInfoCard({
    required IconData icon,
    required String label,
    required String value,
    required Color color,
  }) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.1),
            blurRadius: 10,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        children: [
          Icon(icon, size: 40, color: color),
          const SizedBox(height: 12),
          Text(
            label,
            style: TextStyle(
              fontSize: 14,
              color: Colors.grey.shade600,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            value,
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: Color(0xFF0D47A1),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAQILegend(String range, String status, Color color) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 24,
            decoration: BoxDecoration(
              color: color,
              borderRadius: BorderRadius.circular(6),
            ),
          ),
          const SizedBox(width: 12),
          Text(
            range,
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.bold,
              color: Color(0xFF0D47A1),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              status,
              style: TextStyle(
                fontSize: 14,
                color: Colors.grey.shade600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}