import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../domain/models/tracking_token.dart';

class TrackingTokenWidget extends StatelessWidget {
  final TrackingToken token;
  final VoidCallback? onCopy;
  final VoidCallback? onShare;
  final VoidCallback? onRefresh;
  final bool showActions;

  const TrackingTokenWidget({
    Key? key,
    required this.token,
    this.onCopy,
    this.onShare,
    this.onRefresh,
    this.showActions = true,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildHeader(),
            const SizedBox(height: 12),
            _buildTokenDisplay(),
            const SizedBox(height: 12),
            _buildTokenInfo(),
            if (showActions) ...[
              const SizedBox(height: 16),
              _buildActions(context),
            ],
          ],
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
            color: _getTokenStatusColor().withOpacity(0.1),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(
            _getTokenStatusIcon(),
            color: _getTokenStatusColor(),
            size: 24,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Tracking Token',
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
              ),
              Text(
                'Order #${token.orderId}',
                style: const TextStyle(
                  fontSize: 12,
                  color: Colors.grey,
                ),
              ),
            ],
          ),
        ),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
          decoration: BoxDecoration(
            color: _getTokenStatusColor().withOpacity(0.1),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: _getTokenStatusColor().withOpacity(0.3),
              width: 1,
            ),
          ),
          child: Text(
            _getTokenStatusText(),
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: _getTokenStatusColor(),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildTokenDisplay() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.grey[50],
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: Colors.grey[200]!,
          width: 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Token',
            style: const TextStyle(
              fontSize: 12,
              color: Colors.grey,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: Text(
                  token.token,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                    fontFamily: 'monospace',
                    letterSpacing: 1.2,
                  ),
                ),
              ),
              IconButton(
                onPressed: () {
                  Clipboard.setData(ClipboardData(text: token.token));
                  // Show snackbar or toast
                },
                icon: const Icon(Icons.copy, size: 20),
                tooltip: 'Copy token',
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildTokenInfo() {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.grey[50],
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: Colors.grey[200]!,
          width: 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Token Information',
            style: const TextStyle(
              fontSize: 12,
              color: Colors.grey,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: _buildInfoItem(
                  label: 'Created',
                  value: _formatDate(token.createdAt),
                ),
              ),
              Expanded(
                child: _buildInfoItem(
                  label: 'Expires',
                  value: _formatDate(token.expiresAt),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: _buildInfoItem(
                  label: 'Time Left',
                  value: _formatTimeUntilExpiration(),
                ),
              ),
              Expanded(
                child: _buildInfoItem(
                  label: 'Security',
                  value: _getSecurityLevel(),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildInfoItem({
    required String label,
    required String value,
  }) {
    return Column(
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
        const SizedBox(height: 2),
        Text(
          value,
          style: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }

  Widget _buildActions(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: OutlinedButton.icon(
            onPressed: onCopy ?? () {
              Clipboard.setData(ClipboardData(text: token.token));
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Token copied to clipboard'),
                  duration: Duration(seconds: 2),
                ),
              );
            },
            icon: const Icon(Icons.copy, size: 16),
            label: const Text('Copy'),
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
          child: OutlinedButton.icon(
            onPressed: onShare,
            icon: const Icon(Icons.share, size: 16),
            label: const Text('Share'),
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
            onPressed: onRefresh,
            icon: const Icon(Icons.refresh, size: 16),
            label: const Text('Refresh'),
            style: ElevatedButton.styleFrom(
              backgroundColor: Theme.of(context).primaryColor,
              foregroundColor: Colors.white,
            ),
          ),
        ),
      ],
    );
  }

  IconData _getTokenStatusIcon() {
    if (token.isExpired) {
      return Icons.error;
    } else if (token.isExpiringSoon) {
      return Icons.warning;
    } else {
      return Icons.check_circle;
    }
  }

  Color _getTokenStatusColor() {
    if (token.isExpired) {
      return Colors.red;
    } else if (token.isExpiringSoon) {
      return Colors.orange;
    } else {
      return Colors.green;
    }
  }

  String _getTokenStatusText() {
    if (token.isExpired) {
      return 'Expired';
    } else if (token.isExpiringSoon) {
      return 'Expiring Soon';
    } else {
      return 'Active';
    }
  }

  String _formatDate(DateTime date) {
    return '${date.day}/${date.month}/${date.year}';
  }

  String _formatTimeUntilExpiration() {
    final now = DateTime.now();
    if (token.expiresAt.isBefore(now)) {
      return 'Expired';
    }
    
    final difference = token.expiresAt.difference(now);
    if (difference.inDays > 0) {
      return '${difference.inDays}d';
    } else if (difference.inHours > 0) {
      return '${difference.inHours}h';
    } else {
      return '${difference.inMinutes}m';
    }
  }

  String _getSecurityLevel() {
    final now = DateTime.now();
    final timeUntilExpiration = token.expiresAt.difference(now);
    
    if (timeUntilExpiration.inDays > 30) {
      return 'High';
    } else if (timeUntilExpiration.inDays > 7) {
      return 'Medium';
    } else {
      return 'Low';
    }
  }
}
