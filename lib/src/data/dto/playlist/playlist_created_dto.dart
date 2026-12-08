import 'package:freezed_annotation/freezed_annotation.dart';

part 'playlist_created_dto.freezed.dart';
part 'playlist_created_dto.g.dart';

@freezed
abstract class PlaylistCreatedDTO with _$PlaylistCreatedDTO {
  const factory PlaylistCreatedDTO({@JsonKey(name: 'Id') String? id}) =
      _PlaylistCreatedDTO;

  factory PlaylistCreatedDTO.fromJson(Map<String, dynamic> json) =>
      _$PlaylistCreatedDTOFromJson(json);
}
