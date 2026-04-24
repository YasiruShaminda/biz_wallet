import 'package:cloud_firestore/cloud_firestore.dart';

class BizCard {
  final String id;
  final String frontImageUrl;
  final String backImageUrl;
  final String businessName;
  final String ownerName;
  final String jobTitle;
  final List<String> phones;
  final List<String> emails;
  final String address;
  final String website;
  final String customNote;
  final DateTime createdAt;

  const BizCard({
    required this.id,
    this.frontImageUrl = '',
    this.backImageUrl = '',
    this.businessName = '',
    this.ownerName = '',
    this.jobTitle = '',
    this.phones = const [],
    this.emails = const [],
    this.address = '',
    this.website = '',
    this.customNote = '',
    required this.createdAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'frontImageUrl': frontImageUrl,
      'backImageUrl': backImageUrl,
      'businessName': businessName,
      'ownerName': ownerName,
      'jobTitle': jobTitle,
      'phones': phones,
      'emails': emails,
      'address': address,
      'website': website,
      'customNote': customNote,
      'createdAt': Timestamp.fromDate(createdAt),
    };
  }

  factory BizCard.fromMap(Map<String, dynamic> map) {
    return BizCard(
      id: map['id'] as String? ?? '',
      frontImageUrl: map['frontImageUrl'] as String? ?? '',
      backImageUrl: map['backImageUrl'] as String? ?? '',
      businessName: map['businessName'] as String? ?? '',
      ownerName: map['ownerName'] as String? ?? '',
      jobTitle: map['jobTitle'] as String? ?? '',
      phones: List<String>.from(map['phones'] as List? ?? []),
      emails: List<String>.from(map['emails'] as List? ?? []),
      address: map['address'] as String? ?? '',
      website: map['website'] as String? ?? '',
      customNote: map['customNote'] as String? ?? '',
      createdAt: map['createdAt'] is Timestamp
          ? (map['createdAt'] as Timestamp).toDate()
          : DateTime.now(),
    );
  }

  BizCard copyWith({
    String? id,
    String? frontImageUrl,
    String? backImageUrl,
    String? businessName,
    String? ownerName,
    String? jobTitle,
    List<String>? phones,
    List<String>? emails,
    String? address,
    String? website,
    String? customNote,
    DateTime? createdAt,
  }) {
    return BizCard(
      id: id ?? this.id,
      frontImageUrl: frontImageUrl ?? this.frontImageUrl,
      backImageUrl: backImageUrl ?? this.backImageUrl,
      businessName: businessName ?? this.businessName,
      ownerName: ownerName ?? this.ownerName,
      jobTitle: jobTitle ?? this.jobTitle,
      phones: phones ?? this.phones,
      emails: emails ?? this.emails,
      address: address ?? this.address,
      website: website ?? this.website,
      customNote: customNote ?? this.customNote,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}
