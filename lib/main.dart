import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

void main() {
  runApp(const PokeHttpApp());
}

class PokeHttpApp extends StatelessWidget {
  const PokeHttpApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Peticiones HTTP - PokeAPI',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.red),
        useMaterial3: true,
      ),
      home: const PokemonScreen(),
    );
  }
}

class PokemonScreen extends StatefulWidget {
  const PokemonScreen({super.key});

  @override
  State<PokemonScreen> createState() => _PokemonScreenState();
}

class _PokemonScreenState extends State<PokemonScreen> {
  late Future<Map<String, dynamic>> _pokemonFuture;

  @override
  void initState() {
    super.initState();
    _pokemonFuture = fetchPokemon('snorlax'); // <--- POKÉMON ELEGIDO
  }

  Future<Map<String, dynamic>> fetchPokemon(String name) async {
    final url = Uri.parse('https://pokeapi.co/api/v2/pokemon/$name');

    final response = await http.get(url);

    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    } else {
      throw Exception('Error al cargar datos del Pokémon');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Peticiones HTTP - PokeAPI'),
      ),
      body: Center(
        child: FutureBuilder<Map<String, dynamic>>(
          future: _pokemonFuture,
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const CircularProgressIndicator();
            } else if (snapshot.hasError) {
              return Text('Ocurrió un error: ${snapshot.error}');
            } else if (snapshot.hasData) {
              final data = snapshot.data!;
              final String name = data['name'];
              final int id = data['id'];
              final String? imageUrl =
                  data['sprites']['other']['official-artwork']
                  ['front_default'] ??
                      data['sprites']['front_default'];

              return Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    'Nombre: ${name.toUpperCase()}',
                    style: const TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    'ID: $id',
                    style: const TextStyle(fontSize: 18),
                  ),
                  const SizedBox(height: 20),
                  if (imageUrl != null)
                    Image.network(
                      imageUrl,
                      height: 200,
                    ),
                  const SizedBox(height: 20),
                  const Text(
                    'Datos obtenidos desde Internet (PokeAPI)',
                    style: TextStyle(fontSize: 16),
                  ),
                ],
              );
            } else {
              return const Text('No hay datos disponibles');
            }
          },
        ),
      ),
    );
  }
}