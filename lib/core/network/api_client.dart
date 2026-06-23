import '../constants/app_constants.dart';

class ApiClient {
  final String baseUrl;

  ApiClient({this.baseUrl = AppConstants.baseUrl});

  // HTTP methods will be added once an http package (e.g. dio) is added.
}
