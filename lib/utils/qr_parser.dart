class QrParsedData {
  final String type; // URL, WiFi, Contact, Phone, Text
  final Map<String, String> fields;
  final String raw;

  QrParsedData({required this.type, required this.fields, required this.raw});
}

class QrParser {
  static QrParsedData parse(String raw) {
    final trimmed = raw.trim();

    if (trimmed.startsWith('WIFI:')) {
      return QrParsedData(
        type: 'WiFi',
        fields: {
          'SSID': _extract(trimmed, 'S:'),
          'Password': _extract(trimmed, 'P:'),
          'Enkripsi': _extract(trimmed, 'T:'),
        },
        raw: raw,
      );
    }

    if (trimmed.startsWith('BEGIN:VCARD')) {
      return QrParsedData(
        type: 'Contact',
        fields: {
          'Nama':
              _extractLine(trimmed, 'N:') ??
              _extractLine(trimmed, 'FN:') ??
              '-',
          'Telepon': _extractLine(trimmed, 'TEL:') ?? '-',
          'Email': _extractLine(trimmed, 'EMAIL:') ?? '-',
        },
        raw: raw,
      );
    }

    if (trimmed.startsWith('tel:')) {
      return QrParsedData(
        type: 'Phone',
        fields: {'Nomor': trimmed.replaceFirst('tel:', '')},
        raw: raw,
      );
    }

    if (trimmed.startsWith('http://') || trimmed.startsWith('https://')) {
      return QrParsedData(type: 'URL', fields: {'Link': trimmed}, raw: raw);
    }

    return QrParsedData(type: 'Text', fields: {'Teks': trimmed}, raw: raw);
  }

  static String _extract(String source, String key) {
    final match = RegExp('$key([^;]*);').firstMatch(source);
    return match != null ? match.group(1) ?? '' : '';
  }

  static String? _extractLine(String source, String key) {
    for (final line in source.split('\n')) {
      if (line.startsWith(key)) return line.replaceFirst(key, '').trim();
    }
    return null;
  }
}
