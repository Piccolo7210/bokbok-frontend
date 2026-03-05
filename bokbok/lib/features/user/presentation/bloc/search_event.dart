import 'package:equatable/equatable.dart';
import '../../../auth/data/models/user_model.dart';

abstract class SearchEvent extends Equatable {
  const SearchEvent();

  @override
  List<Object?> get props => [];
}

class SearchQueryChanged extends SearchEvent {
  final String query;

  const SearchQueryChanged(this.query);

  @override
  List<Object?> get props => [query];
}

class ClearSearch extends SearchEvent {}

class SelectUser extends SearchEvent {
  final UserModel user;

  const SelectUser(this.user);

  @override
  List<Object?> get props => [user];
}
