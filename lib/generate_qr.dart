import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'main.dart';
import 'models/history_item.dart';
import 'services/history_service.dart';

enum QrCategory { text, url, wifi, contact, phone }

class GenerateQRCodePage extends StatefulWidget {
  const GenerateQRCodePage({super.key});

  @override
  State<GenerateQRCodePage> createState() => _GenerateQRCodePageState();
}

class _GenerateQRCodePageState extends State<GenerateQRCodePage> {
  QrCategory category = QrCategory.text;
  String? qrData;

  final textCtrl = TextEditingController();
  final urlCtrl = TextEditingController();
  final ssidCtrl = TextEditingController();
  final passCtrl = TextEditingController();
  final nameCtrl = TextEditingController();
  final phoneCtrl = TextEditingController();
  final emailCtrl = TextEditingController();
  final telCtrl = TextEditingController();

  @override
  void dispose() {
    for (final c in [
      textCtrl,
      urlCtrl,
      ssidCtrl,
      passCtrl,
      nameCtrl,
      phoneCtrl,
      emailCtrl,
      telCtrl,
    ]) {
      c.dispose();
    }
    super.dispose();
  }

  final _categories = const [
    (QrCategory.text, Icons.text_fields_rounded, 'Text'),
    (QrCategory.url, Icons.link_rounded, 'URL'),
    (QrCategory.wifi, Icons.wifi_rounded, 'WiFi'),
    (QrCategory.contact, Icons.contact_page_rounded, 'Contact'),
    (QrCategory.phone, Icons.phone_rounded, 'Phone'),
  ];

  String get categoryLabel {
    switch (category) {
      case QrCategory.text:
        return 'Text';
      case QrCategory.url:
        return 'URL';
      case QrCategory.wifi:
        return 'WiFi';
      case QrCategory.contact:
        return 'Contact';
      case QrCategory.phone:
        return 'Phone';
    }
  }

