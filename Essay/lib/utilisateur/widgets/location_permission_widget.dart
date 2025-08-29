import 'package:essay/utilisateur/api/location_service.dart';
import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';

class LocationPermissionWidget extends StatefulWidget {
  final Function(bool) onPermissionChanged;

  const LocationPermissionWidget({Key? key, required this.onPermissionChanged}) : super(key: key);

  @override
  _LocationPermissionWidgetState createState() => _LocationPermissionWidgetState();
}

class _LocationPermissionWidgetState extends State<LocationPermissionWidget> {
  bool _isLoading = false;
  String _errorMessage = '';

  Future<void> _requestLocationPermission() async {
    setState(() {
      _isLoading = true;
      _errorMessage = '';
    });

    try {
      final hasPermission = await LocationService.requestLocationPermission();

      if (hasPermission) {
        // Obtenir et envoyer la position
        final position = await LocationService.getCurrentLocation();
        if (position != null) {
          await LocationService.sendLocationToServer(position);
          widget.onPermissionChanged(true);
        }
      } else {
        setState(() {
          _errorMessage = 'Permission de localisation refusée';
        });
        widget.onPermissionChanged(false);
      }
    } catch (e) {
      setState(() {
        _errorMessage = 'Erreur: $e';
      });
      widget.onPermissionChanged(false);
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text('Localisation Requise'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text('Cette application a besoin de votre localisation pour fonctionner correctement.'),
          SizedBox(height: 16),
          if (_errorMessage.isNotEmpty)
            Text(
              _errorMessage,
              style: TextStyle(color: Colors.red),
            ),
          if (_isLoading)
            CircularProgressIndicator(),
        ],
      ),
      actions: [
        TextButton(
          onPressed: _isLoading ? null : () => Navigator.pop(context),
          child: Text('Plus tard'),
        ),
        ElevatedButton(
          onPressed: _isLoading ? null : _requestLocationPermission,
          child: Text('Autoriser'),
        ),
      ],
    );
  }
}