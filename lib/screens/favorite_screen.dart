import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import '../local/hive_boxes.dart';
import '../services/amiibo_api.dart';
import '../models/amiibo_model.dart';
import 'detail_screen.dart';

class FavoriteScreen extends StatefulWidget {
  @override
  _FavoriteScreenState createState() => _FavoriteScreenState();
}

class _FavoriteScreenState extends State<FavoriteScreen> {
  late Box favoriteBox;

  @override
  void initState() {
    super.initState();
    favoriteBox = Hive.box(HiveBoxes.favoriteBox);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("Favorites")),
      body: ValueListenableBuilder(
        valueListenable: favoriteBox.listenable(),
        builder: (context, Box box, _) {
          if (box.isEmpty) {
            return Center(child: Text("No favorites yet"));
          }

          var heads = box.values.toList();

          return FutureBuilder<List<Amiibo>>(
            future: AmiiboApi.getAllAmiibo(),
            builder: (context, snapshot) {
              if (!snapshot.hasData) {
                return Center(child: CircularProgressIndicator());
              }

              var all = snapshot.data!;
              var favList = all.where((a) => heads.contains(a.head)).toList();

              return ListView.builder(
                padding: EdgeInsets.all(12),
                itemCount: favList.length,
                itemBuilder: (context, index) {
                  var a = favList[index];

                  return Container(
                    margin: EdgeInsets.only(bottom: 12),
                    child: Dismissible(
                      direction: DismissDirection.endToStart,
                      key: Key(a.head),
                      background: Container(
                        padding: EdgeInsets.only(right: 20),
                        alignment: Alignment.centerRight,
                        decoration: BoxDecoration(
                          color: Colors.red,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Icon(
                          Icons.delete,
                          color: Colors.white,
                          size: 30,
                        ),
                      ),
                      confirmDismiss: (direction) async {
                        return await showDialog(
                          context: context,
                          builder: (context) => AlertDialog(
                            title: Text("Remove Favorite?"),
                            content: Text("Do you want to remove ${a.name}?"),
                            actions: [
                              TextButton(
                                child: Text("Cancel"),
                                onPressed: () =>
                                    Navigator.of(context).pop(false),
                              ),
                              ElevatedButton(
                                child: Text("Delete"),
                                onPressed: () =>
                                    Navigator.of(context).pop(true),
                              ),
                            ],
                          ),
                        );
                      },
                      onDismissed: (_) {
                        int removeIndex = box.values.toList().indexOf(a.head);
                        box.deleteAt(removeIndex);
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text("${a.name} removed from favorites"),
                          ),
                        );
                      },
                      child: Container(
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(12),
                          boxShadow: [
                            BoxShadow(color: Colors.black12, blurRadius: 4),
                          ],
                        ),
                        child: ListTile(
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
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => DetailScreen(amiibo: a),
                              ),
                            );
                          },
                        ),
                      ),
                    ),
                  );
                },
              );
            },
          );
        },
      ),
    );
  }
}
