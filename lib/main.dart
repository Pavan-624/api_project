import 'package:material_ui/material_ui.dart';
import 'package:http/http.dart' as http;

import 'dart:async';
import 'dart:convert';

class Data {
  final int id;
  final String name;
  final String email;
  bool isChecked;
  final String companyName;
  final String city;

  Data({
    required this.id,
    required this.name,
    required this.email,
    this.isChecked = false,
    required this.companyName,
    required this.city,
  });

  factory Data.fromJson(Map<String, dynamic> jsonData) {
    final company = jsonData['company'] as Map<String, dynamic>;
    final address = jsonData['address'] as Map<String, dynamic>;
    return Data(
      id: jsonData['id'],
      name: jsonData['name'],
      email: jsonData['email'],
      companyName: company['name'],
      city: address['city'],
    );
  }
}

void main() {
  runApp(const CounterApp());
}

class CounterApp extends StatelessWidget {
  const CounterApp({super.key});

  @override
  Widget build(BuildContext context) {
    const seedColor = Colors.deepPurple;

    return MaterialApp(
      title: 'Counter',
      // This follows the device's light/dark setting. Try .light or .dark.
      themeMode: .system,
      theme: ThemeData(colorScheme: .fromSeed(seedColor: seedColor)),
      darkTheme: ThemeData(
        colorScheme: .fromSeed(seedColor: seedColor, brightness: .dark),
      ),
      home: const CounterPage(title: 'Flutter Demo Home Page'),
    );
  }
}

class CounterPage extends StatefulWidget {
  const CounterPage({super.key, required this.title});

  final String title;

  @override
  State<CounterPage> createState() => _CounterPageState();
}

class _CounterPageState extends State<CounterPage> {
  late Future<List<Data>> usersFuture;

  Future<List<Data>> usersData() async {
    final url = Uri.parse("https://jsonplaceholder.typicode.com/users");

    try {
      final response = await http.get(url);
      if (response.statusCode == 200) {
        final List<dynamic> usersData = jsonDecode(response.body);
        return usersData
            .map((item) => Data.fromJson(item as Map<String, dynamic>))
            .toList();
      } else {
        throw Exception(response.statusCode);
      }
    } catch (e) {
      throw Exception("Exception caught: $e");
    }
  }

  @override
  void initState() {
    super.initState();
    usersFuture = usersData();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        title: Text(widget.title),
      ),
      body: Center(
        child: FutureBuilder(
          future: usersFuture,
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return Center(child: CircularProgressIndicator());
            }
            if (snapshot.hasError) {
              return Center(child: Text("${snapshot.error}"));
            }
            if (snapshot.hasData) {
              final users = snapshot.data!;

              return ListView.builder(
                itemCount: users.length,
                itemBuilder: (context, index) {
                  final user = users[index];
                  return ListTile(
                    leading: Checkbox.adaptive(
                      value: user.isChecked,
                      onChanged: (bool? newValue) {
                        setState(() {
                          user.isChecked = newValue ?? false;
                        });
                      },
                    ),

                    title: Text(user.name),
                    subtitle: Text(user.email),
                    trailing: IconButton(
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => NewPage(data: user),
                          ),
                        );
                      },
                      icon: Icon(Icons.arrow_forward_ios),
                    ),
                  );
                },
              );
            }
            return Center(child: Text("No data found"));
          },
        ),
      ),
    );
  }
}

class NewPage extends StatelessWidget {
  final Data data;
  const NewPage({super.key, required this.data});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Container(
          padding: EdgeInsets.all(10),
          width: 300,
          height: 400,
          decoration: BoxDecoration(
            border: Border.all(width: 2, color: Colors.blue),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(data.companyName),

              SizedBox(height: 20),
              Text(data.city),
            ],
          ),
        ),
      ),
    );
  }
}
