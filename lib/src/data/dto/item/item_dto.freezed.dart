// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'item_dto.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$ItemDTO {

@JsonKey(name: 'Id') String get id;@JsonKey(name: 'Name') String get name;@JsonKey(name: 'Type') String get type;@JsonKey(name: 'IndexNumber') int get indexNumber;@JsonKey(name: 'ParentIndexNumber') int? get parentIndexNumber;@JsonKey(name: 'RunTimeTicks') int get runTimeTicks;@JsonKey(name: 'ChildCount') int? get childCount;@JsonKey(name: 'Path') String? get path;@JsonKey(name: 'CollectionType') String? get collectionType;@JsonKey(name: 'PlaylistItemId') String? get playlistItemId;@JsonKey(name: 'Overview') String? get overview;@JsonKey(name: 'ProductionYear') int? get productionYear;@JsonKey(name: 'PremiereDate') String? get premiereDate;@JsonKey(name: 'DateCreated') String? get dateCreated;@JsonKey(name: 'ArtistItems') List<ArtistDTO> get artists;@JsonKey(name: 'AlbumId') String? get albumId;@JsonKey(name: 'AlbumPrimaryImageTag') String? get albumPrimaryImageTag;@JsonKey(name: 'Album') String? get albumName;@JsonKey(name: 'AlbumArtist') String? get albumArtist;@JsonKey(name: 'AlbumArtists') List<ArtistDTO> get albumArtists;@JsonKey(name: 'Genres') List<String> get genres;@JsonKey(name: 'BackdropImageTags') List<String> get backdropImageTags;@JsonKey(name: 'ImageTags') Map<String, String> get imageTags;@JsonKey(name: 'PrimaryImageTag') String? get primaryImageTag;@JsonKey(name: 'PrimaryImageItemId') String? get primaryImageItemId;@JsonKey(name: 'HasLyrics') bool get hasLyrics;@JsonKey(name: 'UserData') UserData get userData;@JsonKey(name: 'MediaSources') List<MediaSourceDTO> get mediaSources;@JsonKey(name: 'ProviderIds') Map<String, String?> get providerIds;@JsonKey(name: 'NormalizationGain') double? get normalizationGain;
/// Create a copy of ItemDTO
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ItemDTOCopyWith<ItemDTO> get copyWith => _$ItemDTOCopyWithImpl<ItemDTO>(this as ItemDTO, _$identity);

  /// Serializes this ItemDTO to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ItemDTO&&(identical(other.id, id) || other.id == id)&&(identical(other.name, name) || other.name == name)&&(identical(other.type, type) || other.type == type)&&(identical(other.indexNumber, indexNumber) || other.indexNumber == indexNumber)&&(identical(other.parentIndexNumber, parentIndexNumber) || other.parentIndexNumber == parentIndexNumber)&&(identical(other.runTimeTicks, runTimeTicks) || other.runTimeTicks == runTimeTicks)&&(identical(other.childCount, childCount) || other.childCount == childCount)&&(identical(other.path, path) || other.path == path)&&(identical(other.collectionType, collectionType) || other.collectionType == collectionType)&&(identical(other.playlistItemId, playlistItemId) || other.playlistItemId == playlistItemId)&&(identical(other.overview, overview) || other.overview == overview)&&(identical(other.productionYear, productionYear) || other.productionYear == productionYear)&&(identical(other.premiereDate, premiereDate) || other.premiereDate == premiereDate)&&(identical(other.dateCreated, dateCreated) || other.dateCreated == dateCreated)&&const DeepCollectionEquality().equals(other.artists, artists)&&(identical(other.albumId, albumId) || other.albumId == albumId)&&(identical(other.albumPrimaryImageTag, albumPrimaryImageTag) || other.albumPrimaryImageTag == albumPrimaryImageTag)&&(identical(other.albumName, albumName) || other.albumName == albumName)&&(identical(other.albumArtist, albumArtist) || other.albumArtist == albumArtist)&&const DeepCollectionEquality().equals(other.albumArtists, albumArtists)&&const DeepCollectionEquality().equals(other.genres, genres)&&const DeepCollectionEquality().equals(other.backdropImageTags, backdropImageTags)&&const DeepCollectionEquality().equals(other.imageTags, imageTags)&&(identical(other.primaryImageTag, primaryImageTag) || other.primaryImageTag == primaryImageTag)&&(identical(other.primaryImageItemId, primaryImageItemId) || other.primaryImageItemId == primaryImageItemId)&&(identical(other.hasLyrics, hasLyrics) || other.hasLyrics == hasLyrics)&&(identical(other.userData, userData) || other.userData == userData)&&const DeepCollectionEquality().equals(other.mediaSources, mediaSources)&&const DeepCollectionEquality().equals(other.providerIds, providerIds)&&(identical(other.normalizationGain, normalizationGain) || other.normalizationGain == normalizationGain));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hashAll([runtimeType,id,name,type,indexNumber,parentIndexNumber,runTimeTicks,childCount,path,collectionType,playlistItemId,overview,productionYear,premiereDate,dateCreated,const DeepCollectionEquality().hash(artists),albumId,albumPrimaryImageTag,albumName,albumArtist,const DeepCollectionEquality().hash(albumArtists),const DeepCollectionEquality().hash(genres),const DeepCollectionEquality().hash(backdropImageTags),const DeepCollectionEquality().hash(imageTags),primaryImageTag,primaryImageItemId,hasLyrics,userData,const DeepCollectionEquality().hash(mediaSources),const DeepCollectionEquality().hash(providerIds),normalizationGain]);

