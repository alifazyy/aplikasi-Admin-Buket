class CustomerModel {
  final int? id;
  final String name;
  final String phoneNumber;
  final String address;
  final String? email;
  final String? notes;

  const CustomerModel({
    this.id,
    required this.name,
    required this.phoneNumber,
    required this.address,
    this.email,
    this.notes,
  });

  factory CustomerModel.fromJson(Map<String, dynamic> json) {
    return CustomerModel(
      id: json['id'] == null ? null : int.tryParse(json['id'].toString()),
      name: json['name']?.toString() ?? '',
      phoneNumber: json['phone']?.toString() ?? '',
      address: json['address']?.toString() ?? '',
      email: json['email']?.toString(),
      notes: json['notes']?.toString(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'phone': phoneNumber,
      'email': email != null && email!.trim().isNotEmpty ? email!.trim() : null,
      'address': address.trim().isNotEmpty ? address.trim() : null,
      'notes': notes != null && notes!.trim().isNotEmpty ? notes!.trim() : null,
    };
  }

  CustomerModel copyWith({
    int? id,
    String? name,
    String? phoneNumber,
    String? address,
    String? email,
    String? notes,
  }) {
    return CustomerModel(
      id: id ?? this.id,
      name: name ?? this.name,
      phoneNumber: phoneNumber ?? this.phoneNumber,
      address: address ?? this.address,
      email: email ?? this.email,
      notes: notes ?? this.notes,
    );
  }
}
