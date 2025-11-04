import 'package:flutter/material.dart';
import 'package:get/get.dart';

class Passenger {
  final TextEditingController namaController = TextEditingController();
  final TextEditingController ktpController = TextEditingController();

  void dispose() {
    namaController.dispose();
    ktpController.dispose();
  }
}

class BookingDetailController extends GetxController {
  // Data dari halaman sebelumnya
  late dynamic flight;
  late String kotaAsal;
  late String kotaTujuan;
  late DateTime tanggalPergi;
  DateTime? tanggalPulang;
  late int jumlahPenumpang;

  // Form Data Pemesan
  final namaPemesanController = TextEditingController();
  final emailController = TextEditingController();
  final noHpController = TextEditingController();
  final ktpPemesanController = TextEditingController();

  // Form Data Penumpang
  final passengers = <Passenger>[].obs;

  @override
  void onInit() {
    super.onInit();
    final args = Get.arguments as Map<String, dynamic>;
    flight = args['flight'];
    kotaAsal = args['kotaAsal'];
    kotaTujuan = args['kotaTujuan'];
    tanggalPergi = args['tanggalPergi'];
    tanggalPulang = args['tanggalPulang'];
    jumlahPenumpang = args['jumlahPenumpang'];

    // Inisialisasi form penumpang sesuai jumlah
    for (int i = 0; i < jumlahPenumpang; i++) {
      passengers.add(Passenger());
    }
  }

