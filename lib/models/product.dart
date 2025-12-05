import 'package:cloud_firestore/cloud_firestore.dart';

class Product {
  final String id;
  final String codigoIdentidad; // Código único de identificación
  final String nombre;
  final String proveedor;
  final String kitLleva; // Qué kit lleva
  final double valorCompra;
  final int cantidadAComprar;
  final int cantidadActual; // Cantidad que hay actualmente
  final DateTime createdAt;
  final DateTime updatedAt;

  Product({
    required this.id,
    required this.codigoIdentidad,
    required this.nombre,
    required this.proveedor,
    required this.kitLleva,
    required this.valorCompra,
    required this.cantidadAComprar,
    required this.cantidadActual,
    required this.createdAt,
    required this.updatedAt,
  });

  // Crear desde un documento de Firestore
  factory Product.fromFirestore(Map<String, dynamic> data, String id) {
    DateTime? parseTimestamp(dynamic timestamp) {
      if (timestamp == null) return null;
      if (timestamp is DateTime) return timestamp;
      if (timestamp is Timestamp) return timestamp.toDate();
      return null;
    }

    return Product(
      id: id,
      codigoIdentidad: data['codigoIdentidad'] ?? '',
      nombre: data['nombre'] ?? '',
      proveedor: data['proveedor'] ?? '',
      kitLleva: data['kitLleva'] ?? '',
      valorCompra: (data['valorCompra'] ?? 0).toDouble(),
      cantidadAComprar: data['cantidadAComprar'] ?? 0,
      cantidadActual: data['cantidadActual'] ?? 0,
      createdAt: parseTimestamp(data['createdAt']) ?? DateTime.now(),
      updatedAt: parseTimestamp(data['updatedAt']) ?? DateTime.now(),
    );
  }

  // Convertir a Map para guardar en Firestore
  Map<String, dynamic> toFirestore() {
    return {
      'codigoIdentidad': codigoIdentidad,
      'nombre': nombre,
      'proveedor': proveedor,
      'kitLleva': kitLleva,
      'valorCompra': valorCompra,
      'cantidadAComprar': cantidadAComprar,
      'cantidadActual': cantidadActual,
      'createdAt': createdAt,
      'updatedAt': updatedAt,
    };
  }

  // Crear una copia con algunos campos modificados
  Product copyWith({
    String? id,
    String? codigoIdentidad,
    String? nombre,
    String? proveedor,
    String? kitLleva,
    double? valorCompra,
    int? cantidadAComprar,
    int? cantidadActual,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return Product(
      id: id ?? this.id,
      codigoIdentidad: codigoIdentidad ?? this.codigoIdentidad,
      nombre: nombre ?? this.nombre,
      proveedor: proveedor ?? this.proveedor,
      kitLleva: kitLleva ?? this.kitLleva,
      valorCompra: valorCompra ?? this.valorCompra,
      cantidadAComprar: cantidadAComprar ?? this.cantidadAComprar,
      cantidadActual: cantidadActual ?? this.cantidadActual,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}
