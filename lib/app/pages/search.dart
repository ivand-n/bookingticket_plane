import 'package:flutter/material.dart';
import 'package:get/get.dart';

class SearchController extends GetxController {
  final kotaAsalController = TextEditingController();
  final kotaTujuanController = TextEditingController();
  final tanggalPergi = Rx<DateTime?>(null);
  final tanggalPulang = Rx<DateTime?>(null);
  final jumlahPenumpang = 1.obs;

  void pilihTanggalPergi(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );
    if (picked != null) {
      tanggalPergi.value = picked;
    }
  }

  void pilihTanggalPulang(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: tanggalPergi.value ?? DateTime.now(),
      firstDate: tanggalPergi.value ?? DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );
    if (picked != null) {
      tanggalPulang.value = picked;
    }
  }

  void cariPenerbangan() {
    if (kotaAsalController.text.isEmpty ||
        kotaTujuanController.text.isEmpty ||
        tanggalPergi.value == null) {
      Get.snackbar(
        'Error',
        'Mohon lengkapi data pencarian',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
      return;
    }

    // Navigate to search result page
    Get.toNamed(
      '/search-result',
      arguments: {
        'kotaAsal': kotaAsalController.text,
        'kotaTujuan': kotaTujuanController.text,
        'tanggalPergi': tanggalPergi.value,
        'tanggalPulang': tanggalPulang.value,
        'jumlahPenumpang': jumlahPenumpang.value,
      },
    );
  }

  @override
  void onClose() {
    kotaAsalController.dispose();
    kotaTujuanController.dispose();
    super.onClose();
  }
}

class SearchPage extends StatelessWidget {
  const SearchPage({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(SearchController());

    return Scaffold(
      appBar: AppBar(
        title: const Text('Cari Penerbangan'),
        backgroundColor: Colors.blue,
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Kota Asal
            TextField(
              controller: controller.kotaAsalController,
              decoration: InputDecoration(
                labelText: 'Kota Asal',
                prefixIcon: const Icon(Icons.flight_takeoff),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
            ),
            const SizedBox(height: 16),

            // Kota Tujuan
            TextField(
              controller: controller.kotaTujuanController,
              decoration: InputDecoration(
                labelText: 'Kota Tujuan',
                prefixIcon: const Icon(Icons.flight_land),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
            ),
            const SizedBox(height: 16),

            // Tanggal Pergi
            Obx(
              () => InkWell(
                onTap: () => controller.pilihTanggalPergi(context),
                child: InputDecorator(
                  decoration: InputDecoration(
                    labelText: 'Tanggal Pergi',
                    prefixIcon: const Icon(Icons.calendar_today),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  child: Text(
                    controller.tanggalPergi.value == null
                        ? 'Pilih Tanggal'
                        : '${controller.tanggalPergi.value!.day}/${controller.tanggalPergi.value!.month}/${controller.tanggalPergi.value!.year}',
                  ),
                ),
              ),
            ),
            const SizedBox(height: 16),

            // Tanggal Pulang
            Obx(
              () => InkWell(
                onTap: () => controller.pilihTanggalPulang(context),
                child: InputDecorator(
                  decoration: InputDecoration(
                    labelText: 'Tanggal Pulang (Opsional)',
                    prefixIcon: const Icon(Icons.calendar_today),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  child: Text(
                    controller.tanggalPulang.value == null
                        ? 'Pilih Tanggal'
                        : '${controller.tanggalPulang.value!.day}/${controller.tanggalPulang.value!.month}/${controller.tanggalPulang.value!.year}',
                  ),
                ),
              ),
            ),
            const SizedBox(height: 16),

            // Jumlah Penumpang
            Obx(
              () => InputDecorator(
                decoration: InputDecoration(
                  labelText: 'Jumlah Penumpang',
                  prefixIcon: const Icon(Icons.people),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('${controller.jumlahPenumpang.value} Penumpang'),
                    Row(
                      children: [
                        IconButton(
                          onPressed: () {
                            if (controller.jumlahPenumpang.value > 1) {
                              controller.jumlahPenumpang.value--;
                            }
                          },
                          icon: const Icon(Icons.remove_circle_outline),
                        ),
                        IconButton(
                          onPressed: () {
                            if (controller.jumlahPenumpang.value < 10) {
                              controller.jumlahPenumpang.value++;
                            }
                          },
                          icon: const Icon(Icons.add_circle_outline),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),

            // Tombol Cari
            ElevatedButton(
              onPressed: controller.cariPenerbangan,
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.blue,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              child: const Text(
                'Cari Penerbangan',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
