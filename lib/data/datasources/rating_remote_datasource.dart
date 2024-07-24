import 'package:dartz/dartz.dart';
import 'package:fath_school/core/constants/variables.dart';
import 'package:fath_school/data/datasources/auth_local_datasource.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

class RatingRemoteDatasource {
  Future<Either<String, String>> addRating(
    int rating,
    String comment,
  ) async {
    final authData = await AuthLocalDatasource().getAuthData();
    final url = Uri.parse('${Variables.baseUrl}/api/rate-teacher');
    final headers = {
      'Accept': 'application/json',
      'Authorization': 'Bearer ${authData?.token}',
    };

    var request = http.MultipartRequest('POST', url);

    request.headers.addAll(headers);
    request.fields['rating'] = rating.toString();
    request.fields['comment'] = comment;

    http.StreamedResponse response = await request.send();

    if (response.statusCode == 200) {
      final responseBody = await response.stream.bytesToString();
      final responseJson = jsonDecode(responseBody);
      final message = responseJson['message'] ?? 'Rating added successfully';
      return Right(message);
    } else {
      final responseBody = await response.stream.bytesToString();
      final responseJson = jsonDecode(responseBody);
      final error = responseJson['message'] ?? 'Failed to add rating';
      return Left(error);
    }
  }
}
