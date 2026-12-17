class CustomerProfile {
  final String name;
  final String phone;
  final String district;
  final String address;
  final String avatar;
  final String username;
  final String gender;
  final String dob;
  final String email;

  const CustomerProfile({
    this.name = '',
    this.phone = '',
    this.district = '',
    this.address = '',
    this.avatar = '',
    this.username = '',
    this.gender = 'Male',
    this.dob = '06/15/1998',
    this.email = '',
  });

  CustomerProfile copyWith({
    String? name,
    String? phone,
    String? district,
    String? address,
    String? avatar,
    String? username,
    String? gender,
    String? dob,
    String? email,
  }) => CustomerProfile(
    name: name ?? this.name,
    phone: phone ?? this.phone,
    district: district ?? this.district,
    address: address ?? this.address,
    avatar: avatar ?? this.avatar,
    username: username ?? this.username,
    gender: gender ?? this.gender,
    dob: dob ?? this.dob,
    email: email ?? this.email,
  );

  factory CustomerProfile.fromJson(Map<String, dynamic> map) => CustomerProfile(
    name: (map['name'] as String?) ?? '',
    phone: (map['phone'] as String?) ?? '',
    district: (map['district'] as String?) ?? '',
    address: (map['address'] as String?) ?? '',
    avatar: (map['avatar'] as String?) ?? '',
    username: (map['username'] as String?) ?? '',
    gender: (map['gender'] as String?) ?? 'Male',
    dob: (map['dob'] as String?) ?? '06/15/1998',
    email: (map['email'] as String?) ?? '',
  );

  Map<String, dynamic> toJson() => {
    'name': name,
    'phone': phone,
    'district': district,
    'address': address,
    'avatar': avatar,
    'username': username,
    'gender': gender,
    'dob': dob,
    'email': email,
  };
}