@override
String toString() {
  return 'ItemDTO(id: $id, name: $name, type: $type, indexNumber: $indexNumber, parentIndexNumber: $parentIndexNumber, runTimeTicks: $runTimeTicks, childCount: $childCount, path: $path, collectionType: $collectionType, playlistItemId: $playlistItemId, overview: $overview, productionYear: $productionYear, premiereDate: $premiereDate, dateCreated: $dateCreated, artists: $artists, albumId: $albumId, albumPrimaryImageTag: $albumPrimaryImageTag, albumName: $albumName, albumArtist: $albumArtist, albumArtists: $albumArtists, genres: $genres, backdropImageTags: $backdropImageTags, imageTags: $imageTags, primaryImageTag: $primaryImageTag, primaryImageItemId: $primaryImageItemId, hasLyrics: $hasLyrics, userData: $userData, mediaSources: $mediaSources, providerIds: $providerIds, normalizationGain: $normalizationGain)';
}


}

/// @nodoc
abstract mixin class $ItemDTOCopyWith<$Res>  {
  factory $ItemDTOCopyWith(ItemDTO value, $Res Function(ItemDTO) _then) = _$ItemDTOCopyWithImpl;
@useResult
$Res call({
@JsonKey(name: 'Id') String id,@JsonKey(name: 'Name') String name,@JsonKey(name: 'Type') String type,@JsonKey(name: 'IndexNumber') int indexNumber,@JsonKey(name: 'ParentIndexNumber') int? parentIndexNumber,@JsonKey(name: 'RunTimeTicks') int runTimeTicks,@JsonKey(name: 'ChildCount') int? childCount,@JsonKey(name: 'Path') String? path,@JsonKey(name: 'CollectionType') String? collectionType,@JsonKey(name: 'PlaylistItemId') String? playlistItemId,@JsonKey(name: 'Overview') String? overview,@JsonKey(name: 'ProductionYear') int? productionYear,@JsonKey(name: 'PremiereDate') String? premiereDate,@JsonKey(name: 'DateCreated') String? dateCreated,@JsonKey(name: 'ArtistItems') List<ArtistDTO> artists,@JsonKey(name: 'AlbumId') String? albumId,@JsonKey(name: 'AlbumPrimaryImageTag') String? albumPrimaryImageTag,@JsonKey(name: 'Album') String? albumName,@JsonKey(name: 'AlbumArtist') String? albumArtist,@JsonKey(name: 'AlbumArtists') List<ArtistDTO> albumArtists,@JsonKey(name: 'Genres') List<String> genres,@JsonKey(name: 'BackdropImageTags') List<String> backdropImageTags,@JsonKey(name: 'ImageTags') Map<String, String> imageTags,@JsonKey(name: 'PrimaryImageTag') String? primaryImageTag,@JsonKey(name: 'PrimaryImageItemId') String? primaryImageItemId,@JsonKey(name: 'HasLyrics') bool hasLyrics,@JsonKey(name: 'UserData') UserData userData,@JsonKey(name: 'MediaSources') List<MediaSourceDTO> mediaSources,@JsonKey(name: 'ProviderIds') Map<String, String?> providerIds,@JsonKey(name: 'NormalizationGain') double? normalizationGain
});


$UserDataCopyWith<$Res> get userData;

}
/// @nodoc
class _$ItemDTOCopyWithImpl<$Res>
    implements $ItemDTOCopyWith<$Res> {
  _$ItemDTOCopyWithImpl(this._self, this._then);

  final ItemDTO _self;
  final $Res Function(ItemDTO) _then;

/// Create a copy of ItemDTO
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? name = null,Object? type = null,Object? indexNumber = null,Object? parentIndexNumber = freezed,Object? runTimeTicks = null,Object? childCount = freezed,Object? path = freezed,Object? collectionType = freezed,Object? playlistItemId = freezed,Object? overview = freezed,Object? productionYear = freezed,Object? premiereDate = freezed,Object? dateCreated = freezed,Object? artists = null,Object? albumId = freezed,Object? albumPrimaryImageTag = freezed,Object? albumName = freezed,Object? albumArtist = freezed,Object? albumArtists = null,Object? genres = null,Object? backdropImageTags = null,Object? imageTags = null,Object? primaryImageTag = freezed,Object? primaryImageItemId = freezed,Object? hasLyrics = null,Object? userData = null,Object? mediaSources = null,Object? providerIds = null,Object? normalizationGain = freezed,}) {
  return _then(_self.copyWith(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,type: null == type ? _self.type : type // ignore: cast_nullable_to_non_nullable
as String,indexNumber: null == indexNumber ? _self.indexNumber : indexNumber // ignore: cast_nullable_to_non_nullable
as int,parentIndexNumber: freezed == parentIndexNumber ? _self.parentIndexNumber : parentIndexNumber // ignore: cast_nullable_to_non_nullable
as int?,runTimeTicks: null == runTimeTicks ? _self.runTimeTicks : runTimeTicks // ignore: cast_nullable_to_non_nullable
as int,childCount: freezed == childCount ? _self.childCount : childCount // ignore: cast_nullable_to_non_nullable
as int?,path: freezed == path ? _self.path : path // ignore: cast_nullable_to_non_nullable
as String?,collectionType: freezed == collectionType ? _self.collectionType : collectionType // ignore: cast_nullable_to_non_nullable
as String?,playlistItemId: freezed == playlistItemId ? _self.playlistItemId : playlistItemId // ignore: cast_nullable_to_non_nullable
as String?,overview: freezed == overview ? _self.overview : overview // ignore: cast_nullable_to_non_nullable
as String?,productionYear: freezed == productionYear ? _self.productionYear : productionYear // ignore: cast_nullable_to_non_nullable
as int?,premiereDate: freezed == premiereDate ? _self.premiereDate : premiereDate // ignore: cast_nullable_to_non_nullable
as String?,dateCreated: freezed == dateCreated ? _self.dateCreated : dateCreated // ignore: cast_nullable_to_non_nullable
as String?,artists: null == artists ? _self.artists : artists // ignore: cast_nullable_to_non_nullable
as List<ArtistDTO>,albumId: freezed == albumId ? _self.albumId : albumId // ignore: cast_nullable_to_non_nullable
as String?,albumPrimaryImageTag: freezed == albumPrimaryImageTag ? _self.albumPrimaryImageTag : albumPrimaryImageTag // ignore: cast_nullable_to_non_nullable
as String?,albumName: freezed == albumName ? _self.albumName : albumName // ignore: cast_nullable_to_non_nullable
as String?,albumArtist: freezed == albumArtist ? _self.albumArtist : albumArtist // ignore: cast_nullable_to_non_nullable
as String?,albumArtists: null == albumArtists ? _self.albumArtists : albumArtists // ignore: cast_nullable_to_non_nullable
as List<ArtistDTO>,genres: null == genres ? _self.genres : genres // ignore: cast_nullable_to_non_nullable
as List<String>,backdropImageTags: null == backdropImageTags ? _self.backdropImageTags : backdropImageTags // ignore: cast_nullable_to_non_nullable
as List<String>,imageTags: null == imageTags ? _self.imageTags : imageTags // ignore: cast_nullable_to_non_nullable
as Map<String, String>,primaryImageTag: freezed == primaryImageTag ? _self.primaryImageTag : primaryImageTag // ignore: cast_nullable_to_non_nullable
as String?,primaryImageItemId: freezed == primaryImageItemId ? _self.primaryImageItemId : primaryImageItemId // ignore: cast_nullable_to_non_nullable
as String?,hasLyrics: null == hasLyrics ? _self.hasLyrics : hasLyrics // ignore: cast_nullable_to_non_nullable
as bool,userData: null == userData ? _self.userData : userData // ignore: cast_nullable_to_non_nullable
as UserData,mediaSources: null == mediaSources ? _self.mediaSources : mediaSources // ignore: cast_nullable_to_non_nullable
as List<MediaSourceDTO>,providerIds: null == providerIds ? _self.providerIds : providerIds // ignore: cast_nullable_to_non_nullable
as Map<String, String?>,normalizationGain: freezed == normalizationGain ? _self.normalizationGain : normalizationGain // ignore: cast_nullable_to_non_nullable
as double?,
  ));
}
/// Create a copy of ItemDTO
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$UserDataCopyWith<$Res> get userData {
  
  return $UserDataCopyWith<$Res>(_self.userData, (value) {
    return _then(_self.copyWith(userData: value));
  });
}
}


