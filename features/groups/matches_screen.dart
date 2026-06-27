import 'package:flutter/material.dart';
import '../../services/api_service.dart';
import 'models/group_model.dart';
import 'models/match_model.dart';
import 'widgets/match_card.dart';

// Seçili grubun tüm maçlarını listeleyen ekran
class GroupMatchesScreen extends StatefulWidget {
  final Group group;

  const GroupMatchesScreen({super.key, required this.group});

  @override
  State<GroupMatchesScreen> createState() => _GroupMatchesScreenState();
}

class _GroupMatchesScreenState extends State<GroupMatchesScreen> {
  late Future<List<Match>> _matchesFuture;

  @override
  void initState() {
    super.initState();
    _matchesFuture = ApiService().fetchGroupMatches(widget.group);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Grup ${widget.group.name} — Maçlar'),
      ),
      body: FutureBuilder<List<Match>>(
        future: _matchesFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError) {
            return Center(
              child: Text(
                'Maçlar yüklenemedi:\n${snapshot.error}',
                textAlign: TextAlign.center,
              ),
            );
          }

          final matches = snapshot.data ?? [];

          if (matches.isEmpty) {
            return const Center(child: Text('Bu grup için henüz maç bulunamadı.'));
          }

          return ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: matches.length,
            separatorBuilder: (_, __) => const SizedBox(height: 10),
            itemBuilder: (context, index) => MatchCard(match: matches[index]),
          );
        },
      ),
    );
  }
}
