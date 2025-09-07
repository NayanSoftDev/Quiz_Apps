import 'dart:convert';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../model/flashcard_model.dart';

class FlashcardService {
  static const String _storageKey = 'flashcards';

  // Load sample flashcards
  static Future<List<Flashcard>> loadSampleFlashcards() async {
    final String jsonString = await rootBundle.loadString('assets/sample_flashcards.json');
    final List<dynamic> jsonList = json.decode(jsonString);

    return jsonList.map((json) {
      return Flashcard(
        id: json['id'],
        question: json['question'],
        answer: json['answer'],
        createdAt: DateTime.parse(json['createdAt']),
        updatedAt: DateTime.parse(json['updatedAt']),
      );
    }).toList();
  }

  // Save flashcards to local storage
  static Future<void> saveFlashcards(List<Flashcard> flashcards) async {
    final prefs = await SharedPreferences.getInstance();
    final List<String> flashcardStrings = flashcards.map((flashcard) {
      return json.encode(flashcard.toMap());
    }).toList();

    await prefs.setStringList(_storageKey, flashcardStrings);
  }

  // Load flashcards from local storage
  static Future<List<Flashcard>> loadFlashcards() async {
    final prefs = await SharedPreferences.getInstance();
    final List<String>? flashcardStrings = prefs.getStringList(_storageKey);

    if (flashcardStrings == null || flashcardStrings.isEmpty) {
      return loadSampleFlashcards();
    }

    return flashcardStrings.map((String flashcardString) {
      final Map<String, dynamic> flashcardMap = json.decode(flashcardString);
      return Flashcard.fromMap(flashcardMap);
    }).toList();
  }

  // Add a new flashcard
  static Future<void> addFlashcard(Flashcard flashcard) async {
    final List<Flashcard> flashcards = await loadFlashcards();
    flashcards.add(flashcard);
    await saveFlashcards(flashcards);
  }

  // Update an existing flashcard
  static Future<void> updateFlashcard(Flashcard updatedFlashcard) async {
    final List<Flashcard> flashcards = await loadFlashcards();
    final int index = flashcards.indexWhere((flashcard) => flashcard.id == updatedFlashcard.id);

    if (index != -1) {
      flashcards[index] = updatedFlashcard;
      await saveFlashcards(flashcards);
    }
  }

  // Delete a flashcard
  static Future<void> deleteFlashcard(String id) async {
    final List<Flashcard> flashcards = await loadFlashcards();
    flashcards.removeWhere((flashcard) => flashcard.id == id);
    await saveFlashcards(flashcards);
  }
}