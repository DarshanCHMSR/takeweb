import 'package:flutter/material.dart';

import '../models/post.dart';
import '../services/api_service.dart';
import '../widgets/post_card.dart';
import 'detail_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  static const int _postsPerPage = 10;

  final ApiService _apiService = ApiService();
  final TextEditingController _searchController = TextEditingController();

  List<Post> _posts = <Post>[];
  bool _isLoading = true;
  String? _errorMessage;
  String _query = '';
  int _currentPage = 1;

  @override
  void initState() {
    super.initState();
    _fetchPosts();
  }

  @override
  void dispose() {
    _apiService.dispose();
    _searchController.dispose();
    super.dispose();
  }

  List<Post> get _filteredPosts {
    final normalizedQuery = _query.trim().toLowerCase();
    if (normalizedQuery.isEmpty) {
      return _posts;
    }

    return _posts.where((post) {
      final title = post.title.toLowerCase();
      final body = post.body.toLowerCase();
      return title.contains(normalizedQuery) || body.contains(normalizedQuery);
    }).toList(growable: false);
  }

  int get _totalPages {
    final itemCount = _filteredPosts.length;
    if (itemCount == 0) {
      return 1;
    }

    return (itemCount / _postsPerPage).ceil();
  }

  List<Post> get _pagedPosts {
    final posts = _filteredPosts;
    if (posts.isEmpty) {
      return posts;
    }

    final safePage = _currentPage.clamp(1, _totalPages);
    final startIndex = (safePage - 1) * _postsPerPage;
    final endIndex = (startIndex + _postsPerPage).clamp(0, posts.length);
    return posts.sublist(startIndex, endIndex);
  }

  void _setQuery(String value) {
    setState(() {
      _query = value;
      _currentPage = 1;
    });
  }

  void _goToPreviousPage() {
    if (_currentPage <= 1) {
      return;
    }

    setState(() {
      _currentPage -= 1;
    });
  }

  void _goToNextPage() {
    if (_currentPage >= _totalPages) {
      return;
    }

    setState(() {
      _currentPage += 1;
    });
  }

  Future<void> _fetchPosts({bool showLoading = true}) async {
    if (showLoading) {
      setState(() {
        _isLoading = true;
        _errorMessage = null;
      });
    }

    try {
      final posts = await _apiService.fetchPosts();
      if (!mounted) {
        return;
      }

      setState(() {
        _posts = posts;
        _errorMessage = null;
        _isLoading = false;
        _currentPage = 1;
      });
    } catch (error) {
      if (!mounted) {
        return;
      }

      setState(() {
        _errorMessage = error.toString();
        _isLoading = false;
      });

      if (_posts.isNotEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Refresh failed: $_errorMessage'),
          ),
        );
      }
    }
  }

  void _openPostDetails(Post post) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => DetailScreen(post: post),
      ),
    );
  }

  Widget _buildLoadingView() {
    return const Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          CircularProgressIndicator(),
          SizedBox(height: 16),
          Text('Loading posts...'),
        ],
      ),
    );
  }

  Widget _buildErrorView() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.cloud_off_outlined,
              size: 72,
              color: Colors.grey.shade500,
            ),
            const SizedBox(height: 16),
            Text(
              'Unable to load posts',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
            ),
            const SizedBox(height: 8),
            Text(
              _errorMessage ?? 'Something went wrong.',
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: Colors.grey.shade700,
                  ),
            ),
            const SizedBox(height: 20),
            FilledButton.icon(
              onPressed: _fetchPosts,
              icon: const Icon(Icons.refresh),
              label: const Text('Retry'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyView() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.inbox_outlined,
              size: 72,
              color: Colors.grey.shade500,
            ),
            const SizedBox(height: 16),
            Text(
              'No posts found',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
            ),
            const SizedBox(height: 8),
            Text(
              'Try a different search term or refresh the list.',
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: Colors.grey.shade700,
                  ),
            ),
            const SizedBox(height: 20),
            OutlinedButton.icon(
              onPressed: () {
                _searchController.clear();
                setState(() {
                  _query = '';
                });
              },
              icon: const Icon(Icons.clear),
              label: const Text('Clear search'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSearchBar() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
      child: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [
              Theme.of(context).colorScheme.primary.withValues(alpha: 0.10),
              Theme.of(context).colorScheme.tertiary.withValues(alpha: 0.08),
            ],
          ),
          borderRadius: BorderRadius.circular(24),
        ),
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Discover posts',
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
            ),
            const SizedBox(height: 6),
            Text(
              'Browse JSONPlaceholder posts with search and page navigation.',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: Colors.grey.shade700,
                    height: 1.45,
                  ),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _searchController,
              onChanged: _setQuery,
              textInputAction: TextInputAction.search,
              decoration: InputDecoration(
                hintText: 'Search posts',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: _query.isEmpty
                    ? null
                    : IconButton(
                        onPressed: () {
                          _searchController.clear();
                          _setQuery('');
                        },
                        icon: const Icon(Icons.clear),
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatsBar(List<Post> filteredPosts) {
    final showingStart = filteredPosts.isEmpty
        ? 0
        : ((_currentPage - 1) * _postsPerPage) + 1;
    final showingEnd = filteredPosts.isEmpty
        ? 0
        : ((_currentPage - 1) * _postsPerPage + _pagedPosts.length)
            .clamp(0, filteredPosts.length);

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
      child: Row(
        children: [
          Expanded(
            child: _InfoTile(
              label: 'Total posts',
              value: '${_posts.length}',
              icon: Icons.article_outlined,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: _InfoTile(
              label: 'Filtered',
              value: '${filteredPosts.length}',
              icon: Icons.filter_alt_outlined,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: _InfoTile(
              label: 'Showing',
              value: filteredPosts.isEmpty
                  ? '0'
                  : '$showingStart-$showingEnd',
              icon: Icons.view_list_outlined,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPostList(List<Post> posts) {
    final children = <Widget>[];

    for (var index = 0; index < posts.length; index++) {
      final post = posts[index];
      children.add(
        PostCard(
          post: post,
          onTap: () => _openPostDetails(post),
        ),
      );

      if (index < posts.length - 1) {
        children.add(const SizedBox(height: 12));
      }
    }

    return SliverPadding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
      sliver: SliverList(delegate: SliverChildListDelegate(children)),
    );
  }

  Widget _buildPaginationBar() {
    final hasPrevious = _currentPage > 1;
    final hasNext = _currentPage < _totalPages;

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(22),
          border: Border.all(color: Colors.grey.shade200),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.04),
              blurRadius: 24,
              offset: const Offset(0, 10),
            ),
          ],
        ),
        child: Row(
          children: [
            Expanded(
              child: OutlinedButton.icon(
                onPressed: hasPrevious ? _goToPreviousPage : null,
                icon: const Icon(Icons.chevron_left),
                label: const Text('Prev'),
              ),
            ),
            const SizedBox(width: 12),
            Flexible(
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  'Page $_currentPage of $_totalPages  •  ${_pagedPosts.length} posts',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: FilledButton.icon(
                onPressed: hasNext ? _goToNextPage : null,
                icon: const Icon(Icons.chevron_right),
                label: const Text('Next'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final filteredPosts = _filteredPosts;
    final posts = _pagedPosts;

    if (_currentPage > _totalPages) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          setState(() {
            _currentPage = _totalPages;
          });
        }
      });
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Posts Explorer'),
        actions: [
          IconButton(
            onPressed: _fetchPosts,
            tooltip: 'Refresh',
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () => _fetchPosts(showLoading: false),
        child: _isLoading && _posts.isEmpty
            ? ListView(
                physics: const AlwaysScrollableScrollPhysics(),
                children: [
                  SizedBox(
                    height: MediaQuery.of(context).size.height * 0.78,
                    child: _buildLoadingView(),
                  ),
                ],
              )
            : _errorMessage != null && _posts.isEmpty
                ? ListView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    children: [
                      SizedBox(
                        height: MediaQuery.of(context).size.height * 0.78,
                        child: _buildErrorView(),
                      ),
                    ],
                  )
                : CustomScrollView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    slivers: [
                      SliverToBoxAdapter(child: _buildSearchBar()),
                        SliverToBoxAdapter(child: _buildStatsBar(filteredPosts)),
                        if (posts.isEmpty)
                        SliverFillRemaining(
                          hasScrollBody: false,
                          child: _buildEmptyView(),
                        )
                      else
                          _buildPostList(posts),
                        if (posts.isNotEmpty)
                          SliverToBoxAdapter(child: _buildPaginationBar()),
                    ],
                  ),
      ),
    );
  }
}

  class _InfoTile extends StatelessWidget {
    const _InfoTile({
      required this.label,
      required this.value,
      required this.icon,
    });

    final String label;
    final String value;
    final IconData icon;

    @override
    Widget build(BuildContext context) {
      return Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: Colors.grey.shade200),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, color: Theme.of(context).colorScheme.primary),
            const SizedBox(height: 10),
            Text(
              value,
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
            ),
            const SizedBox(height: 2),
            Text(
              label,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: Colors.grey.shade700,
                  ),
            ),
          ],
        ),
      );
    }
  }
