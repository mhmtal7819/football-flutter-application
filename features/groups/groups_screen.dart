import 'package:flutter/material.dart';
import '../../features/knockout/knockout_screen.dart';
import 'models/group_model.dart';
import '../../services/api_service.dart';
import 'widgets/group_card.dart';

class GroupsScreen extends StatefulWidget {
  const GroupsScreen({super.key});

  @override
  State<GroupsScreen> createState() => _GroupsScreenState();
}

class _GroupsScreenState extends State<GroupsScreen> {
  final ApiService _apiService = ApiService();
  late Future<List<Group>> _groupsFuture;

  @override
  void initState() {
    super.initState();
    // Ekran açılır açılmaz verileri çekmeye başla
    _groupsFuture = _apiService.fetchGroups();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return FutureBuilder<List<Group>>(
      future: _groupsFuture,
      builder: (context, snapshot) {
        // 1. DURUM: Veri Yükleniyor
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }
        
        // 2. DURUM: Hata Çıktı (İnternet yok vs.)
        if (snapshot.hasError) {
          return Scaffold(
            body: Center(
              child: Text('Bir hata oluştu:\n${snapshot.error}', textAlign: TextAlign.center),
            ),
          );
        }

        // 3. DURUM: Veri Başarıyla Geldi
        final groups = snapshot.data!;

        // Beklenmedik boş liste durumu
        if (groups.isEmpty) {
          return const Scaffold(
            body: Center(child: Text('Grup verisi bulunamadı.')),
          );
        }

        return DefaultTabController(
          length: groups.length,
          child: Scaffold(
            appBar: AppBar(
              title: const Text('FIFA Dünya Kupası 2026'),
              actions: [
                TextButton.icon(
                  onPressed: () => Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const KnockoutScreen()),
                  ),
                  icon: const Icon(Icons.emoji_events_outlined),
                  label: const Text('Eleme Aşaması'),
                ),
              ],
              bottom: TabBar(
                isScrollable: true,
                tabAlignment: TabAlignment.start,
                indicatorColor: theme.colorScheme.primary,
                tabs: groups.map((g) => Tab(text: 'Grup ${g.name}')).toList(),
              ),
            ),
            body: TabBarView(
              children: groups.map((group) {
                return SingleChildScrollView(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    children: [
                      GroupCard(group: group),
                    ],
                  ),
                );
              }).toList(),
            ),
          ),
        );
      },
    );
  }
}