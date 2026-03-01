import 'package:flutter/material.dart';
import "../data/quote.dart";
import "../data/db_helper.dart";

class QuotesListScreen extends StatefulWidget {
  const QuotesListScreen({super.key});

  @override
  State<QuotesListScreen> createState() => _QuotesListScreenState();
}

class _QuotesListScreenState extends State<QuotesListScreen> {
  late Future<List<Quote>> _quotesFuture;

  @override
  void initState() {
    super.initState();
    _loadQuotes();
  }

  void _loadQuotes() {
    setState(() {
      _quotesFuture = _getQuotes();
    });
  }

  Future<List<Quote>> _getQuotes() async {
    final helper = DbHelper();
    return helper.getQuotes();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("My favorite Quotes")),
      body: FutureBuilder<List<Quote>>(
        future: _quotesFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return Center(child: CircularProgressIndicator());
          } else if (snapshot.hasError) {
            return Center(child: Text("Error ${snapshot.error}"));
          } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return Center(child: Text("No saved quotes yet."));
          } else {
            final quotes = snapshot.data!;
            return RefreshIndicator(
              onRefresh: () async {
                _loadQuotes();
                await _quotesFuture;
              },
              child: ListView.builder(
                itemCount: quotes.length,
                itemBuilder: (context, index) {
                  final quote = quotes[index];
                  final displayText = quote.text.trim().isEmpty
                      ? "(pusty cytat)"
                      : quote.text;
                  final displayAuthor = quote.author.trim().isEmpty
                      ? "(brak autora)"
                      : quote.author;
                  return Dismissible(
                    key: ValueKey<int>(quote.id ?? index),
                    direction: DismissDirection.endToStart,
                    background: Container(
                      color: Colors.red,
                      alignment: Alignment.centerRight,
                      padding: EdgeInsets.only(right: 20),
                      child: Icon(Icons.delete, color: Colors.white, size: 32),
                    ),
                    confirmDismiss: (direction) async {
                      return await showDialog<bool>(
                        context: context,
                        builder: (ctx) => AlertDialog(
                          title: Text("Usuń cytat"),
                          content: Text(
                            "Czy na pewno chcesz usunąć ten cytat z listy?",
                          ),
                          actions: [
                            TextButton(
                              onPressed: () => Navigator.pop(ctx, false),
                              child: Text("Anuluj"),
                            ),
                            TextButton(
                              onPressed: () => Navigator.pop(ctx, true),
                              child: Text("Usuń", style: TextStyle(color: Colors.red)),
                            ),
                          ],
                        ),
                      );
                    },
                    onDismissed: (direction) async {
                      if (quote.id != null) {
                        final helper = DbHelper();
                        await helper.deleteQuote(quote.id!);
                        _loadQuotes();
                      }
                    },
                    child: ListTile(
                      title: Text(displayText),
                      subtitle: Text(displayAuthor),
                      trailing: IconButton(
                        icon: Icon(Icons.delete_outline, color: Colors.grey),
                        onPressed: () async {
                          final confirm = await showDialog<bool>(
                            context: context,
                            builder: (ctx) => AlertDialog(
                              title: Text("Usuń cytat"),
                              content: Text(
                                "Czy na pewno chcesz usunąć ten cytat z listy?",
                              ),
                              actions: [
                                TextButton(
                                  onPressed: () => Navigator.pop(ctx, false),
                                  child: Text("Anuluj"),
                                ),
                                TextButton(
                                  onPressed: () => Navigator.pop(ctx, true),
                                  child: Text("Usuń", style: TextStyle(color: Colors.red)),
                                ),
                              ],
                            ),
                          );
                          if (confirm == true && quote.id != null) {
                            final helper = DbHelper();
                            await helper.deleteQuote(quote.id!);
                            if (mounted) _loadQuotes();
                          }
                        },
                      ),
                    ),
                  );
                },
              ),
            );
          }
        }
      ),
    );
  }
}