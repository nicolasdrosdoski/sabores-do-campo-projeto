class AddressModel {
  final String id;
  final String street;
  final String number;
  final String neighborhood;
  final String city;
  final String zipCode;
  final String? complement;

  AddressModel({
    required this.id,
    required this.street,
    required this.number,
    required this.neighborhood,
    required this.city,
    required this.zipCode,
    this.complement,
  });

  Map<String, dynamic> toMap() {
    return {
      'street': street,
      'number': number,
      'neighborhood': neighborhood,
      'city': city,
      'zipCode': zipCode,
      'complement': complement,
    };
  }

  factory AddressModel.fromMap(Map<String, dynamic> map, String documentId) {
    return AddressModel(
      id: documentId,
      street: map['street'] ?? '',
      number: map['number'] ?? '',
      neighborhood: map['neighborhood'] ?? '',
      city: map['city'] ?? '',
      zipCode: map['zipCode'] ?? '',
      complement: map['complement'],
    );
  }
}
