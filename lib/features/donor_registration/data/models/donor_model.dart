class DonorModel {
  final String donorId;         // Firebase UID — Firestore document ID
  final String donorDisplayId;  // Human-readable ID shown on card: DOIT-XXXXXXXX
  final String name;
  final String bloodGroup;
  final int age;
  final String phone;
  final String email;
  final String location;
  final String lastDonationDate;
  final bool isAvailable;
  final DateTime registeredAt;  // When the donor registration was completed
  final String panchayat;
  final String constituency;
  final String district;
  final String state;

  DonorModel({
    required this.donorId,
    required this.donorDisplayId,
    required this.name,
    required this.bloodGroup,
    required this.age,
    required this.phone,
    required this.email,
    required this.location,
    required this.lastDonationDate,
    required this.isAvailable,
    DateTime? registeredAt,
    this.panchayat = '',
    this.constituency = '',
    this.district = '',
    this.state = '',
  }) : registeredAt = registeredAt ?? DateTime.now();

  /// Generates a unique human-readable donor ID.
  ///
  /// Format: `DOIT-<XXXXXXXX>` — first 8 chars of UID, uppercase.
  ///
  /// Example: `DOIT-A3F9C201`
  static String generateDisplayId(String uid) {
    final shortId = uid.length >= 8
        ? uid.substring(0, 8).toUpperCase()
        : uid.toUpperCase().padRight(8, '0');
    return 'DOIT-$shortId';
  }

  /// Calculates the card validity date: 3 years from [registeredAt].
  ///
  /// Returns a formatted string like `06/2028`.
  String get validTill {
    final expiry = DateTime(
      registeredAt.year + 3,
      registeredAt.month,
    );
    final month = expiry.month.toString().padLeft(2, '0');
    return '$month/${expiry.year}';
  }

  /// Checks if less than 3 months (90 days) have elapsed since [lastDonationDate].
  /// Returns true if the user donated recently (within 3 months) and should be warned.
  bool get hasDonatedRecently {
    if (lastDonationDate.isEmpty || lastDonationDate == "Never or N/A") {
      return false;
    }
    try {
      final parts = lastDonationDate.split('/');
      if (parts.length == 3) {
        final day = int.parse(parts[0]);
        final month = int.parse(parts[1]);
        final year = int.parse(parts[2]);
        final lastDonation = DateTime(year, month, day);
        // Compare dates ignoring time differences
        final today = DateTime(DateTime.now().year, DateTime.now().month, DateTime.now().day);
        final donationDate = DateTime(lastDonation.year, lastDonation.month, lastDonation.day);
        final difference = today.difference(donationDate).inDays;
        return difference < 90;
      }
    } catch (_) {
      // ignore
    }
    return false;
  }

  /// Gets the remaining days until 3 months from last donation date.
  int get daysUntilNextEligibleDonation {
    if (lastDonationDate.isEmpty || lastDonationDate == "Never or N/A") {
      return 0;
    }
    try {
      final parts = lastDonationDate.split('/');
      if (parts.length == 3) {
        final day = int.parse(parts[0]);
        final month = int.parse(parts[1]);
        final year = int.parse(parts[2]);
        final lastDonation = DateTime(year, month, day);
        final today = DateTime(DateTime.now().year, DateTime.now().month, DateTime.now().day);
        final donationDate = DateTime(lastDonation.year, lastDonation.month, lastDonation.day);
        final difference = today.difference(donationDate).inDays;
        final remaining = 90 - difference;
        return remaining > 0 ? remaining : 0;
      }
    } catch (_) {
      // ignore
    }
    return 0;
  }


  // Helper method to create a copy with updated fields
  DonorModel copyWith({
    String? donorId,
    String? donorDisplayId,
    String? name,
    String? bloodGroup,
    int? age,
    String? phone,
    String? email,
    String? location,
    String? lastDonationDate,
    bool? isAvailable,
    DateTime? registeredAt,
    String? panchayat,
    String? constituency,
    String? district,
    String? state,
  }) {
    return DonorModel(
      donorId: donorId ?? this.donorId,
      donorDisplayId: donorDisplayId ?? this.donorDisplayId,
      name: name ?? this.name,
      bloodGroup: bloodGroup ?? this.bloodGroup,
      age: age ?? this.age,
      phone: phone ?? this.phone,
      email: email ?? this.email,
      location: location ?? this.location,
      lastDonationDate: lastDonationDate ?? this.lastDonationDate,
      isAvailable: isAvailable ?? this.isAvailable,
      registeredAt: registeredAt ?? this.registeredAt,
      panchayat: panchayat ?? this.panchayat,
      constituency: constituency ?? this.constituency,
      district: district ?? this.district,
      state: state ?? this.state,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'donorId': donorId,
      'donorDisplayId': donorDisplayId,
      'name': name,
      'bloodGroup': bloodGroup,
      'age': age,
      'phone': phone,
      'email': email,
      'location': location,
      'lastDonationDate': lastDonationDate,
      'isAvailable': isAvailable,
      'registeredAt': registeredAt.toIso8601String(),
      'panchayat': panchayat,
      'constituency': constituency,
      'district': district,
      'state': state,
    };
  }

  factory DonorModel.fromMap(Map<String, dynamic> map) {
    final uid = map['donorId'] ?? '';
    final locationStr = map['location'] ?? '';

    // Parse location parts robustly
    final parts = locationStr.split(',').map((e) => e.trim()).toList();
    String panchayat = map['panchayat'] ?? '';
    String constituency = map['constituency'] ?? '';
    String district = map['district'] ?? '';
    String state = map['state'] ?? '';

    if (panchayat.isEmpty && constituency.isEmpty && district.isEmpty && state.isEmpty) {
      if (parts.length == 4) {
        panchayat = parts[0];
        constituency = parts[1];
        district = parts[2];
        state = parts[3];
      } else if (parts.length == 3) {
        constituency = parts[0];
        district = parts[1];
        state = parts[2];
      } else if (parts.length == 2) {
        constituency = parts[0];
        state = parts[1];
      }
    }

    return DonorModel(
      donorId: uid,
      // Backwards-compat: generate if field missing
      donorDisplayId: map['donorDisplayId'] ?? DonorModel.generateDisplayId(uid),
      name: map['name'] ?? '',
      bloodGroup: map['bloodGroup'] ?? '',
      age: map['age'] is int
          ? map['age']
          : (int.tryParse(map['age']?.toString() ?? '') ?? 0),
      phone: map['phone'] ?? '',
      email: map['email'] ?? '',
      location: locationStr,
      lastDonationDate: map['lastDonationDate'] ?? '',
      isAvailable: map['isAvailable'] ?? false,
      // Parse stored ISO string; fall back to now for old docs
      registeredAt: map['registeredAt'] != null
          ? DateTime.tryParse(map['registeredAt'].toString()) ?? DateTime.now()
          : DateTime.now(),
      panchayat: panchayat,
      constituency: constituency,
      district: district,
      state: state,
    );
  }
}
