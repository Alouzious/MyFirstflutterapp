import 'package:flutter/material.dart';
import '../models/movie.dart';
import '../services/movie_service.dart';
import '../widgets/movie_card.dart';
import 'movie_form_screen.dart';

class WatchlistScreen extends StatefulWidget {
  const WatchlistScreen({super.key});

  @override
  State<WatchlistScreen> createState() => _WatchlistScreenState();
}

class _WatchlistScreenState extends State<WatchlistScreen> {
  List<Movie> _movies = [];
  bool _loading = true;
  String? _filterStatus;
  String? _filterGenre;

  @override
  void initState() {
    super.initState();
    _fetchMovies();
  }

  Future<void> _fetchMovies() async {
    setState(() => _loading = true);
    try {
      final movies = await MovieService.getAllMovies();
      setState(() => _movies = movies);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('Failed to load movies: ${e.toString().replaceFirst('Exception: ', '')}')));
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _deleteMovie(String id) async {
    try {
      await MovieService.deleteMovie(id);
      _fetchMovies();
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.toString().replaceFirst('Exception: ', ''))));
    }
  }

  Future<void> _openForm({Movie? editingMovie}) async {
    final result = await Navigator.push(context, MaterialPageRoute(builder: (_) => MovieFormScreen(editingMovie: editingMovie)));
    if (result == true) _fetchMovies();
  }

  List<Movie> get _filtered => _movies.where((m) {
        if (_filterStatus != null && m.status != _filterStatus) return false;
        if (_filterGenre != null && m.genre != _filterGenre) return false;
        return true;
      }).toList();

  Widget _buildDropdown({required String? value, required String hint, required List<String> items, required ValueChanged<String?> onChanged}) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12),
      decoration: BoxDecoration(color: const Color(0xFF1A1A1A), border: Border.all(color: const Color(0xFF333333)), borderRadius: BorderRadius.circular(8)),
      child: DropdownButton<String?>(
        value: value,
        hint: Text(hint, style: const TextStyle(color: Colors.grey, fontSize: 13)),
        dropdownColor: const Color(0xFF1A1A1A),
        underline: const SizedBox(),
        isExpanded: true,
        style: const TextStyle(color: Colors.white, fontSize: 13),
        items: [
          DropdownMenuItem<String?>(value: null, child: Text(hint)),
          ...items.map((item) => DropdownMenuItem<String?>(value: item, child: Text(item[0].toUpperCase() + item.substring(1)))),
        ],
        onChanged: onChanged,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final genres = _movies.map((m) => m.genre).toSet().toList();

    return Scaffold(
      backgroundColor: const Color(0xFF121212),
      appBar: AppBar(
        backgroundColor: const Color(0xFF121212),
        title: const Text('My Watchlist'),
        actions: [IconButton(icon: const Icon(Icons.refresh), onPressed: _fetchMovies)],
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: const Color(0xFFE50914),
        onPressed: () => _openForm(),
        child: const Icon(Icons.add),
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: _fetchMovies,
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('${_filtered.length} movies', style: const TextStyle(color: Colors.grey, fontSize: 14)),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(child: _buildDropdown(value: _filterStatus, hint: 'All Status', items: const ['unwatched', 'watching', 'watched'], onChanged: (v) => setState(() => _filterStatus = v))),
                        const SizedBox(width: 12),
                        Expanded(child: _buildDropdown(value: _filterGenre, hint: 'All Genres', items: genres, onChanged: (v) => setState(() => _filterGenre = v))),
                      ],
                    ),
                    const SizedBox(height: 16),
                    Expanded(
                      child: _filtered.isEmpty
                          ? const Center(child: Text('No movies found. Add your first movie!', style: TextStyle(color: Colors.grey)))
                          : GridView.builder(
                              itemCount: _filtered.length,
                              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                                  crossAxisCount: 2, childAspectRatio: 0.62, crossAxisSpacing: 12, mainAxisSpacing: 12),
                              itemBuilder: (context, index) {
                                final movie = _filtered[index];
                                return MovieCard(movie: movie, onEdit: () => _openForm(editingMovie: movie), onDelete: () => _deleteMovie(movie.id!));
                              },
                            ),
                    ),
                  ],
                ),
              ),
            ),
    );
  }
}