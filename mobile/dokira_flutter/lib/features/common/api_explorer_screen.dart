import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/network/api_client.dart';
import '../auth/auth_controller.dart';

enum ApiMethod { get, postForm, postJson, putForm, putJson, delete }

class ApiAction {
  final String title;
  final ApiMethod method;
  final String path;
  final Map<String, String> bodyFields;
  final Map<String, String> queryFields;

  const ApiAction({
    required this.title,
    required this.method,
    required this.path,
    this.bodyFields = const {},
    this.queryFields = const {},
  });
}

class ApiExplorerSection {
  final String title;
  final List<ApiAction> actions;

  const ApiExplorerSection({required this.title, required this.actions});
}

class ApiExplorerScreen extends StatefulWidget {
  const ApiExplorerScreen({
    super.key,
    required this.title,
    required this.sections,
  });

  final String title;
  final List<ApiExplorerSection> sections;

  @override
  State<ApiExplorerScreen> createState() => _ApiExplorerScreenState();
}

class _ApiExplorerScreenState extends State<ApiExplorerScreen> {
  final ApiClient _api = ApiClient.instance;

  bool _busy = false;
  String _output = 'Sélectionnez une action API.';

  Future<Map<String, String>?> _promptFields(
    BuildContext context,
    String title,
    Map<String, String> fields,
  ) async {
    if (fields.isEmpty) return {};

    final controllers = {
      for (final e in fields.entries) e.key: TextEditingController(text: e.value),
    };

    final result = await showDialog<Map<String, String>>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(title),
        content: SizedBox(
          width: 420,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: fields.keys
                  .map(
                    (key) => Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: TextField(
                        controller: controllers[key],
                        decoration: InputDecoration(
                          border: const OutlineInputBorder(),
                          labelText: key,
                        ),
                      ),
                    ),
                  )
                  .toList(),
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Annuler'),
          ),
          FilledButton(
            onPressed: () {
              final map = {
                for (final e in controllers.entries) e.key: e.value.text.trim(),
              };
              Navigator.of(context).pop(map);
            },
            child: const Text('Valider'),
          ),
        ],
      ),
    );

    for (final c in controllers.values) {
      c.dispose();
    }
    return result;
  }

  Future<void> _run(ApiAction action) async {
    Map<String, String> bodyFields = {};
    Map<String, String> queryFields = {};

    if (action.queryFields.isNotEmpty) {
      final values = await _promptFields(context, '${action.title} - paramètres', action.queryFields);
      if (values == null) return;
      queryFields = values;
    }

    if (action.bodyFields.isNotEmpty) {
      final values = await _promptFields(context, '${action.title} - corps', action.bodyFields);
      if (values == null) return;
      bodyFields = values;
    }

    setState(() => _busy = true);

    final path = _replacePathParams(action.path, {
      ...queryFields,
      ...bodyFields,
    });

    final query = {
      for (final e in queryFields.entries)
        if (!action.path.contains('{${e.key}}') && e.value.isNotEmpty) e.key: e.value,
    };

    final body = {
      for (final e in bodyFields.entries)
        if (!action.path.contains('{${e.key}}') && e.value.isNotEmpty) e.key: e.value,
    };

    ApiResult result;
    switch (action.method) {
      case ApiMethod.get:
        result = await _api.get(path, query: query);
      case ApiMethod.postForm:
        result = await _api.postForm(path, body: body);
      case ApiMethod.postJson:
        result = await _api.postJson(path, body: body);
      case ApiMethod.putForm:
        result = await _api.putForm(path, body: body);
      case ApiMethod.putJson:
        result = await _api.putJson(path, body: body);
      case ApiMethod.delete:
        result = await _api.delete(path, body: body);
    }

    setState(() {
      _busy = false;
      if (result.ok) {
        _output = 'HTTP ${result.status}\n${ApiClient.pretty(result.data)}';
      } else {
        _output = 'ÉCHEC HTTP ${result.status ?? '-'}\n${result.message ?? ''}\n\n${ApiClient.pretty(result.data)}';
      }
    });
  }

  String _replacePathParams(String path, Map<String, String> values) {
    var result = path;
    for (final entry in values.entries) {
      result = result.replaceAll('{${entry.key}}', entry.value);
    }
    return result;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.title),
        actions: [
          IconButton(
            tooltip: 'Rafraîchir profil',
            onPressed: () => context.read<AuthController>().refreshMe(),
            icon: const Icon(Icons.refresh),
          ),
          IconButton(
            tooltip: 'Déconnexion',
            onPressed: () => context.read<AuthController>().logout(),
            icon: const Icon(Icons.logout),
          ),
        ],
      ),
      body: Row(
        children: [
          Container(
            width: 360,
            decoration: BoxDecoration(
              border: Border(
                right: BorderSide(color: Theme.of(context).colorScheme.outlineVariant),
              ),
            ),
            child: ListView(
              children: widget.sections
                  .map(
                    (section) => ExpansionTile(
                      title: Text(section.title),
                      children: section.actions
                          .map(
                            (a) => ListTile(
                              dense: true,
                              title: Text(a.title),
                              subtitle: Text('${a.method.name.toUpperCase()} ${a.path}'),
                              onTap: _busy ? null : () => _run(a),
                            ),
                          )
                          .toList(),
                    ),
                  )
                  .toList(),
            ),
          ),
          Expanded(
            child: Column(
              children: [
                if (_busy) const LinearProgressIndicator(minHeight: 2),
                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.all(16),
                    child: SelectableText(
                      _output,
                      style: const TextStyle(fontFamily: 'monospace', fontSize: 13),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}


