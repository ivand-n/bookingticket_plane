import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'result.dart'; // Import untuk mengakses class Flight

class MyTicketsController extends GetxController {
  final tickets = <Map<String, dynamic>>[].obs;

  @override
  void onInit() {
    super.onInit();

    // Cek apakah ada data booking baru dari halaman booking
    if (Get.arguments != null) {
      final newBooking = Get.arguments as Map<String, dynamic>;
      tickets.add(newBooking);
    }

    // Load tiket yang sudah tersimpan (dari storage/database)
    loadTickets();
  }

  void loadTickets() {
    // Untuk demo, kita tambahkan beberapa tiket dummy
    // Dalam implementasi real, load dari SharedPreferences atau database
    if (tickets.isEmpty) {
      tickets.addAll([
        {
          'kodeBooking': 'BK1234567890',
          'flight': Flight(
            airline: 'Garuda Indonesia',
            flightNumber: 'GA-123',
            departureTime: '08:00',
            arrivalTime: '10:30',
            price: '1250000',
            duration: '2h 30m',
          ),
          'kotaAsal': 'Jakarta',
          'kotaTujuan': 'Bali',
          'tanggalPergi': DateTime(2025, 11, 15),
          'pemesan': {'nama': 'John Doe', 'email': 'john@example.com'},
          'penumpang': [
            {'nama': 'John Doe', 'ktp': '1234567890123456'},
          ],
          'totalHarga': 1250000,
          'tanggalBooking': DateTime(2025, 11, 1),
        },
        {
          'kodeBooking': 'BK0987654321',
          'flight': Flight(
            airline: 'Lion Air',
            flightNumber: 'JT-456',
            departureTime: '13:30',
            arrivalTime: '16:00',
            price: '950000',
            duration: '2h 30m',
          ),
          'kotaAsal': 'Surabaya',
          'kotaTujuan': 'Medan',
          'tanggalPergi': DateTime(2025, 11, 20),
          'pemesan': {'nama': 'Jane Smith', 'email': 'jane@example.com'},
          'penumpang': [
            {'nama': 'Jane Smith', 'ktp': '6543210987654321'},
            {'nama': 'Bob Smith', 'ktp': '1122334455667788'},
          ],
          'totalHarga': 1900000,
          'tanggalBooking': DateTime(2025, 11, 2),
        },
      ]);
    }
  }

  void viewTicketDetail(Map<String, dynamic> ticket) {
    final flight = ticket['flight'] as Flight;

    Get.dialog(
      Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'Detail Tiket',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    IconButton(
                      onPressed: () => Get.back(),
                      icon: const Icon(Icons.close),
                    ),
                  ],
                ),
                const Divider(),
                const SizedBox(height: 16),

                // Kode Booking
                _buildDetailRow('Kode Booking', ticket['kodeBooking']),
                const SizedBox(height: 12),

                // Maskapai
                _buildDetailRow('Maskapai', flight.airline),
                const SizedBox(height: 12),

                // Nomor Penerbangan
                _buildDetailRow('No. Penerbangan', flight.flightNumber),
                const SizedBox(height: 12),

                // Rute
                _buildDetailRow(
                  'Rute',
                  '${ticket['kotaAsal']} → ${ticket['kotaTujuan']}',
                ),
                const SizedBox(height: 12),

                // Tanggal
                _buildDetailRow('Tanggal', () {
                  final tanggal = ticket['tanggalPergi'] as DateTime;
                  return '${tanggal.day}/${tanggal.month}/${tanggal.year}';
                }()),
                const SizedBox(height: 12),

                // Waktu
                _buildDetailRow(
                  'Waktu',
                  '${flight.departureTime} - ${flight.arrivalTime}',
                ),
                const SizedBox(height: 12),

                // Pemesan
                _buildDetailRow('Pemesan', ticket['pemesan']['nama']),
                const SizedBox(height: 12),

                // Jumlah Penumpang
                _buildDetailRow(
                  'Jumlah Penumpang',
                  '${ticket['penumpang'].length} orang',
                ),
                const SizedBox(height: 12),

                // Total Harga
                _buildDetailRow(
                  'Total Harga',
                  'Rp ${ticket['totalHarga']}',
                  isPrice: true,
                ),

