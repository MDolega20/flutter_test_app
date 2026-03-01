import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:mindful_app/data/db_helper.dart';
import 'dart:convert';

import 'package:mindful_app/data/quote.dart';
import 'package:mindful_app/screens/quotes_list_screen.dart';
import 'package:mindful_app/screens/settings_screen.dart';

class QuoteScreen extends StatefulWidget {
  const QuoteScreen({super.key});

  @override
  State<QuoteScreen> createState() => _QuoteScreenState();
}

class _QuoteScreenState extends State<QuoteScreen> {
  String webAddress = "https://zenquotes.io/api/random";
  Quote? _currentQuote; // aktualnie wyświetlany cytat (używany też przy zapisie)
  Future<Quote>? _quoteFuture;

  @override
  void initState() {
    super.initState();
    _loadQuote();
  }

  void _loadQuote() {
    final future = _fetchQuote();
    _quoteFuture = future;
    future.then((quote) {
      if (mounted) setState(() => _currentQuote = quote);
    });
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("Mindful quote"),
        actions: [
          IconButton(
            onPressed: goToSettings, 
            icon: Icon(Icons.settings)
          ),
          IconButton(
            onPressed: goToList, 
            icon: Icon(Icons.list)
          ),
          IconButton(
            onPressed: _loadQuote,
            icon: Icon(Icons.refresh)
          )
        ],
      ),
      body: FutureBuilder<Quote>(
        future: _quoteFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return Center(child: CircularProgressIndicator(),);
          } else if (snapshot.hasError) {
            return Center(child: Text("Error: ${snapshot.error}"),);
          } else {
            final quote = snapshot.data!;

            return Center(child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(quote.text, style: TextStyle(
                    fontSize: 24,
                    fontStyle: FontStyle.italic
                  )),
                  Text(quote.author, style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold
                  )),
                ],
              ),
            ),);
          }
        }
      ),
      floatingActionButton: FloatingActionButton(
        child: Icon(Icons.save),
        onPressed: _currentQuote == null
            ? null
            : () {
                DbHelper helper = DbHelper();
                helper.insertQuote(_currentQuote!).then((id) {
                  final message = (id == 0)
                      ? "An error occurred"
                      : "The quote was saved succesfully";
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(message),
                      duration: Duration(seconds: 3),
                    ),
                  );
                });
              },
      ),
    );
  }

  Future<Quote> _fetchQuote() async {
    final Uri url = Uri.parse(webAddress);
    final response = await http.get(url);
    if (response.statusCode == 200) {
      final List quoteJson = json.decode(response.body);
      Quote quote = Quote.fromJSON(quoteJson[0]);
      
      return quote;
    } else {

      return Quote(text: ("Error retrieving quote"), author: "");
    }
  }

  void goToSettings() {
    Navigator.push(
      context, 
      MaterialPageRoute(
        builder: (context) => SettingsScreen()
        )
    );
  }
  
  void goToList() {
    Navigator.push(
      context, 
      MaterialPageRoute(
        builder: (context) => QuotesListScreen()
        )
    );
  }

}