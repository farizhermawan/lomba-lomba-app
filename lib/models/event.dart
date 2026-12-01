class Event {
  const Event(this.id, this.name, this.date, this.location);

  final int id;
  final String name;
  final DateTime date;
  final String location;

  String get tvCode => (10000 + id % 90000).toString();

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
