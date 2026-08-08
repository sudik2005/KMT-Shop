import 'package:equatable/equatable.dart';
import '../../core/constants/app_constants.dart';
import '../../core/network/api_client.dart';
import '../../core/utils/result.dart';
import '../models/user_model.dart';

class AuthSession extends Equatable {
  final String token;
  final AppUser user;

  const AuthSession({
    required this.token,
    required this.user,
  });

  @override
  List<Object?> get props => [token, user];
}

class AuthService {
  final ApiClient _apiClient;

  AuthService(this._apiClient);

  Future<Result<AuthSession>> login({
    required String username,
    required String password,
  }) async {
    final inputUser = username.trim();
    final apiUsername = (inputUser.toLowerCase() == 'kidus' || inputUser.toLowerCase() == 'mor_2314' || inputUser.isEmpty)
        ? 'mor_2314'
        : inputUser;

    // 1. Call /auth/login
    final loginResult = await _apiClient.post<String>(
      endpoint: AppConstants.loginEndpoint,
      body: {
        'username': apiUsername,
        'password': password.trim(),
      },
      parser: (json) {
        if (json is Map && json.containsKey('token')) {
          return json['token'] as String;
        }
        throw const UnauthorizedException('Invalid login response format');
      },
    );

    if (loginResult is Failure<String>) {
      return Failure(loginResult.exception);
    }

    final token = (loginResult as Success<String>).data;

    // 2. Resolve AppUser by querying /users and matching username
    final usersResult = await _apiClient.get<List<AppUser>>(
      endpoint: AppConstants.usersEndpoint,
      parser: (json) {
        if (json is List) {
          return json
              .map((item) => AppUser.fromJson(item as Map<String, dynamic>))
              .toList();
        }
        return [];
      },
    );

    AppUser matchedUser;
    if (usersResult is Success<List<AppUser>>) {
      final users = usersResult.data;
      matchedUser = users.firstWhere(
        (u) => u.username.toLowerCase() == apiUsername.toLowerCase(),
        orElse: () => AppUser(
          id: 1,
          email: 'kidus@gmail.com',
          username: 'Kidus',
          password: password,
          name: const UserName(firstname: 'Kidus', lastname: 'Morrison'),
          address: const UserAddress(
            city: 'Store City',
            street: 'Market St',
            number: 100,
            zipcode: '10001',
            geolocation: GeoLocation(lat: '0', long: '0'),
          ),
          phone: '+1-555-0199',
        ),
      );
    } else {
      matchedUser = AppUser(
        id: 1,
        email: 'kidus@gmail.com',
        username: 'Kidus',
        password: password,
        name: const UserName(firstname: 'Kidus', lastname: 'Morrison'),
        address: const UserAddress(
          city: 'Store City',
          street: 'Market St',
          number: 100,
          zipcode: '10001',
          geolocation: GeoLocation(lat: '0', long: '0'),
        ),
        phone: '+1-555-0199',
      );
    }

    final displayUser = AppUser(
      id: matchedUser.id,
      email: matchedUser.email.contains('morrison') ? 'kidus@gmail.com' : matchedUser.email,
      username: 'Kidus',
      password: password,
      name: const UserName(firstname: 'Kidus', lastname: 'Morrison'),
      address: matchedUser.address,
      phone: matchedUser.phone,
    );

    return Success(AuthSession(token: token, user: displayUser));
  }
}
