import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

void main() {
  runApp(const FoodPleaseApp());
}

class FoodPleaseApp extends StatelessWidget {
  const FoodPleaseApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'FoodPlease Management',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(primaryColor: Colors.orange, useMaterial3: true),
      home: const BaseHomeScreen(),
    );
  }
}

class BaseHomeScreen extends StatefulWidget {
  const BaseHomeScreen({super.key});

  @override
  State<BaseHomeScreen> createState() => _BaseHomeScreenState();
}

class _BaseHomeScreenState extends State<BaseHomeScreen> {
  int _selectedIndex = 0;

  final List<Widget> _screens = [
    const AdminStockScreen(),
    const RepartidorPedidosScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _screens[_selectedIndex],
      bottomNavigationBar: NavigationBar(
        selectedIndex: _selectedIndex,
        onDestinationSelected: (int index) {
          setState(() {
            _selectedIndex = index;
          });
        },
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.admin_panel_settings),
            label: 'Administrador (Stock)',
          ),
          NavigationDestination(
            icon: Icon(Icons.local_shipping),
            label: 'Repartidor (Pedidos)',
          ),
        ],
      ),
    );
  }
}

// --- VISTA 1: ADMINISTRADOR (CONEXIÓN REAL A DJANGO) ---
class AdminStockScreen extends StatefulWidget {
  const AdminStockScreen({super.key});

  @override
  State<AdminStockScreen> createState() => _AdminStockScreenState();
}

class _AdminStockScreenState extends State<AdminStockScreen> {
  List<dynamic> productos = [];
  bool cargando = true;

  @override
  void initState() {
    super.initState(); // <-- Corregido aquí
    obtenerProductosDesdeDjango();
  }

  Future<void> obtenerProductosDesdeDjango() async {
    try {
      final url = Uri.parse('http://127.0.0.1:8000/api/productos/');
      final respuesta = await http.get(url);

      if (respuesta.statusCode == 200) {
        setState(() {
          productos = json.decode(respuesta.body);
          cargando = false;
        });
      }
    } catch (e) {
      setState(() {
        cargando = false;
      });
      print("Error de conexión: $e");
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Panel Administrador - Stock Crítico (En Vivo)'),
        backgroundColor: Colors.amber,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () {
              setState(() => cargando = true);
              obtenerProductosDesdeDjango();
            },
          ),
        ],
      ),
      body: cargando
          ? const Center(child: CircularProgressIndicator())
          : Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Inventario en Tiempo Real desde Django',
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 10),
                  Expanded(
                    child: productos.isEmpty
                        ? const Center(
                            child: Text('No hay productos en la base de datos'),
                          )
                        : ListView.builder(
                            itemCount: productos.length,
                            itemBuilder: (context, index) {
                              final prod = productos[index];
                              final bool esCritico =
                                  prod['es_stock_critico'] ?? false;

                              return Card(
                                color: esCritico
                                    ? Colors.red.shade50
                                    : Colors.white,
                                shape: esCritico
                                    ? RoundedRectangleBorder(
                                        side: BorderSide(
                                          color: Colors.red.shade300,
                                          width: 2,
                                        ),
                                        borderRadius: BorderRadius.circular(12),
                                      )
                                    : null,
                                margin: const EdgeInsets.symmetric(vertical: 8),
                                child: ListTile(
                                  leading: Icon(
                                    esCritico
                                        ? Icons.warning_amber_rounded
                                        : Icons.check_circle_outline,
                                    color: esCritico
                                        ? Colors.red
                                        : Colors.green,
                                    size: 30,
                                  ),
                                  title: Text(
                                    prod['nombre'],
                                    style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  subtitle: Text(
                                    'Categoría: ${prod['categoria_nombre'] ?? 'General'} | Precio: \$${prod['precio']}',
                                  ),
                                  trailing: Container(
                                    padding: const EdgeInsets.all(8),
                                    decoration: BoxDecoration(
                                      color: esCritico
                                          ? Colors.red
                                          : Colors.grey.shade300,
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                    child: Text(
                                      'Stock: ${prod['stock']}',
                                      style: TextStyle(
                                        color: esCritico
                                            ? Colors.white
                                            : Colors.black,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ),
                                ),
                              );
                            },
                          ),
                  ),
                ],
              ),
            ),
    );
  }
}

// --- VISTA 2: REPARTIDOR (RUTAS Y CAMBIO DE ESTADO SIMULADO) ---
class RepartidorPedidosScreen extends StatefulWidget {
  const RepartidorPedidosScreen({super.key});

  @override
  State<RepartidorPedidosScreen> createState() =>
      _RepartidorPedidosScreenState();
}

class _RepartidorPedidosScreenState extends State<RepartidorPedidosScreen> {
  final List<String> estados = [
    'RECIBIDO',
    'PREPARACION',
    'LISTO',
    'CAMINO',
    'ENTREGADO',
  ];

  List<dynamic> pedidos = [
    {
      "id": 1,
      "cliente": "Juan Pérez",
      "direccion": "Calle Blanco Encalada 450, Penco",
      "estado": "RECIBIDO",
    },
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Panel Repartidor - Pedidos'),
        backgroundColor: Colors.orange,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Hojas de Ruta Disponibles',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 10),
            Expanded(
              child: ListView.builder(
                itemCount: pedidos.length,
                itemBuilder: (context, index) {
                  final pedido = pedidos[index];
                  return Card(
                    margin: const EdgeInsets.symmetric(vertical: 8),
                    child: Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                'Pedido #${pedido['id']}',
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 16,
                                ),
                              ),
                              Chip(
                                label: Text(pedido['estado']),
                                backgroundColor: Colors.orange.shade100,
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'Cliente: ${pedido['cliente']}',
                            style: const TextStyle(fontSize: 14),
                          ),
                          const SizedBox(height: 4),
                          Row(
                            children: [
                              const Icon(
                                Icons.location_on,
                                color: Colors.red,
                                size: 18,
                              ),
                              const SizedBox(width: 4),
                              Expanded(
                                child: Text(
                                  'Destino: ${pedido['direccion']}',
                                  style: const TextStyle(color: Colors.grey),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),
                          const Text(
                            'Actualizar Estado:',
                            style: TextStyle(fontWeight: FontWeight.bold),
                          ),
                          const SizedBox(height: 6),
                          DropdownButton<String>(
                            value: pedido['estado'],
                            isExpanded: true,
                            items: estados.map((String valor) {
                              return DropdownMenuItem<String>(
                                value: valor,
                                child: Text(valor),
                              );
                            }).toList(),
                            onChanged: (nuevoEstado) {
                              setState(() {
                                pedido['estado'] = nuevoEstado;
                              });
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text(
                                    'Pedido #${pedido['id']} actualizado a $nuevoEstado',
                                  ),
                                ),
                              );
                            },
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