/// Adds pattern-matching-related methods to [ItemDTO].
extension ItemDTOPatterns on ItemDTO {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ItemDTO value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ItemDTO() when $default != null:
return $default(_that);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ItemDTO value)  $default,){
final _that = this;
switch (_that) {
case _ItemDTO():
return $default(_that);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ItemDTO value)?  $default,){
final _that = this;
switch (_that) {
case _ItemDTO() when $default != null:
return $default(_that);case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function(@JsonKey(name: 'Id')  String id, @JsonKey(name: 'Name')  String name, @JsonKey(name: 'Type')  String type, @JsonKey(name: 'IndexNumber')  int indexNumber, @JsonKey(name: 'ParentIndexNumber')  int? parentIndexNumber, @JsonKey(name: 'RunTimeTicks')  int runTimeTicks, @JsonKey(name: 'ChildCount')  int? childCount, @JsonKey(name: 'Path')  String? path, @JsonKey(name: 'CollectionType')  String? collectionType, @JsonKey(name: 'PlaylistItemId')  String? playlistItemId, @JsonKey(name: 'Overview')  String? overview, @JsonKey(name: 'ProductionYear')  int? productionYear, @JsonKey(name: 'PremiereDate')  String? premiereDate, @JsonKey(name: 'DateCreated')  String? dateCreated, @JsonKey(name: 'ArtistItems')  List<ArtistDTO> artists, @JsonKey(name: 'AlbumId')  String? albumId, @JsonKey(name: 'AlbumPrimaryImageTag')  String? albumPrimaryImageTag, @JsonKey(name: 'Album')  String? albumName, @JsonKey(name: 'AlbumArtist')  String? albumArtist, @JsonKey(name: 'AlbumArtists')  List<ArtistDTO> albumArtists, @JsonKey(name: 'Genres')  List<String> genres, @JsonKey(name: 'BackdropImageTags')  List<String> backdropImageTags, @JsonKey(name: 'ImageTags')  Map<String, String> imageTags, @JsonKey(name: 'PrimaryImageTag')  String? primaryImageTag, @JsonKey(name: 'PrimaryImageItemId')  String? primaryImageItemId, @JsonKey(name: 'HasLyrics')  bool hasLyrics, @JsonKey(name: 'UserData')  UserData userData, @JsonKey(name: 'MediaSources')  List<MediaSourceDTO> mediaSources, @JsonKey(name: 'ProviderIds')  Map<String, String?> providerIds, @JsonKey(name: 'NormalizationGain')  double? normalizationGain)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ItemDTO() when $default != null:
return $default(_that.id,_that.name,_that.type,_that.indexNumber,_that.parentIndexNumber,_that.runTimeTicks,_that.childCount,_that.path,_that.collectionType,_that.playlistItemId,_that.overview,_that.productionYear,_that.premiereDate,_that.dateCreated,_that.artists,_that.albumId,_that.albumPrimaryImageTag,_that.albumName,_that.albumArtist,_that.albumArtists,_that.genres,_that.backdropImageTags,_that.imageTags,_that.primaryImageTag,_that.primaryImageItemId,_that.hasLyrics,_that.userData,_that.mediaSources,_that.providerIds,_that.normalizationGain);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function(@JsonKey(name: 'Id')  String id, @JsonKey(name: 'Name')  String name, @JsonKey(name: 'Type')  String type, @JsonKey(name: 'IndexNumber')  int indexNumber, @JsonKey(name: 'ParentIndexNumber')  int? parentIndexNumber, @JsonKey(name: 'RunTimeTicks')  int runTimeTicks, @JsonKey(name: 'ChildCount')  int? childCount, @JsonKey(name: 'Path')  String? path, @JsonKey(name: 'CollectionType')  String? collectionType, @JsonKey(name: 'PlaylistItemId')  String? playlistItemId, @JsonKey(name: 'Overview')  String? overview, @JsonKey(name: 'ProductionYear')  int? productionYear, @JsonKey(name: 'PremiereDate')  String? premiereDate, @JsonKey(name: 'DateCreated')  String? dateCreated, @JsonKey(name: 'ArtistItems')  List<ArtistDTO> artists, @JsonKey(name: 'AlbumId')  String? albumId, @JsonKey(name: 'AlbumPrimaryImageTag')  String? albumPrimaryImageTag, @JsonKey(name: 'Album')  String? albumName, @JsonKey(name: 'AlbumArtist')  String? albumArtist, @JsonKey(name: 'AlbumArtists')  List<ArtistDTO> albumArtists, @JsonKey(name: 'Genres')  List<String> genres, @JsonKey(name: 'BackdropImageTags')  List<String> backdropImageTags, @JsonKey(name: 'ImageTags')  Map<String, String> imageTags, @JsonKey(name: 'PrimaryImageTag')  String? primaryImageTag, @JsonKey(name: 'PrimaryImageItemId')  String? primaryImageItemId, @JsonKey(name: 'HasLyrics')  bool hasLyrics, @JsonKey(name: 'UserData')  UserData userData, @JsonKey(name: 'MediaSources')  List<MediaSourceDTO> mediaSources, @JsonKey(name: 'ProviderIds')  Map<String, String?> providerIds, @JsonKey(name: 'NormalizationGain')  double? normalizationGain)  $default,) {final _that = this;
switch (_that) {
case _ItemDTO():
return $default(_that.id,_that.name,_that.type,_that.indexNumber,_that.parentIndexNumber,_that.runTimeTicks,_that.childCount,_that.path,_that.collectionType,_that.playlistItemId,_that.overview,_that.productionYear,_that.premiereDate,_that.dateCreated,_that.artists,_that.albumId,_that.albumPrimaryImageTag,_that.albumName,_that.albumArtist,_that.albumArtists,_that.genres,_that.backdropImageTags,_that.imageTags,_that.primaryImageTag,_that.primaryImageItemId,_that.hasLyrics,_that.userData,_that.mediaSources,_that.providerIds,_that.normalizationGain);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function(@JsonKey(name: 'Id')  String id, @JsonKey(name: 'Name')  String name, @JsonKey(name: 'Type')  String type, @JsonKey(name: 'IndexNumber')  int indexNumber, @JsonKey(name: 'ParentIndexNumber')  int? parentIndexNumber, @JsonKey(name: 'RunTimeTicks')  int runTimeTicks, @JsonKey(name: 'ChildCount')  int? childCount, @JsonKey(name: 'Path')  String? path, @JsonKey(name: 'CollectionType')  String? collectionType, @JsonKey(name: 'PlaylistItemId')  String? playlistItemId, @JsonKey(name: 'Overview')  String? overview, @JsonKey(name: 'ProductionYear')  int? productionYear, @JsonKey(name: 'PremiereDate')  String? premiereDate, @JsonKey(name: 'DateCreated')  String? dateCreated, @JsonKey(name: 'ArtistItems')  List<ArtistDTO> artists, @JsonKey(name: 'AlbumId')  String? albumId, @JsonKey(name: 'AlbumPrimaryImageTag')  String? albumPrimaryImageTag, @JsonKey(name: 'Album')  String? albumName, @JsonKey(name: 'AlbumArtist')  String? albumArtist, @JsonKey(name: 'AlbumArtists')  List<ArtistDTO> albumArtists, @JsonKey(name: 'Genres')  List<String> genres, @JsonKey(name: 'BackdropImageTags')  List<String> backdropImageTags, @JsonKey(name: 'ImageTags')  Map<String, String> imageTags, @JsonKey(name: 'PrimaryImageTag')  String? primaryImageTag, @JsonKey(name: 'PrimaryImageItemId')  String? primaryImageItemId, @JsonKey(name: 'HasLyrics')  bool hasLyrics, @JsonKey(name: 'UserData')  UserData userData, @JsonKey(name: 'MediaSources')  List<MediaSourceDTO> mediaSources, @JsonKey(name: 'ProviderIds')  Map<String, String?> providerIds, @JsonKey(name: 'NormalizationGain')  double? normalizationGain)?  $default,) {final _that = this;
switch (_that) {
case _ItemDTO() when $default != null:
return $default(_that.id,_that.name,_that.type,_that.indexNumber,_that.parentIndexNumber,_that.runTimeTicks,_that.childCount,_that.path,_that.collectionType,_that.playlistItemId,_that.overview,_that.productionYear,_that.premiereDate,_that.dateCreated,_that.artists,_that.albumId,_that.albumPrimaryImageTag,_that.albumName,_that.albumArtist,_that.albumArtists,_that.genres,_that.backdropImageTags,_that.imageTags,_that.primaryImageTag,_that.primaryImageItemId,_that.hasLyrics,_that.userData,_that.mediaSources,_that.providerIds,_that.normalizationGain);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _ItemDTO extends ItemDTO {
  const _ItemDTO({@JsonKey(name: 'Id') required this.id, @JsonKey(name: 'Name') required this.name, @JsonKey(name: 'Type') required this.type, @JsonKey(name: 'IndexNumber') this.indexNumber = 0, @JsonKey(name: 'ParentIndexNumber') this.parentIndexNumber, @JsonKey(name: 'RunTimeTicks') this.runTimeTicks = 0, @JsonKey(name: 'ChildCount') this.childCount, @JsonKey(name: 'Path') this.path, @JsonKey(name: 'CollectionType') this.collectionType, @JsonKey(name: 'PlaylistItemId') this.playlistItemId, @JsonKey(name: 'Overview') this.overview, @JsonKey(name: 'ProductionYear') this.productionYear, @JsonKey(name: 'PremiereDate') this.premiereDate, @JsonKey(name: 'DateCreated') this.dateCreated, @JsonKey(name: 'ArtistItems') final  List<ArtistDTO> artists = const [], @JsonKey(name: 'AlbumId') this.albumId, @JsonKey(name: 'AlbumPrimaryImageTag') this.albumPrimaryImageTag, @JsonKey(name: 'Album') this.albumName, @JsonKey(name: 'AlbumArtist') this.albumArtist, @JsonKey(name: 'AlbumArtists') final  List<ArtistDTO> albumArtists = const [], @JsonKey(name: 'Genres') final  List<String> genres = const [], @JsonKey(name: 'BackdropImageTags') final  List<String> backdropImageTags = const [], @JsonKey(name: 'ImageTags') final  Map<String, String> imageTags = const {}, @JsonKey(name: 'PrimaryImageTag') this.primaryImageTag, @JsonKey(name: 'PrimaryImageItemId') this.primaryImageItemId, @JsonKey(name: 'HasLyrics') this.hasLyrics = false, @JsonKey(name: 'UserData') this.userData = const UserData(), @JsonKey(name: 'MediaSources') final  List<MediaSourceDTO> mediaSources = const [], @JsonKey(name: 'ProviderIds') final  Map<String, String?> providerIds = const {}, @JsonKey(name: 'NormalizationGain') this.normalizationGain}): _artists = artists,_albumArtists = albumArtists,_genres = genres,_backdropImageTags = backdropImageTags,_imageTags = imageTags,_mediaSources = mediaSources,_providerIds = providerIds,super._();
  factory _ItemDTO.fromJson(Map<String, dynamic> json) => _$ItemDTOFromJson(json);

@override@JsonKey(name: 'Id') final  String id;
@override@JsonKey(name: 'Name') final  String name;
@override@JsonKey(name: 'Type') final  String type;
@override@JsonKey(name: 'IndexNumber') final  int indexNumber;
@override@JsonKey(name: 'ParentIndexNumber') final  int? parentIndexNumber;
@override@JsonKey(name: 'RunTimeTicks') final  int runTimeTicks;
@override@JsonKey(name: 'ChildCount') final  int? childCount;
@override@JsonKey(name: 'Path') final  String? path;
@override@JsonKey(name: 'CollectionType') final  String? collectionType;
@override@JsonKey(name: 'PlaylistItemId') final  String? playlistItemId;
@override@JsonKey(name: 'Overview') final  String? overview;
@override@JsonKey(name: 'ProductionYear') final  int? productionYear;
@override@JsonKey(name: 'PremiereDate') final  String? premiereDate;
@override@JsonKey(name: 'DateCreated') final  String? dateCreated;
 final  List<ArtistDTO> _artists;
@override@JsonKey(name: 'ArtistItems') List<ArtistDTO> get artists {
  if (_artists is EqualUnmodifiableListView) return _artists;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_artists);
}

@override@JsonKey(name: 'AlbumId') final  String? albumId;
@override@JsonKey(name: 'AlbumPrimaryImageTag') final  String? albumPrimaryImageTag;
@override@JsonKey(name: 'Album') final  String? albumName;
@override@JsonKey(name: 'AlbumArtist') final  String? albumArtist;
 final  List<ArtistDTO> _albumArtists;
@override@JsonKey(name: 'AlbumArtists') List<ArtistDTO> get albumArtists {
  if (_albumArtists is EqualUnmodifiableListView) return _albumArtists;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_albumArtists);
}

 final  List<String> _genres;
@override@JsonKey(name: 'Genres') List<String> get genres {
  if (_genres is EqualUnmodifiableListView) return _genres;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_genres);
}

 final  List<String> _backdropImageTags;
@override@JsonKey(name: 'BackdropImageTags') List<String> get backdropImageTags {
  if (_backdropImageTags is EqualUnmodifiableListView) return _backdropImageTags;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_backdropImageTags);
}

 final  Map<String, String> _imageTags;
@override@JsonKey(name: 'ImageTags') Map<String, String> get imageTags {
  if (_imageTags is EqualUnmodifiableMapView) return _imageTags;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableMapView(_imageTags);
}

@override@JsonKey(name: 'PrimaryImageTag') final  String? primaryImageTag;
@override@JsonKey(name: 'PrimaryImageItemId') final  String? primaryImageItemId;
@override@JsonKey(name: 'HasLyrics') final  bool hasLyrics;
@override@JsonKey(name: 'UserData') final  UserData userData;
 final  List<MediaSourceDTO> _mediaSources;
@override@JsonKey(name: 'MediaSources') List<MediaSourceDTO> get mediaSources {
  if (_mediaSources is EqualUnmodifiableListView) return _mediaSources;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_mediaSources);
}

 final  Map<String, String?> _providerIds;
