// class AIModelInfo {
//   final String id;
//   final String name;
//   final String description;
//   final double sizeGB;
//   final String type;
//   final bool supportsVision;
//   final bool supportsAudio;
//   final bool supportsVideo;
//   final double minRamGB;
//   final String license;

//   AIModelInfo({
//     required this.id,
//     required this.name,
//     required this.description,
//     required this.sizeGB,
//     required this.type,
//     required this.supportsVision,
//     required this.supportsAudio,
//     required this.supportsVideo,
//     required this.minRamGB,
//     required this.license,
//   });
// }
import 'dart:convert';

class AIModelInfo {
  final String id;
  final String name;
  final String description;
  final String size;
  final double ramRequired;
  final String url;
  final String filename;
  final String template;

  AIModelInfo({
    required this.id,
    required this.name,
    required this.description,
    required this.size,
    required this.ramRequired,
    required this.url,
    required this.filename,
    required this.template,
  });

  factory AIModelInfo.fromJson(Map<String, dynamic> json) {
    return AIModelInfo(
      id: json['id'],
      name: json['name'],
      description: json['description'],
      size: json['size'],
      ramRequired: (json['ram_required_gb'] as num).toDouble(),
      url: json['url'],
      filename: json['filename'],
      template: json['template'],
    );
  }
}
