// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'library.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$FavoriteEntry {
  String get songSeokey;
  DateTime get addedAt;

  /// `null` when the provider no longer returns this song.
  Song? get song;

  /// Create a copy of FavoriteEntry
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $FavoriteEntryCopyWith<FavoriteEntry> get copyWith =>
      _$FavoriteEntryCopyWithImpl<FavoriteEntry>(
        this as FavoriteEntry,
        _$identity,
      );

  /// Serializes this FavoriteEntry to a JSON map.
  Map<String, dynamic> toJson();

  @override
  bool operator ==(Object other) {
    final _this = this as FavoriteEntry;
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is FavoriteEntry &&
            (identical(other.songSeokey, _this.songSeokey) ||
                other.songSeokey == _this.songSeokey) &&
            (identical(other.addedAt, _this.addedAt) ||
                other.addedAt == _this.addedAt) &&
            (identical(other.song, _this.song) || other.song == _this.song));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode {
    final _this = this as FavoriteEntry;
    return Object.hash(
      runtimeType,
      _this.songSeokey,
      _this.addedAt,
      _this.song,
    );
  }

  @override
  String toString() {
    final _this = this as FavoriteEntry;
    return 'FavoriteEntry(songSeokey: ${_this.songSeokey}, addedAt: ${_this.addedAt}, song: ${_this.song})';
  }
}

/// @nodoc
abstract mixin class $FavoriteEntryCopyWith<$Res> {
  factory $FavoriteEntryCopyWith(
    FavoriteEntry value,
    $Res Function(FavoriteEntry) _then,
  ) = _$FavoriteEntryCopyWithImpl;
  @useResult
  $Res call({String songSeokey, DateTime addedAt, Song? song});

  $SongCopyWith<$Res>? get song;
}

/// @nodoc
class _$FavoriteEntryCopyWithImpl<$Res>
    implements $FavoriteEntryCopyWith<$Res> {
  _$FavoriteEntryCopyWithImpl(this._self, this._then);

  final FavoriteEntry _self;
  final $Res Function(FavoriteEntry) _then;

  /// Create a copy of FavoriteEntry
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? songSeokey = null,
    Object? addedAt = null,
    Object? song = freezed,
  }) {
    return _then(
      FavoriteEntry(
        songSeokey: null == songSeokey
            ? _self.songSeokey
            : songSeokey // ignore: cast_nullable_to_non_nullable
                  as String,
        addedAt: null == addedAt
            ? _self.addedAt
            : addedAt // ignore: cast_nullable_to_non_nullable
                  as DateTime,
        song: freezed == song
            ? _self.song
            : song // ignore: cast_nullable_to_non_nullable
                  as Song?,
      ),
    );
  }

  /// Create a copy of FavoriteEntry
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $SongCopyWith<$Res>? get song {
    if (_self.song == null) {
      return null;
    }

    return $SongCopyWith<$Res>(_self.song!, (value) {
      return _then(_self.copyWith(song: value));
    });
  }
}

/// Adds pattern-matching-related methods to [FavoriteEntry].
extension FavoriteEntryPatterns on FavoriteEntry {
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