  bool validateForm() {
    // Validasi data pemesan
    if (namaPemesanController.text.isEmpty) {
      Get.snackbar(
        'Error',
        'Nama pemesan harus diisi',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
      return false;
    }

    if (emailController.text.isEmpty ||
        !GetUtils.isEmail(emailController.text)) {
      Get.snackbar(
        'Error',
        'Email tidak valid',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
      return false;
    }

    if (noHpController.text.isEmpty || noHpController.text.length < 10) {
      Get.snackbar(
        'Error',
        'Nomor HP tidak valid',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
      return false;
    }

    if (ktpPemesanController.text.isEmpty ||
        ktpPemesanController.text.length != 16) {
      Get.snackbar(
        'Error',
        'Nomor KTP harus 16 digit',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
      return false;
    }

    // Validasi data penumpang
    for (int i = 0; i < passengers.length; i++) {
      if (passengers[i].namaController.text.isEmpty) {
        Get.snackbar(
          'Error',
          'Nama penumpang ${i + 1} harus diisi',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.red,
          colorText: Colors.white,
        );
        return false;
      }

      if (passengers[i].ktpController.text.isEmpty ||
          passengers[i].ktpController.text.length != 16) {
        Get.snackbar(
          'Error',
          'KTP penumpang ${i + 1} harus 16 digit',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.red,
          colorText: Colors.white,
        );
        return false;
      }
    }

    return true;
  }

  void prosesBooking() {
    if (!validateForm()) return;

    // Generate kode booking
    final kodeBooking =
        'BK${DateTime.now().millisecondsSinceEpoch.toString().substring(7)}';

    // Simpan data booking
    final bookingData = {
      'kodeBooking': kodeBooking,
      'flight': flight,
      'kotaAsal': kotaAsal,
      'kotaTujuan': kotaTujuan,
      'tanggalPergi': tanggalPergi,
      'tanggalPulang': tanggalPulang,
      'pemesan': {
        'nama': namaPemesanController.text,
        'email': emailController.text,
        'noHp': noHpController.text,
        'ktp': ktpPemesanController.text,
      },
      'penumpang': passengers
          .map(
            (p) => {'nama': p.namaController.text, 'ktp': p.ktpController.text},
          )
          .toList(),
      'totalHarga': int.parse(flight.price) * jumlahPenumpang,
      'tanggalBooking': DateTime.now(),
    };

    // Simpan ke storage atau kirim ke API
    // Untuk saat ini, langsung navigasi ke halaman tiket
    Get.offAllNamed('/my-tickets', arguments: bookingData);

    Get.snackbar(
      'Berhasil',
      'Booking berhasil! Kode booking: $kodeBooking',
      snackPosition: SnackPosition.BOTTOM,
      backgroundColor: Colors.green,
      colorText: Colors.white,
      duration: const Duration(seconds: 3),
    );
  }

  @override
  void onClose() {
    namaPemesanController.dispose();
    emailController.dispose();
    noHpController.dispose();
    ktpPemesanController.dispose();
    for (var passenger in passengers) {
      passenger.dispose();
    }
    super.onClose();
  }
}

class BookingDetailPage extends StatelessWidget {
  const BookingDetailPage({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(BookingDetailController());

    return Scaffold(
      appBar: AppBar(
        title: const Text('Detail Booking'),
        backgroundColor: Colors.blue,
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            // Info Penerbangan
            Container(
              padding: const EdgeInsets.all(16),
              color: Colors.blue.shade50,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Icon(Icons.flight, color: Colors.blue),
                      const SizedBox(width: 8),
                      Text(
                        controller.flight.airline,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        '${controller.kotaAsal} → ${controller.kotaTujuan}',
                        style: const TextStyle(fontSize: 14),
                      ),
                      Text(
                        'Rp ${controller.flight.price}',
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                          color: Colors.blue,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${controller.tanggalPergi.day}/${controller.tanggalPergi.month}/${controller.tanggalPergi.year} • ${controller.flight.departureTime} - ${controller.flight.arrivalTime}',
                    style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
                  ),
                ],
              ),
            ),

            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Data Pemesan
                  const Text(
                    'Data Pemesan',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 16),

                  TextField(
                    controller: controller.namaPemesanController,
                    decoration: InputDecoration(
                      labelText: 'Nama Lengkap',
                      prefixIcon: const Icon(Icons.person),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),

                  TextField(
                    controller: controller.ktpPemesanController,
                    keyboardType: TextInputType.number,
                    maxLength: 16,
                    decoration: InputDecoration(
                      labelText: 'Nomor KTP',
                      prefixIcon: const Icon(Icons.credit_card),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                      counterText: '',
                    ),
                  ),
                  const SizedBox(height: 12),

                  TextField(
                    controller: controller.emailController,
                    keyboardType: TextInputType.emailAddress,
                    decoration: InputDecoration(
                      labelText: 'Email',
                      prefixIcon: const Icon(Icons.email),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),

                  TextField(
                    controller: controller.noHpController,
                    keyboardType: TextInputType.phone,
                    decoration: InputDecoration(
                      labelText: 'Nomor HP',
                      prefixIcon: const Icon(Icons.phone),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                  ),

                  const SizedBox(height: 24),
                  const Divider(),
                  const SizedBox(height: 16),

                  // Data Penumpang
                  const Text(
                    'Data Penumpang',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 16),

                  Obx(
                    () => Column(
                      children: List.generate(
                        controller.passengers.length,
                        (index) => Container(
                          margin: const EdgeInsets.only(bottom: 16),
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            border: Border.all(color: Colors.grey.shade300),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Penumpang ${index + 1}',
                                style: const TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.blue,
                                ),
                              ),
                              const SizedBox(height: 12),

                              TextField(
                                controller:
                                    controller.passengers[index].namaController,
                                decoration: InputDecoration(
                                  labelText: 'Nama Lengkap',
                                  prefixIcon: const Icon(Icons.person_outline),
                                  border: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                ),
                              ),
                              const SizedBox(height: 12),

                              TextField(
                                controller:
                                    controller.passengers[index].ktpController,
                                keyboardType: TextInputType.number,
                                maxLength: 16,
                                decoration: InputDecoration(
                                  labelText: 'Nomor KTP',
                                  prefixIcon: const Icon(Icons.credit_card),
                                  border: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                  counterText: '',
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(height: 24),

                  // Total Harga
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.blue.shade50,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'Total Pembayaran',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        Text(
                          'Rp ${int.parse(controller.flight.price) * controller.jumlahPenumpang}',
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: Colors.blue,
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 24),

                  // Tombol Booking
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: controller.prosesBooking,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.blue,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                      child: const Text(
                        'Konfirmasi Booking',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
