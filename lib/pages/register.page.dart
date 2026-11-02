
import 'package:flutter/material.dart';

class RegisterPage extends StatefulWidget {
  const RegisterPage({super.key});

  @override
  State<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends State<RegisterPage> {

  final TextEditingController namaController =
      TextEditingController();

  final TextEditingController emailController =
      TextEditingController();

  final TextEditingController alamatController =
      TextEditingController();

  final TextEditingController passwordController =
      TextEditingController();

  DateTime? tanggalLahir;
  String? jenisKelamin;

  // Fungsi memilih tanggal lahir
  Future<void> pilihTanggalLahir() async {
    DateTime? tanggal = await showDatePicker(
      context: context,
      initialDate: DateTime(2005),
      firstDate: DateTime(1950),
      lastDate: DateTime.now(),
    );

    if (tanggal != null) {
      setState(() {
        tanggalLahir = tanggal;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,

      appBar: AppBar(
        title: const Text('Register'),
        backgroundColor:  const Color.fromARGB(255, 99, 61, 84),
        foregroundColor: Colors.white,
      ),

      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),

        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [

            const Text(
              'Buat Akun Baru',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 26,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 10),

            const Text(
              'Silakan lengkapi data diri Anda',
              style: TextStyle(color: Colors.grey),
            ),

            const SizedBox(height: 25),

            // 1. Nama Lengkap
            TextField(
              controller: namaController,
              decoration: const InputDecoration(
                labelText: 'Nama Lengkap',
                prefixIcon: Icon(Icons.person),
                border: OutlineInputBorder(),
              ),
            ),

            const SizedBox(height: 18),

            // 2. Email
            TextField(
              controller: emailController,
              keyboardType: TextInputType.emailAddress,
              decoration: const InputDecoration(
                labelText: 'Email',
                prefixIcon: Icon(Icons.email),
                border: OutlineInputBorder(),
              ),
            ),

            const SizedBox(height: 18),

            // 3. Tanggal Lahir
            TextField(
              readOnly: true,
              onTap: pilihTanggalLahir,
              decoration: InputDecoration(
                labelText: 'Tanggal Lahir',
                prefixIcon: const Icon(Icons.calendar_month),
                suffixIcon: const Icon(Icons.date_range),
                hintText: tanggalLahir == null
                    ? 'Pilih tanggal lahir'
                    : '${tanggalLahir!.day}/'
                      '${tanggalLahir!.month}/'
                      '${tanggalLahir!.year}',
                border: const OutlineInputBorder(),
              ),
            ),

            const SizedBox(height: 18),

            // 4. Jenis Kelamin
            DropdownButtonFormField<String>(
              value: jenisKelamin,
              decoration: const InputDecoration(
                labelText: 'Jenis Kelamin',
                prefixIcon: Icon(Icons.people),
                border: OutlineInputBorder(),
              ),

              items: const [
                DropdownMenuItem(
                  value: 'Laki-laki',
                  child: Text('Laki-laki'),
                ),
                DropdownMenuItem(
                  value: 'Perempuan',
                  child: Text('Perempuan'),
                ),
              ],

              onChanged: (value) {
                setState(() {
                  jenisKelamin = value;
                });
              },
            ),

            const SizedBox(height: 18),

            // 5. Alamat
            TextField(
              controller: alamatController,
              decoration: const InputDecoration(
                labelText: 'Alamat',
                prefixIcon: Icon(Icons.location_on),
                alignLabelWithHint: true,
                border: OutlineInputBorder(),
              ),
            ),

            const SizedBox(height: 18),

            // Password
            TextField(
              controller: passwordController,
              obscureText: true,
              decoration: const InputDecoration(
                labelText: 'Password',
                prefixIcon: Icon(Icons.lock),
                border: OutlineInputBorder(),
              ),
            ),

            const SizedBox(height: 25),

            // 6. Tombol Daftar
            SizedBox(
              width: double.infinity,
              height: 50,

              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color.fromARGB(255, 99, 61, 84),
                  foregroundColor: Colors.white,
                ),

                onPressed: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Tombol Daftar ditekan'),
                    ),
                  );
                },

                child: const Text(
                  'Daftar',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),

          ],
        ),
      ),
    );
  }
}
