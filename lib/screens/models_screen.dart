import 'package:flutter/material.dart';
import '../services/models_service.dart';
import '../services/download_service.dart';
import '../services/device_checker.dart';
import '../data/model_data.dart';

class ModelsScreen extends StatefulWidget {
  @override
  _ModelsScreenState createState() => _ModelsScreenState();
}

class _ModelsScreenState extends State<ModelsScreen> {
  late Future<List<AIModelInfo>> modelsFuture;

  @override
  void initState() {
    super.initState();
    modelsFuture = ModelsService.fetchModels();
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<List<AIModelInfo>>(
      future: modelsFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return Center(child: CircularProgressIndicator());
        }

        if (!snapshot.hasData) {
          return Center(child: Text("Failed to load models"));
        }

        List<AIModelInfo> models = snapshot.data!;

        return ListView.builder(
          itemCount: models.length,
          itemBuilder: (context, index) {
            return FutureBuilder<String>(
              future: DeviceChecker.getModelCompatibility(models[index].ramRequired),
              builder: (context, comp) {
                String status = comp.data ?? "loading";
                return _buildModelCard(models[index], status);
              },
            );
          },
        );
      },
    );
  }

  Widget _buildModelCard(AIModelInfo model, String status) {
    return Card(
      margin: EdgeInsets.all(12),
      child: ListTile(
        title: Text(model.name),
        subtitle: Text("${model.description}\nSize: ${model.size}"),
        isThreeLine: true,
        trailing: _buildStatusBadge(status),
        onTap: () => _openModelDialog(model, status),
      ),
    );
  }

  Widget _buildStatusBadge(String s) {
    Color c = Colors.grey;
    String label = "Checking...";

    if (s == "compatible") {
      c = Colors.green;
      label = "OK";
    } else if (s == "slow") {
      c = Colors.orange;
      label = "Slow";
    } else if (s == "not_supported") {
      c = Colors.red;
      label = "No";
    }

    return Container(
      padding: EdgeInsets.all(8),
      decoration: BoxDecoration(color: c, borderRadius: BorderRadius.circular(6)),
      child: Text(label),
    );
  }

  void _openModelDialog(AIModelInfo model, String status) async {
    if (status == "not_supported") {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Your device cannot run this model")),
      );
      return;
    }

    bool already = await DownloadService.fileExists(model.filename);

    showDialog(
      context: context,
      builder: (_) {
        double progress = 0;

        return StatefulBuilder(
          builder: (context, setState) {
            return AlertDialog(
              title: Text(model.name),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(model.description),
                  SizedBox(height: 16),
                  already
                      ? Text("Model already downloaded")
                      : LinearProgressIndicator(value: progress),
                ],
              ),
              actions: [
                if (!already)
                  TextButton(
                    child: Text("Download"),
                    onPressed: () async {
                      await DownloadService.downloadModel(
                        url: model.url,
                        filename: model.filename,
                        onProgress: (p) {
                          setState(() => progress = p);
                        },
                      );
                      Navigator.pop(context);
                    },
                  ),
                TextButton(
                  child: Text("Close"),
                  onPressed: () => Navigator.pop(context),
                ),
              ],
            );
          },
        );
      },
    );
  }
}
