import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../shared/widgets/app_snackbar.dart';
import '../../../chat/data/datasources/chat_remote_datasource.dart';
import '../bloc/search_bloc.dart';
import '../bloc/search_event.dart';
import '../bloc/search_state.dart';
import '../widgets/user_tile.dart';

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final TextEditingController _searchController = TextEditingController();
  final FocusNode _focusNode = FocusNode();
  String? _loadingUserId;

  @override
  void initState() {
    super.initState();
    // Auto-focus search field
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _focusNode.requestFocus();
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => SearchBloc(),
      child: Scaffold(
        backgroundColor: AppColors.background,
        appBar: AppBar(
          backgroundColor: AppColors.surface,
          leading: IconButton(
            icon: const Icon(Icons.arrow_back, color: AppColors.textPrimary),
            onPressed: () => context.pop(),
          ),
          title: _buildSearchField(),
        ),
        body: BlocBuilder<SearchBloc, SearchState>(
          builder: (context, state) {
            if (state is SearchInitial) {
              return _buildInitialState();
            }
            
            if (state is SearchLoading) {
              return const Center(
                child: CircularProgressIndicator(color: AppColors.primary),
              );
            }
            
            if (state is SearchEmpty) {
              return _buildEmptyState(state.query);
            }
            
            if (state is SearchError) {
              return _buildErrorState(state.message);
            }
            
            if (state is SearchLoaded) {
              return _buildResults(state);
            }
            
            return const SizedBox.shrink();
          },
        ),
      ),
    );
  }

  Widget _buildSearchField() {
    return BlocBuilder<SearchBloc, SearchState>(
      builder: (context, state) {
        return TextField(
          controller: _searchController,
          focusNode: _focusNode,
          onChanged: (value) {
            context.read<SearchBloc>().add(SearchQueryChanged(value));
          },
          style: AppTextStyles.body1.copyWith(color: AppColors.textPrimary),
          decoration: InputDecoration(
            hintText: 'Search name...',
            hintStyle: AppTextStyles.body1.copyWith(color: AppColors.textHint),
            border: InputBorder.none,
            contentPadding: EdgeInsets.zero,
            suffixIcon: _searchController.text.isNotEmpty
                ? IconButton(
                    icon: const Icon(Icons.clear, color: AppColors.textSecondary),
                    onPressed: () {
                      _searchController.clear();
                      context.read<SearchBloc>().add(ClearSearch());
                    },
                  )
                : null,
          ),
        );
      },
    );
  }

  Widget _buildInitialState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.search,
            size: 80,
            color: AppColors.textSecondary.withValues(alpha: 0.5),
          ),
          const SizedBox(height: 16),
          Text(
            'Search for friends',
            style: AppTextStyles.h3.copyWith(color: AppColors.textSecondary),
          ),
          const SizedBox(height: 8),
          Text(
            'Enter a name to find people',
            style: AppTextStyles.body2.copyWith(color: AppColors.textHint),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState(String query) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.person_outline,
            size: 80,
            color: AppColors.textSecondary.withValues(alpha: 0.5),
          ),
          const SizedBox(height: 16),
          Text(
            'No users found',
            style: AppTextStyles.h3.copyWith(color: AppColors.textSecondary),
          ),
          const SizedBox(height: 8),
          Text(
            'No users found for "$query"',
            style: AppTextStyles.body2.copyWith(color: AppColors.textHint),
          ),
        ],
      ),
    );
  }

  Widget _buildErrorState(String message) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(
            Icons.error_outline,
            size: 64,
            color: AppColors.error,
          ),
          const SizedBox(height: 16),
          Text(
            'Something went wrong',
            style: AppTextStyles.h3.copyWith(color: AppColors.textPrimary),
          ),
          const SizedBox(height: 8),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 32),
            child: Text(
              message,
              style: AppTextStyles.body2.copyWith(color: AppColors.textHint),
              textAlign: TextAlign.center,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildResults(SearchLoaded state) {
    return ListView.separated(
      padding: const EdgeInsets.symmetric(vertical: 8),
      itemCount: state.users.length,
      separatorBuilder: (context, index) => const Divider(
        color: AppColors.divider,
        height: 1,
        indent: 72,
      ),
      itemBuilder: (context, index) {
        final user = state.users[index];
        final isThisLoading = _loadingUserId == user.id;

        Future<void> startChat() async {
          if (_loadingUserId != null) return;

          setState(() => _loadingUserId = user.id);

          try {
            final chatDataSource = ChatRemoteDataSource();
            final message = await chatDataSource.startConversation(
              receiverId: user.id,
              content: '👋',
            );

            if (mounted) {
              context.push(
                '/chat/${message.conversationId}',
                extra: {
                  'otherUserId': user.id,
                  'otherUserName': user.name,
                  'otherUserAvatar': user.avatarUrl,
                },
              );
            }
          } catch (e) {
            if (mounted) {
              AppSnackbar.showError(context, 'Could not start chat. Try again.');
            }
          } finally {
            if (mounted) setState(() => _loadingUserId = null);
          }
        }

        return UserTile(
          user: user,
          onTap: startChat,
          trailing: isThisLoading
              ? const SizedBox(
                  width: 24,
                  height: 24,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: AppColors.primary,
                  ),
                )
              : IconButton(
                  icon: const Icon(Icons.message, color: AppColors.primary),
                  onPressed: startChat,
                ),
        );
      },
    );
  }
}