  @optionalTypeArgs
  TResult maybeMap<TResult extends Object?>(
    TResult Function(_FavoriteEntry value)? $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _FavoriteEntry() when $default != null:
        return $default(_that);
      case _:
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

  @optionalTypeArgs
  TResult map<TResult extends Object?>(
    TResult Function(_FavoriteEntry value) $default,
  ) {
    final _that = this;
    switch (_that) {
      case _FavoriteEntry():
        return $default(_that);
      case _:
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

  @optionalTypeArgs
  TResult? mapOrNull<TResult extends Object?>(
    TResult? Function(_FavoriteEntry value)? $default,
  ) {
    final _that = this;
    switch (_that) {
      case _FavoriteEntry() when $default != null:
        return $default(_that);
      case _:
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

  @optionalTypeArgs
  TResult maybeWhen<TResult extends Object?>(
    TResult Function(String songSeokey, DateTime addedAt, Song? song)?
    $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _FavoriteEntry() when $default != null:
        return $default(_that.songSeokey, _that.addedAt, _that.song);
      case _:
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

  @optionalTypeArgs
  TResult when<TResult extends Object?>(
    TResult Function(String songSeokey, DateTime addedAt, Song? song) $default,
  ) {
    final _that = this;
    switch (_that) {
      case _FavoriteEntry():
        return $default(_that.songSeokey, _that.addedAt, _that.song);
      case _:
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

  @optionalTypeArgs
  TResult? whenOrNull<TResult extends Object?>(
    TResult? Function(String songSeokey, DateTime addedAt, Song? song)?
    $default,
  ) {
    final _that = this;
    switch (_that) {
      case _FavoriteEntry() when $default != null:
        return $default(_that.songSeokey, _that.addedAt, _that.song);
      case _:
        return null;
    }
  }
}

/// @nodoc
@JsonSerializable()
class _FavoriteEntry implements FavoriteEntry {
  const _FavoriteEntry({
    required this.songSeokey,
    required this.addedAt,
    this.song,
  });
  factory _FavoriteEntry.fromJson(Map<String, dynamic> json) =>
      _$FavoriteEntryFromJson(json);

  @override
  final String songSeokey;
  @override
  final DateTime addedAt;

  /// `null` when the provider no longer returns this song.
  @override
  final Song? song;

  /// Create a copy of FavoriteEntry
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  _$FavoriteEntryCopyWith<_FavoriteEntry> get copyWith =>
      __$FavoriteEntryCopyWithImpl<_FavoriteEntry>(this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$FavoriteEntryToJson(this);
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _FavoriteEntry &&
            (identical(other.songSeokey, songSeokey) ||
                other.songSeokey == songSeokey) &&
            (identical(other.addedAt, addedAt) || other.addedAt == addedAt) &&
            (identical(other.song, song) || other.song == song));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode {
    return Object.hash(runtimeType, songSeokey, addedAt, song);
  }

  @override
  String toString() {
    return 'FavoriteEntry(songSeokey: $songSeokey, addedAt: $addedAt, song: $song)';
  }
}

/// @nodoc
abstract mixin class _$FavoriteEntryCopyWith<$Res>
    implements $FavoriteEntryCopyWith<$Res> {
  factory _$FavoriteEntryCopyWith(
    _FavoriteEntry value,
    $Res Function(_FavoriteEntry) _then,
  ) = __$FavoriteEntryCopyWithImpl;
  @override
  @useResult
  $Res call({String songSeokey, DateTime addedAt, Song? song});

  @override
  $SongCopyWith<$Res>? get song;
}

/// @nodoc
class __$FavoriteEntryCopyWithImpl<$Res>
    implements _$FavoriteEntryCopyWith<$Res> {
  __$FavoriteEntryCopyWithImpl(this._self, this._then);

  final _FavoriteEntry _self;
  final $Res Function(_FavoriteEntry) _then;

  /// Create a copy of FavoriteEntry
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $Res call({
    Object? songSeokey = null,
    Object? addedAt = null,
    Object? song = freezed,
  }) {
    return _then(
      _FavoriteEntry(
        songSeokey: null == songSeokey
            ? _self.songSeokey
            : songSeokey // ignore: cast_nullable_to_non_nullable
                  as String,
        addedAt: null == addedAt
            ? _self.addedAt
            : addedAt // ignore: cast_nullable_to_non_nullable
                  as DateTime,
        song: freezed == song
            ? _self.song
            : song // ignore: cast_nullable_to_non_nullable
                  as Song?,
      ),
    );
  }

  /// Create a copy of FavoriteEntry
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $SongCopyWith<$Res>? get song {
    if (_self.song == null) {
      return null;
    }

    return $SongCopyWith<$Res>(_self.song!, (value) {
      return _then(_self.copyWith(song: value));
    });
  }
}

/// @nodoc
mixin _$AddFavoriteResponse {
  String get songSeokey;
  bool get created;

  /// Create a copy of AddFavoriteResponse
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $AddFavoriteResponseCopyWith<AddFavoriteResponse> get copyWith =>
      _$AddFavoriteResponseCopyWithImpl<AddFavoriteResponse>(
        this as AddFavoriteResponse,
        _$identity,
      );

  /// Serializes this AddFavoriteResponse to a JSON map.
  Map<String, dynamic> toJson();

  @override
  bool operator ==(Object other) {
    final _this = this as AddFavoriteResponse;
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is AddFavoriteResponse &&
            (identical(other.songSeokey, _this.songSeokey) ||
                other.songSeokey == _this.songSeokey) &&
            (identical(other.created, _this.created) ||
                other.created == _this.created));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode {
    final _this = this as AddFavoriteResponse;
    return Object.hash(runtimeType, _this.songSeokey, _this.created);
  }

  @override
  String toString() {
    final _this = this as AddFavoriteResponse;
    return 'AddFavoriteResponse(songSeokey: ${_this.songSeokey}, created: ${_this.created})';
  }
}

/// @nodoc
abstract mixin class $AddFavoriteResponseCopyWith<$Res> {
  factory $AddFavoriteResponseCopyWith(
    AddFavoriteResponse value,
    $Res Function(AddFavoriteResponse) _then,
  ) = _$AddFavoriteResponseCopyWithImpl;
  @useResult
  $Res call({String songSeokey, bool created});
}

/// @nodoc
class _$AddFavoriteResponseCopyWithImpl<$Res>
    implements $AddFavoriteResponseCopyWith<$Res> {
  _$AddFavoriteResponseCopyWithImpl(this._self, this._then);

  final AddFavoriteResponse _self;
  final $Res Function(AddFavoriteResponse) _then;

  /// Create a copy of AddFavoriteResponse
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({Object? songSeokey = null, Object? created = null}) {
    return _then(
      AddFavoriteResponse(
        songSeokey: null == songSeokey
            ? _self.songSeokey
            : songSeokey // ignore: cast_nullable_to_non_nullable
                  as String,
        created: null == created
            ? _self.created
            : created // ignore: cast_nullable_to_non_nullable
                  as bool,
      ),
    );
  }
}

/// Adds pattern-matching-related methods to [AddFavoriteResponse].
extension AddFavoriteResponsePatterns on AddFavoriteResponse {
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

  @optionalTypeArgs
  TResult maybeMap<TResult extends Object?>(
    TResult Function(_AddFavoriteResponse value)? $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _AddFavoriteResponse() when $default != null:
        return $default(_that);
      case _:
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

  @optionalTypeArgs
  TResult map<TResult extends Object?>(
    TResult Function(_AddFavoriteResponse value) $default,
  ) {
    final _that = this;
    switch (_that) {
      case _AddFavoriteResponse():
        return $default(_that);
      case _:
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

  @optionalTypeArgs
  TResult? mapOrNull<TResult extends Object?>(
    TResult? Function(_AddFavoriteResponse value)? $default,
  ) {
    final _that = this;
    switch (_that) {
      case _AddFavoriteResponse() when $default != null:
        return $default(_that);
      case _:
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

  @optionalTypeArgs
  TResult maybeWhen<TResult extends Object?>(
    TResult Function(String songSeokey, bool created)? $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _AddFavoriteResponse() when $default != null:
        return $default(_that.songSeokey, _that.created);
      case _:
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

  @optionalTypeArgs
  TResult when<TResult extends Object?>(
    TResult Function(String songSeokey, bool created) $default,
  ) {
    final _that = this;
    switch (_that) {
      case _AddFavoriteResponse():
        return $default(_that.songSeokey, _that.created);
      case _:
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

  @optionalTypeArgs
  TResult? whenOrNull<TResult extends Object?>(
    TResult? Function(String songSeokey, bool created)? $default,
  ) {
    final _that = this;
    switch (_that) {
      case _AddFavoriteResponse() when $default != null:
        return $default(_that.songSeokey, _that.created);
      case _:
        return null;
    }
  }
}

/// @nodoc
@JsonSerializable()
class _AddFavoriteResponse implements AddFavoriteResponse {
  const _AddFavoriteResponse({required this.songSeokey, required this.created});
  factory _AddFavoriteResponse.fromJson(Map<String, dynamic> json) =>
      _$AddFavoriteResponseFromJson(json);

  @override
  final String songSeokey;
  @override
  final bool created;

  /// Create a copy of AddFavoriteResponse
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  _$AddFavoriteResponseCopyWith<_AddFavoriteResponse> get copyWith =>
      __$AddFavoriteResponseCopyWithImpl<_AddFavoriteResponse>(
        this,
        _$identity,
      );

  @override
  Map<String, dynamic> toJson() {
    return _$AddFavoriteResponseToJson(this);
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _AddFavoriteResponse &&
            (identical(other.songSeokey, songSeokey) ||
                other.songSeokey == songSeokey) &&
            (identical(other.created, created) || other.created == created));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode {
    return Object.hash(runtimeType, songSeokey, created);
  }

  @override
  String toString() {
    return 'AddFavoriteResponse(songSeokey: $songSeokey, created: $created)';
  }
}

/// @nodoc
abstract mixin class _$AddFavoriteResponseCopyWith<$Res>
    implements $AddFavoriteResponseCopyWith<$Res> {
  factory _$AddFavoriteResponseCopyWith(
    _AddFavoriteResponse value,
    $Res Function(_AddFavoriteResponse) _then,
  ) = __$AddFavoriteResponseCopyWithImpl;
  @override
  @useResult
  $Res call({String songSeokey, bool created});
}

/// @nodoc
class __$AddFavoriteResponseCopyWithImpl<$Res>
    implements _$AddFavoriteResponseCopyWith<$Res> {
  __$AddFavoriteResponseCopyWithImpl(this._self, this._then);

  final _AddFavoriteResponse _self;
  final $Res Function(_AddFavoriteResponse) _then;

  /// Create a copy of AddFavoriteResponse
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $Res call({Object? songSeokey = null, Object? created = null}) {
    return _then(
      _AddFavoriteResponse(
        songSeokey: null == songSeokey
            ? _self.songSeokey
            : songSeokey // ignore: cast_nullable_to_non_nullable
                  as String,
        created: null == created
            ? _self.created
            : created // ignore: cast_nullable_to_non_nullable
                  as bool,
      ),
    );
  }
}

/// @nodoc
mixin _$HistoryEntry {
  String get id;
  String get songSeokey;
  DateTime get playedAt;
  int get progressSeconds;
  int? get durationSeconds;
  bool get completed;
  Song? get song;

  /// Create a copy of HistoryEntry
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $HistoryEntryCopyWith<HistoryEntry> get copyWith =>
      _$HistoryEntryCopyWithImpl<HistoryEntry>(
        this as HistoryEntry,
        _$identity,
      );

  /// Serializes this HistoryEntry to a JSON map.
  Map<String, dynamic> toJson();

  @override
  bool operator ==(Object other) {
    final _this = this as HistoryEntry;
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is HistoryEntry &&
            (identical(other.id, _this.id) || other.id == _this.id) &&
            (identical(other.songSeokey, _this.songSeokey) ||
                other.songSeokey == _this.songSeokey) &&
            (identical(other.playedAt, _this.playedAt) ||
                other.playedAt == _this.playedAt) &&
            (identical(other.progressSeconds, _this.progressSeconds) ||
                other.progressSeconds == _this.progressSeconds) &&
            (identical(other.durationSeconds, _this.durationSeconds) ||
                other.durationSeconds == _this.durationSeconds) &&
            (identical(other.completed, _this.completed) ||
                other.completed == _this.completed) &&
            (identical(other.song, _this.song) || other.song == _this.song));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode {
    final _this = this as HistoryEntry;
    return Object.hash(
      runtimeType,
      _this.id,
      _this.songSeokey,
      _this.playedAt,
      _this.progressSeconds,
      _this.durationSeconds,
      _this.completed,
      _this.song,
    );
  }

  @override
  String toString() {
    final _this = this as HistoryEntry;
    return 'HistoryEntry(id: ${_this.id}, songSeokey: ${_this.songSeokey}, playedAt: ${_this.playedAt}, progressSeconds: ${_this.progressSeconds}, durationSeconds: ${_this.durationSeconds}, completed: ${_this.completed}, song: ${_this.song})';
  }
}

/// @nodoc
abstract mixin class $HistoryEntryCopyWith<$Res> {
  factory $HistoryEntryCopyWith(
    HistoryEntry value,
    $Res Function(HistoryEntry) _then,
  ) = _$HistoryEntryCopyWithImpl;
  @useResult
  $Res call({
    String id,
    String songSeokey,
    DateTime playedAt,
    int progressSeconds,
    int? durationSeconds,
    bool completed,
    Song? song,
  });

  $SongCopyWith<$Res>? get song;
}

/// @nodoc
class _$HistoryEntryCopyWithImpl<$Res> implements $HistoryEntryCopyWith<$Res> {
  _$HistoryEntryCopyWithImpl(this._self, this._then);

  final HistoryEntry _self;
  final $Res Function(HistoryEntry) _then;

  /// Create a copy of HistoryEntry
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? songSeokey = null,
    Object? playedAt = null,
    Object? progressSeconds = null,
    Object? durationSeconds = freezed,
    Object? completed = null,
    Object? song = freezed,
  }) {
    return _then(
      HistoryEntry(
        id: null == id
            ? _self.id
            : id // ignore: cast_nullable_to_non_nullable
                  as String,
        songSeokey: null == songSeokey
            ? _self.songSeokey
            : songSeokey // ignore: cast_nullable_to_non_nullable
                  as String,
        playedAt: null == playedAt
            ? _self.playedAt
            : playedAt // ignore: cast_nullable_to_non_nullable
                  as DateTime,
        progressSeconds: null == progressSeconds
            ? _self.progressSeconds
            : progressSeconds // ignore: cast_nullable_to_non_nullable
                  as int,
        durationSeconds: freezed == durationSeconds
            ? _self.durationSeconds
            : durationSeconds // ignore: cast_nullable_to_non_nullable
                  as int?,
        completed: null == completed
            ? _self.completed
            : completed // ignore: cast_nullable_to_non_nullable
                  as bool,
        song: freezed == song
            ? _self.song
            : song // ignore: cast_nullable_to_non_nullable
                  as Song?,
      ),
    );
  }

  /// Create a copy of HistoryEntry
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $SongCopyWith<$Res>? get song {
    if (_self.song == null) {
      return null;
    }

    return $SongCopyWith<$Res>(_self.song!, (value) {
      return _then(_self.copyWith(song: value));
    });
  }
}

/// Adds pattern-matching-related methods to [HistoryEntry].
extension HistoryEntryPatterns on HistoryEntry {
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

  @optionalTypeArgs
  TResult maybeMap<TResult extends Object?>(
    TResult Function(_HistoryEntry value)? $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _HistoryEntry() when $default != null:
        return $default(_that);
      case _:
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

  @optionalTypeArgs
  TResult map<TResult extends Object?>(
    TResult Function(_HistoryEntry value) $default,
  ) {
    final _that = this;
    switch (_that) {
      case _HistoryEntry():
        return $default(_that);
      case _:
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

  @optionalTypeArgs
  TResult? mapOrNull<TResult extends Object?>(
    TResult? Function(_HistoryEntry value)? $default,
  ) {
    final _that = this;
    switch (_that) {
      case _HistoryEntry() when $default != null:
        return $default(_that);
      case _:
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

  @optionalTypeArgs
  TResult maybeWhen<TResult extends Object?>(
    TResult Function(
      String id,
      String songSeokey,
      DateTime playedAt,
      int progressSeconds,
      int? durationSeconds,
      bool completed,
      Song? song,
    )?
    $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _HistoryEntry() when $default != null:
        return $default(
          _that.id,
          _that.songSeokey,
          _that.playedAt,
          _that.progressSeconds,
          _that.durationSeconds,
          _that.completed,
          _that.song,
        );
      case _:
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

  @optionalTypeArgs
  TResult when<TResult extends Object?>(
    TResult Function(
      String id,
      String songSeokey,
      DateTime playedAt,
      int progressSeconds,
      int? durationSeconds,
      bool completed,
      Song? song,
    )
    $default,
  ) {
    final _that = this;
    switch (_that) {
      case _HistoryEntry():
        return $default(
          _that.id,
          _that.songSeokey,
          _that.playedAt,
          _that.progressSeconds,
          _that.durationSeconds,
          _that.completed,
          _that.song,
        );
      case _:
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

  @optionalTypeArgs
  TResult? whenOrNull<TResult extends Object?>(
    TResult? Function(
      String id,
      String songSeokey,
      DateTime playedAt,
      int progressSeconds,
      int? durationSeconds,
      bool completed,
      Song? song,
    )?
    $default,
  ) {
    final _that = this;
    switch (_that) {
      case _HistoryEntry() when $default != null:
        return $default(
          _that.id,
          _that.songSeokey,
          _that.playedAt,
          _that.progressSeconds,
          _that.durationSeconds,
          _that.completed,
          _that.song,
        );
      case _:
        return null;
    }
  }
}

/// @nodoc
@JsonSerializable()
class _HistoryEntry implements HistoryEntry {
  const _HistoryEntry({
    required this.id,
    required this.songSeokey,
    required this.playedAt,
    this.progressSeconds = 0,
    this.durationSeconds,
    this.completed = false,
    this.song,
  });
  factory _HistoryEntry.fromJson(Map<String, dynamic> json) =>
      _$HistoryEntryFromJson(json);

  @override
  final String id;
  @override
  final String songSeokey;
  @override
  final DateTime playedAt;
  @override
  @JsonKey()
  final int progressSeconds;
  @override
  final int? durationSeconds;
  @override
  @JsonKey()
  final bool completed;
  @override
  final Song? song;

  /// Create a copy of HistoryEntry
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  _$HistoryEntryCopyWith<_HistoryEntry> get copyWith =>
      __$HistoryEntryCopyWithImpl<_HistoryEntry>(this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$HistoryEntryToJson(this);
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _HistoryEntry &&
            (identical(other.id, id) || other.id == id) &&
            (identical(other.songSeokey, songSeokey) ||
                other.songSeokey == songSeokey) &&
            (identical(other.playedAt, playedAt) ||
                other.playedAt == playedAt) &&
            (identical(other.progressSeconds, progressSeconds) ||
                other.progressSeconds == progressSeconds) &&
            (identical(other.durationSeconds, durationSeconds) ||
                other.durationSeconds == durationSeconds) &&
            (identical(other.completed, completed) ||
                other.completed == completed) &&
            (identical(other.song, song) || other.song == song));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode {
    return Object.hash(
      runtimeType,
      id,
      songSeokey,
      playedAt,
      progressSeconds,
      durationSeconds,
      completed,
      song,
    );
  }

  @override
  String toString() {
    return 'HistoryEntry(id: $id, songSeokey: $songSeokey, playedAt: $playedAt, progressSeconds: $progressSeconds, durationSeconds: $durationSeconds, completed: $completed, song: $song)';
  }
}

/// @nodoc
abstract mixin class _$HistoryEntryCopyWith<$Res>
    implements $HistoryEntryCopyWith<$Res> {
  factory _$HistoryEntryCopyWith(
    _HistoryEntry value,
    $Res Function(_HistoryEntry) _then,
  ) = __$HistoryEntryCopyWithImpl;
  @override
  @useResult
  $Res call({
    String id,
    String songSeokey,
    DateTime playedAt,
    int progressSeconds,
    int? durationSeconds,
    bool completed,
    Song? song,
  });

  @override
  $SongCopyWith<$Res>? get song;
}

/// @nodoc
class __$HistoryEntryCopyWithImpl<$Res>
    implements _$HistoryEntryCopyWith<$Res> {
  __$HistoryEntryCopyWithImpl(this._self, this._then);

  final _HistoryEntry _self;
  final $Res Function(_HistoryEntry) _then;

  /// Create a copy of HistoryEntry
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $Res call({
    Object? id = null,
    Object? songSeokey = null,
    Object? playedAt = null,
    Object? progressSeconds = null,
    Object? durationSeconds = freezed,
    Object? completed = null,
    Object? song = freezed,
  }) {
    return _then(
      _HistoryEntry(
        id: null == id
            ? _self.id
            : id // ignore: cast_nullable_to_non_nullable
                  as String,
        songSeokey: null == songSeokey
            ? _self.songSeokey
            : songSeokey // ignore: cast_nullable_to_non_nullable
                  as String,
        playedAt: null == playedAt
            ? _self.playedAt
            : playedAt // ignore: cast_nullable_to_non_nullable
                  as DateTime,
        progressSeconds: null == progressSeconds
            ? _self.progressSeconds
            : progressSeconds // ignore: cast_nullable_to_non_nullable
                  as int,
        durationSeconds: freezed == durationSeconds
            ? _self.durationSeconds
            : durationSeconds // ignore: cast_nullable_to_non_nullable
                  as int?,
        completed: null == completed
            ? _self.completed
            : completed // ignore: cast_nullable_to_non_nullable
                  as bool,
        song: freezed == song
            ? _self.song
            : song // ignore: cast_nullable_to_non_nullable
                  as Song?,
      ),
    );
  }

  /// Create a copy of HistoryEntry
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $SongCopyWith<$Res>? get song {
    if (_self.song == null) {
      return null;
    }

    return $SongCopyWith<$Res>(_self.song!, (value) {
      return _then(_self.copyWith(song: value));
    });
  }
}

/// @nodoc
mixin _$PlaylistRef {
  String get id;
  String get name;

  /// Create a copy of PlaylistRef
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $PlaylistRefCopyWith<PlaylistRef> get copyWith =>
      _$PlaylistRefCopyWithImpl<PlaylistRef>(this as PlaylistRef, _$identity);

  /// Serializes this PlaylistRef to a JSON map.
  Map<String, dynamic> toJson();

  @override
  bool operator ==(Object other) {
    final _this = this as PlaylistRef;
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is PlaylistRef &&
            (identical(other.id, _this.id) || other.id == _this.id) &&
            (identical(other.name, _this.name) || other.name == _this.name));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode {
    final _this = this as PlaylistRef;
    return Object.hash(runtimeType, _this.id, _this.name);
  }

  @override
  String toString() {
    final _this = this as PlaylistRef;
    return 'PlaylistRef(id: ${_this.id}, name: ${_this.name})';
  }
}

/// @nodoc
abstract mixin class $PlaylistRefCopyWith<$Res> {
  factory $PlaylistRefCopyWith(
    PlaylistRef value,
    $Res Function(PlaylistRef) _then,
  ) = _$PlaylistRefCopyWithImpl;
  @useResult
  $Res call({String id, String name});
}

/// @nodoc
class _$PlaylistRefCopyWithImpl<$Res> implements $PlaylistRefCopyWith<$Res> {
  _$PlaylistRefCopyWithImpl(this._self, this._then);

  final PlaylistRef _self;
  final $Res Function(PlaylistRef) _then;

  /// Create a copy of PlaylistRef
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({Object? id = null, Object? name = null}) {
    return _then(
      PlaylistRef(
        id: null == id
            ? _self.id
            : id // ignore: cast_nullable_to_non_nullable
                  as String,
        name: null == name
            ? _self.name
            : name // ignore: cast_nullable_to_non_nullable
                  as String,
      ),
    );
  }
}

/// Adds pattern-matching-related methods to [PlaylistRef].
extension PlaylistRefPatterns on PlaylistRef {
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

  @optionalTypeArgs
  TResult maybeMap<TResult extends Object?>(
    TResult Function(_PlaylistRef value)? $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _PlaylistRef() when $default != null:
        return $default(_that);
      case _:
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

  @optionalTypeArgs
  TResult map<TResult extends Object?>(
    TResult Function(_PlaylistRef value) $default,
  ) {
    final _that = this;
    switch (_that) {
      case _PlaylistRef():
        return $default(_that);
      case _:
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

  @optionalTypeArgs
  TResult? mapOrNull<TResult extends Object?>(
    TResult? Function(_PlaylistRef value)? $default,
  ) {
    final _that = this;
    switch (_that) {
      case _PlaylistRef() when $default != null:
        return $default(_that);
      case _:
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

  @optionalTypeArgs
  TResult maybeWhen<TResult extends Object?>(
    TResult Function(String id, String name)? $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _PlaylistRef() when $default != null:
        return $default(_that.id, _that.name);
      case _:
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

  @optionalTypeArgs
  TResult when<TResult extends Object?>(
    TResult Function(String id, String name) $default,
  ) {
    final _that = this;
    switch (_that) {
      case _PlaylistRef():
        return $default(_that.id, _that.name);
      case _:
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

  @optionalTypeArgs
  TResult? whenOrNull<TResult extends Object?>(
    TResult? Function(String id, String name)? $default,
  ) {
    final _that = this;
    switch (_that) {
      case _PlaylistRef() when $default != null:
        return $default(_that.id, _that.name);
      case _:
        return null;
    }
  }
}

/// @nodoc
@JsonSerializable()
class _PlaylistRef implements PlaylistRef {
  const _PlaylistRef({required this.id, required this.name});
  factory _PlaylistRef.fromJson(Map<String, dynamic> json) =>
      _$PlaylistRefFromJson(json);

  @override
  final String id;
  @override
  final String name;

  /// Create a copy of PlaylistRef
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  _$PlaylistRefCopyWith<_PlaylistRef> get copyWith =>
      __$PlaylistRefCopyWithImpl<_PlaylistRef>(this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$PlaylistRefToJson(this);
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _PlaylistRef &&
            (identical(other.id, id) || other.id == id) &&
            (identical(other.name, name) || other.name == name));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode {
    return Object.hash(runtimeType, id, name);
  }

  @override
  String toString() {
    return 'PlaylistRef(id: $id, name: $name)';
  }
}

/// @nodoc
abstract mixin class _$PlaylistRefCopyWith<$Res>
    implements $PlaylistRefCopyWith<$Res> {
  factory _$PlaylistRefCopyWith(
    _PlaylistRef value,
    $Res Function(_PlaylistRef) _then,
  ) = __$PlaylistRefCopyWithImpl;
  @override
  @useResult
  $Res call({String id, String name});
}

/// @nodoc
class __$PlaylistRefCopyWithImpl<$Res> implements _$PlaylistRefCopyWith<$Res> {
  __$PlaylistRefCopyWithImpl(this._self, this._then);

  final _PlaylistRef _self;
  final $Res Function(_PlaylistRef) _then;

  /// Create a copy of PlaylistRef
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $Res call({Object? id = null, Object? name = null}) {
    return _then(
      _PlaylistRef(
        id: null == id
            ? _self.id
            : id // ignore: cast_nullable_to_non_nullable
                  as String,
        name: null == name
            ? _self.name
            : name // ignore: cast_nullable_to_non_nullable
                  as String,
      ),
    );
  }
}

/// @nodoc
mixin _$RecentlyPlayed {
  /// `song`, `album`, `artist`, `playlist` or `chart`.
  String get entityType;

  /// Seokey, or playlist UUID for `playlist`.
  String get entityId;
  int get playCount;
  DateTime get lastPlayedAt;
  Song? get song;
  Album? get album;
  Artist? get artist;
  PlaylistRef? get playlist;
  Chart? get chart;

  /// Create a copy of RecentlyPlayed
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $RecentlyPlayedCopyWith<RecentlyPlayed> get copyWith =>
      _$RecentlyPlayedCopyWithImpl<RecentlyPlayed>(
        this as RecentlyPlayed,
        _$identity,
      );

  /// Serializes this RecentlyPlayed to a JSON map.
  Map<String, dynamic> toJson();

  @override
  bool operator ==(Object other) {
    final _this = this as RecentlyPlayed;
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is RecentlyPlayed &&
            (identical(other.entityType, _this.entityType) ||
                other.entityType == _this.entityType) &&
            (identical(other.entityId, _this.entityId) ||
                other.entityId == _this.entityId) &&
            (identical(other.playCount, _this.playCount) ||
                other.playCount == _this.playCount) &&
            (identical(other.lastPlayedAt, _this.lastPlayedAt) ||
                other.lastPlayedAt == _this.lastPlayedAt) &&
            (identical(other.song, _this.song) || other.song == _this.song) &&
            (identical(other.album, _this.album) ||
                other.album == _this.album) &&
            (identical(other.artist, _this.artist) ||
                other.artist == _this.artist) &&
            (identical(other.playlist, _this.playlist) ||
                other.playlist == _this.playlist) &&
            (identical(other.chart, _this.chart) ||
                other.chart == _this.chart));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode {
    final _this = this as RecentlyPlayed;
    return Object.hash(
      runtimeType,
      _this.entityType,
      _this.entityId,
      _this.playCount,
      _this.lastPlayedAt,
      _this.song,
      _this.album,
      _this.artist,
      _this.playlist,
      _this.chart,
    );
  }

  @override
  String toString() {
    final _this = this as RecentlyPlayed;
    return 'RecentlyPlayed(entityType: ${_this.entityType}, entityId: ${_this.entityId}, playCount: ${_this.playCount}, lastPlayedAt: ${_this.lastPlayedAt}, song: ${_this.song}, album: ${_this.album}, artist: ${_this.artist}, playlist: ${_this.playlist}, chart: ${_this.chart})';
  }
}

/// @nodoc
abstract mixin class $RecentlyPlayedCopyWith<$Res> {
  factory $RecentlyPlayedCopyWith(
    RecentlyPlayed value,
    $Res Function(RecentlyPlayed) _then,
  ) = _$RecentlyPlayedCopyWithImpl;
  @useResult
  $Res call({
    String entityType,
    String entityId,
    int playCount,
    DateTime lastPlayedAt,
    Song? song,
    Album? album,
    Artist? artist,
    PlaylistRef? playlist,
    Chart? chart,
  });

  $SongCopyWith<$Res>? get song;
  $AlbumCopyWith<$Res>? get album;
  $ArtistCopyWith<$Res>? get artist;
  $PlaylistRefCopyWith<$Res>? get playlist;
  $ChartCopyWith<$Res>? get chart;
}

/// @nodoc
class _$RecentlyPlayedCopyWithImpl<$Res>
    implements $RecentlyPlayedCopyWith<$Res> {
  _$RecentlyPlayedCopyWithImpl(this._self, this._then);

  final RecentlyPlayed _self;
  final $Res Function(RecentlyPlayed) _then;

  /// Create a copy of RecentlyPlayed
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? entityType = null,
    Object? entityId = null,
    Object? playCount = null,
    Object? lastPlayedAt = null,
    Object? song = freezed,
    Object? album = freezed,
    Object? artist = freezed,
    Object? playlist = freezed,
    Object? chart = freezed,
  }) {
    return _then(
      RecentlyPlayed(
        entityType: null == entityType
            ? _self.entityType
            : entityType // ignore: cast_nullable_to_non_nullable
                  as String,
        entityId: null == entityId
            ? _self.entityId
            : entityId // ignore: cast_nullable_to_non_nullable
                  as String,
        playCount: null == playCount
            ? _self.playCount
            : playCount // ignore: cast_nullable_to_non_nullable
                  as int,
        lastPlayedAt: null == lastPlayedAt
            ? _self.lastPlayedAt
            : lastPlayedAt // ignore: cast_nullable_to_non_nullable
                  as DateTime,
        song: freezed == song
            ? _self.song
            : song // ignore: cast_nullable_to_non_nullable
                  as Song?,
        album: freezed == album
            ? _self.album
            : album // ignore: cast_nullable_to_non_nullable
                  as Album?,
        artist: freezed == artist
            ? _self.artist
            : artist // ignore: cast_nullable_to_non_nullable
                  as Artist?,
        playlist: freezed == playlist
            ? _self.playlist
            : playlist // ignore: cast_nullable_to_non_nullable
                  as PlaylistRef?,
        chart: freezed == chart
            ? _self.chart
            : chart // ignore: cast_nullable_to_non_nullable
                  as Chart?,
      ),
    );
  }

  /// Create a copy of RecentlyPlayed
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $SongCopyWith<$Res>? get song {
    if (_self.song == null) {
      return null;
    }

    return $SongCopyWith<$Res>(_self.song!, (value) {
      return _then(_self.copyWith(song: value));
    });
  }

  /// Create a copy of RecentlyPlayed
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $AlbumCopyWith<$Res>? get album {
    if (_self.album == null) {
      return null;
    }

    return $AlbumCopyWith<$Res>(_self.album!, (value) {
      return _then(_self.copyWith(album: value));
    });
  }

  /// Create a copy of RecentlyPlayed
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $ArtistCopyWith<$Res>? get artist {
    if (_self.artist == null) {
      return null;
    }

    return $ArtistCopyWith<$Res>(_self.artist!, (value) {
      return _then(_self.copyWith(artist: value));
    });
  }

  /// Create a copy of RecentlyPlayed
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $PlaylistRefCopyWith<$Res>? get playlist {
    if (_self.playlist == null) {
      return null;
    }

    return $PlaylistRefCopyWith<$Res>(_self.playlist!, (value) {
      return _then(_self.copyWith(playlist: value));
    });
  }

  /// Create a copy of RecentlyPlayed
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $ChartCopyWith<$Res>? get chart {
    if (_self.chart == null) {
      return null;
    }

    return $ChartCopyWith<$Res>(_self.chart!, (value) {
      return _then(_self.copyWith(chart: value));
    });
  }
}

/// Adds pattern-matching-related methods to [RecentlyPlayed].
extension RecentlyPlayedPatterns on RecentlyPlayed {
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

  @optionalTypeArgs
  TResult maybeMap<TResult extends Object?>(
    TResult Function(_RecentlyPlayed value)? $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _RecentlyPlayed() when $default != null:
        return $default(_that);
      case _:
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

  @optionalTypeArgs
  TResult map<TResult extends Object?>(
    TResult Function(_RecentlyPlayed value) $default,
  ) {
    final _that = this;
    switch (_that) {
      case _RecentlyPlayed():
        return $default(_that);
      case _:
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

  @optionalTypeArgs
  TResult? mapOrNull<TResult extends Object?>(
    TResult? Function(_RecentlyPlayed value)? $default,
  ) {
    final _that = this;
    switch (_that) {
      case _RecentlyPlayed() when $default != null:
        return $default(_that);
      case _:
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

  @optionalTypeArgs
  TResult maybeWhen<TResult extends Object?>(
    TResult Function(
      String entityType,
      String entityId,
      int playCount,
      DateTime lastPlayedAt,
      Song? song,
      Album? album,
      Artist? artist,
      PlaylistRef? playlist,
      Chart? chart,
    )?
    $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _RecentlyPlayed() when $default != null:
        return $default(
          _that.entityType,
          _that.entityId,
          _that.playCount,
          _that.lastPlayedAt,
          _that.song,
          _that.album,
          _that.artist,
          _that.playlist,
          _that.chart,
        );
      case _:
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

  @optionalTypeArgs
  TResult when<TResult extends Object?>(
    TResult Function(
      String entityType,
      String entityId,
      int playCount,
      DateTime lastPlayedAt,
      Song? song,
      Album? album,
      Artist? artist,
      PlaylistRef? playlist,
      Chart? chart,
    )
    $default,
  ) {
    final _that = this;
    switch (_that) {
      case _RecentlyPlayed():
        return $default(
          _that.entityType,
          _that.entityId,
          _that.playCount,
          _that.lastPlayedAt,
          _that.song,
          _that.album,
          _that.artist,
          _that.playlist,
          _that.chart,
        );
      case _:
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

  @optionalTypeArgs
  TResult? whenOrNull<TResult extends Object?>(
    TResult? Function(
      String entityType,
      String entityId,
      int playCount,
      DateTime lastPlayedAt,
      Song? song,
      Album? album,
      Artist? artist,
      PlaylistRef? playlist,
      Chart? chart,
    )?
    $default,
  ) {
    final _that = this;
    switch (_that) {
      case _RecentlyPlayed() when $default != null:
        return $default(
          _that.entityType,
          _that.entityId,
          _that.playCount,
          _that.lastPlayedAt,
          _that.song,
          _that.album,
          _that.artist,
          _that.playlist,
          _that.chart,
        );
      case _:
        return null;
    }
  }
}

/// @nodoc
@JsonSerializable()
class _RecentlyPlayed implements RecentlyPlayed {
  const _RecentlyPlayed({
    required this.entityType,
    required this.entityId,
    this.playCount = 0,
    required this.lastPlayedAt,
    this.song,
    this.album,
    this.artist,
    this.playlist,
    this.chart,
  });
  factory _RecentlyPlayed.fromJson(Map<String, dynamic> json) =>
      _$RecentlyPlayedFromJson(json);

  /// `song`, `album`, `artist`, `playlist` or `chart`.
  @override
  final String entityType;

  /// Seokey, or playlist UUID for `playlist`.
  @override
  final String entityId;
  @override
  @JsonKey()
  final int playCount;
  @override
  final DateTime lastPlayedAt;
  @override
  final Song? song;
  @override
  final Album? album;
  @override
  final Artist? artist;
  @override
  final PlaylistRef? playlist;
  @override
  final Chart? chart;

  /// Create a copy of RecentlyPlayed
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  _$RecentlyPlayedCopyWith<_RecentlyPlayed> get copyWith =>
      __$RecentlyPlayedCopyWithImpl<_RecentlyPlayed>(this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$RecentlyPlayedToJson(this);
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _RecentlyPlayed &&
            (identical(other.entityType, entityType) ||
                other.entityType == entityType) &&
            (identical(other.entityId, entityId) ||
                other.entityId == entityId) &&
            (identical(other.playCount, playCount) ||
                other.playCount == playCount) &&
            (identical(other.lastPlayedAt, lastPlayedAt) ||
                other.lastPlayedAt == lastPlayedAt) &&
            (identical(other.song, song) || other.song == song) &&
            (identical(other.album, album) || other.album == album) &&
            (identical(other.artist, artist) || other.artist == artist) &&
            (identical(other.playlist, playlist) ||
                other.playlist == playlist) &&
            (identical(other.chart, chart) || other.chart == chart));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode {
    return Object.hash(
      runtimeType,
      entityType,
      entityId,
      playCount,
      lastPlayedAt,
      song,
      album,
      artist,
      playlist,
      chart,
    );
  }

  @override
  String toString() {
    return 'RecentlyPlayed(entityType: $entityType, entityId: $entityId, playCount: $playCount, lastPlayedAt: $lastPlayedAt, song: $song, album: $album, artist: $artist, playlist: $playlist, chart: $chart)';
  }
}

/// @nodoc
abstract mixin class _$RecentlyPlayedCopyWith<$Res>
    implements $RecentlyPlayedCopyWith<$Res> {
  factory _$RecentlyPlayedCopyWith(
    _RecentlyPlayed value,
    $Res Function(_RecentlyPlayed) _then,
  ) = __$RecentlyPlayedCopyWithImpl;
  @override
  @useResult
  $Res call({
    String entityType,
    String entityId,
    int playCount,
    DateTime lastPlayedAt,
    Song? song,
    Album? album,
    Artist? artist,
    PlaylistRef? playlist,
    Chart? chart,
  });

  @override
  $SongCopyWith<$Res>? get song;
  @override
  $AlbumCopyWith<$Res>? get album;
  @override
  $ArtistCopyWith<$Res>? get artist;
  @override
  $PlaylistRefCopyWith<$Res>? get playlist;
  @override
  $ChartCopyWith<$Res>? get chart;
}

/// @nodoc
class __$RecentlyPlayedCopyWithImpl<$Res>
    implements _$RecentlyPlayedCopyWith<$Res> {
  __$RecentlyPlayedCopyWithImpl(this._self, this._then);

  final _RecentlyPlayed _self;
  final $Res Function(_RecentlyPlayed) _then;

  /// Create a copy of RecentlyPlayed
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $Res call({
    Object? entityType = null,
    Object? entityId = null,
    Object? playCount = null,
    Object? lastPlayedAt = null,
    Object? song = freezed,
    Object? album = freezed,
    Object? artist = freezed,
    Object? playlist = freezed,
    Object? chart = freezed,
  }) {
    return _then(
      _RecentlyPlayed(
        entityType: null == entityType
            ? _self.entityType
            : entityType // ignore: cast_nullable_to_non_nullable
                  as String,
        entityId: null == entityId
            ? _self.entityId
            : entityId // ignore: cast_nullable_to_non_nullable
                  as String,
        playCount: null == playCount
            ? _self.playCount
            : playCount // ignore: cast_nullable_to_non_nullable
                  as int,
        lastPlayedAt: null == lastPlayedAt
            ? _self.lastPlayedAt
            : lastPlayedAt // ignore: cast_nullable_to_non_nullable
                  as DateTime,
        song: freezed == song
            ? _self.song
            : song // ignore: cast_nullable_to_non_nullable
                  as Song?,
        album: freezed == album
            ? _self.album
            : album // ignore: cast_nullable_to_non_nullable
                  as Album?,
        artist: freezed == artist
            ? _self.artist
            : artist // ignore: cast_nullable_to_non_nullable
                  as Artist?,
        playlist: freezed == playlist
            ? _self.playlist
            : playlist // ignore: cast_nullable_to_non_nullable
                  as PlaylistRef?,
        chart: freezed == chart
            ? _self.chart
            : chart // ignore: cast_nullable_to_non_nullable
                  as Chart?,
      ),
    );
  }

  /// Create a copy of RecentlyPlayed
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $SongCopyWith<$Res>? get song {
    if (_self.song == null) {
      return null;
    }

    return $SongCopyWith<$Res>(_self.song!, (value) {
      return _then(_self.copyWith(song: value));
    });
  }

  /// Create a copy of RecentlyPlayed
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $AlbumCopyWith<$Res>? get album {
    if (_self.album == null) {
      return null;
    }

    return $AlbumCopyWith<$Res>(_self.album!, (value) {
      return _then(_self.copyWith(album: value));
    });
  }

  /// Create a copy of RecentlyPlayed
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $ArtistCopyWith<$Res>? get artist {
    if (_self.artist == null) {
      return null;
    }

    return $ArtistCopyWith<$Res>(_self.artist!, (value) {
      return _then(_self.copyWith(artist: value));
    });
  }

  /// Create a copy of RecentlyPlayed
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $PlaylistRefCopyWith<$Res>? get playlist {
    if (_self.playlist == null) {
      return null;
    }

    return $PlaylistRefCopyWith<$Res>(_self.playlist!, (value) {
      return _then(_self.copyWith(playlist: value));
    });
  }

  /// Create a copy of RecentlyPlayed
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $ChartCopyWith<$Res>? get chart {
    if (_self.chart == null) {
      return null;
    }

    return $ChartCopyWith<$Res>(_self.chart!, (value) {
      return _then(_self.copyWith(chart: value));
    });
  }
}

/// @nodoc
mixin _$FollowedArtist {
  String get artistSeokey;
  DateTime get followedAt;
  Artist? get artist;

  /// Create a copy of FollowedArtist
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $FollowedArtistCopyWith<FollowedArtist> get copyWith =>
      _$FollowedArtistCopyWithImpl<FollowedArtist>(
        this as FollowedArtist,
        _$identity,
      );

  /// Serializes this FollowedArtist to a JSON map.
  Map<String, dynamic> toJson();

  @override
  bool operator ==(Object other) {
    final _this = this as FollowedArtist;
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is FollowedArtist &&
            (identical(other.artistSeokey, _this.artistSeokey) ||
                other.artistSeokey == _this.artistSeokey) &&
            (identical(other.followedAt, _this.followedAt) ||
                other.followedAt == _this.followedAt) &&
            (identical(other.artist, _this.artist) ||
                other.artist == _this.artist));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode {
    final _this = this as FollowedArtist;
    return Object.hash(
      runtimeType,
      _this.artistSeokey,
      _this.followedAt,
      _this.artist,
    );
  }

  @override
  String toString() {
    final _this = this as FollowedArtist;
    return 'FollowedArtist(artistSeokey: ${_this.artistSeokey}, followedAt: ${_this.followedAt}, artist: ${_this.artist})';
  }
}

/// @nodoc
abstract mixin class $FollowedArtistCopyWith<$Res> {
  factory $FollowedArtistCopyWith(
    FollowedArtist value,
    $Res Function(FollowedArtist) _then,
  ) = _$FollowedArtistCopyWithImpl;
  @useResult
  $Res call({String artistSeokey, DateTime followedAt, Artist? artist});

  $ArtistCopyWith<$Res>? get artist;
}

/// @nodoc
class _$FollowedArtistCopyWithImpl<$Res>
    implements $FollowedArtistCopyWith<$Res> {
  _$FollowedArtistCopyWithImpl(this._self, this._then);

  final FollowedArtist _self;
  final $Res Function(FollowedArtist) _then;

  /// Create a copy of FollowedArtist
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? artistSeokey = null,
    Object? followedAt = null,
    Object? artist = freezed,
  }) {
    return _then(
      FollowedArtist(
        artistSeokey: null == artistSeokey
            ? _self.artistSeokey
            : artistSeokey // ignore: cast_nullable_to_non_nullable
                  as String,
        followedAt: null == followedAt
            ? _self.followedAt
            : followedAt // ignore: cast_nullable_to_non_nullable
                  as DateTime,
        artist: freezed == artist
            ? _self.artist
            : artist // ignore: cast_nullable_to_non_nullable
                  as Artist?,
      ),
    );
  }

  /// Create a copy of FollowedArtist
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $ArtistCopyWith<$Res>? get artist {
    if (_self.artist == null) {
      return null;
    }

    return $ArtistCopyWith<$Res>(_self.artist!, (value) {
      return _then(_self.copyWith(artist: value));
    });
  }
}

/// Adds pattern-matching-related methods to [FollowedArtist].
extension FollowedArtistPatterns on FollowedArtist {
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

  @optionalTypeArgs
  TResult maybeMap<TResult extends Object?>(
    TResult Function(_FollowedArtist value)? $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _FollowedArtist() when $default != null:
        return $default(_that);
      case _:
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

  @optionalTypeArgs
  TResult map<TResult extends Object?>(
    TResult Function(_FollowedArtist value) $default,
  ) {
    final _that = this;
    switch (_that) {
      case _FollowedArtist():
        return $default(_that);
      case _:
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

  @optionalTypeArgs
  TResult? mapOrNull<TResult extends Object?>(
    TResult? Function(_FollowedArtist value)? $default,
  ) {
    final _that = this;
    switch (_that) {
      case _FollowedArtist() when $default != null:
        return $default(_that);
      case _:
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

  @optionalTypeArgs
  TResult maybeWhen<TResult extends Object?>(
    TResult Function(String artistSeokey, DateTime followedAt, Artist? artist)?
    $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _FollowedArtist() when $default != null:
        return $default(_that.artistSeokey, _that.followedAt, _that.artist);
      case _:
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

  @optionalTypeArgs
  TResult when<TResult extends Object?>(
    TResult Function(String artistSeokey, DateTime followedAt, Artist? artist)
    $default,
  ) {
    final _that = this;
    switch (_that) {
      case _FollowedArtist():
        return $default(_that.artistSeokey, _that.followedAt, _that.artist);
      case _:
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

  @optionalTypeArgs
  TResult? whenOrNull<TResult extends Object?>(
    TResult? Function(String artistSeokey, DateTime followedAt, Artist? artist)?
    $default,
  ) {
    final _that = this;
    switch (_that) {
      case _FollowedArtist() when $default != null:
        return $default(_that.artistSeokey, _that.followedAt, _that.artist);
      case _:
        return null;
    }
  }
}

/// @nodoc
@JsonSerializable()
class _FollowedArtist implements FollowedArtist {
  const _FollowedArtist({
    required this.artistSeokey,
    required this.followedAt,
    this.artist,
  });
  factory _FollowedArtist.fromJson(Map<String, dynamic> json) =>
      _$FollowedArtistFromJson(json);

  @override
  final String artistSeokey;
  @override
  final DateTime followedAt;
  @override
  final Artist? artist;

  /// Create a copy of FollowedArtist
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  _$FollowedArtistCopyWith<_FollowedArtist> get copyWith =>
      __$FollowedArtistCopyWithImpl<_FollowedArtist>(this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$FollowedArtistToJson(this);
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _FollowedArtist &&
            (identical(other.artistSeokey, artistSeokey) ||
                other.artistSeokey == artistSeokey) &&
            (identical(other.followedAt, followedAt) ||
                other.followedAt == followedAt) &&
            (identical(other.artist, artist) || other.artist == artist));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode {
    return Object.hash(runtimeType, artistSeokey, followedAt, artist);
  }

  @override
  String toString() {
    return 'FollowedArtist(artistSeokey: $artistSeokey, followedAt: $followedAt, artist: $artist)';
  }
}

/// @nodoc
abstract mixin class _$FollowedArtistCopyWith<$Res>
    implements $FollowedArtistCopyWith<$Res> {
  factory _$FollowedArtistCopyWith(
    _FollowedArtist value,
    $Res Function(_FollowedArtist) _then,
  ) = __$FollowedArtistCopyWithImpl;
  @override
  @useResult
  $Res call({String artistSeokey, DateTime followedAt, Artist? artist});

  @override
  $ArtistCopyWith<$Res>? get artist;
}

/// @nodoc
class __$FollowedArtistCopyWithImpl<$Res>
    implements _$FollowedArtistCopyWith<$Res> {
  __$FollowedArtistCopyWithImpl(this._self, this._then);

  final _FollowedArtist _self;
  final $Res Function(_FollowedArtist) _then;

  /// Create a copy of FollowedArtist
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $Res call({
    Object? artistSeokey = null,
    Object? followedAt = null,
    Object? artist = freezed,
  }) {
    return _then(
      _FollowedArtist(
        artistSeokey: null == artistSeokey
            ? _self.artistSeokey
            : artistSeokey // ignore: cast_nullable_to_non_nullable
                  as String,
        followedAt: null == followedAt
            ? _self.followedAt
            : followedAt // ignore: cast_nullable_to_non_nullable
                  as DateTime,
        artist: freezed == artist
            ? _self.artist
            : artist // ignore: cast_nullable_to_non_nullable
                  as Artist?,
      ),
    );
  }

  /// Create a copy of FollowedArtist
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $ArtistCopyWith<$Res>? get artist {
    if (_self.artist == null) {
      return null;
    }

    return $ArtistCopyWith<$Res>(_self.artist!, (value) {
      return _then(_self.copyWith(artist: value));
    });
  }
}

/// @nodoc
mixin _$PlaylistOwner {
  String get id;
  String get username;

  /// Create a copy of PlaylistOwner
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $PlaylistOwnerCopyWith<PlaylistOwner> get copyWith =>
      _$PlaylistOwnerCopyWithImpl<PlaylistOwner>(
        this as PlaylistOwner,
        _$identity,
      );

  /// Serializes this PlaylistOwner to a JSON map.
  Map<String, dynamic> toJson();

  @override
  bool operator ==(Object other) {
    final _this = this as PlaylistOwner;
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is PlaylistOwner &&
            (identical(other.id, _this.id) || other.id == _this.id) &&
            (identical(other.username, _this.username) ||
                other.username == _this.username));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode {
    final _this = this as PlaylistOwner;
    return Object.hash(runtimeType, _this.id, _this.username);
  }

  @override
  String toString() {
    final _this = this as PlaylistOwner;
    return 'PlaylistOwner(id: ${_this.id}, username: ${_this.username})';
  }
}

/// @nodoc
abstract mixin class $PlaylistOwnerCopyWith<$Res> {
  factory $PlaylistOwnerCopyWith(
    PlaylistOwner value,
    $Res Function(PlaylistOwner) _then,
  ) = _$PlaylistOwnerCopyWithImpl;
  @useResult
  $Res call({String id, String username});
}

/// @nodoc
class _$PlaylistOwnerCopyWithImpl<$Res>
    implements $PlaylistOwnerCopyWith<$Res> {
  _$PlaylistOwnerCopyWithImpl(this._self, this._then);

  final PlaylistOwner _self;
  final $Res Function(PlaylistOwner) _then;

  /// Create a copy of PlaylistOwner
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({Object? id = null, Object? username = null}) {
    return _then(
      PlaylistOwner(
        id: null == id
            ? _self.id
            : id // ignore: cast_nullable_to_non_nullable
                  as String,
        username: null == username
            ? _self.username
            : username // ignore: cast_nullable_to_non_nullable
                  as String,
      ),
    );
  }
}

/// Adds pattern-matching-related methods to [PlaylistOwner].
extension PlaylistOwnerPatterns on PlaylistOwner {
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

  @optionalTypeArgs
  TResult maybeMap<TResult extends Object?>(
    TResult Function(_PlaylistOwner value)? $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _PlaylistOwner() when $default != null:
        return $default(_that);
      case _:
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

  @optionalTypeArgs
  TResult map<TResult extends Object?>(
    TResult Function(_PlaylistOwner value) $default,
  ) {
    final _that = this;
    switch (_that) {
      case _PlaylistOwner():
        return $default(_that);
      case _:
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

  @optionalTypeArgs
  TResult? mapOrNull<TResult extends Object?>(
    TResult? Function(_PlaylistOwner value)? $default,
  ) {
    final _that = this;
    switch (_that) {
      case _PlaylistOwner() when $default != null:
        return $default(_that);
      case _:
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

  @optionalTypeArgs
  TResult maybeWhen<TResult extends Object?>(
    TResult Function(String id, String username)? $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _PlaylistOwner() when $default != null:
        return $default(_that.id, _that.username);
      case _:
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

  @optionalTypeArgs
  TResult when<TResult extends Object?>(
    TResult Function(String id, String username) $default,
  ) {
    final _that = this;
    switch (_that) {
      case _PlaylistOwner():
        return $default(_that.id, _that.username);
      case _:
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

  @optionalTypeArgs
  TResult? whenOrNull<TResult extends Object?>(
    TResult? Function(String id, String username)? $default,
  ) {
    final _that = this;
    switch (_that) {
      case _PlaylistOwner() when $default != null:
        return $default(_that.id, _that.username);
      case _:
        return null;
    }
  }
}

/// @nodoc
@JsonSerializable()
class _PlaylistOwner implements PlaylistOwner {
  const _PlaylistOwner({required this.id, required this.username});
  factory _PlaylistOwner.fromJson(Map<String, dynamic> json) =>
      _$PlaylistOwnerFromJson(json);

  @override
  final String id;
  @override
  final String username;

  /// Create a copy of PlaylistOwner
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  _$PlaylistOwnerCopyWith<_PlaylistOwner> get copyWith =>
      __$PlaylistOwnerCopyWithImpl<_PlaylistOwner>(this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$PlaylistOwnerToJson(this);
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _PlaylistOwner &&
            (identical(other.id, id) || other.id == id) &&
            (identical(other.username, username) ||
                other.username == username));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode {
    return Object.hash(runtimeType, id, username);
  }

  @override
  String toString() {
    return 'PlaylistOwner(id: $id, username: $username)';
  }
}

/// @nodoc
abstract mixin class _$PlaylistOwnerCopyWith<$Res>
    implements $PlaylistOwnerCopyWith<$Res> {
  factory _$PlaylistOwnerCopyWith(
    _PlaylistOwner value,
    $Res Function(_PlaylistOwner) _then,
  ) = __$PlaylistOwnerCopyWithImpl;
  @override
  @useResult
  $Res call({String id, String username});
}

/// @nodoc
class __$PlaylistOwnerCopyWithImpl<$Res>
    implements _$PlaylistOwnerCopyWith<$Res> {
  __$PlaylistOwnerCopyWithImpl(this._self, this._then);

  final _PlaylistOwner _self;
  final $Res Function(_PlaylistOwner) _then;

  /// Create a copy of PlaylistOwner
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $Res call({Object? id = null, Object? username = null}) {
    return _then(
      _PlaylistOwner(
        id: null == id
            ? _self.id
            : id // ignore: cast_nullable_to_non_nullable
                  as String,
        username: null == username
            ? _self.username
            : username // ignore: cast_nullable_to_non_nullable
                  as String,
      ),
    );
  }
}

/// @nodoc
mixin _$Playlist {
  String get id;
  String get name;
  String? get description;
  String? get coverImage;
  bool get isPublic;
  int get trackCount;
  PlaylistOwner get owner;
  bool get isOwner;
  DateTime get createdAt;
  DateTime get updatedAt;

  /// Create a copy of Playlist
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $PlaylistCopyWith<Playlist> get copyWith =>
      _$PlaylistCopyWithImpl<Playlist>(this as Playlist, _$identity);

  /// Serializes this Playlist to a JSON map.
  Map<String, dynamic> toJson();

  @override
  bool operator ==(Object other) {
    final _this = this as Playlist;
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is Playlist &&
            (identical(other.id, _this.id) || other.id == _this.id) &&
            (identical(other.name, _this.name) || other.name == _this.name) &&
            (identical(other.description, _this.description) ||
                other.description == _this.description) &&
            (identical(other.coverImage, _this.coverImage) ||
                other.coverImage == _this.coverImage) &&
            (identical(other.isPublic, _this.isPublic) ||
                other.isPublic == _this.isPublic) &&
            (identical(other.trackCount, _this.trackCount) ||
                other.trackCount == _this.trackCount) &&
            (identical(other.owner, _this.owner) ||
                other.owner == _this.owner) &&
            (identical(other.isOwner, _this.isOwner) ||
                other.isOwner == _this.isOwner) &&
            (identical(other.createdAt, _this.createdAt) ||
                other.createdAt == _this.createdAt) &&
            (identical(other.updatedAt, _this.updatedAt) ||
                other.updatedAt == _this.updatedAt));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode {
    final _this = this as Playlist;
    return Object.hash(
      runtimeType,
      _this.id,
      _this.name,
      _this.description,
      _this.coverImage,
      _this.isPublic,
      _this.trackCount,
      _this.owner,
      _this.isOwner,
      _this.createdAt,
      _this.updatedAt,
    );
  }

  @override
  String toString() {
    final _this = this as Playlist;
    return 'Playlist(id: ${_this.id}, name: ${_this.name}, description: ${_this.description}, coverImage: ${_this.coverImage}, isPublic: ${_this.isPublic}, trackCount: ${_this.trackCount}, owner: ${_this.owner}, isOwner: ${_this.isOwner}, createdAt: ${_this.createdAt}, updatedAt: ${_this.updatedAt})';
  }
}

/// @nodoc
abstract mixin class $PlaylistCopyWith<$Res> {
  factory $PlaylistCopyWith(Playlist value, $Res Function(Playlist) _then) =
      _$PlaylistCopyWithImpl;
  @useResult
  $Res call({
    String id,
    String name,
    String? description,
    String? coverImage,
    bool isPublic,
    int trackCount,
    PlaylistOwner owner,
    bool isOwner,
    DateTime createdAt,
    DateTime updatedAt,
  });

  $PlaylistOwnerCopyWith<$Res> get owner;
}

/// @nodoc
class _$PlaylistCopyWithImpl<$Res> implements $PlaylistCopyWith<$Res> {
  _$PlaylistCopyWithImpl(this._self, this._then);

  final Playlist _self;
  final $Res Function(Playlist) _then;

  /// Create a copy of Playlist
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? name = null,
    Object? description = freezed,
    Object? coverImage = freezed,
    Object? isPublic = null,
    Object? trackCount = null,
    Object? owner = null,
    Object? isOwner = null,
    Object? createdAt = null,
    Object? updatedAt = null,
  }) {
    return _then(
      Playlist(
        id: null == id
            ? _self.id
            : id // ignore: cast_nullable_to_non_nullable
                  as String,
        name: null == name
            ? _self.name
            : name // ignore: cast_nullable_to_non_nullable
                  as String,
        description: freezed == description
            ? _self.description
            : description // ignore: cast_nullable_to_non_nullable
                  as String?,
        coverImage: freezed == coverImage
            ? _self.coverImage
            : coverImage // ignore: cast_nullable_to_non_nullable
                  as String?,
        isPublic: null == isPublic
            ? _self.isPublic
            : isPublic // ignore: cast_nullable_to_non_nullable
                  as bool,
        trackCount: null == trackCount
            ? _self.trackCount
            : trackCount // ignore: cast_nullable_to_non_nullable
                  as int,
        owner: null == owner
            ? _self.owner
            : owner // ignore: cast_nullable_to_non_nullable
                  as PlaylistOwner,
        isOwner: null == isOwner
            ? _self.isOwner
            : isOwner // ignore: cast_nullable_to_non_nullable
                  as bool,
        createdAt: null == createdAt
            ? _self.createdAt
            : createdAt // ignore: cast_nullable_to_non_nullable
                  as DateTime,
        updatedAt: null == updatedAt
            ? _self.updatedAt
            : updatedAt // ignore: cast_nullable_to_non_nullable
                  as DateTime,
      ),
    );
  }

  /// Create a copy of Playlist
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $PlaylistOwnerCopyWith<$Res> get owner {
    return $PlaylistOwnerCopyWith<$Res>(_self.owner, (value) {
      return _then(_self.copyWith(owner: value));
    });
  }
}

/// Adds pattern-matching-related methods to [Playlist].
extension PlaylistPatterns on Playlist {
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

  @optionalTypeArgs
  TResult maybeMap<TResult extends Object?>(
    TResult Function(_Playlist value)? $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _Playlist() when $default != null:
        return $default(_that);
      case _:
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

  @optionalTypeArgs
  TResult map<TResult extends Object?>(
    TResult Function(_Playlist value) $default,
  ) {
    final _that = this;
    switch (_that) {
      case _Playlist():
        return $default(_that);
      case _:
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

  @optionalTypeArgs
  TResult? mapOrNull<TResult extends Object?>(
    TResult? Function(_Playlist value)? $default,
  ) {
    final _that = this;
    switch (_that) {
      case _Playlist() when $default != null:
        return $default(_that);
      case _:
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

  @optionalTypeArgs
  TResult maybeWhen<TResult extends Object?>(
    TResult Function(
      String id,
      String name,
      String? description,
      String? coverImage,
      bool isPublic,
      int trackCount,
      PlaylistOwner owner,
      bool isOwner,
      DateTime createdAt,
      DateTime updatedAt,
    )?
    $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _Playlist() when $default != null:
        return $default(
          _that.id,
          _that.name,
          _that.description,
          _that.coverImage,
          _that.isPublic,
          _that.trackCount,
          _that.owner,
          _that.isOwner,
          _that.createdAt,
          _that.updatedAt,
        );
      case _:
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

  @optionalTypeArgs
  TResult when<TResult extends Object?>(
    TResult Function(
      String id,
      String name,
      String? description,
      String? coverImage,
      bool isPublic,
      int trackCount,
      PlaylistOwner owner,
      bool isOwner,
      DateTime createdAt,
      DateTime updatedAt,
    )
    $default,
  ) {
    final _that = this;
    switch (_that) {
      case _Playlist():
        return $default(
          _that.id,
          _that.name,
          _that.description,
          _that.coverImage,
          _that.isPublic,
          _that.trackCount,
          _that.owner,
          _that.isOwner,
          _that.createdAt,
          _that.updatedAt,
        );
      case _:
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

  @optionalTypeArgs
  TResult? whenOrNull<TResult extends Object?>(
    TResult? Function(
      String id,
      String name,
      String? description,
      String? coverImage,
      bool isPublic,
      int trackCount,
      PlaylistOwner owner,
      bool isOwner,
      DateTime createdAt,
      DateTime updatedAt,
    )?
    $default,
  ) {
    final _that = this;
    switch (_that) {
      case _Playlist() when $default != null:
        return $default(
          _that.id,
          _that.name,
          _that.description,
          _that.coverImage,
          _that.isPublic,
          _that.trackCount,
          _that.owner,
          _that.isOwner,
          _that.createdAt,
          _that.updatedAt,
        );
      case _:
        return null;
    }
  }
}

/// @nodoc
@JsonSerializable()
class _Playlist implements Playlist {
  const _Playlist({
    required this.id,
    required this.name,
    this.description,
    this.coverImage,
    this.isPublic = false,
    this.trackCount = 0,
    required this.owner,
    this.isOwner = false,
    required this.createdAt,
    required this.updatedAt,
  });
  factory _Playlist.fromJson(Map<String, dynamic> json) =>
      _$PlaylistFromJson(json);

  @override
  final String id;
  @override
  final String name;
  @override
  final String? description;
  @override
  final String? coverImage;
  @override
  @JsonKey()
  final bool isPublic;
  @override
  @JsonKey()
  final int trackCount;
  @override
  final PlaylistOwner owner;
  @override
  @JsonKey()
  final bool isOwner;
  @override
  final DateTime createdAt;
  @override
  final DateTime updatedAt;

  /// Create a copy of Playlist
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  _$PlaylistCopyWith<_Playlist> get copyWith =>
      __$PlaylistCopyWithImpl<_Playlist>(this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$PlaylistToJson(this);
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _Playlist &&
            (identical(other.id, id) || other.id == id) &&
            (identical(other.name, name) || other.name == name) &&
            (identical(other.description, description) ||
                other.description == description) &&
            (identical(other.coverImage, coverImage) ||
                other.coverImage == coverImage) &&
            (identical(other.isPublic, isPublic) ||
                other.isPublic == isPublic) &&
            (identical(other.trackCount, trackCount) ||
                other.trackCount == trackCount) &&
            (identical(other.owner, owner) || other.owner == owner) &&
            (identical(other.isOwner, isOwner) || other.isOwner == isOwner) &&
            (identical(other.createdAt, createdAt) ||
                other.createdAt == createdAt) &&
            (identical(other.updatedAt, updatedAt) ||
                other.updatedAt == updatedAt));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode {
    return Object.hash(
      runtimeType,
      id,
      name,
      description,
      coverImage,
      isPublic,
      trackCount,
      owner,
      isOwner,
      createdAt,
      updatedAt,
    );
  }

  @override
  String toString() {
    return 'Playlist(id: $id, name: $name, description: $description, coverImage: $coverImage, isPublic: $isPublic, trackCount: $trackCount, owner: $owner, isOwner: $isOwner, createdAt: $createdAt, updatedAt: $updatedAt)';
  }
}

/// @nodoc
abstract mixin class _$PlaylistCopyWith<$Res>
    implements $PlaylistCopyWith<$Res> {
  factory _$PlaylistCopyWith(_Playlist value, $Res Function(_Playlist) _then) =
      __$PlaylistCopyWithImpl;
  @override
  @useResult
  $Res call({
    String id,
    String name,
    String? description,
    String? coverImage,
    bool isPublic,
    int trackCount,
    PlaylistOwner owner,
    bool isOwner,
    DateTime createdAt,
    DateTime updatedAt,
  });

  @override
  $PlaylistOwnerCopyWith<$Res> get owner;
}

/// @nodoc
class __$PlaylistCopyWithImpl<$Res> implements _$PlaylistCopyWith<$Res> {
  __$PlaylistCopyWithImpl(this._self, this._then);

  final _Playlist _self;
  final $Res Function(_Playlist) _then;

  /// Create a copy of Playlist
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $Res call({
    Object? id = null,
    Object? name = null,
    Object? description = freezed,
    Object? coverImage = freezed,
    Object? isPublic = null,
    Object? trackCount = null,
    Object? owner = null,
    Object? isOwner = null,
    Object? createdAt = null,
    Object? updatedAt = null,
  }) {
    return _then(
      _Playlist(
        id: null == id
            ? _self.id
            : id // ignore: cast_nullable_to_non_nullable
                  as String,
        name: null == name
            ? _self.name
            : name // ignore: cast_nullable_to_non_nullable
                  as String,
        description: freezed == description
            ? _self.description
            : description // ignore: cast_nullable_to_non_nullable
                  as String?,
        coverImage: freezed == coverImage
            ? _self.coverImage
            : coverImage // ignore: cast_nullable_to_non_nullable
                  as String?,
        isPublic: null == isPublic
            ? _self.isPublic
            : isPublic // ignore: cast_nullable_to_non_nullable
                  as bool,
        trackCount: null == trackCount
            ? _self.trackCount
            : trackCount // ignore: cast_nullable_to_non_nullable
                  as int,
        owner: null == owner
            ? _self.owner
            : owner // ignore: cast_nullable_to_non_nullable
                  as PlaylistOwner,
        isOwner: null == isOwner
            ? _self.isOwner
            : isOwner // ignore: cast_nullable_to_non_nullable
                  as bool,
        createdAt: null == createdAt
            ? _self.createdAt
            : createdAt // ignore: cast_nullable_to_non_nullable
                  as DateTime,
        updatedAt: null == updatedAt
            ? _self.updatedAt
            : updatedAt // ignore: cast_nullable_to_non_nullable
                  as DateTime,
      ),
    );
  }

  /// Create a copy of Playlist
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $PlaylistOwnerCopyWith<$Res> get owner {
    return $PlaylistOwnerCopyWith<$Res>(_self.owner, (value) {
      return _then(_self.copyWith(owner: value));
    });
  }
}

/// @nodoc
mixin _$PlaylistTrack {
  int get position;
  String get songSeokey;
  DateTime get addedAt;

  /// `null` when the provider no longer returns this song.
  Song? get song;

  /// Create a copy of PlaylistTrack
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $PlaylistTrackCopyWith<PlaylistTrack> get copyWith =>
      _$PlaylistTrackCopyWithImpl<PlaylistTrack>(
        this as PlaylistTrack,
        _$identity,
      );

  /// Serializes this PlaylistTrack to a JSON map.
  Map<String, dynamic> toJson();

  @override
  bool operator ==(Object other) {
    final _this = this as PlaylistTrack;
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is PlaylistTrack &&
            (identical(other.position, _this.position) ||
                other.position == _this.position) &&
            (identical(other.songSeokey, _this.songSeokey) ||
                other.songSeokey == _this.songSeokey) &&
            (identical(other.addedAt, _this.addedAt) ||
                other.addedAt == _this.addedAt) &&
            (identical(other.song, _this.song) || other.song == _this.song));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode {
    final _this = this as PlaylistTrack;
    return Object.hash(
      runtimeType,
      _this.position,
      _this.songSeokey,
      _this.addedAt,
      _this.song,
    );
  }

  @override
  String toString() {
    final _this = this as PlaylistTrack;
    return 'PlaylistTrack(position: ${_this.position}, songSeokey: ${_this.songSeokey}, addedAt: ${_this.addedAt}, song: ${_this.song})';
  }
}

/// @nodoc
abstract mixin class $PlaylistTrackCopyWith<$Res> {
  factory $PlaylistTrackCopyWith(
    PlaylistTrack value,
    $Res Function(PlaylistTrack) _then,
  ) = _$PlaylistTrackCopyWithImpl;
  @useResult
  $Res call({int position, String songSeokey, DateTime addedAt, Song? song});

  $SongCopyWith<$Res>? get song;
}

/// @nodoc
class _$PlaylistTrackCopyWithImpl<$Res>
    implements $PlaylistTrackCopyWith<$Res> {
  _$PlaylistTrackCopyWithImpl(this._self, this._then);

  final PlaylistTrack _self;
  final $Res Function(PlaylistTrack) _then;

  /// Create a copy of PlaylistTrack
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? position = null,
    Object? songSeokey = null,
    Object? addedAt = null,
    Object? song = freezed,
  }) {
    return _then(
      PlaylistTrack(
        position: null == position
            ? _self.position
            : position // ignore: cast_nullable_to_non_nullable
                  as int,
        songSeokey: null == songSeokey
            ? _self.songSeokey
            : songSeokey // ignore: cast_nullable_to_non_nullable
                  as String,
        addedAt: null == addedAt
            ? _self.addedAt
            : addedAt // ignore: cast_nullable_to_non_nullable
                  as DateTime,
        song: freezed == song
            ? _self.song
            : song // ignore: cast_nullable_to_non_nullable
                  as Song?,
      ),
    );
  }

  /// Create a copy of PlaylistTrack
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $SongCopyWith<$Res>? get song {
    if (_self.song == null) {
      return null;
    }

    return $SongCopyWith<$Res>(_self.song!, (value) {
      return _then(_self.copyWith(song: value));
    });
  }
}

/// Adds pattern-matching-related methods to [PlaylistTrack].
extension PlaylistTrackPatterns on PlaylistTrack {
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

  @optionalTypeArgs
  TResult maybeMap<TResult extends Object?>(
    TResult Function(_PlaylistTrack value)? $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _PlaylistTrack() when $default != null:
        return $default(_that);
      case _:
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

  @optionalTypeArgs
  TResult map<TResult extends Object?>(
    TResult Function(_PlaylistTrack value) $default,
  ) {
    final _that = this;
    switch (_that) {
      case _PlaylistTrack():
        return $default(_that);
      case _:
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

  @optionalTypeArgs
  TResult? mapOrNull<TResult extends Object?>(
    TResult? Function(_PlaylistTrack value)? $default,
  ) {
    final _that = this;
    switch (_that) {
      case _PlaylistTrack() when $default != null:
        return $default(_that);
      case _:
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

  @optionalTypeArgs
  TResult maybeWhen<TResult extends Object?>(
    TResult Function(
      int position,
      String songSeokey,
      DateTime addedAt,
      Song? song,
    )?
    $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _PlaylistTrack() when $default != null:
        return $default(
          _that.position,
          _that.songSeokey,
          _that.addedAt,
          _that.song,
        );
      case _:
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

  @optionalTypeArgs
  TResult when<TResult extends Object?>(
    TResult Function(
      int position,
      String songSeokey,
      DateTime addedAt,
      Song? song,
    )
    $default,
  ) {
    final _that = this;
    switch (_that) {
      case _PlaylistTrack():
        return $default(
          _that.position,
          _that.songSeokey,
          _that.addedAt,
          _that.song,
        );
      case _:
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

  @optionalTypeArgs
  TResult? whenOrNull<TResult extends Object?>(
    TResult? Function(
      int position,
      String songSeokey,
      DateTime addedAt,
      Song? song,
    )?
    $default,
  ) {
    final _that = this;
    switch (_that) {
      case _PlaylistTrack() when $default != null:
        return $default(
          _that.position,
          _that.songSeokey,
          _that.addedAt,
          _that.song,
        );
      case _:
        return null;
    }
  }
}

/// @nodoc
@JsonSerializable()
class _PlaylistTrack implements PlaylistTrack {
  const _PlaylistTrack({
    required this.position,
    required this.songSeokey,
    required this.addedAt,
    this.song,
  });
  factory _PlaylistTrack.fromJson(Map<String, dynamic> json) =>
      _$PlaylistTrackFromJson(json);

  @override
  final int position;
  @override
  final String songSeokey;
  @override
  final DateTime addedAt;

  /// `null` when the provider no longer returns this song.
  @override
  final Song? song;

  /// Create a copy of PlaylistTrack
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  _$PlaylistTrackCopyWith<_PlaylistTrack> get copyWith =>
      __$PlaylistTrackCopyWithImpl<_PlaylistTrack>(this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$PlaylistTrackToJson(this);
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _PlaylistTrack &&
            (identical(other.position, position) ||
                other.position == position) &&
            (identical(other.songSeokey, songSeokey) ||
                other.songSeokey == songSeokey) &&
            (identical(other.addedAt, addedAt) || other.addedAt == addedAt) &&
            (identical(other.song, song) || other.song == song));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode {
    return Object.hash(runtimeType, position, songSeokey, addedAt, song);
  }

  @override
  String toString() {
    return 'PlaylistTrack(position: $position, songSeokey: $songSeokey, addedAt: $addedAt, song: $song)';
  }
}

/// @nodoc
abstract mixin class _$PlaylistTrackCopyWith<$Res>
    implements $PlaylistTrackCopyWith<$Res> {
  factory _$PlaylistTrackCopyWith(
    _PlaylistTrack value,
    $Res Function(_PlaylistTrack) _then,
  ) = __$PlaylistTrackCopyWithImpl;
  @override
  @useResult
  $Res call({int position, String songSeokey, DateTime addedAt, Song? song});

  @override
  $SongCopyWith<$Res>? get song;
}

/// @nodoc
class __$PlaylistTrackCopyWithImpl<$Res>
    implements _$PlaylistTrackCopyWith<$Res> {
  __$PlaylistTrackCopyWithImpl(this._self, this._then);

  final _PlaylistTrack _self;
  final $Res Function(_PlaylistTrack) _then;

  /// Create a copy of PlaylistTrack
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $Res call({
    Object? position = null,
    Object? songSeokey = null,
    Object? addedAt = null,
    Object? song = freezed,
  }) {
    return _then(
      _PlaylistTrack(
        position: null == position
            ? _self.position
            : position // ignore: cast_nullable_to_non_nullable
                  as int,
        songSeokey: null == songSeokey
            ? _self.songSeokey
            : songSeokey // ignore: cast_nullable_to_non_nullable
                  as String,
        addedAt: null == addedAt
            ? _self.addedAt
            : addedAt // ignore: cast_nullable_to_non_nullable
                  as DateTime,
        song: freezed == song
            ? _self.song
            : song // ignore: cast_nullable_to_non_nullable
                  as Song?,
      ),
    );
  }

  /// Create a copy of PlaylistTrack
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $SongCopyWith<$Res>? get song {
    if (_self.song == null) {
      return null;
    }

    return $SongCopyWith<$Res>(_self.song!, (value) {
      return _then(_self.copyWith(song: value));
    });
  }
}

/// @nodoc
mixin _$PlaylistDetail {
  String get id;
  String get name;
  String? get description;
  String? get coverImage;
  bool get isPublic;
  int get trackCount;
  PlaylistOwner get owner;
  bool get isOwner;
  DateTime get createdAt;
  DateTime get updatedAt;
  Artwork get artwork;
  List<PlaylistTrack> get tracks;

  /// Create a copy of PlaylistDetail
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $PlaylistDetailCopyWith<PlaylistDetail> get copyWith =>
      _$PlaylistDetailCopyWithImpl<PlaylistDetail>(
        this as PlaylistDetail,
        _$identity,
      );

  /// Serializes this PlaylistDetail to a JSON map.
  Map<String, dynamic> toJson();

  @override
  bool operator ==(Object other) {
    final _this = this as PlaylistDetail;
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is PlaylistDetail &&
            (identical(other.id, _this.id) || other.id == _this.id) &&
            (identical(other.name, _this.name) || other.name == _this.name) &&
            (identical(other.description, _this.description) ||
                other.description == _this.description) &&
            (identical(other.coverImage, _this.coverImage) ||
                other.coverImage == _this.coverImage) &&
            (identical(other.isPublic, _this.isPublic) ||
                other.isPublic == _this.isPublic) &&
            (identical(other.trackCount, _this.trackCount) ||
                other.trackCount == _this.trackCount) &&
            (identical(other.owner, _this.owner) ||
                other.owner == _this.owner) &&
            (identical(other.isOwner, _this.isOwner) ||
                other.isOwner == _this.isOwner) &&
            (identical(other.createdAt, _this.createdAt) ||
                other.createdAt == _this.createdAt) &&
            (identical(other.updatedAt, _this.updatedAt) ||
                other.updatedAt == _this.updatedAt) &&
            (identical(other.artwork, _this.artwork) ||
                other.artwork == _this.artwork) &&
            const DeepCollectionEquality().equals(other.tracks, _this.tracks));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode {
    final _this = this as PlaylistDetail;
    return Object.hash(
      runtimeType,
      _this.id,
      _this.name,
      _this.description,
      _this.coverImage,
      _this.isPublic,
      _this.trackCount,
      _this.owner,
      _this.isOwner,
      _this.createdAt,
      _this.updatedAt,
      _this.artwork,
      const DeepCollectionEquality().hash(_this.tracks),
    );
  }

  @override
  String toString() {
    final _this = this as PlaylistDetail;
    return 'PlaylistDetail(id: ${_this.id}, name: ${_this.name}, description: ${_this.description}, coverImage: ${_this.coverImage}, isPublic: ${_this.isPublic}, trackCount: ${_this.trackCount}, owner: ${_this.owner}, isOwner: ${_this.isOwner}, createdAt: ${_this.createdAt}, updatedAt: ${_this.updatedAt}, artwork: ${_this.artwork}, tracks: ${_this.tracks})';
  }
}

/// @nodoc
abstract mixin class $PlaylistDetailCopyWith<$Res> {
  factory $PlaylistDetailCopyWith(
    PlaylistDetail value,
    $Res Function(PlaylistDetail) _then,
  ) = _$PlaylistDetailCopyWithImpl;
  @useResult
  $Res call({
    String id,
    String name,
    String? description,
    String? coverImage,
    bool isPublic,
    int trackCount,
    PlaylistOwner owner,
    bool isOwner,
    DateTime createdAt,
    DateTime updatedAt,
    Artwork artwork,
    List<PlaylistTrack> tracks,
  });

  $PlaylistOwnerCopyWith<$Res> get owner;
  $ArtworkCopyWith<$Res> get artwork;
}

/// @nodoc
class _$PlaylistDetailCopyWithImpl<$Res>
    implements $PlaylistDetailCopyWith<$Res> {
  _$PlaylistDetailCopyWithImpl(this._self, this._then);

  final PlaylistDetail _self;
  final $Res Function(PlaylistDetail) _then;

  /// Create a copy of PlaylistDetail
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? name = null,
    Object? description = freezed,
    Object? coverImage = freezed,
    Object? isPublic = null,
    Object? trackCount = null,
    Object? owner = null,
    Object? isOwner = null,
    Object? createdAt = null,
    Object? updatedAt = null,
    Object? artwork = null,
    Object? tracks = null,
  }) {
    return _then(
      PlaylistDetail(
        id: null == id
            ? _self.id
            : id // ignore: cast_nullable_to_non_nullable
                  as String,
        name: null == name
            ? _self.name
            : name // ignore: cast_nullable_to_non_nullable
                  as String,
        description: freezed == description
            ? _self.description
            : description // ignore: cast_nullable_to_non_nullable
                  as String?,
        coverImage: freezed == coverImage
            ? _self.coverImage
            : coverImage // ignore: cast_nullable_to_non_nullable
                  as String?,
        isPublic: null == isPublic
            ? _self.isPublic
            : isPublic // ignore: cast_nullable_to_non_nullable
                  as bool,
        trackCount: null == trackCount
            ? _self.trackCount
            : trackCount // ignore: cast_nullable_to_non_nullable
                  as int,
        owner: null == owner
            ? _self.owner
            : owner // ignore: cast_nullable_to_non_nullable
                  as PlaylistOwner,
        isOwner: null == isOwner
            ? _self.isOwner
            : isOwner // ignore: cast_nullable_to_non_nullable
                  as bool,
        createdAt: null == createdAt
            ? _self.createdAt
            : createdAt // ignore: cast_nullable_to_non_nullable
                  as DateTime,
        updatedAt: null == updatedAt
            ? _self.updatedAt
            : updatedAt // ignore: cast_nullable_to_non_nullable
                  as DateTime,
        artwork: null == artwork
            ? _self.artwork
            : artwork // ignore: cast_nullable_to_non_nullable
                  as Artwork,
        tracks: null == tracks
            ? _self.tracks
            : tracks // ignore: cast_nullable_to_non_nullable
                  as List<PlaylistTrack>,
      ),
    );
  }

  /// Create a copy of PlaylistDetail
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $PlaylistOwnerCopyWith<$Res> get owner {
    return $PlaylistOwnerCopyWith<$Res>(_self.owner, (value) {
      return _then(_self.copyWith(owner: value));
    });
  }

  /// Create a copy of PlaylistDetail
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $ArtworkCopyWith<$Res> get artwork {
    return $ArtworkCopyWith<$Res>(_self.artwork, (value) {
      return _then(_self.copyWith(artwork: value));
    });
  }
}

/// Adds pattern-matching-related methods to [PlaylistDetail].
extension PlaylistDetailPatterns on PlaylistDetail {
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

  @optionalTypeArgs
  TResult maybeMap<TResult extends Object?>(
    TResult Function(_PlaylistDetail value)? $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _PlaylistDetail() when $default != null:
        return $default(_that);
      case _:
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

  @optionalTypeArgs
  TResult map<TResult extends Object?>(
    TResult Function(_PlaylistDetail value) $default,
  ) {
    final _that = this;
    switch (_that) {
      case _PlaylistDetail():
        return $default(_that);
      case _:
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

  @optionalTypeArgs
  TResult? mapOrNull<TResult extends Object?>(
    TResult? Function(_PlaylistDetail value)? $default,
  ) {
    final _that = this;
    switch (_that) {
      case _PlaylistDetail() when $default != null:
        return $default(_that);
      case _:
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

  @optionalTypeArgs
  TResult maybeWhen<TResult extends Object?>(
    TResult Function(
      String id,
      String name,
      String? description,
      String? coverImage,
      bool isPublic,
      int trackCount,
      PlaylistOwner owner,
      bool isOwner,
      DateTime createdAt,
      DateTime updatedAt,
      Artwork artwork,
      List<PlaylistTrack> tracks,
    )?
    $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _PlaylistDetail() when $default != null:
        return $default(
          _that.id,
          _that.name,
          _that.description,
          _that.coverImage,
          _that.isPublic,
          _that.trackCount,
          _that.owner,
          _that.isOwner,
          _that.createdAt,
          _that.updatedAt,
          _that.artwork,
          _that.tracks,
        );
      case _:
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

  @optionalTypeArgs
  TResult when<TResult extends Object?>(
    TResult Function(
      String id,
      String name,
      String? description,
      String? coverImage,
      bool isPublic,
      int trackCount,
      PlaylistOwner owner,
      bool isOwner,
      DateTime createdAt,
      DateTime updatedAt,
      Artwork artwork,
      List<PlaylistTrack> tracks,
    )
    $default,
  ) {
    final _that = this;
    switch (_that) {
      case _PlaylistDetail():
        return $default(
          _that.id,
          _that.name,
          _that.description,
          _that.coverImage,
          _that.isPublic,
          _that.trackCount,
          _that.owner,
          _that.isOwner,
          _that.createdAt,
          _that.updatedAt,
          _that.artwork,
          _that.tracks,
        );
      case _:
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

  @optionalTypeArgs
  TResult? whenOrNull<TResult extends Object?>(
    TResult? Function(
      String id,
      String name,
      String? description,
      String? coverImage,
      bool isPublic,
      int trackCount,
      PlaylistOwner owner,
      bool isOwner,
      DateTime createdAt,
      DateTime updatedAt,
      Artwork artwork,
      List<PlaylistTrack> tracks,
    )?
    $default,
  ) {
    final _that = this;
    switch (_that) {
      case _PlaylistDetail() when $default != null:
        return $default(
          _that.id,
          _that.name,
          _that.description,
          _that.coverImage,
          _that.isPublic,
          _that.trackCount,
          _that.owner,
          _that.isOwner,
          _that.createdAt,
          _that.updatedAt,
          _that.artwork,
          _that.tracks,
        );
      case _:
        return null;
    }
  }
}

/// @nodoc
@JsonSerializable()
class _PlaylistDetail extends PlaylistDetail {
  const _PlaylistDetail({
    required this.id,
    required this.name,
    this.description,
    this.coverImage,
    this.isPublic = false,
    this.trackCount = 0,
    required this.owner,
    this.isOwner = false,
    required this.createdAt,
    required this.updatedAt,
    this.artwork = const Artwork(),
    List<PlaylistTrack> tracks = const <PlaylistTrack>[],
  }) : _tracks = tracks,
       super._();
  factory _PlaylistDetail.fromJson(Map<String, dynamic> json) =>
      _$PlaylistDetailFromJson(json);

  @override
  final String id;
  @override
  final String name;
  @override
  final String? description;
  @override
  final String? coverImage;
  @override
  @JsonKey()
  final bool isPublic;
  @override
  @JsonKey()
  final int trackCount;
  @override
  final PlaylistOwner owner;
  @override
  @JsonKey()
  final bool isOwner;
  @override
  final DateTime createdAt;
  @override
  final DateTime updatedAt;
  @override
  @JsonKey()
  final Artwork artwork;
  final List<PlaylistTrack> _tracks;
  @override
  @JsonKey()
  List<PlaylistTrack> get tracks {
    if (_tracks is EqualUnmodifiableListView) return _tracks;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_tracks);
  }

  /// Create a copy of PlaylistDetail
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  _$PlaylistDetailCopyWith<_PlaylistDetail> get copyWith =>
      __$PlaylistDetailCopyWithImpl<_PlaylistDetail>(this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$PlaylistDetailToJson(this);
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _PlaylistDetail &&
            (identical(other.id, id) || other.id == id) &&
            (identical(other.name, name) || other.name == name) &&
            (identical(other.description, description) ||
                other.description == description) &&
            (identical(other.coverImage, coverImage) ||
                other.coverImage == coverImage) &&
            (identical(other.isPublic, isPublic) ||
                other.isPublic == isPublic) &&
            (identical(other.trackCount, trackCount) ||
                other.trackCount == trackCount) &&
            (identical(other.owner, owner) || other.owner == owner) &&
            (identical(other.isOwner, isOwner) || other.isOwner == isOwner) &&
            (identical(other.createdAt, createdAt) ||
                other.createdAt == createdAt) &&
            (identical(other.updatedAt, updatedAt) ||
                other.updatedAt == updatedAt) &&
            (identical(other.artwork, artwork) || other.artwork == artwork) &&
            const DeepCollectionEquality().equals(other.tracks, _tracks));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode {
    return Object.hash(
      runtimeType,
      id,
      name,
      description,
      coverImage,
      isPublic,
      trackCount,
      owner,
      isOwner,
      createdAt,
      updatedAt,
      artwork,
      const DeepCollectionEquality().hash(_tracks),
    );
  }

  @override
  String toString() {
    return 'PlaylistDetail(id: $id, name: $name, description: $description, coverImage: $coverImage, isPublic: $isPublic, trackCount: $trackCount, owner: $owner, isOwner: $isOwner, createdAt: $createdAt, updatedAt: $updatedAt, artwork: $artwork, tracks: $tracks)';
  }
}

/// @nodoc
abstract mixin class _$PlaylistDetailCopyWith<$Res>
    implements $PlaylistDetailCopyWith<$Res> {
  factory _$PlaylistDetailCopyWith(
    _PlaylistDetail value,
    $Res Function(_PlaylistDetail) _then,
  ) = __$PlaylistDetailCopyWithImpl;
  @override
  @useResult
  $Res call({
    String id,
    String name,
    String? description,
    String? coverImage,
    bool isPublic,
    int trackCount,
    PlaylistOwner owner,
    bool isOwner,
    DateTime createdAt,
    DateTime updatedAt,
    Artwork artwork,
    List<PlaylistTrack> tracks,
  });

  @override
  $PlaylistOwnerCopyWith<$Res> get owner;
  @override
  $ArtworkCopyWith<$Res> get artwork;
}

/// @nodoc
class __$PlaylistDetailCopyWithImpl<$Res>
    implements _$PlaylistDetailCopyWith<$Res> {
  __$PlaylistDetailCopyWithImpl(this._self, this._then);

  final _PlaylistDetail _self;
  final $Res Function(_PlaylistDetail) _then;

  /// Create a copy of PlaylistDetail
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $Res call({
    Object? id = null,
    Object? name = null,
    Object? description = freezed,
    Object? coverImage = freezed,
    Object? isPublic = null,
    Object? trackCount = null,
    Object? owner = null,
    Object? isOwner = null,
    Object? createdAt = null,
    Object? updatedAt = null,
    Object? artwork = null,
    Object? tracks = null,
  }) {
    return _then(
      _PlaylistDetail(
        id: null == id
            ? _self.id
            : id // ignore: cast_nullable_to_non_nullable
                  as String,
        name: null == name
            ? _self.name
            : name // ignore: cast_nullable_to_non_nullable
                  as String,
        description: freezed == description
            ? _self.description
            : description // ignore: cast_nullable_to_non_nullable
                  as String?,
        coverImage: freezed == coverImage
            ? _self.coverImage
            : coverImage // ignore: cast_nullable_to_non_nullable
                  as String?,
        isPublic: null == isPublic
            ? _self.isPublic
            : isPublic // ignore: cast_nullable_to_non_nullable
                  as bool,
        trackCount: null == trackCount
            ? _self.trackCount
            : trackCount // ignore: cast_nullable_to_non_nullable
                  as int,
        owner: null == owner
            ? _self.owner
            : owner // ignore: cast_nullable_to_non_nullable
                  as PlaylistOwner,
        isOwner: null == isOwner
            ? _self.isOwner
            : isOwner // ignore: cast_nullable_to_non_nullable
                  as bool,
        createdAt: null == createdAt
            ? _self.createdAt
            : createdAt // ignore: cast_nullable_to_non_nullable
                  as DateTime,
        updatedAt: null == updatedAt
            ? _self.updatedAt
            : updatedAt // ignore: cast_nullable_to_non_nullable
                  as DateTime,
        artwork: null == artwork
            ? _self.artwork
            : artwork // ignore: cast_nullable_to_non_nullable
                  as Artwork,
        tracks: null == tracks
            ? _self._tracks
            : tracks // ignore: cast_nullable_to_non_nullable
                  as List<PlaylistTrack>,
      ),
    );
  }

  /// Create a copy of PlaylistDetail
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $PlaylistOwnerCopyWith<$Res> get owner {
    return $PlaylistOwnerCopyWith<$Res>(_self.owner, (value) {
      return _then(_self.copyWith(owner: value));
    });
  }

  /// Create a copy of PlaylistDetail
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $ArtworkCopyWith<$Res> get artwork {
    return $ArtworkCopyWith<$Res>(_self.artwork, (value) {
      return _then(_self.copyWith(artwork: value));
    });
  }
}

/// @nodoc
mixin _$AddTracksResponse {
  List<String> get added;
  List<String> get skippedDuplicates;
  int get trackCount;

  /// Create a copy of AddTracksResponse
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $AddTracksResponseCopyWith<AddTracksResponse> get copyWith =>
      _$AddTracksResponseCopyWithImpl<AddTracksResponse>(
        this as AddTracksResponse,
        _$identity,
      );

  /// Serializes this AddTracksResponse to a JSON map.
  Map<String, dynamic> toJson();

  @override
  bool operator ==(Object other) {
    final _this = this as AddTracksResponse;
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is AddTracksResponse &&
            const DeepCollectionEquality().equals(other.added, _this.added) &&
            const DeepCollectionEquality().equals(
              other.skippedDuplicates,
              _this.skippedDuplicates,
            ) &&
            (identical(other.trackCount, _this.trackCount) ||
                other.trackCount == _this.trackCount));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode {
    final _this = this as AddTracksResponse;
    return Object.hash(
      runtimeType,
      const DeepCollectionEquality().hash(_this.added),
      const DeepCollectionEquality().hash(_this.skippedDuplicates),
      _this.trackCount,
    );
  }

  @override
  String toString() {
    final _this = this as AddTracksResponse;
    return 'AddTracksResponse(added: ${_this.added}, skippedDuplicates: ${_this.skippedDuplicates}, trackCount: ${_this.trackCount})';
  }
}

/// @nodoc
abstract mixin class $AddTracksResponseCopyWith<$Res> {
  factory $AddTracksResponseCopyWith(
    AddTracksResponse value,
    $Res Function(AddTracksResponse) _then,
  ) = _$AddTracksResponseCopyWithImpl;
  @useResult
  $Res call({
    List<String> added,
    List<String> skippedDuplicates,
    int trackCount,
  });
}

/// @nodoc
class _$AddTracksResponseCopyWithImpl<$Res>
    implements $AddTracksResponseCopyWith<$Res> {
  _$AddTracksResponseCopyWithImpl(this._self, this._then);

  final AddTracksResponse _self;
  final $Res Function(AddTracksResponse) _then;

  /// Create a copy of AddTracksResponse
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? added = null,
    Object? skippedDuplicates = null,
    Object? trackCount = null,
  }) {
    return _then(
      AddTracksResponse(
        added: null == added
            ? _self.added
            : added // ignore: cast_nullable_to_non_nullable
                  as List<String>,
        skippedDuplicates: null == skippedDuplicates
            ? _self.skippedDuplicates
            : skippedDuplicates // ignore: cast_nullable_to_non_nullable
                  as List<String>,
        trackCount: null == trackCount
            ? _self.trackCount
            : trackCount // ignore: cast_nullable_to_non_nullable
                  as int,
      ),
    );
  }
}

/// Adds pattern-matching-related methods to [AddTracksResponse].
extension AddTracksResponsePatterns on AddTracksResponse {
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

  @optionalTypeArgs
  TResult maybeMap<TResult extends Object?>(
    TResult Function(_AddTracksResponse value)? $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _AddTracksResponse() when $default != null:
        return $default(_that);
      case _:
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

  @optionalTypeArgs
  TResult map<TResult extends Object?>(
    TResult Function(_AddTracksResponse value) $default,
  ) {
    final _that = this;
    switch (_that) {
      case _AddTracksResponse():
        return $default(_that);
      case _:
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

  @optionalTypeArgs
  TResult? mapOrNull<TResult extends Object?>(
    TResult? Function(_AddTracksResponse value)? $default,
  ) {
    final _that = this;
    switch (_that) {
      case _AddTracksResponse() when $default != null:
        return $default(_that);
      case _:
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

  @optionalTypeArgs
  TResult maybeWhen<TResult extends Object?>(
    TResult Function(
      List<String> added,
      List<String> skippedDuplicates,
      int trackCount,
    )?
    $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _AddTracksResponse() when $default != null:
        return $default(_that.added, _that.skippedDuplicates, _that.trackCount);
      case _:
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

  @optionalTypeArgs
  TResult when<TResult extends Object?>(
    TResult Function(
      List<String> added,
      List<String> skippedDuplicates,
      int trackCount,
    )
    $default,
  ) {
    final _that = this;
    switch (_that) {
      case _AddTracksResponse():
        return $default(_that.added, _that.skippedDuplicates, _that.trackCount);
      case _:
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

  @optionalTypeArgs
  TResult? whenOrNull<TResult extends Object?>(
    TResult? Function(
      List<String> added,
      List<String> skippedDuplicates,
      int trackCount,
    )?
    $default,
  ) {
    final _that = this;
    switch (_that) {
      case _AddTracksResponse() when $default != null:
        return $default(_that.added, _that.skippedDuplicates, _that.trackCount);
      case _:
        return null;
    }
  }
}

/// @nodoc
@JsonSerializable()
class _AddTracksResponse implements AddTracksResponse {
  const _AddTracksResponse({
    List<String> added = const <String>[],
    List<String> skippedDuplicates = const <String>[],
    required this.trackCount,
  }) : _added = added,
       _skippedDuplicates = skippedDuplicates;
  factory _AddTracksResponse.fromJson(Map<String, dynamic> json) =>
      _$AddTracksResponseFromJson(json);

  final List<String> _added;
  @override
  @JsonKey()
  List<String> get added {
    if (_added is EqualUnmodifiableListView) return _added;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_added);
  }

  final List<String> _skippedDuplicates;
  @override
  @JsonKey()
  List<String> get skippedDuplicates {
    if (_skippedDuplicates is EqualUnmodifiableListView)
      return _skippedDuplicates;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_skippedDuplicates);
  }

  @override
  final int trackCount;

  /// Create a copy of AddTracksResponse
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  _$AddTracksResponseCopyWith<_AddTracksResponse> get copyWith =>
      __$AddTracksResponseCopyWithImpl<_AddTracksResponse>(this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$AddTracksResponseToJson(this);
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _AddTracksResponse &&
            const DeepCollectionEquality().equals(other.added, _added) &&
            const DeepCollectionEquality().equals(
              other.skippedDuplicates,
              _skippedDuplicates,
            ) &&
            (identical(other.trackCount, trackCount) ||
                other.trackCount == trackCount));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode {
    return Object.hash(
      runtimeType,
      const DeepCollectionEquality().hash(_added),
      const DeepCollectionEquality().hash(_skippedDuplicates),
      trackCount,
    );
  }

  @override
  String toString() {
    return 'AddTracksResponse(added: $added, skippedDuplicates: $skippedDuplicates, trackCount: $trackCount)';
  }
}

/// @nodoc
abstract mixin class _$AddTracksResponseCopyWith<$Res>
    implements $AddTracksResponseCopyWith<$Res> {
  factory _$AddTracksResponseCopyWith(
    _AddTracksResponse value,
    $Res Function(_AddTracksResponse) _then,
  ) = __$AddTracksResponseCopyWithImpl;
  @override
  @useResult
  $Res call({
    List<String> added,
    List<String> skippedDuplicates,
    int trackCount,
  });
}

/// @nodoc
class __$AddTracksResponseCopyWithImpl<$Res>
    implements _$AddTracksResponseCopyWith<$Res> {
  __$AddTracksResponseCopyWithImpl(this._self, this._then);

  final _AddTracksResponse _self;
  final $Res Function(_AddTracksResponse) _then;

  /// Create a copy of AddTracksResponse
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $Res call({
    Object? added = null,
    Object? skippedDuplicates = null,
    Object? trackCount = null,
  }) {
    return _then(
      _AddTracksResponse(
        added: null == added
            ? _self._added
            : added // ignore: cast_nullable_to_non_nullable
                  as List<String>,
        skippedDuplicates: null == skippedDuplicates
            ? _self._skippedDuplicates
            : skippedDuplicates // ignore: cast_nullable_to_non_nullable
                  as List<String>,
        trackCount: null == trackCount
            ? _self.trackCount
            : trackCount // ignore: cast_nullable_to_non_nullable
                  as int,
      ),
    );
  }
}

/// @nodoc
mixin _$User {
  String get id;
  String get email;
  String get username;
  String? get displayName;
  String? get bio;
  String? get avatarUrl;

  /// ISO 3166-1 alpha-2 country code.
  String? get country;

  /// False until first-run onboarding is finished or skipped.
  bool get onboardingCompleted;
  DateTime get createdAt;
  DateTime? get lastLoginAt;

  /// Create a copy of User
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $UserCopyWith<User> get copyWith =>
      _$UserCopyWithImpl<User>(this as User, _$identity);

  /// Serializes this User to a JSON map.
  Map<String, dynamic> toJson();

  @override
  bool operator ==(Object other) {
    final _this = this as User;
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is User &&
            (identical(other.id, _this.id) || other.id == _this.id) &&
            (identical(other.email, _this.email) ||
                other.email == _this.email) &&
            (identical(other.username, _this.username) ||
                other.username == _this.username) &&
            (identical(other.displayName, _this.displayName) ||
                other.displayName == _this.displayName) &&
            (identical(other.bio, _this.bio) || other.bio == _this.bio) &&
            (identical(other.avatarUrl, _this.avatarUrl) ||
                other.avatarUrl == _this.avatarUrl) &&
            (identical(other.country, _this.country) ||
                other.country == _this.country) &&
            (identical(other.onboardingCompleted, _this.onboardingCompleted) ||
                other.onboardingCompleted == _this.onboardingCompleted) &&
            (identical(other.createdAt, _this.createdAt) ||
                other.createdAt == _this.createdAt) &&
            (identical(other.lastLoginAt, _this.lastLoginAt) ||
                other.lastLoginAt == _this.lastLoginAt));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode {
    final _this = this as User;
    return Object.hash(
      runtimeType,
      _this.id,
      _this.email,
      _this.username,
      _this.displayName,
      _this.bio,
      _this.avatarUrl,
      _this.country,
      _this.onboardingCompleted,
      _this.createdAt,
      _this.lastLoginAt,
    );
  }

  @override
  String toString() {
    final _this = this as User;
    return 'User(id: ${_this.id}, email: ${_this.email}, username: ${_this.username}, displayName: ${_this.displayName}, bio: ${_this.bio}, avatarUrl: ${_this.avatarUrl}, country: ${_this.country}, onboardingCompleted: ${_this.onboardingCompleted}, createdAt: ${_this.createdAt}, lastLoginAt: ${_this.lastLoginAt})';
  }
}

/// @nodoc
abstract mixin class $UserCopyWith<$Res> {
  factory $UserCopyWith(User value, $Res Function(User) _then) =
      _$UserCopyWithImpl;
  @useResult
  $Res call({
    String id,
    String email,
    String username,
    String? displayName,
    String? bio,
    String? avatarUrl,
    String? country,
    bool onboardingCompleted,
    DateTime createdAt,
    DateTime? lastLoginAt,
  });
}

/// @nodoc
class _$UserCopyWithImpl<$Res> implements $UserCopyWith<$Res> {
  _$UserCopyWithImpl(this._self, this._then);

  final User _self;
  final $Res Function(User) _then;

  /// Create a copy of User
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? email = null,
    Object? username = null,
    Object? displayName = freezed,
    Object? bio = freezed,
    Object? avatarUrl = freezed,
    Object? country = freezed,
    Object? onboardingCompleted = null,
    Object? createdAt = null,
    Object? lastLoginAt = freezed,
  }) {
    return _then(
      User(
        id: null == id
            ? _self.id
            : id // ignore: cast_nullable_to_non_nullable
                  as String,
        email: null == email
            ? _self.email
            : email // ignore: cast_nullable_to_non_nullable
                  as String,
        username: null == username
            ? _self.username
            : username // ignore: cast_nullable_to_non_nullable
                  as String,
        displayName: freezed == displayName
            ? _self.displayName
            : displayName // ignore: cast_nullable_to_non_nullable
                  as String?,
        bio: freezed == bio
            ? _self.bio
            : bio // ignore: cast_nullable_to_non_nullable
                  as String?,
        avatarUrl: freezed == avatarUrl
            ? _self.avatarUrl
            : avatarUrl // ignore: cast_nullable_to_non_nullable
                  as String?,
        country: freezed == country
            ? _self.country
            : country // ignore: cast_nullable_to_non_nullable
                  as String?,
        onboardingCompleted: null == onboardingCompleted
            ? _self.onboardingCompleted
            : onboardingCompleted // ignore: cast_nullable_to_non_nullable
                  as bool,
        createdAt: null == createdAt
            ? _self.createdAt
            : createdAt // ignore: cast_nullable_to_non_nullable
                  as DateTime,
        lastLoginAt: freezed == lastLoginAt
            ? _self.lastLoginAt
            : lastLoginAt // ignore: cast_nullable_to_non_nullable
                  as DateTime?,
      ),
    );
  }
}

/// Adds pattern-matching-related methods to [User].
extension UserPatterns on User {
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

  @optionalTypeArgs
  TResult maybeMap<TResult extends Object?>(
    TResult Function(_User value)? $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _User() when $default != null:
        return $default(_that);
      case _:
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

  @optionalTypeArgs
  TResult map<TResult extends Object?>(TResult Function(_User value) $default) {
    final _that = this;
    switch (_that) {
      case _User():
        return $default(_that);
      case _:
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

  @optionalTypeArgs
  TResult? mapOrNull<TResult extends Object?>(
    TResult? Function(_User value)? $default,
  ) {
    final _that = this;
    switch (_that) {
      case _User() when $default != null:
        return $default(_that);
      case _:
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

  @optionalTypeArgs
  TResult maybeWhen<TResult extends Object?>(
    TResult Function(
      String id,
      String email,
      String username,
      String? displayName,
      String? bio,
      String? avatarUrl,
      String? country,
      bool onboardingCompleted,
      DateTime createdAt,
      DateTime? lastLoginAt,
    )?
    $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _User() when $default != null:
        return $default(
          _that.id,
          _that.email,
          _that.username,
          _that.displayName,
          _that.bio,
          _that.avatarUrl,
          _that.country,
          _that.onboardingCompleted,
          _that.createdAt,
          _that.lastLoginAt,
        );
      case _:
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

  @optionalTypeArgs
  TResult when<TResult extends Object?>(
    TResult Function(
      String id,
      String email,
      String username,
      String? displayName,
      String? bio,
      String? avatarUrl,
      String? country,
      bool onboardingCompleted,
      DateTime createdAt,
      DateTime? lastLoginAt,
    )
    $default,
  ) {
    final _that = this;
    switch (_that) {
      case _User():
        return $default(
          _that.id,
          _that.email,
          _that.username,
          _that.displayName,
          _that.bio,
          _that.avatarUrl,
          _that.country,
          _that.onboardingCompleted,
          _that.createdAt,
          _that.lastLoginAt,
        );
      case _:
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

  @optionalTypeArgs
  TResult? whenOrNull<TResult extends Object?>(
    TResult? Function(
      String id,
      String email,
      String username,
      String? displayName,
      String? bio,
      String? avatarUrl,
      String? country,
      bool onboardingCompleted,
      DateTime createdAt,
      DateTime? lastLoginAt,
    )?
    $default,
  ) {
    final _that = this;
    switch (_that) {
      case _User() when $default != null:
        return $default(
          _that.id,
          _that.email,
          _that.username,
          _that.displayName,
          _that.bio,
          _that.avatarUrl,
          _that.country,
          _that.onboardingCompleted,
          _that.createdAt,
          _that.lastLoginAt,
        );
      case _:
        return null;
    }
  }
}

/// @nodoc
@JsonSerializable()
class _User extends User {
  const _User({
    required this.id,
    required this.email,
    required this.username,
    this.displayName,
    this.bio,
    this.avatarUrl,
    this.country,
    this.onboardingCompleted = false,
    required this.createdAt,
    this.lastLoginAt,
  }) : super._();
  factory _User.fromJson(Map<String, dynamic> json) => _$UserFromJson(json);

  @override
  final String id;
  @override
  final String email;
  @override
  final String username;
  @override
  final String? displayName;
  @override
  final String? bio;
  @override
  final String? avatarUrl;

  /// ISO 3166-1 alpha-2 country code.
  @override
  final String? country;

  /// False until first-run onboarding is finished or skipped.
  @override
  @JsonKey()
  final bool onboardingCompleted;
  @override
  final DateTime createdAt;
  @override
  final DateTime? lastLoginAt;

  /// Create a copy of User
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  _$UserCopyWith<_User> get copyWith =>
      __$UserCopyWithImpl<_User>(this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$UserToJson(this);
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _User &&
            (identical(other.id, id) || other.id == id) &&
            (identical(other.email, email) || other.email == email) &&
            (identical(other.username, username) ||
                other.username == username) &&
            (identical(other.displayName, displayName) ||
                other.displayName == displayName) &&
            (identical(other.bio, bio) || other.bio == bio) &&
            (identical(other.avatarUrl, avatarUrl) ||
                other.avatarUrl == avatarUrl) &&
            (identical(other.country, country) || other.country == country) &&
            (identical(other.onboardingCompleted, onboardingCompleted) ||
                other.onboardingCompleted == onboardingCompleted) &&
            (identical(other.createdAt, createdAt) ||
                other.createdAt == createdAt) &&
            (identical(other.lastLoginAt, lastLoginAt) ||
                other.lastLoginAt == lastLoginAt));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode {
    return Object.hash(
      runtimeType,
      id,
      email,
      username,
      displayName,
      bio,
      avatarUrl,
      country,
      onboardingCompleted,
      createdAt,
      lastLoginAt,
    );
  }

  @override
  String toString() {
    return 'User(id: $id, email: $email, username: $username, displayName: $displayName, bio: $bio, avatarUrl: $avatarUrl, country: $country, onboardingCompleted: $onboardingCompleted, createdAt: $createdAt, lastLoginAt: $lastLoginAt)';
  }
}

/// @nodoc
abstract mixin class _$UserCopyWith<$Res> implements $UserCopyWith<$Res> {
  factory _$UserCopyWith(_User value, $Res Function(_User) _then) =
      __$UserCopyWithImpl;
  @override
  @useResult
  $Res call({
    String id,
    String email,
    String username,
    String? displayName,
    String? bio,
    String? avatarUrl,
    String? country,
    bool onboardingCompleted,
    DateTime createdAt,
    DateTime? lastLoginAt,
  });
}

/// @nodoc
class __$UserCopyWithImpl<$Res> implements _$UserCopyWith<$Res> {
  __$UserCopyWithImpl(this._self, this._then);

  final _User _self;
  final $Res Function(_User) _then;

  /// Create a copy of User
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $Res call({
    Object? id = null,
    Object? email = null,
    Object? username = null,
    Object? displayName = freezed,
    Object? bio = freezed,
    Object? avatarUrl = freezed,
    Object? country = freezed,
    Object? onboardingCompleted = null,
    Object? createdAt = null,
    Object? lastLoginAt = freezed,
  }) {
    return _then(
      _User(
        id: null == id
            ? _self.id
            : id // ignore: cast_nullable_to_non_nullable
                  as String,
        email: null == email
            ? _self.email
            : email // ignore: cast_nullable_to_non_nullable
                  as String,
        username: null == username
            ? _self.username
            : username // ignore: cast_nullable_to_non_nullable
                  as String,
        displayName: freezed == displayName
            ? _self.displayName
            : displayName // ignore: cast_nullable_to_non_nullable
                  as String?,
        bio: freezed == bio
            ? _self.bio
            : bio // ignore: cast_nullable_to_non_nullable
                  as String?,
        avatarUrl: freezed == avatarUrl
            ? _self.avatarUrl
            : avatarUrl // ignore: cast_nullable_to_non_nullable
                  as String?,
        country: freezed == country
            ? _self.country
            : country // ignore: cast_nullable_to_non_nullable
                  as String?,
        onboardingCompleted: null == onboardingCompleted
            ? _self.onboardingCompleted
            : onboardingCompleted // ignore: cast_nullable_to_non_nullable
                  as bool,
        createdAt: null == createdAt
            ? _self.createdAt
            : createdAt // ignore: cast_nullable_to_non_nullable
                  as DateTime,
        lastLoginAt: freezed == lastLoginAt
            ? _self.lastLoginAt
            : lastLoginAt // ignore: cast_nullable_to_non_nullable
                  as DateTime?,
      ),
    );
  }
}

/// @nodoc
mixin _$UserSettings {
  Quality get audioQuality;
  String get preferredLanguage;
  bool get explicitContent;
  bool get autoplay;

  /// 0-12 seconds.
  int get crossfadeSeconds;

  /// Create a copy of UserSettings
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $UserSettingsCopyWith<UserSettings> get copyWith =>
      _$UserSettingsCopyWithImpl<UserSettings>(
        this as UserSettings,
        _$identity,
      );

  /// Serializes this UserSettings to a JSON map.
  Map<String, dynamic> toJson();

  @override
  bool operator ==(Object other) {
    final _this = this as UserSettings;
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is UserSettings &&
            (identical(other.audioQuality, _this.audioQuality) ||
                other.audioQuality == _this.audioQuality) &&
            (identical(other.preferredLanguage, _this.preferredLanguage) ||
                other.preferredLanguage == _this.preferredLanguage) &&
            (identical(other.explicitContent, _this.explicitContent) ||
                other.explicitContent == _this.explicitContent) &&
            (identical(other.autoplay, _this.autoplay) ||
                other.autoplay == _this.autoplay) &&
            (identical(other.crossfadeSeconds, _this.crossfadeSeconds) ||
                other.crossfadeSeconds == _this.crossfadeSeconds));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode {
    final _this = this as UserSettings;
    return Object.hash(
      runtimeType,
      _this.audioQuality,
      _this.preferredLanguage,
      _this.explicitContent,
      _this.autoplay,
      _this.crossfadeSeconds,
    );
  }

  @override
  String toString() {
    final _this = this as UserSettings;
    return 'UserSettings(audioQuality: ${_this.audioQuality}, preferredLanguage: ${_this.preferredLanguage}, explicitContent: ${_this.explicitContent}, autoplay: ${_this.autoplay}, crossfadeSeconds: ${_this.crossfadeSeconds})';
  }
}

/// @nodoc
abstract mixin class $UserSettingsCopyWith<$Res> {
  factory $UserSettingsCopyWith(
    UserSettings value,
    $Res Function(UserSettings) _then,
  ) = _$UserSettingsCopyWithImpl;
  @useResult
  $Res call({
    Quality audioQuality,
    String preferredLanguage,
    bool explicitContent,
    bool autoplay,
    int crossfadeSeconds,
  });
}

/// @nodoc
class _$UserSettingsCopyWithImpl<$Res> implements $UserSettingsCopyWith<$Res> {
  _$UserSettingsCopyWithImpl(this._self, this._then);

  final UserSettings _self;
  final $Res Function(UserSettings) _then;

  /// Create a copy of UserSettings
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? audioQuality = null,
    Object? preferredLanguage = null,
    Object? explicitContent = null,
    Object? autoplay = null,
    Object? crossfadeSeconds = null,
  }) {
    return _then(
      UserSettings(
        audioQuality: null == audioQuality
            ? _self.audioQuality
            : audioQuality // ignore: cast_nullable_to_non_nullable
                  as Quality,
        preferredLanguage: null == preferredLanguage
            ? _self.preferredLanguage
            : preferredLanguage // ignore: cast_nullable_to_non_nullable
                  as String,
        explicitContent: null == explicitContent
            ? _self.explicitContent
            : explicitContent // ignore: cast_nullable_to_non_nullable
                  as bool,
        autoplay: null == autoplay
            ? _self.autoplay
            : autoplay // ignore: cast_nullable_to_non_nullable
                  as bool,
        crossfadeSeconds: null == crossfadeSeconds
            ? _self.crossfadeSeconds
            : crossfadeSeconds // ignore: cast_nullable_to_non_nullable
                  as int,
      ),
    );
  }
}

/// Adds pattern-matching-related methods to [UserSettings].
extension UserSettingsPatterns on UserSettings {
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

  @optionalTypeArgs
  TResult maybeMap<TResult extends Object?>(
    TResult Function(_UserSettings value)? $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _UserSettings() when $default != null:
        return $default(_that);
      case _:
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

  @optionalTypeArgs
  TResult map<TResult extends Object?>(
    TResult Function(_UserSettings value) $default,
  ) {
    final _that = this;
    switch (_that) {
      case _UserSettings():
        return $default(_that);
      case _:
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

  @optionalTypeArgs
  TResult? mapOrNull<TResult extends Object?>(
    TResult? Function(_UserSettings value)? $default,
  ) {
    final _that = this;
    switch (_that) {
      case _UserSettings() when $default != null:
        return $default(_that);
      case _:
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

  @optionalTypeArgs
  TResult maybeWhen<TResult extends Object?>(
    TResult Function(
      Quality audioQuality,
      String preferredLanguage,
      bool explicitContent,
      bool autoplay,
      int crossfadeSeconds,
    )?
    $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _UserSettings() when $default != null:
        return $default(
          _that.audioQuality,
          _that.preferredLanguage,
          _that.explicitContent,
          _that.autoplay,
          _that.crossfadeSeconds,
        );
      case _:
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

  @optionalTypeArgs
  TResult when<TResult extends Object?>(
    TResult Function(
      Quality audioQuality,
      String preferredLanguage,
      bool explicitContent,
      bool autoplay,
      int crossfadeSeconds,
    )
    $default,
  ) {
    final _that = this;
    switch (_that) {
      case _UserSettings():
        return $default(
          _that.audioQuality,
          _that.preferredLanguage,
          _that.explicitContent,
          _that.autoplay,
          _that.crossfadeSeconds,
        );
      case _:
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

  @optionalTypeArgs
  TResult? whenOrNull<TResult extends Object?>(
    TResult? Function(
      Quality audioQuality,
      String preferredLanguage,
      bool explicitContent,
      bool autoplay,
      int crossfadeSeconds,
    )?
    $default,
  ) {
    final _that = this;
    switch (_that) {
      case _UserSettings() when $default != null:
        return $default(
          _that.audioQuality,
          _that.preferredLanguage,
          _that.explicitContent,
          _that.autoplay,
          _that.crossfadeSeconds,
        );
      case _:
        return null;
    }
  }
}

/// @nodoc
@JsonSerializable()
class _UserSettings implements UserSettings {
  const _UserSettings({
    this.audioQuality = Quality.auto,
    this.preferredLanguage = 'English',
    this.explicitContent = true,
    this.autoplay = true,
    this.crossfadeSeconds = 0,
  });
  factory _UserSettings.fromJson(Map<String, dynamic> json) =>
      _$UserSettingsFromJson(json);

  @override
  @JsonKey()
  final Quality audioQuality;
  @override
  @JsonKey()
  final String preferredLanguage;
  @override
  @JsonKey()
  final bool explicitContent;
  @override
  @JsonKey()
  final bool autoplay;

  /// 0-12 seconds.
  @override
  @JsonKey()
  final int crossfadeSeconds;

  /// Create a copy of UserSettings
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  _$UserSettingsCopyWith<_UserSettings> get copyWith =>
      __$UserSettingsCopyWithImpl<_UserSettings>(this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$UserSettingsToJson(this);
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _UserSettings &&
            (identical(other.audioQuality, audioQuality) ||
                other.audioQuality == audioQuality) &&
            (identical(other.preferredLanguage, preferredLanguage) ||
                other.preferredLanguage == preferredLanguage) &&
            (identical(other.explicitContent, explicitContent) ||
                other.explicitContent == explicitContent) &&
            (identical(other.autoplay, autoplay) ||
                other.autoplay == autoplay) &&
            (identical(other.crossfadeSeconds, crossfadeSeconds) ||
                other.crossfadeSeconds == crossfadeSeconds));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode {
    return Object.hash(
      runtimeType,
      audioQuality,
      preferredLanguage,
      explicitContent,
      autoplay,
      crossfadeSeconds,
    );
  }

  @override
  String toString() {
    return 'UserSettings(audioQuality: $audioQuality, preferredLanguage: $preferredLanguage, explicitContent: $explicitContent, autoplay: $autoplay, crossfadeSeconds: $crossfadeSeconds)';
  }
}

/// @nodoc
abstract mixin class _$UserSettingsCopyWith<$Res>
    implements $UserSettingsCopyWith<$Res> {
  factory _$UserSettingsCopyWith(
    _UserSettings value,
    $Res Function(_UserSettings) _then,
  ) = __$UserSettingsCopyWithImpl;
  @override
  @useResult
  $Res call({
    Quality audioQuality,
    String preferredLanguage,
    bool explicitContent,
    bool autoplay,
    int crossfadeSeconds,
  });
}

/// @nodoc
class __$UserSettingsCopyWithImpl<$Res>
    implements _$UserSettingsCopyWith<$Res> {
  __$UserSettingsCopyWithImpl(this._self, this._then);

  final _UserSettings _self;
  final $Res Function(_UserSettings) _then;

  /// Create a copy of UserSettings
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $Res call({
    Object? audioQuality = null,
    Object? preferredLanguage = null,
    Object? explicitContent = null,
    Object? autoplay = null,
    Object? crossfadeSeconds = null,
  }) {
    return _then(
      _UserSettings(
        audioQuality: null == audioQuality
            ? _self.audioQuality
            : audioQuality // ignore: cast_nullable_to_non_nullable
                  as Quality,
        preferredLanguage: null == preferredLanguage
            ? _self.preferredLanguage
            : preferredLanguage // ignore: cast_nullable_to_non_nullable
                  as String,
        explicitContent: null == explicitContent
            ? _self.explicitContent
            : explicitContent // ignore: cast_nullable_to_non_nullable
                  as bool,
        autoplay: null == autoplay
            ? _self.autoplay
            : autoplay // ignore: cast_nullable_to_non_nullable
                  as bool,
        crossfadeSeconds: null == crossfadeSeconds
            ? _self.crossfadeSeconds
            : crossfadeSeconds // ignore: cast_nullable_to_non_nullable
                  as int,
      ),
    );
  }
}

/// @nodoc
mixin _$Device {
  String get id;
  String get deviceName;
  String get platform;
  DateTime get createdAt;
  DateTime get lastSeenAt;
  bool get current;

  /// Create a copy of Device
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $DeviceCopyWith<Device> get copyWith =>
      _$DeviceCopyWithImpl<Device>(this as Device, _$identity);

  /// Serializes this Device to a JSON map.
  Map<String, dynamic> toJson();

  @override
  bool operator ==(Object other) {
    final _this = this as Device;
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is Device &&
            (identical(other.id, _this.id) || other.id == _this.id) &&
            (identical(other.deviceName, _this.deviceName) ||
                other.deviceName == _this.deviceName) &&
            (identical(other.platform, _this.platform) ||
                other.platform == _this.platform) &&
            (identical(other.createdAt, _this.createdAt) ||
                other.createdAt == _this.createdAt) &&
            (identical(other.lastSeenAt, _this.lastSeenAt) ||
                other.lastSeenAt == _this.lastSeenAt) &&
            (identical(other.current, _this.current) ||
                other.current == _this.current));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode {
    final _this = this as Device;
    return Object.hash(
      runtimeType,
      _this.id,
      _this.deviceName,
      _this.platform,
      _this.createdAt,
      _this.lastSeenAt,
      _this.current,
    );
  }

  @override
  String toString() {
    final _this = this as Device;
    return 'Device(id: ${_this.id}, deviceName: ${_this.deviceName}, platform: ${_this.platform}, createdAt: ${_this.createdAt}, lastSeenAt: ${_this.lastSeenAt}, current: ${_this.current})';
  }
}

/// @nodoc
abstract mixin class $DeviceCopyWith<$Res> {
  factory $DeviceCopyWith(Device value, $Res Function(Device) _then) =
      _$DeviceCopyWithImpl;
  @useResult
  $Res call({
    String id,
    String deviceName,
    String platform,
    DateTime createdAt,
    DateTime lastSeenAt,
    bool current,
  });
}

/// @nodoc
class _$DeviceCopyWithImpl<$Res> implements $DeviceCopyWith<$Res> {
  _$DeviceCopyWithImpl(this._self, this._then);

  final Device _self;
  final $Res Function(Device) _then;

  /// Create a copy of Device
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? deviceName = null,
    Object? platform = null,
    Object? createdAt = null,
    Object? lastSeenAt = null,
    Object? current = null,
  }) {
    return _then(
      Device(
        id: null == id
            ? _self.id
            : id // ignore: cast_nullable_to_non_nullable
                  as String,
        deviceName: null == deviceName
            ? _self.deviceName
            : deviceName // ignore: cast_nullable_to_non_nullable
                  as String,
        platform: null == platform
            ? _self.platform
            : platform // ignore: cast_nullable_to_non_nullable
                  as String,
        createdAt: null == createdAt
            ? _self.createdAt
            : createdAt // ignore: cast_nullable_to_non_nullable
                  as DateTime,
        lastSeenAt: null == lastSeenAt
            ? _self.lastSeenAt
            : lastSeenAt // ignore: cast_nullable_to_non_nullable
                  as DateTime,
        current: null == current
            ? _self.current
            : current // ignore: cast_nullable_to_non_nullable
                  as bool,
      ),
    );
  }
}

/// Adds pattern-matching-related methods to [Device].
extension DevicePatterns on Device {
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

  @optionalTypeArgs
  TResult maybeMap<TResult extends Object?>(
    TResult Function(_Device value)? $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _Device() when $default != null:
        return $default(_that);
      case _:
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

  @optionalTypeArgs
  TResult map<TResult extends Object?>(
    TResult Function(_Device value) $default,
  ) {
    final _that = this;
    switch (_that) {
      case _Device():
        return $default(_that);
      case _:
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

  @optionalTypeArgs
  TResult? mapOrNull<TResult extends Object?>(
    TResult? Function(_Device value)? $default,
  ) {
    final _that = this;
    switch (_that) {
      case _Device() when $default != null:
        return $default(_that);
      case _:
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

  @optionalTypeArgs
  TResult maybeWhen<TResult extends Object?>(
    TResult Function(
      String id,
      String deviceName,
      String platform,
      DateTime createdAt,
      DateTime lastSeenAt,
      bool current,
    )?
    $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _Device() when $default != null:
        return $default(
          _that.id,
          _that.deviceName,
          _that.platform,
          _that.createdAt,
          _that.lastSeenAt,
          _that.current,
        );
      case _:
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

  @optionalTypeArgs
  TResult when<TResult extends Object?>(
    TResult Function(
      String id,
      String deviceName,
      String platform,
      DateTime createdAt,
      DateTime lastSeenAt,
      bool current,
    )
    $default,
  ) {
    final _that = this;
    switch (_that) {
      case _Device():
        return $default(
          _that.id,
          _that.deviceName,
          _that.platform,
          _that.createdAt,
          _that.lastSeenAt,
          _that.current,
        );
      case _:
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

  @optionalTypeArgs
  TResult? whenOrNull<TResult extends Object?>(
    TResult? Function(
      String id,
      String deviceName,
      String platform,
      DateTime createdAt,
      DateTime lastSeenAt,
      bool current,
    )?
    $default,
  ) {
    final _that = this;
    switch (_that) {
      case _Device() when $default != null:
        return $default(
          _that.id,
          _that.deviceName,
          _that.platform,
          _that.createdAt,
          _that.lastSeenAt,
          _that.current,
        );
      case _:
        return null;
    }
  }
}

/// @nodoc
@JsonSerializable()
class _Device implements Device {
  const _Device({
    required this.id,
    required this.deviceName,
    required this.platform,
    required this.createdAt,
    required this.lastSeenAt,
    this.current = false,
  });
  factory _Device.fromJson(Map<String, dynamic> json) => _$DeviceFromJson(json);

  @override
  final String id;
  @override
  final String deviceName;
  @override
  final String platform;
  @override
  final DateTime createdAt;
  @override
  final DateTime lastSeenAt;
  @override
  @JsonKey()
  final bool current;

  /// Create a copy of Device
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  _$DeviceCopyWith<_Device> get copyWith =>
      __$DeviceCopyWithImpl<_Device>(this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$DeviceToJson(this);
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _Device &&
            (identical(other.id, id) || other.id == id) &&
            (identical(other.deviceName, deviceName) ||
                other.deviceName == deviceName) &&
            (identical(other.platform, platform) ||
                other.platform == platform) &&
            (identical(other.createdAt, createdAt) ||
                other.createdAt == createdAt) &&
            (identical(other.lastSeenAt, lastSeenAt) ||
                other.lastSeenAt == lastSeenAt) &&
            (identical(other.current, current) || other.current == current));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode {
    return Object.hash(
      runtimeType,
      id,
      deviceName,
      platform,
      createdAt,
      lastSeenAt,
      current,
    );
  }

  @override
  String toString() {
    return 'Device(id: $id, deviceName: $deviceName, platform: $platform, createdAt: $createdAt, lastSeenAt: $lastSeenAt, current: $current)';
  }
}

/// @nodoc
abstract mixin class _$DeviceCopyWith<$Res> implements $DeviceCopyWith<$Res> {
  factory _$DeviceCopyWith(_Device value, $Res Function(_Device) _then) =
      __$DeviceCopyWithImpl;
  @override
  @useResult
  $Res call({
    String id,
    String deviceName,
    String platform,
    DateTime createdAt,
    DateTime lastSeenAt,
    bool current,
  });
}

/// @nodoc
class __$DeviceCopyWithImpl<$Res> implements _$DeviceCopyWith<$Res> {
  __$DeviceCopyWithImpl(this._self, this._then);

  final _Device _self;
  final $Res Function(_Device) _then;

  /// Create a copy of Device
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $Res call({
    Object? id = null,
    Object? deviceName = null,
    Object? platform = null,
    Object? createdAt = null,
    Object? lastSeenAt = null,
    Object? current = null,
  }) {
    return _then(
      _Device(
        id: null == id
            ? _self.id
            : id // ignore: cast_nullable_to_non_nullable
                  as String,
        deviceName: null == deviceName
            ? _self.deviceName
            : deviceName // ignore: cast_nullable_to_non_nullable
                  as String,
        platform: null == platform
            ? _self.platform
            : platform // ignore: cast_nullable_to_non_nullable
                  as String,
        createdAt: null == createdAt
            ? _self.createdAt
            : createdAt // ignore: cast_nullable_to_non_nullable
                  as DateTime,
        lastSeenAt: null == lastSeenAt
            ? _self.lastSeenAt
            : lastSeenAt // ignore: cast_nullable_to_non_nullable
                  as DateTime,
        current: null == current
            ? _self.current
            : current // ignore: cast_nullable_to_non_nullable
                  as bool,
      ),
    );
  }
}

/// @nodoc
mixin _$AuthSession {
  User get user;

  /// True when this sign-in created the account.
  bool get isNewUser;
  String get accessToken;
  String get tokenType;

  /// Access token lifetime in seconds.
  int get expiresIn;

  /// Present for non-browser clients only.
  String? get refreshToken;
  int get refreshExpiresIn;

  /// Double-submit CSRF token for browser clients.
  String? get csrfToken;
  String get deviceId;

  /// Create a copy of AuthSession
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $AuthSessionCopyWith<AuthSession> get copyWith =>
      _$AuthSessionCopyWithImpl<AuthSession>(this as AuthSession, _$identity);

  /// Serializes this AuthSession to a JSON map.
  Map<String, dynamic> toJson();

  @override
  bool operator ==(Object other) {
    final _this = this as AuthSession;
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is AuthSession &&
            (identical(other.user, _this.user) || other.user == _this.user) &&
            (identical(other.isNewUser, _this.isNewUser) ||
                other.isNewUser == _this.isNewUser) &&
            (identical(other.accessToken, _this.accessToken) ||
                other.accessToken == _this.accessToken) &&
            (identical(other.tokenType, _this.tokenType) ||
                other.tokenType == _this.tokenType) &&
            (identical(other.expiresIn, _this.expiresIn) ||
                other.expiresIn == _this.expiresIn) &&
            (identical(other.refreshToken, _this.refreshToken) ||
                other.refreshToken == _this.refreshToken) &&
            (identical(other.refreshExpiresIn, _this.refreshExpiresIn) ||
                other.refreshExpiresIn == _this.refreshExpiresIn) &&
            (identical(other.csrfToken, _this.csrfToken) ||
                other.csrfToken == _this.csrfToken) &&
            (identical(other.deviceId, _this.deviceId) ||
                other.deviceId == _this.deviceId));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode {
    final _this = this as AuthSession;
    return Object.hash(
      runtimeType,
      _this.user,
      _this.isNewUser,
      _this.accessToken,
      _this.tokenType,
      _this.expiresIn,
      _this.refreshToken,
      _this.refreshExpiresIn,
      _this.csrfToken,
      _this.deviceId,
    );
  }

  @override
  String toString() {
    final _this = this as AuthSession;
    return 'AuthSession(user: ${_this.user}, isNewUser: ${_this.isNewUser}, accessToken: ${_this.accessToken}, tokenType: ${_this.tokenType}, expiresIn: ${_this.expiresIn}, refreshToken: ${_this.refreshToken}, refreshExpiresIn: ${_this.refreshExpiresIn}, csrfToken: ${_this.csrfToken}, deviceId: ${_this.deviceId})';
  }
}

/// @nodoc
abstract mixin class $AuthSessionCopyWith<$Res> {
  factory $AuthSessionCopyWith(
    AuthSession value,
    $Res Function(AuthSession) _then,
  ) = _$AuthSessionCopyWithImpl;
  @useResult
  $Res call({
    User user,
    bool isNewUser,
    String accessToken,
    String tokenType,
    int expiresIn,
    String? refreshToken,
    int refreshExpiresIn,
    String? csrfToken,
    String deviceId,
  });

  $UserCopyWith<$Res> get user;
}

/// @nodoc
class _$AuthSessionCopyWithImpl<$Res> implements $AuthSessionCopyWith<$Res> {
  _$AuthSessionCopyWithImpl(this._self, this._then);

  final AuthSession _self;
  final $Res Function(AuthSession) _then;

  /// Create a copy of AuthSession
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? user = null,
    Object? isNewUser = null,
    Object? accessToken = null,
    Object? tokenType = null,
    Object? expiresIn = null,
    Object? refreshToken = freezed,
    Object? refreshExpiresIn = null,
    Object? csrfToken = freezed,
    Object? deviceId = null,
  }) {
    return _then(
      AuthSession(
        user: null == user
            ? _self.user
            : user // ignore: cast_nullable_to_non_nullable
                  as User,
        isNewUser: null == isNewUser
            ? _self.isNewUser
            : isNewUser // ignore: cast_nullable_to_non_nullable
                  as bool,
        accessToken: null == accessToken
            ? _self.accessToken
            : accessToken // ignore: cast_nullable_to_non_nullable
                  as String,
        tokenType: null == tokenType
            ? _self.tokenType
            : tokenType // ignore: cast_nullable_to_non_nullable
                  as String,
        expiresIn: null == expiresIn
            ? _self.expiresIn
            : expiresIn // ignore: cast_nullable_to_non_nullable
                  as int,
        refreshToken: freezed == refreshToken
            ? _self.refreshToken
            : refreshToken // ignore: cast_nullable_to_non_nullable
                  as String?,
        refreshExpiresIn: null == refreshExpiresIn
            ? _self.refreshExpiresIn
            : refreshExpiresIn // ignore: cast_nullable_to_non_nullable
                  as int,
        csrfToken: freezed == csrfToken
            ? _self.csrfToken
            : csrfToken // ignore: cast_nullable_to_non_nullable
                  as String?,
        deviceId: null == deviceId
            ? _self.deviceId
            : deviceId // ignore: cast_nullable_to_non_nullable
                  as String,
      ),
    );
  }

  /// Create a copy of AuthSession
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $UserCopyWith<$Res> get user {
    return $UserCopyWith<$Res>(_self.user, (value) {
      return _then(_self.copyWith(user: value));
    });
  }
}

/// Adds pattern-matching-related methods to [AuthSession].
extension AuthSessionPatterns on AuthSession {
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

  @optionalTypeArgs
  TResult maybeMap<TResult extends Object?>(
    TResult Function(_AuthSession value)? $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _AuthSession() when $default != null:
        return $default(_that);
      case _:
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

  @optionalTypeArgs
  TResult map<TResult extends Object?>(
    TResult Function(_AuthSession value) $default,
  ) {
    final _that = this;
    switch (_that) {
      case _AuthSession():
        return $default(_that);
      case _:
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

  @optionalTypeArgs
  TResult? mapOrNull<TResult extends Object?>(
    TResult? Function(_AuthSession value)? $default,
  ) {
    final _that = this;
    switch (_that) {
      case _AuthSession() when $default != null:
        return $default(_that);
      case _:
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

  @optionalTypeArgs
  TResult maybeWhen<TResult extends Object?>(
    TResult Function(
      User user,
      bool isNewUser,
      String accessToken,
      String tokenType,
      int expiresIn,
      String? refreshToken,
      int refreshExpiresIn,
      String? csrfToken,
      String deviceId,
    )?
    $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _AuthSession() when $default != null:
        return $default(
          _that.user,
          _that.isNewUser,
          _that.accessToken,
          _that.tokenType,
          _that.expiresIn,
          _that.refreshToken,
          _that.refreshExpiresIn,
          _that.csrfToken,
          _that.deviceId,
        );
      case _:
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

  @optionalTypeArgs
  TResult when<TResult extends Object?>(
    TResult Function(
      User user,
      bool isNewUser,
      String accessToken,
      String tokenType,
      int expiresIn,
      String? refreshToken,
      int refreshExpiresIn,
      String? csrfToken,
      String deviceId,
    )
    $default,
  ) {
    final _that = this;
    switch (_that) {
      case _AuthSession():
        return $default(
          _that.user,
          _that.isNewUser,
          _that.accessToken,
          _that.tokenType,
          _that.expiresIn,
          _that.refreshToken,
          _that.refreshExpiresIn,
          _that.csrfToken,
          _that.deviceId,
        );
      case _:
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

  @optionalTypeArgs
  TResult? whenOrNull<TResult extends Object?>(
    TResult? Function(
      User user,
      bool isNewUser,
      String accessToken,
      String tokenType,
      int expiresIn,
      String? refreshToken,
      int refreshExpiresIn,
      String? csrfToken,
      String deviceId,
    )?
    $default,
  ) {
    final _that = this;
    switch (_that) {
      case _AuthSession() when $default != null:
        return $default(
          _that.user,
          _that.isNewUser,
          _that.accessToken,
          _that.tokenType,
          _that.expiresIn,
          _that.refreshToken,
          _that.refreshExpiresIn,
          _that.csrfToken,
          _that.deviceId,
        );
      case _:
        return null;
    }
  }
}

/// @nodoc
@JsonSerializable()
class _AuthSession implements AuthSession {
  const _AuthSession({
    required this.user,
    this.isNewUser = false,
    required this.accessToken,
    this.tokenType = 'Bearer',
    required this.expiresIn,
    this.refreshToken,
    required this.refreshExpiresIn,
    this.csrfToken,
    required this.deviceId,
  });
  factory _AuthSession.fromJson(Map<String, dynamic> json) =>
      _$AuthSessionFromJson(json);

  @override
  final User user;

  /// True when this sign-in created the account.
  @override
  @JsonKey()
  final bool isNewUser;
  @override
  final String accessToken;
  @override
  @JsonKey()
  final String tokenType;

  /// Access token lifetime in seconds.
  @override
  final int expiresIn;

  /// Present for non-browser clients only.
  @override
  final String? refreshToken;
  @override
  final int refreshExpiresIn;

  /// Double-submit CSRF token for browser clients.
  @override
  final String? csrfToken;
  @override
  final String deviceId;

  /// Create a copy of AuthSession
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  _$AuthSessionCopyWith<_AuthSession> get copyWith =>
      __$AuthSessionCopyWithImpl<_AuthSession>(this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$AuthSessionToJson(this);
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _AuthSession &&
            (identical(other.user, user) || other.user == user) &&
            (identical(other.isNewUser, isNewUser) ||
                other.isNewUser == isNewUser) &&
            (identical(other.accessToken, accessToken) ||
                other.accessToken == accessToken) &&
            (identical(other.tokenType, tokenType) ||
                other.tokenType == tokenType) &&
            (identical(other.expiresIn, expiresIn) ||
                other.expiresIn == expiresIn) &&
            (identical(other.refreshToken, refreshToken) ||
                other.refreshToken == refreshToken) &&
            (identical(other.refreshExpiresIn, refreshExpiresIn) ||
                other.refreshExpiresIn == refreshExpiresIn) &&
            (identical(other.csrfToken, csrfToken) ||
                other.csrfToken == csrfToken) &&
            (identical(other.deviceId, deviceId) ||
                other.deviceId == deviceId));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode {
    return Object.hash(
      runtimeType,
      user,
      isNewUser,
      accessToken,
      tokenType,
      expiresIn,
      refreshToken,
      refreshExpiresIn,
      csrfToken,
      deviceId,
    );
  }

  @override
  String toString() {
    return 'AuthSession(user: $user, isNewUser: $isNewUser, accessToken: $accessToken, tokenType: $tokenType, expiresIn: $expiresIn, refreshToken: $refreshToken, refreshExpiresIn: $refreshExpiresIn, csrfToken: $csrfToken, deviceId: $deviceId)';
  }
}

/// @nodoc
abstract mixin class _$AuthSessionCopyWith<$Res>
    implements $AuthSessionCopyWith<$Res> {
  factory _$AuthSessionCopyWith(
    _AuthSession value,
    $Res Function(_AuthSession) _then,
  ) = __$AuthSessionCopyWithImpl;
  @override
  @useResult
  $Res call({
    User user,
    bool isNewUser,
    String accessToken,
    String tokenType,
    int expiresIn,
    String? refreshToken,
    int refreshExpiresIn,
    String? csrfToken,
    String deviceId,
  });

  @override
  $UserCopyWith<$Res> get user;
}

/// @nodoc
class __$AuthSessionCopyWithImpl<$Res> implements _$AuthSessionCopyWith<$Res> {
  __$AuthSessionCopyWithImpl(this._self, this._then);

  final _AuthSession _self;
  final $Res Function(_AuthSession) _then;

  /// Create a copy of AuthSession
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $Res call({
    Object? user = null,
    Object? isNewUser = null,
    Object? accessToken = null,
    Object? tokenType = null,
    Object? expiresIn = null,
    Object? refreshToken = freezed,
    Object? refreshExpiresIn = null,
    Object? csrfToken = freezed,
    Object? deviceId = null,
  }) {
    return _then(
      _AuthSession(
        user: null == user
            ? _self.user
            : user // ignore: cast_nullable_to_non_nullable
                  as User,
        isNewUser: null == isNewUser
            ? _self.isNewUser
            : isNewUser // ignore: cast_nullable_to_non_nullable
                  as bool,
        accessToken: null == accessToken
            ? _self.accessToken
            : accessToken // ignore: cast_nullable_to_non_nullable
                  as String,
        tokenType: null == tokenType
            ? _self.tokenType
            : tokenType // ignore: cast_nullable_to_non_nullable
                  as String,
        expiresIn: null == expiresIn
            ? _self.expiresIn
            : expiresIn // ignore: cast_nullable_to_non_nullable
                  as int,
        refreshToken: freezed == refreshToken
            ? _self.refreshToken
            : refreshToken // ignore: cast_nullable_to_non_nullable
                  as String?,
        refreshExpiresIn: null == refreshExpiresIn
            ? _self.refreshExpiresIn
            : refreshExpiresIn // ignore: cast_nullable_to_non_nullable
                  as int,
        csrfToken: freezed == csrfToken
            ? _self.csrfToken
            : csrfToken // ignore: cast_nullable_to_non_nullable
                  as String?,
        deviceId: null == deviceId
            ? _self.deviceId
            : deviceId // ignore: cast_nullable_to_non_nullable
                  as String,
      ),
    );
  }

  /// Create a copy of AuthSession
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $UserCopyWith<$Res> get user {
    return $UserCopyWith<$Res>(_self.user, (value) {
      return _then(_self.copyWith(user: value));
    });
  }
}

/// @nodoc
mixin _$TokenPair {
  String get accessToken;
  String get tokenType;
  int get expiresIn;
  String? get refreshToken;
  int get refreshExpiresIn;
  String? get csrfToken;

  /// Create a copy of TokenPair
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $TokenPairCopyWith<TokenPair> get copyWith =>
      _$TokenPairCopyWithImpl<TokenPair>(this as TokenPair, _$identity);

  /// Serializes this TokenPair to a JSON map.
  Map<String, dynamic> toJson();

  @override
  bool operator ==(Object other) {
    final _this = this as TokenPair;
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is TokenPair &&
            (identical(other.accessToken, _this.accessToken) ||
                other.accessToken == _this.accessToken) &&
            (identical(other.tokenType, _this.tokenType) ||
                other.tokenType == _this.tokenType) &&
            (identical(other.expiresIn, _this.expiresIn) ||
                other.expiresIn == _this.expiresIn) &&
            (identical(other.refreshToken, _this.refreshToken) ||
                other.refreshToken == _this.refreshToken) &&
            (identical(other.refreshExpiresIn, _this.refreshExpiresIn) ||
                other.refreshExpiresIn == _this.refreshExpiresIn) &&
            (identical(other.csrfToken, _this.csrfToken) ||
                other.csrfToken == _this.csrfToken));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode {
    final _this = this as TokenPair;
    return Object.hash(
      runtimeType,
      _this.accessToken,
      _this.tokenType,
      _this.expiresIn,
      _this.refreshToken,
      _this.refreshExpiresIn,
      _this.csrfToken,
    );
  }

  @override
  String toString() {
    final _this = this as TokenPair;
    return 'TokenPair(accessToken: ${_this.accessToken}, tokenType: ${_this.tokenType}, expiresIn: ${_this.expiresIn}, refreshToken: ${_this.refreshToken}, refreshExpiresIn: ${_this.refreshExpiresIn}, csrfToken: ${_this.csrfToken})';
  }
}

/// @nodoc
abstract mixin class $TokenPairCopyWith<$Res> {
  factory $TokenPairCopyWith(TokenPair value, $Res Function(TokenPair) _then) =
      _$TokenPairCopyWithImpl;
  @useResult
  $Res call({
    String accessToken,
    String tokenType,
    int expiresIn,
    String? refreshToken,
    int refreshExpiresIn,
    String? csrfToken,
  });
}

/// @nodoc
class _$TokenPairCopyWithImpl<$Res> implements $TokenPairCopyWith<$Res> {
  _$TokenPairCopyWithImpl(this._self, this._then);

  final TokenPair _self;
  final $Res Function(TokenPair) _then;

  /// Create a copy of TokenPair
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? accessToken = null,
    Object? tokenType = null,
    Object? expiresIn = null,
    Object? refreshToken = freezed,
    Object? refreshExpiresIn = null,
    Object? csrfToken = freezed,
  }) {
    return _then(
      TokenPair(
        accessToken: null == accessToken
            ? _self.accessToken
            : accessToken // ignore: cast_nullable_to_non_nullable
                  as String,
        tokenType: null == tokenType
            ? _self.tokenType
            : tokenType // ignore: cast_nullable_to_non_nullable
                  as String,
        expiresIn: null == expiresIn
            ? _self.expiresIn
            : expiresIn // ignore: cast_nullable_to_non_nullable
                  as int,
        refreshToken: freezed == refreshToken
            ? _self.refreshToken
            : refreshToken // ignore: cast_nullable_to_non_nullable
                  as String?,
        refreshExpiresIn: null == refreshExpiresIn
            ? _self.refreshExpiresIn
            : refreshExpiresIn // ignore: cast_nullable_to_non_nullable
                  as int,
        csrfToken: freezed == csrfToken
            ? _self.csrfToken
            : csrfToken // ignore: cast_nullable_to_non_nullable
                  as String?,
      ),
    );
  }
}

/// Adds pattern-matching-related methods to [TokenPair].
extension TokenPairPatterns on TokenPair {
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

  @optionalTypeArgs
  TResult maybeMap<TResult extends Object?>(
    TResult Function(_TokenPair value)? $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _TokenPair() when $default != null:
        return $default(_that);
      case _:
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

  @optionalTypeArgs
  TResult map<TResult extends Object?>(
    TResult Function(_TokenPair value) $default,
  ) {
    final _that = this;
    switch (_that) {
      case _TokenPair():
        return $default(_that);
      case _:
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

  @optionalTypeArgs
  TResult? mapOrNull<TResult extends Object?>(
    TResult? Function(_TokenPair value)? $default,
  ) {
    final _that = this;
    switch (_that) {
      case _TokenPair() when $default != null:
        return $default(_that);
      case _:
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

  @optionalTypeArgs
  TResult maybeWhen<TResult extends Object?>(
    TResult Function(
      String accessToken,
      String tokenType,
      int expiresIn,
      String? refreshToken,
      int refreshExpiresIn,
      String? csrfToken,
    )?
    $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _TokenPair() when $default != null:
        return $default(
          _that.accessToken,
          _that.tokenType,
          _that.expiresIn,
          _that.refreshToken,
          _that.refreshExpiresIn,
          _that.csrfToken,
        );
      case _:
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

  @optionalTypeArgs
  TResult when<TResult extends Object?>(
    TResult Function(
      String accessToken,
      String tokenType,
      int expiresIn,
      String? refreshToken,
      int refreshExpiresIn,
      String? csrfToken,
    )
    $default,
  ) {
    final _that = this;
    switch (_that) {
      case _TokenPair():
        return $default(
          _that.accessToken,
          _that.tokenType,
          _that.expiresIn,
          _that.refreshToken,
          _that.refreshExpiresIn,
          _that.csrfToken,
        );
      case _:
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

  @optionalTypeArgs
  TResult? whenOrNull<TResult extends Object?>(
    TResult? Function(
      String accessToken,
      String tokenType,
      int expiresIn,
      String? refreshToken,
      int refreshExpiresIn,
      String? csrfToken,
    )?
    $default,
  ) {
    final _that = this;
    switch (_that) {
      case _TokenPair() when $default != null:
        return $default(
          _that.accessToken,
          _that.tokenType,
          _that.expiresIn,
          _that.refreshToken,
          _that.refreshExpiresIn,
          _that.csrfToken,
        );
      case _:
        return null;
    }
  }
}

/// @nodoc
@JsonSerializable()
class _TokenPair implements TokenPair {
  const _TokenPair({
    required this.accessToken,
    this.tokenType = 'Bearer',
    required this.expiresIn,
    this.refreshToken,
    required this.refreshExpiresIn,
    this.csrfToken,
  });
  factory _TokenPair.fromJson(Map<String, dynamic> json) =>
      _$TokenPairFromJson(json);

  @override
  final String accessToken;
  @override
  @JsonKey()
  final String tokenType;
  @override
  final int expiresIn;
  @override
  final String? refreshToken;
  @override
  final int refreshExpiresIn;
  @override
  final String? csrfToken;

  /// Create a copy of TokenPair
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  _$TokenPairCopyWith<_TokenPair> get copyWith =>
      __$TokenPairCopyWithImpl<_TokenPair>(this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$TokenPairToJson(this);
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _TokenPair &&
            (identical(other.accessToken, accessToken) ||
                other.accessToken == accessToken) &&
            (identical(other.tokenType, tokenType) ||
                other.tokenType == tokenType) &&
            (identical(other.expiresIn, expiresIn) ||
                other.expiresIn == expiresIn) &&
            (identical(other.refreshToken, refreshToken) ||
                other.refreshToken == refreshToken) &&
            (identical(other.refreshExpiresIn, refreshExpiresIn) ||
                other.refreshExpiresIn == refreshExpiresIn) &&
            (identical(other.csrfToken, csrfToken) ||
                other.csrfToken == csrfToken));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode {
    return Object.hash(
      runtimeType,
      accessToken,
      tokenType,
      expiresIn,
      refreshToken,
      refreshExpiresIn,
      csrfToken,
    );
  }

  @override
  String toString() {
    return 'TokenPair(accessToken: $accessToken, tokenType: $tokenType, expiresIn: $expiresIn, refreshToken: $refreshToken, refreshExpiresIn: $refreshExpiresIn, csrfToken: $csrfToken)';
  }
}

/// @nodoc
abstract mixin class _$TokenPairCopyWith<$Res>
    implements $TokenPairCopyWith<$Res> {
  factory _$TokenPairCopyWith(
    _TokenPair value,
    $Res Function(_TokenPair) _then,
  ) = __$TokenPairCopyWithImpl;
  @override
  @useResult
  $Res call({
    String accessToken,
    String tokenType,
    int expiresIn,
    String? refreshToken,
    int refreshExpiresIn,
    String? csrfToken,
  });
}

/// @nodoc
class __$TokenPairCopyWithImpl<$Res> implements _$TokenPairCopyWith<$Res> {
  __$TokenPairCopyWithImpl(this._self, this._then);

  final _TokenPair _self;
  final $Res Function(_TokenPair) _then;

  /// Create a copy of TokenPair
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $Res call({
    Object? accessToken = null,
    Object? tokenType = null,
    Object? expiresIn = null,
    Object? refreshToken = freezed,
    Object? refreshExpiresIn = null,
    Object? csrfToken = freezed,
  }) {
    return _then(
      _TokenPair(
        accessToken: null == accessToken
            ? _self.accessToken
            : accessToken // ignore: cast_nullable_to_non_nullable
                  as String,
        tokenType: null == tokenType
            ? _self.tokenType
            : tokenType // ignore: cast_nullable_to_non_nullable
                  as String,
        expiresIn: null == expiresIn
            ? _self.expiresIn
            : expiresIn // ignore: cast_nullable_to_non_nullable
                  as int,
        refreshToken: freezed == refreshToken
            ? _self.refreshToken
            : refreshToken // ignore: cast_nullable_to_non_nullable
                  as String?,
        refreshExpiresIn: null == refreshExpiresIn
            ? _self.refreshExpiresIn
            : refreshExpiresIn // ignore: cast_nullable_to_non_nullable
                  as int,
        csrfToken: freezed == csrfToken
            ? _self.csrfToken
            : csrfToken // ignore: cast_nullable_to_non_nullable
                  as String?,
      ),
    );
  }
}

/// @nodoc
mixin _$PageMeta {
  int get page;
  int get perPage;
  int get total;
  int get totalPages;

  /// Create a copy of PageMeta
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $PageMetaCopyWith<PageMeta> get copyWith =>
      _$PageMetaCopyWithImpl<PageMeta>(this as PageMeta, _$identity);

  /// Serializes this PageMeta to a JSON map.
  Map<String, dynamic> toJson();

  @override
  bool operator ==(Object other) {
    final _this = this as PageMeta;
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is PageMeta &&
            (identical(other.page, _this.page) || other.page == _this.page) &&
            (identical(other.perPage, _this.perPage) ||
                other.perPage == _this.perPage) &&
            (identical(other.total, _this.total) ||
                other.total == _this.total) &&
            (identical(other.totalPages, _this.totalPages) ||
                other.totalPages == _this.totalPages));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode {
    final _this = this as PageMeta;
    return Object.hash(
      runtimeType,
      _this.page,
      _this.perPage,
      _this.total,
      _this.totalPages,
    );
  }

  @override
  String toString() {
    final _this = this as PageMeta;
    return 'PageMeta(page: ${_this.page}, perPage: ${_this.perPage}, total: ${_this.total}, totalPages: ${_this.totalPages})';
  }
}

/// @nodoc
abstract mixin class $PageMetaCopyWith<$Res> {
  factory $PageMetaCopyWith(PageMeta value, $Res Function(PageMeta) _then) =
      _$PageMetaCopyWithImpl;
  @useResult
  $Res call({int page, int perPage, int total, int totalPages});
}

/// @nodoc
class _$PageMetaCopyWithImpl<$Res> implements $PageMetaCopyWith<$Res> {
  _$PageMetaCopyWithImpl(this._self, this._then);

  final PageMeta _self;
  final $Res Function(PageMeta) _then;

  /// Create a copy of PageMeta
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? page = null,
    Object? perPage = null,
    Object? total = null,
    Object? totalPages = null,
  }) {
    return _then(
      PageMeta(
        page: null == page
            ? _self.page
            : page // ignore: cast_nullable_to_non_nullable
                  as int,
        perPage: null == perPage
            ? _self.perPage
            : perPage // ignore: cast_nullable_to_non_nullable
                  as int,
        total: null == total
            ? _self.total
            : total // ignore: cast_nullable_to_non_nullable
                  as int,
        totalPages: null == totalPages
            ? _self.totalPages
            : totalPages // ignore: cast_nullable_to_non_nullable
                  as int,
      ),
    );
  }
}

/// Adds pattern-matching-related methods to [PageMeta].
extension PageMetaPatterns on PageMeta {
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

  @optionalTypeArgs
  TResult maybeMap<TResult extends Object?>(
    TResult Function(_PageMeta value)? $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _PageMeta() when $default != null:
        return $default(_that);
      case _:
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

  @optionalTypeArgs
  TResult map<TResult extends Object?>(
    TResult Function(_PageMeta value) $default,
  ) {
    final _that = this;
    switch (_that) {
      case _PageMeta():
        return $default(_that);
      case _:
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

  @optionalTypeArgs
  TResult? mapOrNull<TResult extends Object?>(
    TResult? Function(_PageMeta value)? $default,
  ) {
    final _that = this;
    switch (_that) {
      case _PageMeta() when $default != null:
        return $default(_that);
      case _:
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

  @optionalTypeArgs
  TResult maybeWhen<TResult extends Object?>(
    TResult Function(int page, int perPage, int total, int totalPages)?
    $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _PageMeta() when $default != null:
        return $default(
          _that.page,
          _that.perPage,
          _that.total,
          _that.totalPages,
        );
      case _:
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

  @optionalTypeArgs
  TResult when<TResult extends Object?>(
    TResult Function(int page, int perPage, int total, int totalPages) $default,
  ) {
    final _that = this;
    switch (_that) {
      case _PageMeta():
        return $default(
          _that.page,
          _that.perPage,
          _that.total,
          _that.totalPages,
        );
      case _:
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

  @optionalTypeArgs
  TResult? whenOrNull<TResult extends Object?>(
    TResult? Function(int page, int perPage, int total, int totalPages)?
    $default,
  ) {
    final _that = this;
    switch (_that) {
      case _PageMeta() when $default != null:
        return $default(
          _that.page,
          _that.perPage,
          _that.total,
          _that.totalPages,
        );
      case _:
        return null;
    }
  }
}

/// @nodoc
@JsonSerializable()
class _PageMeta extends PageMeta {
  const _PageMeta({
    required this.page,
    required this.perPage,
    required this.total,
    required this.totalPages,
  }) : super._();
  factory _PageMeta.fromJson(Map<String, dynamic> json) =>
      _$PageMetaFromJson(json);

  @override
  final int page;
  @override
  final int perPage;
  @override
  final int total;
  @override
  final int totalPages;

  /// Create a copy of PageMeta
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  _$PageMetaCopyWith<_PageMeta> get copyWith =>
      __$PageMetaCopyWithImpl<_PageMeta>(this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$PageMetaToJson(this);
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _PageMeta &&
            (identical(other.page, page) || other.page == page) &&
            (identical(other.perPage, perPage) || other.perPage == perPage) &&
            (identical(other.total, total) || other.total == total) &&
            (identical(other.totalPages, totalPages) ||
                other.totalPages == totalPages));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode {
    return Object.hash(runtimeType, page, perPage, total, totalPages);
  }

  @override
  String toString() {
    return 'PageMeta(page: $page, perPage: $perPage, total: $total, totalPages: $totalPages)';
  }
}

/// @nodoc
abstract mixin class _$PageMetaCopyWith<$Res>
    implements $PageMetaCopyWith<$Res> {
  factory _$PageMetaCopyWith(_PageMeta value, $Res Function(_PageMeta) _then) =
      __$PageMetaCopyWithImpl;
  @override
  @useResult
  $Res call({int page, int perPage, int total, int totalPages});
}

/// @nodoc
class __$PageMetaCopyWithImpl<$Res> implements _$PageMetaCopyWith<$Res> {
  __$PageMetaCopyWithImpl(this._self, this._then);

  final _PageMeta _self;
  final $Res Function(_PageMeta) _then;

  /// Create a copy of PageMeta
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $Res call({
    Object? page = null,
    Object? perPage = null,
    Object? total = null,
    Object? totalPages = null,
  }) {
    return _then(
      _PageMeta(
        page: null == page
            ? _self.page
            : page // ignore: cast_nullable_to_non_nullable
                  as int,
        perPage: null == perPage
            ? _self.perPage
            : perPage // ignore: cast_nullable_to_non_nullable
                  as int,
        total: null == total
            ? _self.total
            : total // ignore: cast_nullable_to_non_nullable
                  as int,
        totalPages: null == totalPages
            ? _self.totalPages
            : totalPages // ignore: cast_nullable_to_non_nullable
                  as int,
      ),
    );
  }
}
