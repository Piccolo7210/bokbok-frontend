import 'package:equatable/equatable.dart';

abstract class ProfileEvent extends Equatable {
  const ProfileEvent();

  @override
  List<Object?> get props => [];
}

class LoadProfile extends ProfileEvent {}

class UpdateProfile extends ProfileEvent {
  final String? name;
  final String? about;
  final String? email;

  const UpdateProfile({this.name, this.about, this.email});

  @override
  List<Object?> get props => [name, about, email];
}

class UpdateAvatar extends ProfileEvent {
  final String filePath;

  const UpdateAvatar(this.filePath);

  @override
  List<Object?> get props => [filePath];
}

class Logout extends ProfileEvent {}
