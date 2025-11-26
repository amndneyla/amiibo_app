import 'package:flutter/material.dart';
import '../models/amiibo_model.dart';
import '../local/hive_boxes.dart';
import 'package:hive_flutter/hive_flutter.dart';

class DetailScreen extends StatefulWidget {
  final Amiibo amiibo;

  DetailScreen({required this.amiibo});

  @override
  _DetailScreenState createState() => _DetailScreenState();
}

class _DetailScreenState extends State<DetailScreen> {
  late Box favoriteBox;

  @override
  void initState() {
    super.initState();
    favoriteBox = Hive.box(HiveBoxes.favoriteBox);
  }

  bool isFavorite(String head) {
    return favoriteBox.values.contains(head);
  }

  void toggleFavorite(String head) {
    if (isFavorite(head)) {
      int index = favoriteBox.values.toList().indexOf(head);
      favoriteBox.deleteAt(index);
    } else {
      favoriteBox.add(head);
    }
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    var a = widget.amiibo;

    return Scaffold(
      appBar: AppBar(
        title: Text("Amiibo Details"),
        actions: [
          IconButton(
            icon: Icon(
              isFavorite(a.head) ? Icons.favorite : Icons.favorite_border,
              color: Colors.red,
            ),
            onPressed: () => toggleFavorite(a.head),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(16),
        child: Container(
          padding: EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.95),
            borderRadius: BorderRadius.circular(12),
            boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 6)],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: Image.network(a.image, height: 200),
                ),
              ),
              SizedBox(height: 20),
              Text(
                a.name,
                style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
              ),
              SizedBox(height: 10),
              detailRow("Amiibo Series", a.amiiboSeries),
              detailRow("Character", a.character),
              detailRow("Game Series", a.gameSeries),
              detailRow("Type", a.type),
              detailRow("Head", a.head),
              detailRow("Tail", a.tail),
              SizedBox(height: 15),
              Text(
                "Release Dates",
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              detailRow("Australia", a.release['au'] ?? "-"),
              detailRow("Europe", a.release['eu'] ?? "-"),
              detailRow("Japan", a.release['jp'] ?? "-"),
              detailRow("North America", a.release['na'] ?? "-"),
            ],
          ),
        ),
      ),
    );
  }

  Widget detailRow(String label, String value) {
    return Padding(
      padding: EdgeInsets.only(bottom: 6),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label),
          Text(value, style: TextStyle(fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }
}
