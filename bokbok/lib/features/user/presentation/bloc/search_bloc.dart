import 'dart:async';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../data/datasources/user_remote_datasource.dart';
import 'search_event.dart';
import 'search_state.dart';

class SearchBloc extends Bloc<SearchEvent, SearchState> {
  final UserRemoteDataSource _userDataSource = UserRemoteDataSource();
  Timer? _debounce;

  SearchBloc() : super(SearchInitial()) {
    on<SearchQueryChanged>(_onSearchQueryChanged);
    on<ClearSearch>(_onClearSearch);
  }

  Future<void> _onSearchQueryChanged(
    SearchQueryChanged event,
    Emitter<SearchState> emit,
  ) async {
    final query = event.query.trim();

    if (query.isEmpty) {
      emit(SearchInitial());
      return;
    }

    if (query.length < 2) {
      return;
    }

    // Cancel previous debounce
    _debounce?.cancel();

    emit(SearchLoading());

    // Debounce search
    await Future.delayed(const Duration(milliseconds: 300));

    try {
      final users = await _userDataSource.searchUsers(query);
      
      if (users.isEmpty) {
        emit(SearchEmpty(query));
      } else {
        emit(SearchLoaded(users: users, query: query));
      }
    } catch (e) {
      emit(SearchError(e.toString()));
    }
  }

  void _onClearSearch(
    ClearSearch event,
    Emitter<SearchState> emit,
  ) {
    _debounce?.cancel();
    emit(SearchInitial());
  }

  @override
  Future<void> close() {
    _debounce?.cancel();
    return super.close();
  }
}
