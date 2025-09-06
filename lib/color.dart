import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:share_plus/share_plus.dart';

class ColorHome extends StatefulWidget {
  const ColorHome({super.key});

  @override
  State<ColorHome> createState() => _ColorHomeState();
}

class _ColorHomeState extends State<ColorHome> {
  Color _currentColor = Colors.blue;
  bool _isLocked = false;
  final List<Color> _favorites = [];
  final List<Color> _history = [];


  void _generateRandomColor() {
    if (_isLocked) return;
    final random = Random();
    final newColor = Color.fromARGB(
      255,
      random.nextInt(256),
      random.nextInt(256),
      random.nextInt(256),
    );
    setState(() {
      _currentColor = newColor;
      _history.insert(0, newColor);
      if (_history.length > 5) _history.removeLast();
    });
  }

  String _colorToHex(Color color) {
    final a = (color.a * 255.0).round() & 0xff;
    final r = (color.r * 255.0).round() & 0xff;
    final g = (color.g * 255.0).round() & 0xff;
    final b = (color.b * 255.0).round() & 0xff;

    return '#'
            '${a.toRadixString(16).padLeft(2, '0')}'
            '${r.toRadixString(16).padLeft(2, '0')}'
            '${g.toRadixString(16).padLeft(2, '0')}'
            '${b.toRadixString(16).padLeft(2, '0')}'
        .toUpperCase();
  }

  void _copyHex() {
    final hex = _colorToHex(_currentColor);
    Clipboard.setData(ClipboardData(text: hex));
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(const SnackBar(content: Text("Copied to clipboard!")));
  }

  void _saveFavorite() {
    setState(() {
      if (!_favorites.contains(_currentColor)) {
        _favorites.add(_currentColor);
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text("Added to favorites!")));
      }
    });
  }

  Color _textColor(Color background) {
    return background.computeLuminance() > 0.5 ? Colors.black : Colors.white;
  }

  void _shareColor() {
    final hex = _colorToHex(_currentColor);
    Share.share("Check out this color: $hex");
  }

  @override
  Widget build(BuildContext context) {
    final textColor = _textColor(_currentColor);

    return Scaffold(
      appBar: AppBar(
        title: const Text("Color Picker"),
        actions: [
          IconButton(
            icon: Icon(_isLocked ? Icons.lock : Icons.lock_open),
            onPressed: () => setState(() => _isLocked = !_isLocked),
          ),
          IconButton(icon: const Icon(Icons.share), onPressed: _shareColor),
        ],
      ),
      body: AnimatedContainer(
        duration: const Duration(milliseconds: 500),
        color: _currentColor,
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              GestureDetector(
                onTap: _copyHex,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      _colorToHex(_currentColor),
                      style: TextStyle(
                        fontSize: 40,
                        fontWeight: FontWeight.bold,
                        color: textColor,
                      ),
                    ),
                    const SizedBox(width: 10),
                    InkWell(
                      onTap: _copyHex,
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.copy, size: 15, color: textColor),
                          const SizedBox(width: 5),
                          Text(
                            "Copy Hex Code",
                            style: TextStyle(fontSize: 16, color: textColor),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 20),
              ElevatedButton(
                onPressed: _generateRandomColor,
                child: const Text("Generate Color"),
              ),
              const SizedBox(height: 10),
              ElevatedButton(
                onPressed: _saveFavorite,
                child: const Text("Save Favorite"),
              ),
              const SizedBox(height: 30),

              if (_favorites.isNotEmpty) ...[
                const Text("Favorites:", style: TextStyle(fontSize: 20)),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 8,
                  children: _favorites
                      .map((c) => Container(width: 40, height: 40, color: c))
                      .toList(),
                ),
              ],

              const SizedBox(height: 30),

              if (_history.isNotEmpty) ...[
                const Text("History:", style: TextStyle(fontSize: 20)),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 8,
                  children: _history
                      .map((c) => Container(width: 40, height: 40, color: c))
                      .toList(),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
