import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

class Flight {
  final String airline;
  final String departureTime;
  final String arrivalTime;
  final String price;
  final String flightNumber;
  final String duration;

  Flight({
    required this.airline,
    required this.departureTime,
    required this.arrivalTime,
    required this.price,
    required this.flightNumber,
    required this.duration,
  });

  factory Flight.fromJson(Map<String, dynamic> json) {
    return Flight(
      airline: json['airline'] ?? 'Unknown Airline',
      departureTime: json['departure_time'] ?? '00:00',
      arrivalTime: json['arrival_time'] ?? '00:00',
      price: json['price']?.toString() ?? '0',
      flightNumber: json['flight_number'] ?? 'N/A',
      duration: json['duration'] ?? 'N/A',
    );
  }
}

class SearchResultController extends GetxController {
  final isLoading = true.obs;
  final flights = <Flight>[].obs;
  final errorMessage = ''.obs;

  late String kotaAsal;
  late String kotaTujuan;
  late DateTime tanggalPergi;
  DateTime? tanggalPulang;
  late int jumlahPenumpang;

  @override
  void onInit() {
    super.onInit();
    final args = Get.arguments as Map<String, dynamic>;
    kotaAsal = args['kotaAsal'];
    kotaTujuan = args['kotaTujuan'];
    tanggalPergi = args['tanggalPergi'];
    tanggalPulang = args['tanggalPulang'];
    jumlahPenumpang = args['jumlahPenumpang'];

    fetchFlights();
  }

  Future<void> fetchFlights() async {
    try {
      isLoading.value = true;
      errorMessage.value = '';

      // Format tanggal untuk API
      String formattedDate =
          '${tanggalPergi.year}-${tanggalPergi.month.toString().padLeft(2, '0')}-${tanggalPergi.day.toString().padLeft(2, '0')}';

      // URL API (ganti dengan endpoint yang sesuai)
      final url = Uri.parse(
        'https://api.flightapi.io/multitrip/65eb6ytue784475dccfa32?'
        'arp1=${kotaAsal.toUpperCase()}&'
        'arp2=${kotaTujuan.toUpperCase()}&'
        'date1=$formattedDate&'
        'adults=$jumlahPenumpang&'
        'infants=0&'
        'children=0&'
        'cabinclass=Economy&'
        'currency=USD',
      );

      final response = await http.get(url);

      if (response.statusCode == 200) {
        final data = json.decode(response.body);

        // Parse response sesuai struktur API
        if (data['flights'] != null && data['flights'] is List) {
          flights.value = (data['flights'] as List)
              .map((flight) => Flight.fromJson(flight))
              .toList();
        } else {
          // Jika API tidak mengembalikan data, gunakan data dummy
          _loadDummyData();
        }
      } else {
        // Jika API error, gunakan data dummy
        _loadDummyData();
      }
    } catch (e) {
      // Jika terjadi error, gunakan data dummy
      _loadDummyData();
    } finally {
      isLoading.value = false;
    }
  }

  void _loadDummyData() {
    // Data dummy untuk testing
    flights.value = [
      Flight(
        airline: 'Garuda Indonesia',
        departureTime: '08:00',
        arrivalTime: '10:30',
        price: '1250000',
        flightNumber: 'GA-123',
        duration: '2h 30m',
      ),
      Flight(
        airline: 'Lion Air',
        departureTime: '10:15',
        arrivalTime: '12:45',
        price: '950000',
        flightNumber: 'JT-456',
        duration: '2h 30m',
      ),
      Flight(
        airline: 'Citilink',
        departureTime: '13:30',
        arrivalTime: '16:00',
        price: '850000',
        flightNumber: 'QG-789',
        duration: '2h 30m',
      ),
      Flight(
        airline: 'AirAsia',
        departureTime: '15:45',
        arrivalTime: '18:15',
        price: '780000',
        flightNumber: 'QZ-321',
        duration: '2h 30m',
      ),
      Flight(
        airline: 'Batik Air',
        departureTime: '18:00',
        arrivalTime: '20:30',
        price: '1100000',
        flightNumber: 'ID-654',
        duration: '2h 30m',
      ),
    ];
  }

