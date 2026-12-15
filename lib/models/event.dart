class Event {
  const Event(this.id, this.name, this.date, this.location, {this.tvCode});

  final int id;
  final String name;
  final DateTime date;
  final String location;

  final String? tvCode;

  String get details {
    const months = [
      'Januari',
      'Februari',
      'Maret',
      'April',
      'Mei',
      'Juni',
      'Juli',
      'Agustus',
      'September',
      'Oktober',
      'November',
      'Desember',
    ];
    final formatted = '${date.day} ${months[date.month - 1]} ${date.year}';
    return location.isEmpty ? formatted : '$formatted · $location';
  }
}