@override@JsonKey(name: 'ProviderIds') Map<String, String?> get providerIds {
  if (_providerIds is EqualUnmodifiableMapView) return _providerIds;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableMapView(_providerIds);
}

@override@JsonKey(name: 'NormalizationGain') final  double? normalizationGain;

/// Create a copy of ItemDTO
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ItemDTOCopyWith<_ItemDTO> get copyWith => __$ItemDTOCopyWithImpl<_ItemDTO>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$ItemDTOToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _ItemDTO&&(identical(other.id, id) || other.id == id)&&(identical(other.name, name) || other.name == name)&&(identical(other.type, type) || other.type == type)&&(identical(other.indexNumber, indexNumber) || other.indexNumber == indexNumber)&&(identical(other.parentIndexNumber, parentIndexNumber) || other.parentIndexNumber == parentIndexNumber)&&(identical(other.runTimeTicks, runTimeTicks) || other.runTimeTicks == runTimeTicks)&&(identical(other.childCount, childCount) || other.childCount == childCount)&&(identical(other.path, path) || other.path == path)&&(identical(other.collectionType, collectionType) || other.collectionType == collectionType)&&(identical(other.playlistItemId, playlistItemId) || other.playlistItemId == playlistItemId)&&(identical(other.overview, overview) || other.overview == overview)&&(identical(other.productionYear, productionYear) || other.productionYear == productionYear)&&(identical(other.premiereDate, premiereDate) || other.premiereDate == premiereDate)&&(identical(other.dateCreated, dateCreated) || other.dateCreated == dateCreated)&&const DeepCollectionEquality().equals(other._artists, _artists)&&(identical(other.albumId, albumId) || other.albumId == albumId)&&(identical(other.albumPrimaryImageTag, albumPrimaryImageTag) || other.albumPrimaryImageTag == albumPrimaryImageTag)&&(identical(other.albumName, albumName) || other.albumName == albumName)&&(identical(other.albumArtist, albumArtist) || other.albumArtist == albumArtist)&&const DeepCollectionEquality().equals(other._albumArtists, _albumArtists)&&const DeepCollectionEquality().equals(other._genres, _genres)&&const DeepCollectionEquality().equals(other._backdropImageTags, _backdropImageTags)&&const DeepCollectionEquality().equals(other._imageTags, _imageTags)&&(identical(other.primaryImageTag, primaryImageTag) || other.primaryImageTag == primaryImageTag)&&(identical(other.primaryImageItemId, primaryImageItemId) || other.primaryImageItemId == primaryImageItemId)&&(identical(other.hasLyrics, hasLyrics) || other.hasLyrics == hasLyrics)&&(identical(other.userData, userData) || other.userData == userData)&&const DeepCollectionEquality().equals(other._mediaSources, _mediaSources)&&const DeepCollectionEquality().equals(other._providerIds, _providerIds)&&(identical(other.normalizationGain, normalizationGain) || other.normalizationGain == normalizationGain));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hashAll([runtimeType,id,name,type,indexNumber,parentIndexNumber,runTimeTicks,childCount,path,collectionType,playlistItemId,overview,productionYear,premiereDate,dateCreated,const DeepCollectionEquality().hash(_artists),albumId,albumPrimaryImageTag,albumName,albumArtist,const DeepCollectionEquality().hash(_albumArtists),const DeepCollectionEquality().hash(_genres),const DeepCollectionEquality().hash(_backdropImageTags),const DeepCollectionEquality().hash(_imageTags),primaryImageTag,primaryImageItemId,hasLyrics,userData,const DeepCollectionEquality().hash(_mediaSources),const DeepCollectionEquality().hash(_providerIds),normalizationGain]);

