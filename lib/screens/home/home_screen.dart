import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../remote/remote_screen.dart';
import '../../models/ac_brand.dart';
import '../../services/ir_platform_channel.dart';
import '../../services/language_service.dart';
import '../../widgets/app_background.dart';
import 'widgets/add_device_dialog.dart';
import 'widgets/device_card.dart';
import 'widgets/home_header.dart';
import 'widgets/ir_status_dialog.dart';
import 'widgets/settings_dialog.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  bool _isFirstLoad = true;
  AcBrand? _defaultDeviceBrand;
  List<AcBrand> _devices = List.of(AcBrand.values);

  @override
  void initState() {
    super.initState();
    _loadDevices();
    _checkDefaultDevice();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _checkIrSensor();
    });
  }

  Future<void> _persistDevices() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(
      'my_ac_devices',
      _devices.map((b) => b.displayName).toList(),
    );
  }

  Future<void> _loadDevices() async {
    final prefs = await SharedPreferences.getInstance();
    final savedNames = prefs.getStringList('my_ac_devices');
    final savedBrands = savedNames
        ?.map(AcBrand.fromDisplayName)
        .whereType<AcBrand>()
        .toList();

    /* Upgrade the old 4-brand list, or reset if unparsable. */
    if (savedBrands == null || savedBrands.length <= 4) {
      await _persistDevices();
    } else if (mounted) {
      setState(() {
        _devices = savedBrands;
      });
    }
  }

  Future<void> _checkDefaultDevice() async {
    final prefs = await SharedPreferences.getInstance();
    final defaultBrand = AcBrand.fromDisplayName(
      prefs.getString('default_device_brand'),
    );
    if (!mounted) return;

    setState(() {
      _defaultDeviceBrand = defaultBrand;
    });

    if (_isFirstLoad && defaultBrand != null) {
      _isFirstLoad = false;
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => RemoteScreen(
            name: defaultBrand.displayName,
            brand: defaultBrand,
          ),
        ),
      ).then((_) {
        _checkDefaultDevice();
      });
    }
  }

  Future<void> _checkIrSensor() async {
    final prefs = await SharedPreferences.getInstance();
    final hasShownBefore = prefs.getBool('has_shown_ir_check') ?? false;
    final hasIr = await IrBlasterService.hasIrEmitter();

    if (!hasIr) {
      /* Warn every time there's no IR hardware */
      if (mounted) {
        showIrStatusDialog(context, isWarning: true);
      }
    } else {
      /* Has IR: only inform once, on first run */
      if (!hasShownBefore) {
        await prefs.setBool('has_shown_ir_check', true);
        if (mounted) {
          showIrStatusDialog(context, isWarning: false);
        }
      }
    }
  }

  Future<void> _addDevice(AcBrand brand) async {
    if (_devices.contains(brand)) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            LanguageService().currentLanguage == 'vi'
                ? 'Thiết bị ${brand.displayName} đã tồn tại!'
                : '${brand.displayName} device already exists!',
          ),
          backgroundColor: Colors.redAccent,
        ),
      );
      return;
    }
    setState(() {
      _devices.add(brand);
    });
    await _persistDevices();
  }

  Future<void> _deleteDevice(AcBrand brand) async {
    setState(() {
      _devices.remove(brand);
    });
    await _persistDevices();

    /* Clear default device if it was the one deleted */
    if (_defaultDeviceBrand == brand) {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove('default_device_name');
      await prefs.remove('default_device_brand');
      _checkDefaultDevice();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          const AppBackground(),

          /* Glowing background spot */
          Positioned(
            top: -150,
            right: -50,
            child: Container(
              width: 300,
              height: 300,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  colors: [
                    Colors.blue.withOpacity(0.15),
                    Colors.blue.withOpacity(0.0),
                  ],
                ),
              ),
            ),
          ),

          /* Main content */
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 24),

                  HomeHeader(
                    onOpenSettings: () => showSettingsDialog(
                      context,
                      onLanguageChanged: () => setState(() {}),
                    ),
                  ),

                  const SizedBox(height: 32),

                  /* List of devices */
                  Expanded(
                    child: ListView.builder(
                      physics: const BouncingScrollPhysics(),
                      itemCount: _devices.length,
                      itemBuilder: (context, index) {
                        final brand = _devices[index];
                        return DeviceCard(
                          brand: brand,
                          isDefault: _defaultDeviceBrand == brand,
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => RemoteScreen(
                                  name: brand.displayName,
                                  brand: brand,
                                ),
                              ),
                            ).then((_) {
                              _checkDefaultDevice();
                            });
                          },
                          onDelete: () => _deleteDevice(brand),
                        );
                      },
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        elevation: 8,
        backgroundColor: Colors.blueAccent[700],
        onPressed: () => showAddDeviceDialog(context, onAdd: _addDevice),
        child: const Icon(Icons.add, color: Colors.white, size: 28),
      ),
    );
  }
}