  void pilihPenerbangan(Flight flight) {
    Get.toNamed(
      '/booking-detail',
      arguments: {
        'flight': flight,
        'kotaAsal': kotaAsal,
        'kotaTujuan': kotaTujuan,
        'tanggalPergi': tanggalPergi,
        'tanggalPulang': tanggalPulang,
        'jumlahPenumpang': jumlahPenumpang,
      },
    );
  }
}

class SearchResultPage extends StatelessWidget {
  const SearchResultPage({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(SearchResultController());

    return Scaffold(
      appBar: AppBar(
        title: const Text('Hasil Pencarian'),
        backgroundColor: Colors.blue,
        foregroundColor: Colors.white,
      ),
      body: Column(
        children: [
          // Info Pencarian
          Container(
            padding: const EdgeInsets.all(16),
            color: Colors.blue.shade50,
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            controller.kotaAsal,
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          Text(
                            '${controller.tanggalPergi.day}/${controller.tanggalPergi.month}/${controller.tanggalPergi.year}',
                            style: TextStyle(
                              fontSize: 12,
                              color: Colors.grey.shade600,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const Icon(Icons.arrow_forward, color: Colors.blue),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Text(
                            controller.kotaTujuan,
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          Text(
                            '${controller.jumlahPenumpang} Penumpang',
                            style: TextStyle(
                              fontSize: 12,
                              color: Colors.grey.shade600,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),

          // List Penerbangan
          Expanded(
            child: Obx(() {
              if (controller.isLoading.value) {
                return const Center(child: CircularProgressIndicator());
              }

              if (controller.flights.isEmpty) {
                return Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.flight_takeoff,
                        size: 64,
                        color: Colors.grey.shade400,
                      ),
                      const SizedBox(height: 16),
                      Text(
                        'Tidak ada penerbangan tersedia',
                        style: TextStyle(
                          fontSize: 16,
                          color: Colors.grey.shade600,
                        ),
                      ),
                    ],
                  ),
                );
              }

              return ListView.builder(
                padding: const EdgeInsets.all(16),
                itemCount: controller.flights.length,
                itemBuilder: (context, index) {
                  final flight = controller.flights[index];
                  return Card(
                    margin: const EdgeInsets.only(bottom: 12),
                    elevation: 2,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: InkWell(
                      onTap: () => controller.pilihPenerbangan(flight),
                      borderRadius: BorderRadius.circular(12),
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // Nama Maskapai
                            Row(
                              children: [
                                Container(
                                  padding: const EdgeInsets.all(8),
                                  decoration: BoxDecoration(
                                    color: Colors.blue.shade50,
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: const Icon(
                                    Icons.flight,
                                    color: Colors.blue,
                                    size: 24,
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        flight.airline,
                                        style: const TextStyle(
                                          fontSize: 16,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                      Text(
                                        flight.flightNumber,
                                        style: TextStyle(
                                          fontSize: 12,
                                          color: Colors.grey.shade600,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 16),

                            // Waktu Penerbangan
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      flight.departureTime,
                                      style: const TextStyle(
                                        fontSize: 20,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                    Text(
                                      controller.kotaAsal,
                                      style: TextStyle(
                                        fontSize: 12,
                                        color: Colors.grey.shade600,
                                      ),
                                    ),
                                  ],
                                ),
                                Column(
                                  children: [
                                    Icon(
                                      Icons.arrow_forward,
                                      color: Colors.grey.shade400,
                                    ),
                                    Text(
                                      flight.duration,
                                      style: TextStyle(
                                        fontSize: 10,
                                        color: Colors.grey.shade600,
                                      ),
                                    ),
                                  ],
                                ),
                                Column(
                                  crossAxisAlignment: CrossAxisAlignment.end,
                                  children: [
                                    Text(
                                      flight.arrivalTime,
                                      style: const TextStyle(
                                        fontSize: 20,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                    Text(
                                      controller.kotaTujuan,
                                      style: TextStyle(
                                        fontSize: 12,
                                        color: Colors.grey.shade600,
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                            const Divider(height: 24),

                            // Harga
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  'Harga per orang',
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: Colors.grey.shade600,
                                  ),
                                ),
                                Text(
                                  'Rp ${flight.price}',
                                  style: const TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.blue,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                },
              );
            }),
          ),
        ],
      ),
    );
  }
}
