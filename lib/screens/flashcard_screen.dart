import 'package:flutter/material.dart';
import '../model/flashcard_model.dart';

import '../services/flashcard_service.dart';
import '../widgets/flashcard_widget.dart';
import 'flashcard_edit_screen.dart';

class FlashcardScreen extends StatefulWidget {
  const FlashcardScreen({super.key});

  @override
  State<FlashcardScreen> createState() => _FlashcardScreenState();
}

class _FlashcardScreenState extends State<FlashcardScreen> {
  int _currentIndex = 0;
  final PageController _pageController = PageController();
  List<Flashcard> _flashcards = [];

  @override
  void initState() {
    super.initState();
    _loadFlashcards();
  }

  Future<void> _loadFlashcards() async {
    final flashcards = await FlashcardService.loadFlashcards();
    setState(() {
      _flashcards = flashcards;
    });
  }

  void _nextCard() {
    if (_currentIndex < _flashcards.length - 1) {
      setState(() {
        _currentIndex++;
      });
      _pageController.animateToPage(
        _currentIndex,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
    }
  }

  void _previousCard() {
    if (_currentIndex > 0) {
      setState(() {
        _currentIndex--;
      });
      _pageController.animateToPage(
        _currentIndex,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
    }
  }

  void _addFlashcard() async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => const FlashcardEditScreen(),
      ),
    );

    if (result != null && result is Flashcard) {
      await FlashcardService.addFlashcard(result);
      await _loadFlashcards();

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Flashcard added successfully'),
          duration: Duration(seconds: 2),
        ),
      );
    }
  }

  void _editFlashcard() async {
    if (_flashcards.isEmpty) return;

    final result = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => FlashcardEditScreen(
          flashcard: _flashcards[_currentIndex],
        ),
      ),
    );

    if (result != null && result is Flashcard) {
      await FlashcardService.updateFlashcard(result);
      await _loadFlashcards();

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Flashcard updated successfully'),
          duration: Duration(seconds: 2),
        ),
      );
    }
  }

  void _deleteFlashcard() {
    if (_flashcards.isEmpty) return;

    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Delete Flashcard'),
          content: const Text('Are you sure you want to delete this flashcard?'),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () async {
                await FlashcardService.deleteFlashcard(_flashcards[_currentIndex].id);
                await _loadFlashcards();

                if (_currentIndex >= _flashcards.length && _flashcards.isNotEmpty) {
                  _currentIndex = _flashcards.length - 1;
                } else if (_flashcards.isEmpty) {
                  _currentIndex = 0;
                }

                Navigator.of(context).pop();

                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Flashcard deleted'),
                    duration: Duration(seconds: 2),
                  ),
                );
              },
              child: const Text('Delete', style: TextStyle(color: Colors.red)),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Flashcards', style: TextStyle(fontWeight: FontWeight.w600)),
        backgroundColor: Colors.white,
        foregroundColor: Colors.blue,
        elevation: 1,
        actions: [
          IconButton(
            icon: const Icon(Icons.add, size: 28),
            onPressed: _addFlashcard,
            tooltip: 'Add Flashcard',
          ),
        ],
      ),
      body: _flashcards.isEmpty
          ? Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.lightbulb_outline, size: 64, color: Colors.grey),
            const SizedBox(height: 24),
            const Text(
              'No flashcards yet!',
              style: TextStyle(fontSize: 20, color: Colors.grey, fontWeight: FontWeight.w500),
            ),
            const SizedBox(height: 12),
            const Text(
              'Add your first flashcard to get started',
              style: TextStyle(color: Colors.grey),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 32),
            ElevatedButton(
              onPressed: _addFlashcard,
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.blue,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: const Text('Create First Flashcard', style: TextStyle(fontSize: 16)),
            ),
          ],
        ),
      )
          : Column(
        children: [
          // Progress indicator
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  '${_currentIndex + 1} of ${_flashcards.length}',
                  style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w500, color: Colors.blue),
                ),
                IconButton(
                  icon: const Icon(Icons.delete_outline, size: 24),
                  onPressed: _deleteFlashcard,
                  tooltip: 'Delete Flashcard',
                  color: Colors.grey,
                ),
              ],
            ),
          ),

          // Flashcards area
          Expanded(
            child: PageView.builder(
              controller: _pageController,
              itemCount: _flashcards.length,
              onPageChanged: (index) {
                setState(() {
                  _currentIndex = index;
                });
              },
              itemBuilder: (context, index) {
                return Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                  child: FlashcardWidget(flashcard: _flashcards[index]),
                );
              },
            ),
          ),

          // Navigation buttons
          Container(
            padding: const EdgeInsets.all(20),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                ElevatedButton(
                  onPressed: _previousCard,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.white,
                    foregroundColor: Colors.blue,
                    padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                      side: const BorderSide(color: Colors.blue),
                    ),
                  ),
                  child: const Row(
                    children: [
                      Icon(Icons.arrow_back, size: 20),
                      SizedBox(width: 8),
                      Text('Previous', style: TextStyle(fontSize: 16)),
                    ],
                  ),
                ),
                ElevatedButton(
                  onPressed: _editFlashcard,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.white,
                    foregroundColor: Colors.blue,
                    padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                      side: const BorderSide(color: Colors.blue),
                    ),
                  ),
                  child: const Row(
                    children: [
                      Icon(Icons.edit, size: 20),
                      SizedBox(width: 8),
                      Text('Edit', style: TextStyle(fontSize: 16)),
                    ],
                  ),
                ),
                ElevatedButton(
                  onPressed: _nextCard,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.blue,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: const Row(
                    children: [
                      Text('Next', style: TextStyle(fontSize: 16)),
                      SizedBox(width: 8),
                      Icon(Icons.arrow_forward, size: 20),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }
}