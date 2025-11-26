import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/amiibo_model.dart';

class AmiiboApi {
  static const String url = "https://www.amiiboapi.com/api/amiibo";

  static Future<List<Amiibo>> getAllAmiibo() async {
    final response = await http.get(Uri.parse(url));
    final jsonData = json.decode(response.body)["amiibo"];
    return jsonData.map<Amiibo>((e) => Amiibo.fromJson(e)).toList();
  }

  static Future<Amiibo> getAmiiboByHead(String head) async {
    final response = await http.get(Uri.parse("$url/?head=$head"));
    final jsonData = json.decode(response.body)["amiibo"][0];
    return Amiibo.fromJson(jsonData);
  }
}
