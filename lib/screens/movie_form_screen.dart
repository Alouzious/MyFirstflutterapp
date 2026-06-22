import 'package:flutter/material.dart';
import '../models/movie.dart';
import '../services/movie_service.dart';
import '../services/tmdb_service.dart';
import '../widgets/custom_text_field.dart';

class MovieFormScreen extends StatefulWidget {
  final Movie? editingMovie;

  const MovieFormScreen({super.key, this.editingMovie});

  @override
  State<MovieFormScreen> createState() => _MovieFormScreenState();
}

class _MovieFormScreenState extends State<MovieFormScreen> {
  final _titleController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _genreController = TextEditingController();
  final _releaseYearController = TextEditingController();
  final _posterUrlController = TextEditingController();
  final _searchController = TextEditingController();
  int _rating = 1;
  String _status = 'unwatched';
  bool _saving = false;
  bool _searching = false;
  List<Map<String, dynamic>> _searchResults = [];

  bool get _isEditing => widget.editingMovie != null;

  @override
  void initState() {
    super.initState();
    if (_isEditing) {
      final m = widget.editingMovie!;
      _titleController.text = m.title;
      _descriptionController.text = m.description;
      _genreController.text = m.genre;
      _releaseYearController.text = m.releaseYear.toString();
      _posterUrlController.text = m.posterUrl;
      _rating = m.rating;
      _status = m.status;
    }
  }

  Future<void> _handleSearch() async {
    if (_searchController.text.trim().isEmpty) return;
    setState(() => _searching = true);
    try {
      final results = await TmdbService.searchMovies(_searchController.text.trim());
      setState(() => _searchResults = results);
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('TMDB search failed')));
    } finally {
      if (mounted) setState(() => _searching = false);
    }
  }

  void _selectMovie(Map<String, dynamic> movie) {
    final releaseDate = movie['release_date'] as String?;
    final posterPath = movie['poster_path'];
    setState(() {
      _titleController.text = movie['title'] ?? '';
      _descriptionController.text = movie['overview'] ?? '';
      _releaseYearController.text =
          (releaseDate != null && releaseDate.isNotEmpty) ? releaseDate.split('-')[0] : '';
      _posterUrlController.text = posterPath != null ? 'https://image.tmdb.org/t/p/w500$posterPath' : '';
      _searchResults = [];
      _searchController.clear();
    });
  }

  Future<void> _handleSubmit() async {
    if ([_titleController, _genreController, _releaseYearController, _posterUrlController, _descriptionController]
        .any((c) => c.text.trim().isEmpty)) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Please fill in all fields')));
      return;
    }

    setState(() => _saving = true);
    final movie = Movie(
      id: widget.editingMovie?.id,
      title: _titleController.text.trim(),
      description: _descriptionController.text.trim(),
      genre: _genreController.text.trim(),
      releaseYear: int.tryParse(_releaseYearController.text.trim()) ?? 0,
      posterUrl: _posterUrlController.text.trim(),
      rating: _rating,
      status: _status,
    );

    try {
      if (_isEditing) {
        await MovieService.updateMovie(widget.editingMovie!.id!, movie);
      } else {
        await MovieService.createMovie(movie);
      }
      if (!mounted) return;
      Navigator.pop(context, true);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.toString().replaceFirst('Exception: ', ''))));
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    _genreController.dispose();
    _releaseYearController.dispose();
    _posterUrlController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  InputDecoration _dropdownDecoration(String label) => InputDecoration(
        labelText: label,
        labelStyle: const TextStyle(color: Colors.grey),
        filled: true,
        fillColor: const Color(0xFF1A1A1A),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: BorderSide.none),
      );

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF121212),
      appBar: AppBar(backgroundColor: const Color(0xFF121212), title: Text(_isEditing ? 'Edit Movie' : 'Add New Movie')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (!_isEditing) ...[
              Row(
                children: [
                  Expanded(child: CustomTextField(controller: _searchController, label: 'Search TMDB to auto-fill')),
                  const SizedBox(width: 8),
                  ElevatedButton(
                    onPressed: _searching ? null : _handleSearch,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFFE50914),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                    ),
                    child: _searching
                        ? const SizedBox(height: 16, width: 16, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                        : const Text('Search', style: TextStyle(color: Colors.white)),
                  ),
                ],
              ),
              if (_searchResults.isNotEmpty)
                Container(
                  margin: const EdgeInsets.only(top: 8),
                  decoration: BoxDecoration(color: const Color(0xFF1A1A1A), borderRadius: BorderRadius.circular(8)),
                  child: Column(
                    children: _searchResults.map((movie) {
                      final posterPath = movie['poster_path'];
                      return ListTile(
                        leading: posterPath != null
                            ? Image.network('https://image.tmdb.org/t/p/w92$posterPath', width: 36, height: 54, fit: BoxFit.cover)
                            : const SizedBox(width: 36, height: 54),
                        title: Text(movie['title'] ?? '', style: const TextStyle(color: Colors.white, fontSize: 14)),
                        subtitle: Text((movie['release_date'] ?? '').toString().split('-').first,
                            style: const TextStyle(color: Colors.grey, fontSize: 12)),
                        onTap: () => _selectMovie(movie),
                      );
                    }).toList(),
                  ),
                ),
              const SizedBox(height: 16),
            ],
            CustomTextField(controller: _titleController, label: 'Title'),
            const SizedBox(height: 12),
            CustomTextField(controller: _genreController, label: 'Genre (e.g. Sci-Fi, Action)'),
            const SizedBox(height: 12),
            CustomTextField(controller: _releaseYearController, label: 'Release Year'),
            const SizedBox(height: 12),
            CustomTextField(controller: _posterUrlController, label: 'Poster URL'),
            const SizedBox(height: 12),
            CustomTextField(controller: _descriptionController, label: 'Description'),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: DropdownButtonFormField<int>(
                    value: _rating,
                    dropdownColor: const Color(0xFF1A1A1A),
                    decoration: _dropdownDecoration('Rating'),
                    style: const TextStyle(color: Colors.white),
                    items: [1, 2, 3, 4, 5].map((r) => DropdownMenuItem(value: r, child: Text('$r Star${r > 1 ? 's' : ''}'))).toList(),
                    onChanged: (v) => setState(() => _rating = v!),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: DropdownButtonFormField<String>(
                    value: _status,
                    dropdownColor: const Color(0xFF1A1A1A),
                    decoration: _dropdownDecoration('Status'),
                    style: const TextStyle(color: Colors.white),
                    items: const [
                      DropdownMenuItem(value: 'unwatched', child: Text('Unwatched')),
                      DropdownMenuItem(value: 'watching', child: Text('Watching')),
                      DropdownMenuItem(value: 'watched', child: Text('Watched')),
                    ],
                    onChanged: (v) => setState(() => _status = v!),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: _saving ? null : _handleSubmit,
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFE50914),
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
              ),
              child: _saving
                  ? const SizedBox(height: 20, width: 20, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                  : Text(_isEditing ? 'Update Movie' : 'Add Movie', style: const TextStyle(color: Colors.white, fontSize: 16)),
            ),
          ],
        ),
      ),
    );
  }
}