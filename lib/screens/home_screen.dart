import 'package:flutter/material.dart';
import '../services/amiibo_api.dart';
import '../models/amiibo_model.dart';
import 'detail_screen.dart';
import '../local/hive_boxes.dart';
import 'package:hive_flutter/hive_flutter.dart';

class HomeScreen extends StatefulWidget {
  @override
  _HomeScreenState createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  late Future<List<Amiibo>> futureAmiibo;
  var favoriteBox = Hive.box(HiveBoxes.favoriteBox);

  bool isRefreshing = false;

  @override
  void initState() {
    super.initState();
    futureAmiibo = AmiiboApi.getAllAmiibo();
  }

  Future<void> pullToRefresh() async {
    setState(() => isRefreshing = true);

    await Future.delayed(Duration(milliseconds: 800));

    setState(() {
      futureAmiibo = AmiiboApi.getAllAmiibo();
      isRefreshing = false;
    });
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
    return Scaffold(
      appBar: AppBar(title: Text("Nintendo Amiibo List")),

      body: RefreshIndicator(
        onRefresh: pullToRefresh,
        color: Colors.blue,
        child: isRefreshing
            ? Center(child: CircularProgressIndicator())
            : FutureBuilder<List<Amiibo>>(
                future: futureAmiibo,
                builder: (context, snapshot) {
                  if (!snapshot.hasData) {
                    return Center(child: CircularProgressIndicator());
                  }

                  var list = snapshot.data!;

                  return ListView.builder(
                    padding: EdgeInsets.all(12),
                    itemCount: list.length,
                    itemBuilder: (context, i) {
                      var a = list[i];

                      return Container(
                        margin: EdgeInsets.only(bottom: 12),
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.9),
                          borderRadius: BorderRadius.circular(12),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black12,
                              blurRadius: 6,
                              offset: Offset(0, 3),
                            ),
                          ],
                        ),
                        child: ListTile(
                          contentPadding: EdgeInsets.all(12),
                          leading: ClipRRect(
                            borderRadius: BorderRadius.circular(8),
                            child: Image.network(
                              a.image,
                              width: 50,
                              height: 50,
                            ),
                          ),
                          title: Text(
                            a.name,
                            style: TextStyle(fontWeight: FontWeight.bold),
                          ),
                          subtitle: Text(a.gameSeries),
                          trailing: IconButton(
                            icon: Icon(
                              isFavorite(a.head)
                                  ? Icons.favorite
                                  : Icons.favorite_border,
                              color: Colors.red,
                            ),
                            onPressed: () => toggleFavorite(a.head),
                          ),
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => DetailScreen(amiibo: a),
                              ),
                            );
                          },
                        ),
                      );
                    },
                  );
                },
              ),
      ),
    );
  }
}
