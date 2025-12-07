import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/package.dart';
import '../services/api_service.dart';
import 'delivery_screen.dart';
import 'login_screen.dart';

class PackageListScreen extends StatefulWidget {
  final int userId;
  const PackageListScreen({super.key, required this.userId});

  @override
  State<PackageListScreen> createState() => _PackageListScreenState();
}

class _PackageListScreenState extends State<PackageListScreen> {
  final ApiService _api = ApiService();
  bool _loading = true;
  List<Package> _packages = [];
  String _userName = "Agente";

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _userName = prefs.getString("user_name") ?? "Agente";
    });

    try {
      final pkgs = await _api.getPackages(widget.userId);
      setState(() {
        _packages = pkgs;
        _loading = false;
      });
    } catch (e) {
      setState(() {
        _loading = false;
      });
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Error al cargar paquetes: $e")),
      );
    }
  }

  Future<void> _logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.clear();
    if (!mounted) return;
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (_) => const LoginScreen()),
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("Entregas asignadas - $_userName"),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: _logout,
          ),
        ],
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: _loadData,
              child: _packages.isEmpty
                  ? ListView(     // ← YA NO ES CONST
                      children: const [
                        SizedBox(height: 200),
                        Center(
                          child: Text(
                            "No hay paquetes asignados",
                            style: TextStyle(fontSize: 16),
                          ),
                        ),
                      ],
                    )
                  : ListView.builder(
                      itemCount: _packages.length,
                      itemBuilder: (context, index) {
                        final pkg = _packages[index];
                        return Card(
                          margin: const EdgeInsets.symmetric(
                              horizontal: 12, vertical: 6),
                          child: ListTile(
                            leading: const Icon(Icons.local_shipping),
                            title: Text(pkg.code),
                            subtitle: Text(pkg.address),
                            trailing: const Icon(Icons.chevron_right),
                            onTap: () async {
                              final updated = await Navigator.push<bool>(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => DeliveryScreen(
                                    package: pkg,
                                    agentId: widget.userId,
                                  ),
                                ),
                              );

                              if (updated == true) {
                                _loadData(); // ← RECARGA AUTOMÁTICA
                              }
                            },
                          ),
                        );
                      },
                    ),
            ),
    );
  }
}
