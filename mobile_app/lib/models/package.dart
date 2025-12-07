class Package {
  final int id;
  final String code;
  final String address;
  final String recipient;
  final double lat;
  final double lng;

  Package({
    required this.id,
    required this.code,
    required this.address,
    required this.recipient,
    required this.lat,
    required this.lng,
  });

  factory Package.fromJson(Map<String, dynamic> json) {
    return Package(
      id: json['id'] as int,
      code: json['code'] as String,
      address: json['address'] as String,
      recipient: json['recipient'] as String,
      lat: (json['lat'] as num).toDouble(),
      lng: (json['lng'] as num).toDouble(),
    );
  }
}