@override
String toString() {
  return 'ItemDTO(id: $id, name: $name, type: $type, indexNumber: $indexNumber, parentIndexNumber: $parentIndexNumber, runTimeTicks: $runTimeTicks, childCount: $childCount, path: $path, collectionType: $collectionType, playlistItemId: $playlistItemId, overview: $overview, productionYear: $productionYear, premiereDate: $premiereDate, dateCreated: $dateCreated, artists: $artists, albumId: $albumId, albumPrimaryImageTag: $albumPrimaryImageTag, albumName: $albumName, albumArtist: $albumArtist, albumArtists: $albumArtists, genres: $genres, backdropImageTags: $backdropImageTags, imageTags: $imageTags, primaryImageTag: $primaryImageTag, primaryImageItemId: $primaryImageItemId, hasLyrics: $hasLyrics, userData: $userData, mediaSources: $mediaSources, providerIds: $providerIds, normalizationGain: $normalizationGain)';
}


}

/// @nodoc
abstract mixin class _$ItemDTOCopyWith<$Res> implements $ItemDTOCopyWith<$Res> {
  factory _$ItemDTOCopyWith(_ItemDTO value, $Res Function(_ItemDTO) _then) = __$ItemDTOCopyWithImpl;
@override @useResult
$Res call({
@JsonKey(name: 'Id') String id,@JsonKey(name: 'Name') String name,@JsonKey(name: 'Type') String type,@JsonKey(name: 'IndexNumber') int indexNumber,@JsonKey(name: 'ParentIndexNumber') int? parentIndexNumber,@JsonKey(name: 'RunTimeTicks') int runTimeTicks,@JsonKey(name: 'ChildCount') int? childCount,@JsonKey(name: 'Path') String? path,@JsonKey(name: 'CollectionType') String? collectionType,@JsonKey(name: 'PlaylistItemId') String? playlistItemId,@JsonKey(name: 'Overview') String? overview,@JsonKey(name: 'ProductionYear') int? productionYear,@JsonKey(name: 'PremiereDate') String? premiereDate,@JsonKey(name: 'DateCreated') String? dateCreated,@JsonKey(name: 'ArtistItems') List<ArtistDTO> artists,@JsonKey(name: 'AlbumId') String? albumId,@JsonKey(name: 'AlbumPrimaryImageTag') String? albumPrimaryImageTag,@JsonKey(name: 'Album') String? albumName,@JsonKey(name: 'AlbumArtist') String? albumArtist,@JsonKey(name: 'AlbumArtists') List<ArtistDTO> albumArtists,@JsonKey(name: 'Genres') List<String> genres,@JsonKey(name: 'BackdropImageTags') List<String> backdropImageTags,@JsonKey(name: 'ImageTags') Map<String, String> imageTags,@JsonKey(name: 'PrimaryImageTag') String? primaryImageTag,@JsonKey(name: 'PrimaryImageItemId') String? primaryImageItemId,@JsonKey(name: 'HasLyrics') bool hasLyrics,@JsonKey(name: 'UserData') UserData userData,@JsonKey(name: 'MediaSources') List<MediaSourceDTO> mediaSources,@JsonKey(name: 'ProviderIds') Map<String, String?> providerIds,@JsonKey(name: 'NormalizationGain') double? normalizationGain
});


@override $UserDataCopyWith<$Res> get userData;

}
/// @nodoc
class __$ItemDTOCopyWithImpl<$Res>
    implements _$ItemDTOCopyWith<$Res> {
  __$ItemDTOCopyWithImpl(this._self, this._then);

  final _ItemDTO _self;
  final $Res Function(_ItemDTO) _then;

/// Create a copy of ItemDTO
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? name = null,Object? type = null,Object? indexNumber = null,Object? parentIndexNumber = freezed,Object? runTimeTicks = null,Object? childCount = freezed,Object? path = freezed,Object? collectionType = freezed,Object? playlistItemId = freezed,Object? overview = freezed,Object? productionYear = freezed,Object? premiereDate = freezed,Object? dateCreated = freezed,Object? artists = null,Object? albumId = freezed,Object? albumPrimaryImageTag = freezed,Object? albumName = freezed,Object? albumArtist = freezed,Object? albumArtists = null,Object? genres = null,Object? backdropImageTags = null,Object? imageTags = null,Object? primaryImageTag = freezed,Object? primaryImageItemId = freezed,Object? hasLyrics = null,Object? userData = null,Object? mediaSources = null,Object? providerIds = null,Object? normalizationGain = freezed,}) {
  return _then(_ItemDTO(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,type: null == type ? _self.type : type // ignore: cast_nullable_to_non_nullable
as String,indexNumber: null == indexNumber ? _self.indexNumber : indexNumber // ignore: cast_nullable_to_non_nullable
as int,parentIndexNumber: freezed == parentIndexNumber ? _self.parentIndexNumber : parentIndexNumber // ignore: cast_nullable_to_non_nullable
as int?,runTimeTicks: null == runTimeTicks ? _self.runTimeTicks : runTimeTicks // ignore: cast_nullable_to_non_nullable
as int,childCount: freezed == childCount ? _self.childCount : childCount // ignore: cast_nullable_to_non_nullable
as int?,path: freezed == path ? _self.path : path // ignore: cast_nullable_to_non_nullable
as String?,collectionType: freezed == collectionType ? _self.collectionType : collectionType // ignore: cast_nullable_to_non_nullable
as String?,playlistItemId: freezed == playlistItemId ? _self.playlistItemId : playlistItemId // ignore: cast_nullable_to_non_nullable
as String?,overview: freezed == overview ? _self.overview : overview // ignore: cast_nullable_to_non_nullable
as String?,productionYear: freezed == productionYear ? _self.productionYear : productionYear // ignore: cast_nullable_to_non_nullable
as int?,premiereDate: freezed == premiereDate ? _self.premiereDate : premiereDate // ignore: cast_nullable_to_non_nullable
as String?,dateCreated: freezed == dateCreated ? _self.dateCreated : dateCreated // ignore: cast_nullable_to_non_nullable
as String?,artists: null == artists ? _self._artists : artists // ignore: cast_nullable_to_non_nullable
as List<ArtistDTO>,albumId: freezed == albumId ? _self.albumId : albumId // ignore: cast_nullable_to_non_nullable
as String?,albumPrimaryImageTag: freezed == albumPrimaryImageTag ? _self.albumPrimaryImageTag : albumPrimaryImageTag // ignore: cast_nullable_to_non_nullable
as String?,albumName: freezed == albumName ? _self.albumName : albumName // ignore: cast_nullable_to_non_nullable
as String?,albumArtist: freezed == albumArtist ? _self.albumArtist : albumArtist // ignore: cast_nullable_to_non_nullable
as String?,albumArtists: null == albumArtists ? _self._albumArtists : albumArtists // ignore: cast_nullable_to_non_nullable
as List<ArtistDTO>,genres: null == genres ? _self._genres : genres // ignore: cast_nullable_to_non_nullable
as List<String>,backdropImageTags: null == backdropImageTags ? _self._backdropImageTags : backdropImageTags // ignore: cast_nullable_to_non_nullable
as List<String>,imageTags: null == imageTags ? _self._imageTags : imageTags // ignore: cast_nullable_to_non_nullable
as Map<String, String>,primaryImageTag: freezed == primaryImageTag ? _self.primaryImageTag : primaryImageTag // ignore: cast_nullable_to_non_nullable
as String?,primaryImageItemId: freezed == primaryImageItemId ? _self.primaryImageItemId : primaryImageItemId // ignore: cast_nullable_to_non_nullable
as String?,hasLyrics: null == hasLyrics ? _self.hasLyrics : hasLyrics // ignore: cast_nullable_to_non_nullable
as bool,userData: null == userData ? _self.userData : userData // ignore: cast_nullable_to_non_nullable
as UserData,mediaSources: null == mediaSources ? _self._mediaSources : mediaSources // ignore: cast_nullable_to_non_nullable
as List<MediaSourceDTO>,providerIds: null == providerIds ? _self._providerIds : providerIds // ignore: cast_nullable_to_non_nullable
as Map<String, String?>,normalizationGain: freezed == normalizationGain ? _self.normalizationGain : normalizationGain // ignore: cast_nullable_to_non_nullable
as double?,
  ));
}

/// Create a copy of ItemDTO
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$UserDataCopyWith<$Res> get userData {
  
  return $UserDataCopyWith<$Res>(_self.userData, (value) {
    return _then(_self.copyWith(userData: value));
  });
}
}

// dart format on
