import 'package:dio/dio.dart';

class ApiService {
  static const String baseUrl = 'https://api.mytravaly.com/public/v1/';
  static const String authToken = '71523fdd8d26f585315b4233e39d9263';

  late final Dio _dio;
  String? _visitorToken;
  bool _isRegistering = false;
  bool _registrationComplete = false;

  ApiService() {
    _dio = Dio(
      BaseOptions(
        baseUrl: baseUrl,
        connectTimeout: const Duration(seconds: 30),
        receiveTimeout: const Duration(seconds: 30),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
      ),
    );
    // Do NOT auto-register; require explicit call at app/session start.
  }

  /// Registers device; must be called at startup BEFORE API calls.
  Future<bool> registerDevice() async {
    if (_isRegistering) {
      while (_isRegistering) {
        await Future.delayed(const Duration(milliseconds: 100));
      }
      return _registrationComplete;
    }
    if (_registrationComplete && _visitorToken != null) return true;

    _isRegistering = true;
    try {
      print('\n📱 Registering device...');
      final response = await _dio.post(
        '',
        data: {
          "action": "deviceRegister",
          "deviceRegister": {
            "deviceModel": "Flutter",
            "deviceFingerprint": "Flutter/Generic",
            "deviceBrand": "Flutter",
            "deviceId": "FLUTTER_${DateTime.now().millisecondsSinceEpoch}",
            "deviceName": "Flutter_App",
            "deviceManufacturer": "Flutter",
            "deviceProduct": "FlutterApp",
            "deviceSerialNumber": "unknown"
          }
        },
        options: Options(
          headers: {'authtoken': authToken},
        ),
      );
      if (response.statusCode == 201 && response.data['status'] == true) {
        _visitorToken = response.data['data']['visitorToken'];
        _registrationComplete = true;
        print('✅ visitorToken: $_visitorToken');
        return true;
      }
      print('❌ Registration failed: ${response.data}');
      return false;
    } catch (e) {
      print('❌ Device registration error: $e');
      return false;
    } finally {
      _isRegistering = false;
    }
  }

  /// ASSERT registration before hotel requests
  Future<void> _ensureRegistered() async {
    if (!_registrationComplete || _visitorToken == null) {
      final ok = await registerDevice();
      if (!ok) throw Exception('Could not get visitorToken, cannot continue.');
    }
  }

  /// Hotel List - requires visitorToken
  Future<Response> getHotels({int limit = 10}) async {
    await _ensureRegistered();
    return await _dio.post(
      '',
      data: {
        "action": "popularStay",
        "popularStay": {
          "limit": limit > 10 ? 10 : limit,
          "entityType": "Any",
          "filter": {
            "searchType": "byRandom",
            "searchTypeInfo": {"country": "India"},
          },
          "currency": "INR"
        }
      },
      options: Options(
        headers: {
          'authtoken': authToken,
          'visitortoken': _visitorToken!,
        },
      ),
    );
  }

  /// Search - requires visitorToken
  Future<Response> searchHotels({required String query, int limit = 10}) async {
    await _ensureRegistered();
    // First, searchAutoComplete
    final autoCompleteResp = await _dio.post(
      '',
      data: {
        "action": "searchAutoComplete",
        "searchAutoComplete": {
          "inputText": query,
          "searchType": ["byCity", "byState", "byCountry", "byPropertyName"],
          "limit": limit
        }
      },
      options: Options(
        headers: {
          'authtoken': authToken,
          'visitortoken': _visitorToken!,
        },
      ),
    );
    // Use suggestions logic as you need; example fallback:
    return await _dio.post(
      '',
      data: {
        "action": "popularStay",
        "popularStay": {
          "limit": limit > 10 ? 10 : limit,
          "entityType": "Any",
          "filter": {
            "searchType": "byRandom",
            "searchTypeInfo": {"country": "India"},
          },
          "currency": "INR"
        }
      },
      options: Options(
        headers: {
          'authtoken': authToken,
          'visitortoken': _visitorToken!,
        },
      ),
    );
  }

  /// Single hotel details - requires visitorToken
  Future<Response> getHotelById(String id) async {
    await _ensureRegistered();
    return await _dio.post(
      '',
      data: {
        "action": "getHotelDetails",
        "propertyCode": id,
      },
      options: Options(
        headers: {
          'authtoken': authToken,
          'visitortoken': _visitorToken!,
        },
      ),
    );
  }

  /// Return visitorToken for debugging/info
  String? get visitorToken => _visitorToken;
}
