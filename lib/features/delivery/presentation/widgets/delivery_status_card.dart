import 'package:flutter/material.dart';
import '../../domain/models/shipment.dart';

class DeliveryStatusCard extends StatelessWidget {
  final Shipment shipment;
  final VoidCallback? onTap;
  final bool showDetails;
  final bool showActions;

  const DeliveryStatusCard({
    Key? key,
    required this.shipment,
    this.onTap,
    this.showDetails = true,
    this.showActions = false,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildHeader(),
              const SizedBox(height: 12),
              if (showDetails) ...[
                _buildDetails(),
                const SizedBox(height: 12),
              ],
              _buildStatusIndicator(),
              if (showActions) ...[
                const SizedBox(height: 16),
                _buildActions(context),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: _getStatusColor().withOpacity(0.1),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(
            _getStatusIcon(),
            color: _getStatusColor(),
            size: 24,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Order #${shipment.orderId}',
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
              ),
              if (shipment.trackingNumber != null)
                Text(
                  'Tracking: ${shipment.trackingNumber}',
                  style: const TextStyle(
                    fontSize: 12,
                    color: Colors.grey,
                  ),
                ),
            ],
          ),
        ),
        Text(
          _formatDate(shipment.createdAt),
          style: const TextStyle(
            fontSize: 12,
            color: Colors.grey,
          ),
        ),
      ],
    );
  }

  Widget _buildDetails() {
    return Column(
      children: [
        _buildDetailRow(
          icon: Icons.location_on,
          label: 'Pickup',
          value: shipment.pickupLocation.address,
        ),
        const SizedBox(height: 8),
        _buildDetailRow(
          icon: Icons.location_on,
          label: 'Delivery',
          value: shipment.dropoffLocation.address,
        ),
        if (shipment.driverId != null) ...[
          const SizedBox(height: 8),
          _buildDetailRow(
            icon: Icons.person,
            label: 'Driver',
            value: 'Driver #${shipment.driverId}',
          ),
        ],
        if (shipment.notes != null && shipment.notes!.isNotEmpty) ...[
          const SizedBox(height: 8),
          _buildDetailRow(
            icon: Icons.note,
            label: 'Notes',
            value: shipment.notes!,
          ),
        ],
      ],
    );
  }

  Widget _buildDetailRow({
    required IconData icon,
    required String label,
    required String value,
  }) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(
          icon,
          size: 16,
          color: Colors.grey[600],
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: const TextStyle(
                  fontSize: 12,
                  color: Colors.grey,
                  fontWeight: FontWeight.w500,
                ),
              ),
              Text(
                value,
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildStatusIndicator() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: _getStatusColor().withOpacity(0.1),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: _getStatusColor().withOpacity(0.3),
          width: 1,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            _getStatusIcon(),
            size: 16,
            color: _getStatusColor(),
          ),
          const SizedBox(width: 8),
          Text(
            _getStatusText(),
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: _getStatusColor(),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActions(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: OutlinedButton.icon(
            onPressed: () {
              // Navigate to tracking details
            },
            icon: const Icon(Icons.track_changes, size: 16),
            label: const Text('Track'),
            style: OutlinedButton.styleFrom(
              foregroundColor: Theme.of(context).primaryColor,
              side: BorderSide(
                color: Theme.of(context).primaryColor,
              ),
            ),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: ElevatedButton.icon(
            onPressed: () {
              // Show delivery details
            },
            icon: const Icon(Icons.info_outline, size: 16),
            label: const Text('Details'),
            style: ElevatedButton.styleFrom(
              backgroundColor: Theme.of(context).primaryColor,
              foregroundColor: Colors.white,
            ),
          ),
        ),
      ],
    );
  }

  IconData _getStatusIcon() {
    switch (shipment.status) {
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

  Color _getStatusColor() {
    switch (shipment.status) {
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

  String _getStatusText() {
    switch (shipment.status) {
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

  String _formatDate(DateTime date) {
    final now = DateTime.now();
    final difference = now.difference(date);

    if (difference.inDays > 0) {
      return '${difference.inDays}d ago';
    } else if (difference.inHours > 0) {
      return '${difference.inHours}h ago';
    } else if (difference.inMinutes > 0) {
      return '${difference.inMinutes}m ago';
    } else {
      return 'Just now';
    }
  }
}
