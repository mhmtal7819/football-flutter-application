import 'package:flutter/material.dart';
import '../../services/api_service.dart';
import '../groups/models/match_model.dart';
import '../groups/widgets/match_card.dart';

class KnockoutScreen extends StatefulWidget {
  const KnockoutScreen({super.key});

  @override
  State<KnockoutScreen> createState() => _KnockoutScreenState();
}

class _KnockoutScreenState extends State<KnockoutScreen> {
  late Future<Map<String, List<Match>>> _roundsFuture;

  // Turların gösterim sırası ve Tab isimleri
  static const _roundOrder = [
    'Son 32', 'Son 16', 'Çeyrek Final', 'Yarı Final', '3. lük Maçı', 'Final',
  ];

  @override
  void initState() {
    super.initState();
    _roundsFuture = ApiService().fetchKnockoutRounds();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return FutureBuilder<Map<String, List<Match>>>(
      future: _roundsFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }

        if (snapshot.hasError) {
          return Scaffold(
            appBar: AppBar(title: const Text('Eleme Aşaması'), actions: [_GruplarButton()]),
            body: Center(
              child: Text('Veriler yüklenemedi:\n${snapshot.error}', textAlign: TextAlign.center),
            ),
          );
        }

        final rounds = snapshot.data ?? {};

        if (rounds.isEmpty) {
          return Scaffold(
            appBar: AppBar(title: const Text('Eleme Aşaması'), actions: [_GruplarButton()]),
            body: const Center(child: Text('Henüz eleme aşaması verisi bulunamadı.')),
          );
        }

        // Sadece veride mevcut olan turları belirlenmiş sırayla al
        final orderedRounds = _roundOrder.where(rounds.containsKey).toList();

        return DefaultTabController(
          length: orderedRounds.length,
          child: Scaffold(
            appBar: AppBar(
              title: const Text('Eleme Aşaması'),
              actions: [_GruplarButton()],
              bottom: TabBar(
                isScrollable: true,
                tabAlignment: TabAlignment.start,
                indicatorColor: theme.colorScheme.primary,
                tabs: orderedRounds.map((r) => Tab(text: r)).toList(),
              ),
            ),
            body: TabBarView(
              children: orderedRounds.map((roundName) {
                final matches = rounds[roundName]!;
                return ListView.separated(
                  padding: const EdgeInsets.all(16),
                  itemCount: matches.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 10),
                  itemBuilder: (_, index) => MatchCard(match: matches[index]),
                );
              }).toList(),
            ),
          ),
        );
      },
    );
  }
}

// AppBar'da "Gruplar" butonu — tıklayınca bir önceki ekrana döner
class _GruplarButton extends StatelessWidget {
  const _GruplarButton();

  @override
  Widget build(BuildContext context) {
    return TextButton.icon(
      onPressed: () => Navigator.pop(context),
      icon: const Icon(Icons.grid_view_outlined),
      label: const Text('Gruplar'),
    );
  }
}
