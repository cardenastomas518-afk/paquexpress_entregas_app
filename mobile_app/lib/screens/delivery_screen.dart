import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:geolocator/geolocator.dart';
import 'package:image_picker/image_picker.dart';
import 'package:latlong2/latlong.dart';
import '../models/package.dart';
import '../services/api_service.dart';

class DeliveryScreen extends StatefulWidget {
  final Package package;
  final int agentId;

  const DeliveryScreen({
    super.key,
    required this.package,
    required this.agentId,
  });

  @override
  State<DeliveryScreen> createState() => _DeliveryScreenState();
}

class _DeliveryScreenState extends State<DeliveryScreen> {
  final ApiService _api = ApiService();
  LatLng? _currentPosition;
  Uint8List? _imageBytes;

  bool _sending = false;
  bool _entregaRegistrada = false;

  /// Coordenadas REALES donde se entregó el paquete
  double? _entregaLat;
  double? _entregaLng;

  @override
  void initState() {
    super.initState();
    _obtainLocation();
  }

  Future<void> _obtainLocation() async {
    bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Activa el GPS para obtener la ubicación")),
      );
      return;
    }

    LocationPermission permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Permiso de ubicación denegado")),
        );
        return;
      }
    }

    if (permission == LocationPermission.deniedForever) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Permiso de ubicación denegado permanentemente")),
      );
      return;
    }

    final pos = await Geolocator.getCurrentPosition(
      desiredAccuracy: LocationAccuracy.high,
    );

    if (!mounted) return;

    setState(() {
      _currentPosition = LatLng(pos.latitude, pos.longitude);
    });
  }

  Future<void> _pickImage() async {
    final picker = ImagePicker();
    final picked = await picker.pickImage(source: ImageSource.camera);
    if (picked != null) {
      final bytes = await picked.readAsBytes();
      setState(() {
        _imageBytes = bytes;
      });
    }
  }

  Future<void> _confirmDelivery() async {
    if (_currentPosition == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("No se ha obtenido la ubicación actual")),
      );
      return;
    }
    if (_imageBytes == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Debes tomar una foto de evidencia")),
      );
      return;
    }

    setState(() {
      _sending = true;
    });

    try {
      final ok = await _api.registerDelivery(
        packageId: widget.package.id,
        agentId: widget.agentId,
        latitude: _currentPosition!.latitude,
        longitude: _currentPosition!.longitude,
        imageBytes: _imageBytes!,
        filename: "evidencia_${widget.package.id}.jpg",
      );

      if (!mounted) return;

      if (ok) {
        /// Guardar coordenadas REALES de entrega
        _entregaLat = _currentPosition!.latitude;
        _entregaLng = _currentPosition!.longitude;

        setState(() {
          _entregaRegistrada = true;
        });

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Entrega registrada correctamente")),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Error al registrar la entrega")),
        );
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Error de conexión: $e")),
      );
    } finally {
      if (mounted) {
        setState(() {
          _sending = false;
        });
      }
    }
  }

  /// Mapa que muestra dónde se ENTREGÓ realmente el paquete
  Widget _mapaEntregaReal() {
    if (_entregaLat == null || _entregaLng == null) {
      return const SizedBox.shrink();
    }

    return SizedBox(
      height: 250,
      child: FlutterMap(
        options: MapOptions(
          center: LatLng(_entregaLat!, _entregaLng!),   // ← CORREGIDO
          zoom: 17,                                      // ← CORREGIDO
        ),
        children: [
          TileLayer(
            urlTemplate: "https://{s}.tile.openstreetmap.org/{z}/{x}/{y}.png",
            userAgentPackageName: "com.example.paquexpress_osm_app",
            subdomains: const ["a", "b", "c"],
          ),
          MarkerLayer(
            markers: [
              Marker(
                point: LatLng(_entregaLat!, _entregaLng!),
                width: 45,
                height: 45,
                builder: (_) => const Icon(
                  Icons.location_on,
                  color: Colors.green,
                  size: 38,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final package = widget.package;
    final destino = LatLng(package.lat, package.lng);
    final center = _currentPosition ?? destino;

    return Scaffold(
      appBar: AppBar(
        title: Text("Entrega ${package.code}"),
      ),
      body: Column(
        children: [
          // 🔵 Mapa destino / ubicación actual
          Expanded(
            flex: 3,
            child: FlutterMap(
              options: MapOptions(
                center: center,
                zoom: 15,
              ),
              children: [
                TileLayer(
                  urlTemplate: "https://{s}.tile.openstreetmap.org/{z}/{x}/{y}.png",
                  subdomains: const ["a", "b", "c"],
                  userAgentPackageName: "com.example.paquexpress_osm_app",
                ),
                MarkerLayer(
                  markers: [
                    /// Punto de destino (rojo)
                    Marker(
                      point: destino,
                      width: 40,
                      height: 40,
                      builder: (_) => const Icon(
                        Icons.location_on,
                        color: Colors.red,
                        size: 32,
                      ),
                    ),

                    /// Ubicación actual (azul)
                    if (_currentPosition != null)
                      Marker(
                        point: _currentPosition!,
                        width: 40,
                        height: 40,
                        builder: (_) => const Icon(
                          Icons.person_pin_circle,
                          color: Colors.blue,
                          size: 32,
                        ),
                      ),
                  ],
                ),
              ],
            ),
          ),

          // 🔵 Mapa REAL de entrega (si ya está entregado)
          if (_entregaRegistrada) _mapaEntregaReal(),

          Expanded(
            flex: 2,
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      package.address,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text("Destinatario: ${package.recipient}"),
                    const SizedBox(height: 4),
                    Text("Destino planeado: ${package.lat}, ${package.lng}"),
                    const SizedBox(height: 8),
                    const Divider(),

                    const Text(
                      "Evidencia fotográfica",
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 8),

                    Row(
                      children: [
                        ElevatedButton.icon(
                          onPressed: _pickImage,
                          icon: const Icon(Icons.camera_alt),
                          label: const Text("Tomar foto"),
                        ),
                        const SizedBox(width: 12),
                        if (_imageBytes != null)
                          const Icon(Icons.check_circle, color: Colors.green),
                      ],
                    ),

                    if (_imageBytes != null)
                      Padding(
                        padding: const EdgeInsets.only(top: 12),
                        child: SizedBox(
                          height: 140,
                          child: Image.memory(
                            _imageBytes!,
                            fit: BoxFit.cover,
                          ),
                        ),
                      ),

                    const SizedBox(height: 12),

                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton.icon(
                        onPressed:
                            (_sending || _entregaRegistrada) ? null : _confirmDelivery,
                        icon: _sending
                            ? const SizedBox(
                                width: 18,
                                height: 18,
                                child: CircularProgressIndicator(strokeWidth: 2),
                              )
                            : const Icon(Icons.check),
                        label:
                            Text(_sending ? "Enviando..." : "PAQUETE ENTREGADO"),
                      ),
                    ),

                    if (_entregaRegistrada)
                      Column(
                        children: [
                          const SizedBox(height: 12),
                          SizedBox(
                            width: double.infinity,
                            child: OutlinedButton.icon(
                              onPressed: () =>
                                  Navigator.pop(context, true),
                              icon: const Icon(Icons.refresh),
                              label: const Text("Reiniciar y volver a la lista"),
                            ),
                          ),
                        ],
                      )
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
