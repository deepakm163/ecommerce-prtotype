import 'package:flutter/material.dart';
import '../repositories/admin_repository.dart';

class AdminThemesUseCase {
  final AdminRepository _repository;

  AdminThemesUseCase(this._repository);

  Future<List<Map<String, dynamic>>> getThemes(String tenantId) async {
    return await _repository.getThemes(tenantId);
  }

  Future<Map<String, dynamic>?> getTheme(String themeId, String tenantId) async {
    return await _repository.getTheme(themeId, tenantId);
  }

  Future<void> createTheme(Map<String, dynamic> themeData, String tenantId) async {
    _validateThemeData(themeData);
    
    final enrichedData = {
      ...themeData,
      'tenantId': tenantId,
      'createdAt': DateTime.now().toIso8601String(),
      'updatedAt': DateTime.now().toIso8601String(),
      'isActive': themeData['isActive'] ?? false,
      'version': themeData['version'] ?? '1.0.0',
    };

    await _repository.createTheme(enrichedData, tenantId);
  }

  Future<void> updateTheme(String themeId, Map<String, dynamic> themeData, String tenantId) async {
    _validateThemeData(themeData);
    
    final enrichedData = {
      ...themeData,
      'updatedAt': DateTime.now().toIso8601String(),
      'version': _incrementVersion(themeData['version'] ?? '1.0.0'),
    };

    await _repository.updateTheme(themeId, enrichedData, tenantId);
  }

  Future<void> deleteTheme(String themeId, String tenantId) async {
    await _repository.deleteTheme(themeId, tenantId);
  }

  Future<void> activateTheme(String themeId, String tenantId) async {
    // First, deactivate all other themes
    final themes = await _repository.getThemes(tenantId);
    for (final theme in themes) {
      if (theme['id'] != themeId && theme['isActive'] == true) {
        await _repository.updateTheme(theme['id'], {'isActive': false}, tenantId);
      }
    }
    
    // Then activate the selected theme
    await _repository.activateTheme(themeId, tenantId);
  }

  Future<void> duplicateTheme(String themeId, String tenantId, String newName) async {
    final originalTheme = await _repository.getTheme(themeId, tenantId);
    if (originalTheme == null) {
      throw ArgumentError('Theme not found');
    }

    final duplicatedData = {
      ...originalTheme,
      'name': newName,
      'isActive': false,
      'createdAt': DateTime.now().toIso8601String(),
      'updatedAt': DateTime.now().toIso8601String(),
      'version': '1.0.0',
    };

    // Remove the id field so a new one is generated
    duplicatedData.remove('id');
    
    await _repository.createTheme(duplicatedData, tenantId);
  }

  Future<void> bulkUpdateThemes(List<String> themeIds, String tenantId, Map<String, dynamic> updates) async {
    for (final themeId in themeIds) {
      await _repository.updateTheme(themeId, updates, tenantId);
    }
  }

  Future<void> bulkDeleteThemes(List<String> themeIds, String tenantId) async {
    for (final themeId in themeIds) {
      await _repository.deleteTheme(themeId, tenantId);
    }
  }

  // Validation methods
  void _validateThemeData(Map<String, dynamic> themeData) {
    final requiredFields = ['name', 'primaryColor', 'secondaryColor'];
    
    for (final field in requiredFields) {
      if (themeData[field] == null || themeData[field].toString().trim().isEmpty) {
        throw ArgumentError('$field is required');
      }
    }

    // Validate color format (hex colors)
    if (themeData['primaryColor'] != null) {
      if (!_isValidHexColor(themeData['primaryColor'])) {
        throw ArgumentError('Primary color must be a valid hex color');
      }
    }

    if (themeData['secondaryColor'] != null) {
      if (!_isValidHexColor(themeData['secondaryColor'])) {
        throw ArgumentError('Secondary color must be a valid hex color');
      }
    }

    // Validate version format
    if (themeData['version'] != null) {
      if (!_isValidVersion(themeData['version'])) {
        throw ArgumentError('Version must be in semantic versioning format (e.g., 1.0.0)');
      }
    }
  }

  bool _isValidHexColor(String color) {
    final hexColorRegex = RegExp(r'^#([A-Fa-f0-9]{6}|[A-Fa-f0-9]{3})$');
    return hexColorRegex.hasMatch(color);
  }

  bool _isValidVersion(String version) {
    final versionRegex = RegExp(r'^\d+\.\d+\.\d+$');
    return versionRegex.hasMatch(version);
  }

  String _incrementVersion(String currentVersion) {
    final parts = currentVersion.split('.');
    if (parts.length != 3) return '1.0.0';
    
    final major = int.tryParse(parts[0]) ?? 1;
    final minor = int.tryParse(parts[1]) ?? 0;
    final patch = int.tryParse(parts[2]) ?? 0;
    
    return '${major}.${minor}.${patch + 1}';
  }

  // Helper methods
  String getThemeStatus(bool isActive) {
    return isActive ? 'Active' : 'Inactive';
  }

  Color getThemeStatusColor(bool isActive) {
    return isActive ? Colors.green : Colors.grey;
  }

  String formatVersion(String version) {
    return 'v$version';
  }

  String formatDate(DateTime date) {
    return '${date.day}/${date.month}/${date.year}';
  }

  String formatDateTime(DateTime dateTime) {
    return '${dateTime.day}/${dateTime.month}/${dateTime.year} ${dateTime.hour}:${dateTime.minute.toString().padLeft(2, '0')}';
  }

  bool isThemeActive(Map<String, dynamic> theme) {
    return theme['isActive'] == true;
  }

  bool canActivateTheme(Map<String, dynamic> theme) {
    return theme['isActive'] != true;
  }

  bool canDeleteTheme(Map<String, dynamic> theme) {
    return theme['isActive'] != true;
  }

  bool canDuplicateTheme(Map<String, dynamic> theme) {
    return true; // Any theme can be duplicated
  }

  Map<String, dynamic> getDefaultThemeData() {
    return {
      'name': 'Default Theme',
      'primaryColor': '#1976D2',
      'secondaryColor': '#424242',
      'backgroundColor': '#FFFFFF',
      'textColor': '#000000',
      'accentColor': '#FF4081',
      'fontFamily': 'Roboto',
      'fontSize': 14.0,
      'borderRadius': 8.0,
      'shadow': true,
      'description': 'Default theme for the application',
    };
  }

  Map<String, dynamic> getDarkThemeData() {
    return {
      'name': 'Dark Theme',
      'primaryColor': '#BB86FC',
      'secondaryColor': '#03DAC6',
      'backgroundColor': '#121212',
      'textColor': '#FFFFFF',
      'accentColor': '#FF4081',
      'fontFamily': 'Roboto',
      'fontSize': 14.0,
      'borderRadius': 8.0,
      'shadow': true,
      'description': 'Dark theme for better visibility in low light',
    };
  }
}