  void _generate() {
    String data;
    switch (category) {
      case QrCategory.text:
        if (textCtrl.text.trim().isEmpty)
          return _showError('Teks tidak boleh kosong');
        data = textCtrl.text.trim();
        break;
      case QrCategory.url:
        if (urlCtrl.text.trim().isEmpty)
          return _showError('Link tidak boleh kosong');
        var link = urlCtrl.text.trim();
        if (!link.startsWith('http://') && !link.startsWith('https://'))
          link = 'https://$link';
        data = link;
        break;
      case QrCategory.wifi:
        if (ssidCtrl.text.trim().isEmpty)
          return _showError('Nama WiFi (SSID) wajib diisi');
        data =
            'WIFI:T:WPA;S:${ssidCtrl.text.trim()};P:${passCtrl.text.trim()};;';
        break;
      case QrCategory.contact:
        if (nameCtrl.text.trim().isEmpty)
          return _showError('Nama kontak wajib diisi');
        data =
            'BEGIN:VCARD\nVERSION:3.0\nN:${nameCtrl.text.trim()}\nTEL:${phoneCtrl.text.trim()}\nEMAIL:${emailCtrl.text.trim()}\nEND:VCARD';
        break;
      case QrCategory.phone:
        if (telCtrl.text.trim().isEmpty)
          return _showError('Nomor telepon wajib diisi');
        data = 'tel:${telCtrl.text.trim()}';
        break;
    }

    setState(() => qrData = data);

    HistoryService.instance.add(
      HistoryItem(
        id: DateTime.now().microsecondsSinceEpoch.toString(),
        activity: ActivityType.generate,
        dataType: categoryLabel,
        content: data,
        timestamp: DateTime.now(),
      ),
    );

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        behavior: SnackBarBehavior.floating,
        backgroundColor: AppColors.primaryDark,
        content: Text(
          'QR Code berhasil dibuat',
          style: GoogleFonts.plusJakartaSans(),
        ),
      ),
    );
  }

  void _showError(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(behavior: SnackBarBehavior.floating, content: Text(msg)),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bg,
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: 130,
            pinned: true,
            backgroundColor: AppColors.primary,
            foregroundColor: Colors.white,
            elevation: 0,
            centerTitle: true,
            automaticallyImplyLeading: false,
            leading: Padding(
              padding: const EdgeInsets.only(left: 8),
              child: IconButton(
                icon: const Icon(
                  Icons.arrow_back_ios_new_rounded,
                  color: Colors.white,
                  size: 20,
                ),
                onPressed: () => Navigator.pop(context),
              ),
            ),
            flexibleSpace: FlexibleSpaceBar(
              centerTitle: true,
              titlePadding: const EdgeInsets.only(bottom: 16),
              title: Text(
                "Generate QR Code",
                style: GoogleFonts.plusJakartaSans(
                  fontWeight: FontWeight.w700,
                  fontSize: 17,
                  color: Colors.white,
                ),
              ),
              background: Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      AppColors.primaryDark,
                      AppColors.primary,
                      AppColors.bg,
                    ],
                    stops: const [0.0, 0.65, 1.0],
                  ),
                ),
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 30),
              child: Column(
                children: [
                  _preview(),
                  const SizedBox(height: 28),
                  _sectionLabel("Jenis Data"),
                  const SizedBox(height: 12),
                  _categoryGrid(),
                  const SizedBox(height: 24),
                  _sectionLabel("Detail"),
                  const SizedBox(height: 12),
                  ..._fieldsForCategory(),
                  const SizedBox(height: 26),
                  _generateButton(),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _sectionLabel(String text) {
    return Align(
      alignment: Alignment.centerLeft,
      child: Text(
        text,
        style: GoogleFonts.plusJakartaSans(
          fontSize: 13,
          fontWeight: FontWeight.w700,
          color: Colors.grey[600],
          letterSpacing: 0.3,
        ),
      ),
    );
  }

  Widget _preview() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 32),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(28),
        boxShadow: [
          BoxShadow(
            color: AppColors.primaryDark.withOpacity(0.08),
            blurRadius: 30,
            offset: const Offset(0, 14),
          ),
        ],
      ),
      child: Column(
        children: [
          AnimatedSwitcher(
            duration: const Duration(milliseconds: 350),
            transitionBuilder: (child, anim) =>
                ScaleTransition(scale: anim, child: child),
            child: qrData == null
                ? _placeholder()
                : Container(
                    key: ValueKey(qrData),
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      border: Border.all(
                        color: const Color(0xFFEAF4F4),
                        width: 6,
                      ),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: QrImageView(
                      data: qrData!,
                      version: QrVersions.auto,
                      size: 190,
                      eyeStyle: const QrEyeStyle(
                        eyeShape: QrEyeShape.square,
                        color: AppColors.primaryDark,
                      ),
                      dataModuleStyle: const QrDataModuleStyle(
                        dataModuleShape: QrDataModuleShape.square,
                        color: AppColors.primary,
                      ),
                    ),
                  ),
          ),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
            decoration: BoxDecoration(
              color: AppColors.primary.withOpacity(0.1),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              qrData == null ? 'Belum ada QR' : 'Tipe: $categoryLabel',
              style: GoogleFonts.plusJakartaSans(
                fontSize: 12.5,
                fontWeight: FontWeight.w700,
                color: AppColors.primaryDark,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _placeholder() {
    return Container(
      width: 190,
      height: 190,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: AppColors.bg,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Icon(
        Icons.qr_code_2_rounded,
        size: 70,
        color: AppColors.primary.withOpacity(0.35),
      ),
    );
  }

  Widget _categoryGrid() {
    return Wrap(
      spacing: 10,
      runSpacing: 10,
      children: _categories.map((c) {
        final (cat, icon, label) = c;
        final selected = category == cat;
        return GestureDetector(
          onTap: () => setState(() {
            category = cat;
            qrData = null;
          }),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(
              color: selected ? AppColors.primary : Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: selected ? AppColors.primary : const Color(0xFFE3EFEF),
              ),
              boxShadow: selected
                  ? [
                      BoxShadow(
                        color: AppColors.primary.withOpacity(0.3),
                        blurRadius: 14,
                        offset: const Offset(0, 6),
                      ),
                    ]
                  : [],
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  icon,
                  size: 17,
                  color: selected ? Colors.white : AppColors.primaryDark,
                ),
                const SizedBox(width: 7),
                Text(
                  label,
                  style: GoogleFonts.plusJakartaSans(
                    color: selected ? Colors.white : const Color(0xFF0F2E2F),
                    fontWeight: FontWeight.w600,
                    fontSize: 13.5,
                  ),
                ),
              ],
            ),
          ),
        );
      }).toList(),
    );
  }

  List<Widget> _fieldsForCategory() {
    List<Widget> fields;
    switch (category) {
      case QrCategory.text:
        fields = [
          _field(
            textCtrl,
            'Teks',
            Icons.text_fields_rounded,
            hint: 'Tulis apa saja...',
            maxLines: 3,
          ),
        ];
        break;
      case QrCategory.url:
        fields = [
          _field(
            urlCtrl,
            'Link / URL',
            Icons.link_rounded,
            hint: 'is.uad.ac.id',
          ),
        ];
        break;
      case QrCategory.wifi:
        fields = [
          _field(ssidCtrl, 'Nama WiFi (SSID)', Icons.wifi_rounded),
          const SizedBox(height: 14),
          _field(passCtrl, 'Password', Icons.lock_rounded, obscure: true),
        ];
        break;
      case QrCategory.contact:
        fields = [
          _field(nameCtrl, 'Nama Lengkap', Icons.person_rounded),
          const SizedBox(height: 14),
          _field(phoneCtrl, 'Nomor Telepon', Icons.phone_rounded),
          const SizedBox(height: 14),
          _field(emailCtrl, 'Email', Icons.email_rounded),
        ];
        break;
      case QrCategory.phone:
        fields = [
          _field(
            telCtrl,
            'Nomor Telepon',
            Icons.phone_rounded,
            hint: '+6281234567890',
          ),
        ];
        break;
    }
    return [
      Container(
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(22),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.04),
              blurRadius: 18,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: Column(children: fields),
      ),
    ];
  }

  Widget _field(
    TextEditingController ctrl,
    String label,
    IconData icon, {
    String? hint,
    bool obscure = false,
    int maxLines = 1,
  }) {
    return TextField(
      controller: ctrl,
      obscureText: obscure,
      maxLines: maxLines,
      style: GoogleFonts.plusJakartaSans(fontSize: 14.5),
      decoration: InputDecoration(
        labelText: label,
        labelStyle: GoogleFonts.plusJakartaSans(
          fontSize: 13.5,
          color: Colors.grey[600],
        ),
        hintText: hint,
        hintStyle: GoogleFonts.plusJakartaSans(
          fontSize: 13.5,
          color: Colors.grey[400],
        ),
        prefixIcon: Icon(icon, color: AppColors.primary, size: 20),
        filled: true,
        fillColor: AppColors.bg,
        contentPadding: const EdgeInsets.symmetric(
          vertical: 14,
          horizontal: 14,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide.none,
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: AppColors.primary, width: 1.6),
        ),
      ),
    );
  }

  Widget _generateButton() {
    return SizedBox(
      width: double.infinity,
      height: 54,
      child: ElevatedButton(
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.primary,
          foregroundColor: Colors.white,
          elevation: 6,
          shadowColor: AppColors.primary.withOpacity(0.4),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
        ),
        onPressed: _generate,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              "Generate Sekarang",
              style: GoogleFonts.plusJakartaSans(
                fontWeight: FontWeight.w700,
                fontSize: 15.5,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
