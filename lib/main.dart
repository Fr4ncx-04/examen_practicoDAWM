import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

// 1. MODELO DE DATOS (Sin cambios)
class Producto {
  final String id;
  String nombre;
  double precio;
  int existencia;
  DateTime fechaRegistro;

  Producto({
    required this.id,
    required this.nombre,
    required this.precio,
    required this.existencia,
    required this.fechaRegistro,
  });

  factory Producto.fromJson(Map<String, dynamic> json) {
    return Producto(
      id: json['id'] as String,
      nombre: json['nombre'] as String,
      precio: (json['precio'] as num).toDouble(),
      existencia: json['existencia'] as int,
      fechaRegistro: DateTime.parse(json['fechaRegistro'] as String),
    );
  }

  Map<String, dynamic> toJsonForCreation() {
    return {
      'nombre': nombre,
      'precio': precio,
      'existencia': existencia,
    };
  }

  Map<String, dynamic> toJsonForUpdate() {
    return {
      'id': id,
      'nombre': nombre,
      'precio': precio,
      'existencia': existencia,
      'fechaRegistro': fechaRegistro.toIso8601String(),
    };
  }
}

// 2. CONFIGURACIÓN INICIAL
void main() {
  runApp(const InventariosApp());
}

class InventariosApp extends StatelessWidget {
  const InventariosApp({super.key});

  @override
  Widget build(BuildContext context) {
    const Color primaryColor = Color(0xFF0D47A1);
    const Color accentColor = Color(0xFF1976D2);
    const Color backgroundColor = Color(0xFFF4F6F6);

    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Gestor de Inventario',
      theme: ThemeData(
        primaryColor: primaryColor,
        scaffoldBackgroundColor: backgroundColor,
        appBarTheme: const AppBarTheme(
          backgroundColor: primaryColor,
          foregroundColor: Colors.white,
          elevation: 2,
        ),
        floatingActionButtonTheme: const FloatingActionButtonThemeData(
          backgroundColor: accentColor,
          foregroundColor: Colors.white,
        ),
        dialogTheme: DialogThemeData(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12.0),
          ),
          elevation: 5,
        ),
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: accentColor,
            foregroundColor: Colors.white,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(8.0),
            ),
          ),
        ),
        textButtonTheme: TextButtonThemeData(
          style: TextButton.styleFrom(
            foregroundColor: Colors.blueGrey[700],
          ),
        ),
        dataTableTheme: DataTableThemeData(
          headingRowColor:
              MaterialStateProperty.all(Colors.blueGrey[100]),
          dataRowColor: MaterialStateProperty.all(Colors.white),
          headingTextStyle: const TextStyle(
            fontWeight: FontWeight.bold,
            color: Colors.black87,
          ),
          dividerThickness: 1,
          horizontalMargin: 16,
        ),
        cardTheme: CardThemeData(
          elevation: 1,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(8.0),
          ),
        ),
      ),
      home: const ProductosScreen(),
    );
  }
}

// 3. PANTALLA PRINCIPAL 
class ProductosScreen extends StatefulWidget {
  const ProductosScreen({super.key});

  @override
  State<ProductosScreen> createState() => _ProductosScreenState();
}

class _ProductosScreenState extends State<ProductosScreen> {
  static const String _baseUrl = 'http://miapiunach.somee.com/api/Productos';

