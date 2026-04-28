class CompanySettings {
  final String name;
  final String? logoBase64;
  final String? address;
  final String? phone;

  CompanySettings({
    required this.name,
    this.logoBase64,
    this.address,
    this.phone,
  });

  Map<String, dynamic> toJson() => {
    'name': name,
    'logoBase64': logoBase64,
    'address': address,
    'phone': phone,
  };

  factory CompanySettings.fromJson(Map<String, dynamic> json) =>
      CompanySettings(
        name: json['name'] ?? 'اسم الشركة',
        logoBase64: json['logoBase64'],
        address: json['address'],
        phone: json['phone'],
      );
}
