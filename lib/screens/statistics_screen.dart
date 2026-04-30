import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../blocs/statistics/statistics_bloc.dart';
import '../blocs/statistics/statistics_event.dart';
import '../blocs/statistics/statistics_state.dart';
import '../config/theme.dart';

class StatisticsScreen extends StatelessWidget {
  const StatisticsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => StatisticsBloc()..add(LoadStatistics()),
      child: const _StatisticsScreenContent(),
    );
  }
}

class _StatisticsScreenContent extends StatelessWidget {
  const _StatisticsScreenContent();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Statistics'),
      ),
      body: BlocBuilder<StatisticsBloc, StatisticsState>(
        builder: (context, state) {
          if (state.status == StatisticsStatus.loading) {
            return const Center(child: CircularProgressIndicator());
          }

          if (state.status == StatisticsStatus.failure) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text('Error: ${state.errorMessage}'),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: () {
                      context.read<StatisticsBloc>().add(LoadStatistics());
                    },
                    child: const Text('Retry'),
                  ),
                ],
              ),
            );
          }

          final stats = state.stats;

          return RefreshIndicator(
            onRefresh: () async {
              context.read<StatisticsBloc>().add(LoadStatistics());
            },
            child: SingleChildScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildOverviewSection(stats),
                  const SizedBox(height: 24),
                  _buildTrendSection(stats),
                  const SizedBox(height: 24),
                  _buildSourceDistributionSection(stats),
                  const SizedBox(height: 24),
                  _buildContentTypeSection(stats),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildOverviewSection(stats) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Overview',
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: _StatCard(
                title: 'Total',
                value: stats.totalCollections.toString(),
                icon: Icons.collections_bookmark,
                color: AppTheme.primary,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _StatCard(
                title: 'Favorites',
                value: stats.totalFavorites.toString(),
                icon: Icons.favorite,
                color: Colors.red,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildTrendSection(stats) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Trend',
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: _StatCard(
                title: 'Today',
                value: stats.today.toString(),
                icon: Icons.today,
                color: Colors.green,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _StatCard(
                title: 'This Week',
                value: stats.thisWeek.toString(),
                icon: Icons.date_range,
                color: Colors.blue,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _StatCard(
                title: 'This Month',
                value: stats.thisMonth.toString(),
                icon: Icons.calendar_month,
                color: Colors.purple,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildSourceDistributionSection(stats) {
    final bySource = stats.bySourceType as Map<String, int>;
    final total = stats.totalCollections;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'By Source',
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 12),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                _SourceItem(
                  name: 'Web',
                  count: bySource['web'] ?? 0,
                  total: total,
                  color: Colors.blue,
                  icon: Icons.language,
                ),
                const Divider(),
                _SourceItem(
                  name: 'Bilibili',
                  count: bySource['bilibili'] ?? 0,
                  total: total,
                  color: Colors.pink,
                  icon: Icons.video_library,
                ),
                const Divider(),
                _SourceItem(
                  name: '小红书',
                  count: bySource['xiaohongshu'] ?? 0,
                  total: total,
                  color: Colors.red,
                  icon: Icons.camera_alt,
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildContentTypeSection(stats) {
    final byContent = stats.byContentType as Map<String, int>;
    final total = stats.totalCollections;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'By Content Type',
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 12),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                _SourceItem(
                  name: 'Text',
                  count: byContent['text'] ?? 0,
                  total: total,
                  color: Colors.teal,
                  icon: Icons.text_fields,
                ),
                const Divider(),
                _SourceItem(
                  name: 'Screenshot',
                  count: byContent['screenshot'] ?? 0,
                  total: total,
                  color: Colors.orange,
                  icon: Icons.screenshot,
                ),
                const Divider(),
                _SourceItem(
                  name: 'HTML',
                  count: byContent['html'] ?? 0,
                  total: total,
                  color: Colors.indigo,
                  icon: Icons.code,
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _StatCard extends StatelessWidget {
  final String title;
  final String value;
  final IconData icon;
  final Color color;

  const _StatCard({
    required this.title,
    required this.value,
    required this.icon,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Icon(icon, color: color, size: 32),
            const SizedBox(height: 8),
            Text(
              value,
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              title,
              style: const TextStyle(
                fontSize: 12,
                color: Colors.grey,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SourceItem extends StatelessWidget {
  final String name;
  final int count;
  final int total;
  final Color color;
  final IconData icon;

  const _SourceItem({
    required this.name,
    required this.count,
    required this.total,
    required this.color,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    final percentage = total > 0 ? (count / total * 100).toStringAsFixed(1) : '0.0';

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          Icon(icon, color: color, size: 24),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  name,
                  style: const TextStyle(fontWeight: FontWeight.w500),
                ),
                const SizedBox(height: 4),
                LinearProgressIndicator(
                  value: total > 0 ? count / total : 0,
                  backgroundColor: Colors.grey[200],
                  valueColor: AlwaysStoppedAnimation<Color>(color),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                count.toString(),
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  color: color,
                ),
              ),
              Text(
                '$percentage%',
                style: const TextStyle(
                  fontSize: 12,
                  color: Colors.grey,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