                const SizedBox(height: 20),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () => Get.back(),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.blue,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                    child: const Text('Tutup'),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildDetailRow(String label, String value, {bool isPrice = false}) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 120,
          child: Text(
            label,
            style: TextStyle(fontSize: 14, color: Colors.grey.shade600),
          ),
        ),
        Expanded(
          child: Text(
            value,
            style: TextStyle(
              fontSize: 14,
              fontWeight: isPrice ? FontWeight.bold : FontWeight.normal,
              color: isPrice ? Colors.blue : Colors.black,
            ),
          ),
        ),
      ],
    );
  }
}

class MyTicketsPage extends StatelessWidget {
  const MyTicketsPage({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(MyTicketsController());

    return Scaffold(
      appBar: AppBar(
        title: const Text('Tiket Saya'),
        backgroundColor: Colors.blue,
        foregroundColor: Colors.white,
      ),
      body: Obx(() {
        if (controller.tickets.isEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.confirmation_number_outlined,
                  size: 80,
                  color: Colors.grey.shade400,
                ),
                const SizedBox(height: 16),
                Text(
                  'Belum ada tiket',
                  style: TextStyle(fontSize: 18, color: Colors.grey.shade600),
                ),
                const SizedBox(height: 8),
                Text(
                  'Pesan tiket pertama Anda sekarang!',
                  style: TextStyle(fontSize: 14, color: Colors.grey.shade500),
                ),
                const SizedBox(height: 24),
                ElevatedButton.icon(
                  onPressed: () => Get.offAllNamed('/search'),
                  icon: const Icon(Icons.search),
                  label: const Text('Cari Penerbangan'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.blue,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 24,
                      vertical: 12,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                ),
              ],
            ),
          );
        }

        return ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: controller.tickets.length,
          itemBuilder: (context, index) {
            final ticket = controller.tickets[index];
            final flight = ticket['flight'] as Flight;
            final tanggal = ticket['tanggalPergi'] as DateTime;

            return Card(
              margin: const EdgeInsets.only(bottom: 16),
              elevation: 3,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              child: InkWell(
                onTap: () => controller.viewTicketDetail(ticket),
                borderRadius: BorderRadius.circular(12),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Header - Kode Booking
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 6,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.blue.shade50,
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Text(
                              ticket['kodeBooking'],
                              style: const TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.bold,
                                color: Colors.blue,
                              ),
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 6,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.green.shade50,
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Row(
                              children: [
                                Icon(
                                  Icons.check_circle,
                                  size: 14,
                                  color: Colors.green.shade700,
                                ),
                                const SizedBox(width: 4),
                                Text(
                                  'Aktif',
                                  style: TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.green.shade700,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),

                      // Rute
                      Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  ticket['kotaAsal'],
                                  style: const TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                Text(
                                  flight.departureTime,
                                  style: TextStyle(
                                    fontSize: 14,
                                    color: Colors.grey.shade600,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Column(
                            children: [
                              const Icon(
                                Icons.flight,
                                color: Colors.blue,
                                size: 20,
                              ),
                              Text(
                                flight.airline,
                                style: TextStyle(
                                  fontSize: 10,
                                  color: Colors.grey.shade600,
                                ),
                              ),
                            ],
                          ),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: [
                                Text(
                                  ticket['kotaTujuan'],
                                  style: const TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                Text(
                                  flight.arrivalTime,
                                  style: TextStyle(
                                    fontSize: 14,
                                    color: Colors.grey.shade600,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),

                      const Divider(),
                      const SizedBox(height: 8),

                      // Info tambahan
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Row(
                            children: [
                              Icon(
                                Icons.calendar_today,
                                size: 14,
                                color: Colors.grey.shade600,
                              ),
                              const SizedBox(width: 4),
                              Text(
                                '${tanggal.day}/${tanggal.month}/${tanggal.year}',
                                style: TextStyle(
                                  fontSize: 12,
                                  color: Colors.grey.shade600,
                                ),
                              ),
                            ],
                          ),
                          Row(
                            children: [
                              Icon(
                                Icons.people,
                                size: 14,
                                color: Colors.grey.shade600,
                              ),
                              const SizedBox(width: 4),
                              Text(
                                '${ticket['penumpang'].length} Penumpang',
                                style: TextStyle(
                                  fontSize: 12,
                                  color: Colors.grey.shade600,
                                ),
                              ),
                            ],
                          ),
                          Text(
                            'Rp ${ticket['totalHarga']}',
                            style: const TextStyle(
                              fontSize: 14,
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
    );
  }
}
