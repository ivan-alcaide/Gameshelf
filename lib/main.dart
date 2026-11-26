import 'package:flutter/material.dart';

import 'dart:convert';

import 'package:http/http.dart' as http;

void main() {
  runApp(const GameShelfApp());
}

// MODELO DE DATOS
class Videojuego {
  final int id;
  String nombre;
  String plataforma;
  String genero;
  String fechaLanzamiento;
  String imagen;

  Videojuego({
    required this.id,
    required this.nombre,
    required this.plataforma,
    required this.genero,
    required this.fechaLanzamiento,
    required this.imagen,
  });
}

// CONFIGURACIÓN GENERAL
class GameShelfApp extends StatelessWidget {
  const GameShelfApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'GameShelf',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.deepPurple,
          brightness: Brightness.dark,
        ),
      ),
      home: const HomeScreen(),
    );
  }
}

// PANTALLA PRINCIPAL
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  // Aquí guardaremos los videojuegos recibidos de la API.
  List<Videojuego> videojuegos = [];

  // Aquí realizaremos la petición HTTP.

  Future<void> consultarVideojuegos() async {
    final url = Uri.parse('https://www.freetogame.com/api/games');

    try {
      final respuesta = await http.get(url);

      if (respuesta.statusCode == 200) {
        final List datos = jsonDecode(respuesta.body);

        List<Videojuego> lista = datos.take(20).map((juego) {
          return Videojuego(
            id: juego['id'],
            nombre: juego['title'],
            plataforma: juego['platform'],
            genero: juego['genre'],
            fechaLanzamiento: juego['release_date'],
            imagen: juego['thumbnail'],
          );
        }).toList();

        setState(() {
          videojuegos = lista;
        });
      } else {
        throw Exception('Error en la petición HTTP');
      }
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Error al consultar la API: $e')));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('GAMESHELF'), centerTitle: true),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 12),

              const Text(
                'VIDEOJUEGOS',
                style: TextStyle(
                  color: Colors.deepPurpleAccent,
                  letterSpacing: 3,
                  fontSize: 13,
                  fontWeight: FontWeight.bold,
                ),
              ),

              const SizedBox(height: 12),

              const Text(
                'Explora tu\ncolección',
                style: TextStyle(fontSize: 36, fontWeight: FontWeight.bold),
              ),

              const SizedBox(height: 12),

              const Text(
                'Descubre videojuegos mediante una API y peticiones HTTP.',
                style: TextStyle(fontSize: 15),
              ),

              const SizedBox(height: 24),

              // ESTADO DE LA CONEXIÓN
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white10,
                  borderRadius: BorderRadius.circular(18),
                ),
                child: const Row(
                  children: [
                    Icon(Icons.wifi_off, color: Colors.amber),
                    SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Sin videojuegos cargados',
                            style: TextStyle(fontWeight: FontWeight.bold),
                          ),
                          SizedBox(height: 3),
                          Text('Pulsa el botón para consultar la API.'),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

              // LISTADO DE VIDEOJUEGOS
              Expanded(
                child: videojuegos.isEmpty
                    ? const Center(
                        child: Text('Pulsa el botón para cargar videojuegos'),
                      )
                    : ListView.builder(
                        itemCount: videojuegos.length,
                        itemBuilder: (context, index) {
                          final juego = videojuegos[index];

                          return Card(
                            margin: const EdgeInsets.only(bottom: 12),
                            child: ListTile(
                              onTap: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (context) =>
                                        DetallesVideojuego(juego: juego),
                                  ),
                                );
                              },
                              leading: ClipRRect(
                                borderRadius: BorderRadius.circular(8),
                                child: Image.network(
                                  juego.imagen,
                                  width: 70,
                                  height: 70,
                                  fit: BoxFit.cover,
                                  errorBuilder: (context, error, stackTrace) {
                                    return const Icon(
                                      Icons.sports_esports,
                                      size: 35,
                                    );
                                  },
                                ),
                              ),
                              title: Text(
                                juego.nombre,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 16,
                                ),
                              ),
                              subtitle: Padding(
                                padding: const EdgeInsets.only(top: 6),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(juego.genero),
                                    const SizedBox(height: 4),
                                    Text(
                                      juego.plataforma,
                                      style: const TextStyle(
                                        color: Colors.deepPurpleAccent,
                                        fontSize: 12,
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      'Lanzamiento: ${juego.fechaLanzamiento}',
                                      style: const TextStyle(fontSize: 11),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          );
                        },
                      ),
              ),

              // BOTÓN DE CONSULTA
              SizedBox(
                width: double.infinity,
                child: FilledButton.icon(
                  onPressed: consultarVideojuegos,
                  icon: const Icon(Icons.rocket_launch),
                  label: const Text('Explorar videojuegos'),
                ),
              ),

              const SizedBox(height: 8),
            ],
          ),
        ),
      ),
    );
  }
}

// PANTALLA DE DETALLES
class DetallesVideojuego extends StatelessWidget {
  final Videojuego juego;

  const DetallesVideojuego({super.key, required this.juego});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Detalles del videojuego')),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(16),
              child: Image.network(
                juego.imagen,
                width: double.infinity,
                height: 220,
                fit: BoxFit.cover,
              ),
            ),
            const SizedBox(height: 20),
            Text(
              juego.nombre,
              style: const TextStyle(fontSize: 26, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 20),
            Text('Género: ${juego.genero}'),
            const SizedBox(height: 12),
            Text('Plataforma: ${juego.plataforma}'),
            const SizedBox(height: 12),
            Text('Lanzamiento: ${juego.fechaLanzamiento}'),
          ],
        ),
      ),
    );
  }
}
