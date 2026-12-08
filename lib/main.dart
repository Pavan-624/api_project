import 'dart:convert';
// import 'dart:developer';
// import 'dart:ffi';
// import 'dart:io';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;



class Geo{
  final lat;
  final lng;

  Geo({required this.lat, required this.lng});
  

  factory Geo.fromJson(Map<String, dynamic> jsonData){

    return Geo(
      lat : double.parse(['lat'].toString()),
      lng : double.parse(['lng'].toString()),
    );
  }
}

class Company{
  final name;

  Company({required this.name});


  factory Company.fromJson(Map<String, dynamic> jsonData){

    return Company(name: jsonData['name'] as String);

  }
}

class Address{
  final street;
  final city;
  final Geo geo;

  Address({required this.street, required this.city, required this.geo});

factory Address.fromJson(Map<String, dynamic> jsonData){

  return Address(city: jsonData['city'] as String, 
  street: jsonData['street'] as String, 
  geo: Geo.fromJson(jsonData['geo'] as Map<String, dynamic>)
  
  
  );
}

}

class User{
  final id;
  final name;
  final email;
  final username;
  final Address address;
  final Company company;
  User({required this.id, required this.name,required this.email, required this.username, required this.address, required this.company});

  factory User.fetchUser(Map<String, dynamic> json){


    return 
    User(
      id: json['id'] as int,
      name: json['name'] as String,
      email: json['email'] as String,
      username: json['username'] as String,
      address: Address.fromJson(json['address'] as Map<String,dynamic>),
      company: Company.fromJson(json['company'] as Map<String, dynamic>)
      

      
    );

  }

}

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  // This widget is the root of your application.
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Flutter Demo API',
     
      home: const MyHomePage(),
    );
  }
}

class MyHomePage extends StatefulWidget {
  const MyHomePage({super.key});

 

  @override
  State<MyHomePage> createState() => _MyHomePageState();
}

class _MyHomePageState extends State<MyHomePage> {

late Future<List<User>> futureUser;



@override
void initState(){
  super.initState();
  futureUser = fetchUser();
}

Future<List<User>> fetchUser() async{

      final url = Uri.parse("https://jsonplaceholder.typicode.com/users");

      final response = await http.get(url);

      if(response.statusCode == 200){

        final List<dynamic> jsonList  = jsonDecode(response.body) as List<dynamic>;
      return jsonList.map((item) => User.fetchUser(item as Map<String,dynamic> )).toList();


      } 
      else{
        throw Exception("Failed to load data.");
      }
}

  @override
  Widget build(BuildContext context) {
   
    return Scaffold(
   body:  FutureBuilder(future: futureUser, builder: (context,snapshot){
    if(snapshot.connectionState == ConnectionState.waiting){
      return const Center(child: CircularProgressIndicator());
    }
    else if(snapshot.hasError){
      return  Center(child: Text("Something went Wrong: ${snapshot.error}"));
    }

      final users = snapshot.data!;
      return ListView.builder(
        itemCount: users.length,

        
        itemBuilder: ((context, index) {
          final user = users[index];
          return ListTile(
            leading: CircleAvatar(child: Text("${user.id}"),),
            title: Text(user.name),
            subtitle: Text(user.email),
            trailing: const Icon(Icons.arrow_forward_ios),
            onTap: (){
              // ScaffoldMessenger.of(context).showSnackBar(
              //   SnackBar(content:  Text("Tapped on ${user.name}"))
              // );
              // log("Tapped on ${user.name}");


              Navigator.push(context, MaterialPageRoute(builder: (context) => DetailsPage(user: users[index]),),);
            },
          );
        
      }) ,);
   })
     
    );
  }
}




class DetailsPage extends StatelessWidget{
  final User user;

  const DetailsPage({super.key, required this.user});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Container(
          padding: EdgeInsets.all(15),
          width: 400,
          height: 300,
          decoration: BoxDecoration(
            border: Border.all(
              width: 2,
          )
          ),
        child:
        Column(
          children: [
         Text("username : ${user.username}"),
        SizedBox(height: 10,),
        Text("City: ${user.address.city.toString()}"),
        SizedBox(height: 10,),
        Text("City: ${user.address.street.toString()}"),
        SizedBox(height: 10,),
        // Text("City: ${user.address.city.toString()}"),

          ],
      
        )
        ),

        ),
      );
  }
}