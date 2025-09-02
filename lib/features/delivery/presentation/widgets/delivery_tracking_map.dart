import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import '../../domain/models/shipment.dart';
import '../../domain/models/driver_location.dart';

class DeliveryTrackingMap extends StatefulWidget {
  final Shipment shipment;
  final DriverLocation? driverLocation;
  final double? progress;
  final Duration? eta;
  final Function(LatLng)? onMapTapped;
  final bool showRoute;
  final bool showDriverLocation;
  final bool showDestination;

  const DeliveryTrackingMap({
    Key? key,
    required this.shipment,
    this.driverLocation,
    this.progress,
    this.eta,
    this.onMapTapped,
    this.showRoute = true,
    this.showDriverLocation = true,
    this.showDestination = true,
  }) : super(key: key);

  @override
  State<DeliveryTrackingMap> createState() => _DeliveryTrackingMapState();
}

class _DeliveryTrackingMapState extends State<DeliveryTrackingMap> {
  GoogleMapController? _mapController;
  Set<Marker> _markers = {};
  Set<Polyline> _polylines = {};
  LatLng? _center;

  @override
  void initState() {
    super.initState();
    _initializeMap();
  }

  @override
  void didUpdateWidget(DeliveryTrackingMap oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.shipment != widget.shipment ||
        oldWidget.driverLocation != widget.driverLocation) {
      _updateMap();
    }
  }

  void _initializeMap() {
    _center = LatLng(
      widget.shipment.pickupLocation.lat,
      widget.shipment.pickupLocation.lng,
    );
    _updateMap();
  }

  void _updateMap() {
    _markers.clear();
    _polylines.clear();

    // Add pickup location marker
    _markers.add(
      Marker(
        markerId: const MarkerId('pickup'),
        position: LatLng(
          widget.shipment.pickupLocation.lat,
          widget.shipment.pickupLocation.lng,
        ),
        icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueGreen),
        infoWindow: InfoWindow(
          title: 'Pickup Location',
          snippet: widget.shipment.pickupLocation.address,
        ),
      ),
    );

    // Add destination marker
    if (widget.showDestination) {
      _markers.add(
        Marker(
          markerId: const MarkerId('destination'),
          position: LatLng(
            widget.shipment.dropoffLocation.lat,
            widget.shipment.dropoffLocation.lng,
          ),
          icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueRed),
          infoWindow: InfoWindow(
            title: 'Delivery Destination',
            snippet: widget.shipment.dropoffLocation.address,
          ),
        ),
      );
    }

    // Add driver location marker
    if (widget.showDriverLocation && widget.driverLocation != null) {
      _markers.add(
        Marker(
          markerId: const MarkerId('driver'),
          position: LatLng(
            widget.driverLocation!.lat,
            widget.driverLocation!.lng,
          ),
          icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueBlue),
          infoWindow: InfoWindow(
            title: 'Driver Location',
            snippet: widget.driverLocation!.address ?? 'Current Location',
          ),
        ),
      );
    }

    // Add route polyline
    if (widget.showRoute && widget.driverLocation != null) {
      _polylines.add(
        Polyline(
          polylineId: const PolylineId('route'),
          points: [
            LatLng(
              widget.driverLocation!.lat,
              widget.driverLocation!.lng,
            ),
            LatLng(
              widget.shipment.dropoffLocation.lat,
              widget.shipment.dropoffLocation.lng,
            ),
          ],
          color: Colors.blue,
          width: 3,
          patterns: [PatternItem.dash(20), PatternItem.gap(10)],
        ),
      );
    }

    // Update map center to show all markers
    _updateMapCenter();
  }

  void _updateMapCenter() {
    if (_markers.isEmpty) return;

    double minLat = _markers.first.position.latitude;
    double maxLat = _markers.first.position.latitude;
    double minLng = _markers.first.position.longitude;
    double maxLng = _markers.first.position.longitude;

    for (final marker in _markers) {
      minLat = minLat < marker.position.latitude ? minLat : marker.position.latitude;
      maxLat = maxLat > marker.position.latitude ? maxLat : marker.position.latitude;
      minLng = minLng < marker.position.longitude ? minLng : marker.position.longitude;
      maxLng = maxLng > marker.position.longitude ? maxLng : marker.position.longitude;
    }

    final centerLat = (minLat + maxLat) / 2;
    final centerLng = (minLng + maxLng) / 2;
    _center = LatLng(centerLat, centerLng);

    // Calculate appropriate zoom level
    final latDiff = maxLat - minLat;
    final lngDiff = maxLng - minLng;
    final maxDiff = latDiff > lngDiff ? latDiff : lngDiff;
    
    double zoom = 14.0;
    if (maxDiff > 0.1) zoom = 10.0;
    if (maxDiff > 0.5) zoom = 8.0;
    if (maxDiff > 1.0) zoom = 6.0;

    _mapController?.animateCamera(
      CameraUpdate.newCameraPosition(
        CameraPosition(
          target: _center!,
          zoom: zoom,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 300,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(12),
        child: Stack(
          children: [
            GoogleMap(
              initialCameraPosition: CameraPosition(
                target: _center ?? const LatLng(40.7128, -74.0060),
                zoom: 14.0,
              ),
              onMapCreated: (GoogleMapController controller) {
                _mapController = controller;
              },
              markers: _markers,
              polylines: _polylines,
              onTap: (LatLng position) {
                widget.onMapTapped?.call(position);
              },
              mapType: MapType.normal,
              myLocationEnabled: false,
              myLocationButtonEnabled: false,
              zoomControlsEnabled: true,
              compassEnabled: true,
              mapToolbarEnabled: false,
            ),
            if (widget.progress != null || widget.eta != null)
              Positioned(
                top: 16,
                right: 16,
                child: Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(8),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.1),
                        blurRadius: 4,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (widget.progress != null)
                        Text(
                          'Progress: ${(widget.progress! * 100).round()}%',
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      if (widget.eta != null)
                        Text(
                          'ETA: ${_formatDuration(widget.eta!)}',
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            Positioned(
              bottom: 16,
              left: 16,
              right: 16,
              child: Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(8),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.1),
                      blurRadius: 4,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: Row(
                  children: [
                    Icon(
                      _getStatusIcon(widget.shipment.status),
                      color: _getStatusColor(widget.shipment.status),
                      size: 20,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        _getStatusText(widget.shipment.status),
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    if (widget.shipment.trackingNumber != null)
                      Text(
                        widget.shipment.trackingNumber!,
                        style: const TextStyle(
                          fontSize: 12,
                          color: Colors.grey,
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _formatDuration(Duration duration) {
    if (duration.inHours > 0) {
      return '${duration.inHours}h ${duration.inMinutes % 60}m';
    } else {
      return '${duration.inMinutes}m';
    }
  }

  IconData _getStatusIcon(ShipmentStatus status) {
    switch (status) {
      case ShipmentStatus.pending:
        return Icons.schedule;
      case ShipmentStatus.assigned:
        return Icons.person;
      case ShipmentStatus.pickedUp:
        return Icons.local_shipping;
      case ShipmentStatus.inTransit:
        return Icons.directions_car;
      case ShipmentStatus.delivered:
        return Icons.check_circle;
      case ShipmentStatus.failed:
        return Icons.error;
      case ShipmentStatus.cancelled:
        return Icons.cancel;
    }
  }

  Color _getStatusColor(ShipmentStatus status) {
    switch (status) {
      case ShipmentStatus.pending:
        return Colors.orange;
      case ShipmentStatus.assigned:
        return Colors.blue;
      case ShipmentStatus.pickedUp:
        return Colors.purple;
      case ShipmentStatus.inTransit:
        return Colors.deepOrange;
      case ShipmentStatus.delivered:
        return Colors.green;
      case ShipmentStatus.failed:
        return Colors.red;
      case ShipmentStatus.cancelled:
        return Colors.grey;
    }
  }

  String _getStatusText(ShipmentStatus status) {
    switch (status) {
      case ShipmentStatus.pending:
        return 'Pending';
      case ShipmentStatus.assigned:
        return 'Assigned';
      case ShipmentStatus.pickedUp:
        return 'Picked Up';
      case ShipmentStatus.inTransit:
        return 'In Transit';
      case ShipmentStatus.delivered:
        return 'Delivered';
      case ShipmentStatus.failed:
        return 'Failed';
      case ShipmentStatus.cancelled:
        return 'Cancelled';
    }
  }
}