  late Future<List<Producto>> _productosFuture;
  List<Producto> _productosList = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _refreshProductos();
  }

  Icon _getProductIcon(String productName) {
    String lowerName = productName.toLowerCase();
    IconData icon;
    Color color;

    if (lowerName.contains('leche') || lowerName.contains('lácteo')) {
      icon = Icons.local_drink;
      color = Colors.lightBlue;
    } else if (lowerName.contains('sandia') || lowerName.contains('fruta')) {
      icon = Icons.apple; // O Icons.cake, Icons.local_grocery_store
      color = Colors.redAccent;
    } else if (lowerName.contains('chocolate') || lowerName.contains('dulce')) {
      icon = Icons.icecream;
      color = Colors.brown;
    } else if (lowerName.contains('cola') || lowerName.contains('bebida')) {
      icon = Icons.local_bar;
      color = Colors.red;
    } else if (lowerName.contains('jabon') || lowerName.contains('limpieza')) {
      icon = Icons.cleaning_services;
      color = Colors.teal;
    } else if (lowerName.contains('juguete')) {
      icon = Icons.sports_esports;
      color = Colors.deepPurple;
    } else {
      // Icono por defecto
      icon = Icons.inventory_2_outlined;
      color = Colors.blueGrey;
    }

    return Icon(icon, color: color, size: 20);
  }

  // Lógica para recargar y manejar el estado
  Future<void> _refreshProductos() async {
    setState(() {
      _isLoading = true;
    });
    try {
      _productosFuture = fetchProductos();
      _productosList = await _productosFuture;
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error al cargar datos: $e'),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  // ENDPOINT 1: GET /api/Productos
  Future<List<Producto>> fetchProductos() async {
    final response = await http.get(Uri.parse(_baseUrl));
    if (response.statusCode == 200) {
      Iterable list = json.decode(response.body);
      return list.map((model) => Producto.fromJson(model)).toList();
    } else {
      throw Exception(
          'Fallo al cargar productos (Status: ${response.statusCode})');
    }
  }

  // ENDPOINT 2: POST /api/Productos
  Future<void> addProducto(Producto productoNuevo) async {
    final response = await http.post(
      Uri.parse(_baseUrl),
      headers: <String, String>{
        'Content-Type': 'application/json; charset=UTF-8',
      },
      body: jsonEncode(productoNuevo.toJsonForCreation()),
    );
    if (response.statusCode == 201 || response.statusCode == 200) {
      _refreshProductos();
    } else {
      throw Exception(
          'Fallo al crear producto (Status: ${response.statusCode})');
    }
  }

  // ENDPOINT 3: PUT /api/Productos/{id}
  Future<void> updateProducto(Producto producto) async {
    final response = await http.put(
      Uri.parse('$_baseUrl/${producto.id}'),
      headers: <String, String>{
        'Content-Type': 'application/json; charset=UTF-8',
      },
      body: jsonEncode(producto.toJsonForUpdate()),
    );
    if (response.statusCode == 204 || response.statusCode == 200) {
      _refreshProductos();
    } else {
      throw Exception(
          'Fallo al actualizar producto (Status: ${response.statusCode})');
    }
  }

  // ENDPOINT 4: DELETE /api/Productos/{id}
  Future<void> deleteProducto(String id) async {
    final response = await http.delete(
      Uri.parse('$_baseUrl/$id'),
    );
    if (response.statusCode == 204 || response.statusCode == 200) {
      _refreshProductos();
    } else {
      throw Exception(
          'Fallo al eliminar producto (Status: ${response.statusCode})');
    }
  }

  // WIDGETS DE INTERACCIÓN (Formulario y Diálogos)

  Future<bool> _showConfirmationDialog({
    required String title,
    required Widget content,
    String confirmText = "Aceptar",
  }) async {
    bool? result = await showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text(title),
          content: content,
          actions: <Widget>[
            TextButton(
              child: const Text('Cancelar'),
              onPressed: () => Navigator.of(context).pop(false),
            ),
            ElevatedButton(
              child: Text(confirmText),
              onPressed: () => Navigator.of(context).pop(true),
            ),
          ],
        );
      },
    );
    return result ?? false;
  }

  /// Muestra el formulario para CREAR o EDITAR
  void _showProductForm({Producto? producto}) {
    final isEditing = producto != null;
    final GlobalKey<FormState> formKey = GlobalKey<FormState>();

    final nombreController =
        TextEditingController(text: isEditing ? producto.nombre : '');
    final precioController =
        TextEditingController(text: isEditing ? producto.precio.toString() : '');
    final existenciaController = TextEditingController(
        text: isEditing ? producto.existencia.toString() : '');

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text(isEditing ? 'Editar Producto' : 'Agregar Producto'),
          content: Form(
            key: formKey,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextFormField(
                    controller: nombreController,
                    decoration:
                        const InputDecoration(labelText: 'Nombre del Producto'),
                    validator: (value) =>
                        value!.isEmpty ? 'El nombre es obligatorio' : null,
                  ),
                  TextFormField(
                    controller: precioController,
                    decoration: const InputDecoration(labelText: 'Precio'),
                    keyboardType:
                        const TextInputType.numberWithOptions(decimal: true),
                    validator: (value) {
                      if (value!.isEmpty) return 'El precio es obligatorio';
                      if (double.tryParse(value) == null) {
                        return 'Ingrese un número válido';
                      }
                      return null;
                    },
                  ),
                  TextFormField(
                    controller: existenciaController,
                    decoration: const InputDecoration(labelText: 'Existencia'),
                    keyboardType: TextInputType.number,
                    validator: (value) {
                      if (value!.isEmpty) return 'La existencia es obligatoria';
                      if (int.tryParse(value) == null) {
                        return 'Ingrese un número entero válido';
                      }
                      return null;
                    },
                  ),
                ],
              ),
            ),
          ),
          actions: <Widget>[
            TextButton(
              child: const Text('Cancelar'),
              onPressed: () => Navigator.of(context).pop(),
            ),
            ElevatedButton(
              child: Text(isEditing ? 'Guardar' : 'Crear'),
              onPressed: () {
                // 1. Validar el formulario
                if (formKey.currentState!.validate()) {
                  try {
                    // 2. Crear el objeto Producto
                    final productoAGuardar = Producto(
                      id: isEditing
                          ? producto.id
                          : '',
                      nombre: nombreController.text,
                      precio: double.parse(precioController.text),
                      existencia: int.parse(existenciaController.text),
                      fechaRegistro: isEditing
                          ? producto.fechaRegistro
                          : DateTime.now(),
                    );

                    // 3. Cerrar el formulario
                    Navigator.of(context).pop();

                    // 4. Mostrar diálogo de confirmación
                    _showSaveConfirmation(productoAGuardar, isEditing);
                  } catch (e) {
                    print('Error al procesar formulario: $e');
                  }
                }
              },
            ),
          ],
        );
      },
    );
  }

  /// Diálogo de confirmación para GUARDAR o ACTUALIZAR
  void _showSaveConfirmation(Producto producto, bool isEditing) async {
    final title =
        isEditing ? "Confirmar Actualización" : "Confirmar Creación";
    final content = Text(
        "¿Estás seguro de que deseas ${isEditing ? 'guardar los cambios' : 'crear el producto'} \'${producto.nombre}\'?");

    bool confirmed = await _showConfirmationDialog(
      title: title,
      content: content,
      confirmText: isEditing ? "Guardar" : "Crear",
    );

    if (confirmed) {
      try {
        if (isEditing) {
          await updateProducto(producto);
        } else {
          await addProducto(producto);
        }
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
                'Producto ${isEditing ? 'actualizado' : 'creado'} con éxito.'),
            backgroundColor: Colors.green,
          ),
        );
      } catch (e) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error al guardar: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  /// Diálogo de confirmación para ELIMINAR
  void _showDeleteConfirmation(Producto producto) async {
    final content = Text(
        "¿Estás seguro de que deseas eliminar permanentemente el producto \'${producto.nombre}\'?");

    bool confirmed = await _showConfirmationDialog(
      title: "Confirmar Eliminación",
      content: content,
      confirmText: "Eliminar",
    );

    if (confirmed) {
      try {
        await deleteProducto(producto.id);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Producto eliminado con éxito.'),
            backgroundColor: Colors.green,
          ),
        );
      } catch (e) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error al eliminar: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  // ESTRUCTURA DE LA UI
  Widget _buildDataTable(List<Producto> productos) {
    // Formatea la fecha a dd/MM/yyyy
    String formatDate(DateTime date) {
      return "${date.day.toString().padLeft(2, '0')}/${date.month.toString().padLeft(2, '0')}/${date.year}";
    }

    return DataTable(
      columns: const [
        // 🚨 CAMBIO: No necesitas una columna extra, integramos el icono en la celda Nombre
        DataColumn(label: Text('Nombre')), 
        DataColumn(label: Text('Precio'), numeric: true),
        DataColumn(label: Text('Existencia'), numeric: true),
        DataColumn(label: Text('Fecha Registro')),
        DataColumn(label: Text('Acciones')),
      ],
      rows: productos.map((producto) {
        return DataRow(
          cells: [
            // 🚨 CAMBIO: Usamos DataCell con Row para incluir el icono y el texto
            DataCell(
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  _getProductIcon(producto.nombre), // <- Llamada a la nueva función
                  const SizedBox(width: 8),
                  Text(producto.nombre),
                ],
              ),
            ),
            // El resto de las celdas se mantienen igual
            DataCell(Text('\$${producto.precio.toStringAsFixed(2)}')),
            DataCell(Text(producto.existencia.toString())),
            DataCell(Text(formatDate(producto.fechaRegistro))),
            DataCell(
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  IconButton(
                    icon: Icon(Icons.edit, color: Colors.blue[700]),
                    onPressed: () => _showProductForm(producto: producto),
                    tooltip: 'Editar',
                  ),
                  IconButton(
                    icon: Icon(Icons.delete, color: Colors.red[700]),
                    onPressed: () => _showDeleteConfirmation(producto),
                    tooltip: 'Eliminar',
                  ),
                ],
              ),
            ),
          ],
        );
      }).toList(),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Gestor de Inventario'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _refreshProductos,
            tooltip: 'Recargar',
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _productosList.isEmpty
              ? _buildEmptyState(context) 
              : RefreshIndicator(
                  onRefresh: _refreshProductos,
                  child: SingleChildScrollView(
                    scrollDirection: Axis.vertical,
                    padding: const EdgeInsets.all(16.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Padding(
                          padding: const EdgeInsets.only(bottom: 16.0),
                          child: Align(
                            alignment: Alignment.centerRight,
                            child: ElevatedButton.icon(
                              icon: const Icon(Icons.add),
                              label: const Text('Agregar Producto'),
                              onPressed: () => _showProductForm(),
                            ),
                          ),
                        ),
                        
                        SingleChildScrollView(
                          scrollDirection: Axis.horizontal,
                          child: Card(
                            child: _buildDataTable(_productosList),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
    );
  }

  Widget _buildEmptyState(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Text(
            'No hay productos registrados.',
            style: TextStyle(fontSize: 18, color: Colors.blueGrey),
          ),
          const SizedBox(height: 16),
          ElevatedButton.icon(
            icon: const Icon(Icons.add),
            label: const Text('Agregar Producto'),
            onPressed: () => _showProductForm(),
          ),
        ],
      ),
    );
  }
}