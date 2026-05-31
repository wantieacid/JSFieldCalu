import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class FormulasScreen extends StatefulWidget {
  const FormulasScreen({super.key});

  @override
  State<FormulasScreen> createState() => _FormulasScreenState();
}

class _FormulasScreenState extends State<FormulasScreen> {
  List<Map<String, dynamic>> _all = [];
  List<Map<String, dynamic>> _filtered = [];
  String _query = '';
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final raw = await rootBundle.loadString('assets/formulas_zh.json');
    final list = (jsonDecode(raw) as List).cast<Map<String, dynamic>>();
    setState(() {
      _all = list;
      _filtered = list;
      _loading = false;
    });
  }

  void _search(String q) {
    setState(() {
      _query = q;
      if (q.isEmpty) {
        _filtered = _all;
        return;
      }
      final lower = q.toLowerCase();
      _filtered = _all.where((item) {
        final title = (item['title'] as String).toLowerCase();
        final keywords = (item['keywords'] as List).join(' ').toLowerCase();
        final body = (item['body'] as String).toLowerCase();
        return title.contains(lower) ||
            keywords.contains(lower) ||
            body.contains(lower);
      }).toList();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('公式说明'),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(64),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
            child: SearchBar(
              hintText: '搜索：超焦距、放大率、等效光圈…',
              leading: const Icon(Icons.search),
              onChanged: _search,
              trailing: _query.isNotEmpty
                  ? [
                      IconButton(
                        icon: const Icon(Icons.clear),
                        onPressed: () => _search(''),
                      ),
                    ]
                  : null,
            ),
          ),
        ),
      ),
      body: SafeArea(
        child: _loading
            ? const Center(child: CircularProgressIndicator())
            : _filtered.isEmpty
                ? const Center(child: Text('未找到匹配公式'))
                : ListView.builder(
                    padding: const EdgeInsets.all(16),
                  itemCount: _filtered.length,
                  itemBuilder: (context, i) {
                    final item = _filtered[i];
                    return Card(
                      margin: const EdgeInsets.only(bottom: 12),
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              item['title'] as String,
                              style: Theme.of(context)
                                  .textTheme
                                  .titleMedium
                                  ?.copyWith(fontWeight: FontWeight.bold),
                            ),
                            const SizedBox(height: 8),
                            Container(
                              width: double.infinity,
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: Colors.grey.shade100,
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Text(
                                item['formula'] as String,
                                style: const TextStyle(
                                  fontFamily: 'monospace',
                                  fontSize: 14,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(item['body'] as String),
                            if (item['conditions'] != null) ...[
                              const SizedBox(height: 8),
                              Text(
                                '适用条件：${item['conditions']}',
                                style: TextStyle(
                                  fontSize: 13,
                                  color: Colors.grey.shade700,
                                  fontStyle: FontStyle.italic,
                                ),
                              ),
                            ],
                            if (item['reference'] != null) ...[
                              const SizedBox(height: 4),
                              Text(
                                '参考：${item['reference']}',
                                style: TextStyle(
                                  fontSize: 12,
                                  color: Colors.grey.shade500,
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                    );
                  },
                ),
      ),
    );
  }
}
