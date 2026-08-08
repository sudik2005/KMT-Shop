import 'package:equatable/equatable.dart';

class GeoLocation extends Equatable {
  final String lat;
  final String long;

  const GeoLocation({
    required this.lat,
    required this.long,
  });

  factory GeoLocation.fromJson(Map<String, dynamic> json) {
    return GeoLocation(
      lat: json['lat']?.toString() ?? '',
      long: json['long']?.toString() ?? '',
    );
  }

  Map<String, dynamic> toJson() => {'lat': lat, 'long': long};

  @override
  List<Object?> get props => [lat, long];
}

class UserAddress extends Equatable {
  final String city;
  final String street;
  final int number;
  final String zipcode;
  final GeoLocation geolocation;

  const UserAddress({
    required this.city,
    required this.street,
    required this.number,
    required this.zipcode,
    required this.geolocation,
  });

  factory UserAddress.fromJson(Map<String, dynamic> json) {
    return UserAddress(
      city: json['city'] as String? ?? '',
      street: json['street'] as String? ?? '',
      number: (json['number'] as num?)?.toInt() ?? 0,
      zipcode: json['zipcode'] as String? ?? '',
      geolocation: json['geolocation'] != null && json['geolocation'] is Map<String, dynamic>
          ? GeoLocation.fromJson(json['geolocation'] as Map<String, dynamic>)
          : const GeoLocation(lat: '', long: ''),
    );
  }

  Map<String, dynamic> toJson() => {
        'city': city,
        'street': street,
        'number': number,
        'zipcode': zipcode,
        'geolocation': geolocation.toJson(),
      };

  String get formattedAddress => '$number $street, $city, $zipcode';

  @override
  List<Object?> get props => [city, street, number, zipcode, geolocation];
}

class UserName extends Equatable {
  final String firstname;
  final String lastname;

  const UserName({
    required this.firstname,
    required this.lastname,
  });

  factory UserName.fromJson(Map<String, dynamic> json) {
    return UserName(
      firstname: json['firstname'] as String? ?? '',
      lastname: json['lastname'] as String? ?? '',
    );
  }

  Map<String, dynamic> toJson() => {
        'firstname': firstname,
        'lastname': lastname,
      };

  String get fullName => '$firstname $lastname'.trim();

  @override
  List<Object?> get props => [firstname, lastname];
}

class AppUser extends Equatable {
  final int id;
  final String email;
  final String username;
  final String password;
  final UserName name;
  final UserAddress address;
  final String phone;

  const AppUser({
    required this.id,
    required this.email,
    required this.username,
    required this.password,
    required this.name,
    required this.address,
    required this.phone,
  });

  factory AppUser.fromJson(Map<String, dynamic> json) {
    return AppUser(
      id: (json['id'] as num?)?.toInt() ?? 0,
      email: json['email'] as String? ?? '',
      username: json['username'] as String? ?? '',
      password: json['password'] as String? ?? '',
      name: json['name'] != null && json['name'] is Map<String, dynamic>
          ? UserName.fromJson(json['name'] as Map<String, dynamic>)
          : const UserName(firstname: '', lastname: ''),
      address: json['address'] != null && json['address'] is Map<String, dynamic>
          ? UserAddress.fromJson(json['address'] as Map<String, dynamic>)
          : const UserAddress(
              city: '',
              street: '',
              number: 0,
              zipcode: '',
              geolocation: GeoLocation(lat: '', long: ''),
            ),
      phone: json['phone'] as String? ?? '',
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'email': email,
        'username': username,
        'password': password,
        'name': name.toJson(),
        'address': address.toJson(),
        'phone': phone,
      };

  @override
  List<Object?> get props => [id, email, username, password, name, address, phone];
}
