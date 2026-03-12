import 'dart:convert';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/ambience.dart';

class AmbienceRepository {
  Future<List<Ambience>> getAmbiences() async {
    try {
      final String response =
          await rootBundle.loadString('assets/data/ambiences.json');
      final data = await json.decode(response) as List<dynamic>;
      return data.map((json) => Ambience.fromJson(json)).toList();
    } catch (e) {
      print('Error loading ambiences: $e');
      return [];
    }
  }
}

final ambienceRepositoryProvider = Provider<AmbienceRepository>((ref) {
  return AmbienceRepository();
});

final ambiencesProvider = FutureProvider<List<Ambience>>((ref) async {
  final repository = ref.read(ambienceRepositoryProvider);
  return repository.getAmbiences();
});
