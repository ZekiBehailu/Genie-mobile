/// Address model for user addresses
class Address {
  final String id;
  final String title;
  final String address;
  final String additionalInfo;
  final String zipCode;
  final String city;
  final String state;
  final String country;
  final bool isDefault;

  const Address({
    required this.id,
    required this.title,
    required this.address,
    this.additionalInfo = '',
    this.zipCode = '',
    this.city = '',
    this.state = '',
    this.country = '',
    this.isDefault = false,
  });

  factory Address.fromJson(Map<String, dynamic> json) {
    return Address(
      id: json['id'] as String,
      title: json['title'] as String? ?? '',
      address: json['address'] as String? ?? '',
      additionalInfo: json['additionalInfo'] as String? ?? '',
      zipCode: json['zipCode'] as String? ?? '',
      city: json['city'] as String? ?? '',
      state: json['state'] as String? ?? '',
      country: json['country'] as String? ?? '',
      isDefault: json['isDefault'] as bool? ?? false,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'address': address,
      'additionalInfo': additionalInfo,
      'zipCode': zipCode,
      'city': city,
      'state': state,
      'country': country,
      'isDefault': isDefault,
    };
  }

  Address copyWith({
    String? id,
    String? title,
    String? address,
    String? additionalInfo,
    String? zipCode,
    String? city,
    String? state,
    String? country,
    bool? isDefault,
  }) {
    return Address(
      id: id ?? this.id,
      title: title ?? this.title,
      address: address ?? this.address,
      additionalInfo: additionalInfo ?? this.additionalInfo,
      zipCode: zipCode ?? this.zipCode,
      city: city ?? this.city,
      state: state ?? this.state,
      country: country ?? this.country,
      isDefault: isDefault ?? this.isDefault,
    );
  }

  /// Get formatted address for display
  String get fullAddress {
    final parts = [
      address,
      if (additionalInfo.isNotEmpty) additionalInfo,
      if (city.isNotEmpty) city,
      if (state.isNotEmpty) state,
      if (zipCode.isNotEmpty) zipCode,
      if (country.isNotEmpty) country,
    ];
    return parts.join(', ');
  }
}

/// User model for API data
class UserModel {
  final String id;
  final String email;
  final String username;
  final String firstName;
  final String lastName;
  final String avatar;
  final int wishBalance;
  final String? lastSignIn;
  final int followersCount;
  final int followingsCount;
  final int notificationsCount;
  final List<Address> addresses;

  const UserModel({
    required this.id,
    required this.email,
    required this.username,
    required this.firstName,
    required this.lastName,
    this.avatar = '',
    this.wishBalance = 0,
    this.lastSignIn,
    this.followersCount = 0,
    this.followingsCount = 0,
    this.notificationsCount = 0,
    this.addresses = const [],
  });

  /// Get full name
  String get fullName => '$firstName $lastName';

  /// Get username with @ prefix
  String get displayUsername => '@$username';

  /// Get initials for avatar fallback
  String get initials {
    final first = firstName.isNotEmpty ? firstName[0] : '';
    final last = lastName.isNotEmpty ? lastName[0] : '';
    return (first + last).toUpperCase();
  }

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      id: json['id'] as String? ?? '',
      email: json['email'] as String? ?? '',
      username: json['username'] as String? ?? '',
      firstName: json['firstName'] as String? ?? '',
      lastName: json['lastName'] as String? ?? '',
      avatar: json['avatar'] as String? ?? '',
      wishBalance: json['wishBalance'] as int? ?? 0,
      lastSignIn: json['lastSignIn'] as String?,
      followersCount: json['followersCount'] as int? ?? 0,
      followingsCount: json['followingsCount'] as int? ?? 0,
      notificationsCount: json['notificationsCount'] as int? ?? 0,
      addresses: (json['addresses'] as List<dynamic>?)
              ?.map((a) => Address.fromJson(a as Map<String, dynamic>))
              .toList() ??
          [],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'email': email,
      'username': username,
      'firstName': firstName,
      'lastName': lastName,
      'avatar': avatar,
      'wishBalance': wishBalance,
      'lastSignIn': lastSignIn,
      'followersCount': followersCount,
      'followingsCount': followingsCount,
      'notificationsCount': notificationsCount,
      'addresses': addresses.map((a) => a.toJson()).toList(),
    };
  }

  UserModel copyWith({
    String? id,
    String? email,
    String? username,
    String? firstName,
    String? lastName,
    String? avatar,
    int? wishBalance,
    String? lastSignIn,
    int? followersCount,
    int? followingsCount,
    int? notificationsCount,
    List<Address>? addresses,
  }) {
    return UserModel(
      id: id ?? this.id,
      email: email ?? this.email,
      username: username ?? this.username,
      firstName: firstName ?? this.firstName,
      lastName: lastName ?? this.lastName,
      avatar: avatar ?? this.avatar,
      wishBalance: wishBalance ?? this.wishBalance,
      lastSignIn: lastSignIn ?? this.lastSignIn,
      followersCount: followersCount ?? this.followersCount,
      followingsCount: followingsCount ?? this.followingsCount,
      notificationsCount: notificationsCount ?? this.notificationsCount,
      addresses: addresses ?? this.addresses,
    );
  }
}
