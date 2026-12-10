// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'playback.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$PlaybackContext {
  @JsonKey(name: 'type')
  ContextType get kind;

  /// Album/artist/chart seokey or a Resonance playlist UUID.
  String? get id;

  /// Create a copy of PlaybackContext
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $PlaybackContextCopyWith<PlaybackContext> get copyWith =>
      _$PlaybackContextCopyWithImpl<PlaybackContext>(
        this as PlaybackContext,
        _$identity,
      );

  /// Serializes this PlaybackContext to a JSON map.
  Map<String, dynamic> toJson();

  @override
  bool operator ==(Object other) {
    final _this = this as PlaybackContext;
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is PlaybackContext &&
            (identical(other.kind, _this.kind) || other.kind == _this.kind) &&
            (identical(other.id, _this.id) || other.id == _this.id));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode {
    final _this = this as PlaybackContext;
    return Object.hash(runtimeType, _this.kind, _this.id);
  }

  @override
  String toString() {
    final _this = this as PlaybackContext;
    return 'PlaybackContext(kind: ${_this.kind}, id: ${_this.id})';
  }
}

/// @nodoc
abstract mixin class $PlaybackContextCopyWith<$Res> {
  factory $PlaybackContextCopyWith(
    PlaybackContext value,
    $Res Function(PlaybackContext) _then,
  ) = _$PlaybackContextCopyWithImpl;
  @useResult
  $Res call({@JsonKey(name: 'type') ContextType kind, String? id});
}

/// @nodoc
class _$PlaybackContextCopyWithImpl<$Res>
    implements $PlaybackContextCopyWith<$Res> {
  _$PlaybackContextCopyWithImpl(this._self, this._then);

  final PlaybackContext _self;
  final $Res Function(PlaybackContext) _then;

  /// Create a copy of PlaybackContext
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({Object? kind = null, Object? id = freezed}) {
    return _then(
      PlaybackContext(
        kind: null == kind
            ? _self.kind
            : kind // ignore: cast_nullable_to_non_nullable
                  as ContextType,
        id: freezed == id
            ? _self.id
            : id // ignore: cast_nullable_to_non_nullable
                  as String?,
      ),
    );
  }
}

/// Adds pattern-matching-related methods to [PlaybackContext].
extension PlaybackContextPatterns on PlaybackContext {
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
    TResult Function(_PlaybackContext value)? $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _PlaybackContext() when $default != null:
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
    TResult Function(_PlaybackContext value) $default,
  ) {
    final _that = this;
    switch (_that) {
      case _PlaybackContext():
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
    TResult? Function(_PlaybackContext value)? $default,
  ) {
    final _that = this;
    switch (_that) {
      case _PlaybackContext() when $default != null:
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
    TResult Function(@JsonKey(name: 'type') ContextType kind, String? id)?
    $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _PlaybackContext() when $default != null:
        return $default(_that.kind, _that.id);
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
    TResult Function(@JsonKey(name: 'type') ContextType kind, String? id)
    $default,
  ) {
    final _that = this;
    switch (_that) {
      case _PlaybackContext():
        return $default(_that.kind, _that.id);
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
    TResult? Function(@JsonKey(name: 'type') ContextType kind, String? id)?
    $default,
  ) {
    final _that = this;
    switch (_that) {
      case _PlaybackContext() when $default != null:
        return $default(_that.kind, _that.id);
      case _:
        return null;
    }
  }
}

/// @nodoc
@JsonSerializable()
class _PlaybackContext implements PlaybackContext {
  const _PlaybackContext({@JsonKey(name: 'type') required this.kind, this.id});
  factory _PlaybackContext.fromJson(Map<String, dynamic> json) =>
      _$PlaybackContextFromJson(json);

  @override
  @JsonKey(name: 'type')
  final ContextType kind;

  /// Album/artist/chart seokey or a Resonance playlist UUID.
  @override
  final String? id;

  /// Create a copy of PlaybackContext
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  _$PlaybackContextCopyWith<_PlaybackContext> get copyWith =>
      __$PlaybackContextCopyWithImpl<_PlaybackContext>(this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$PlaybackContextToJson(this);
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _PlaybackContext &&
            (identical(other.kind, kind) || other.kind == kind) &&
            (identical(other.id, id) || other.id == id));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode {
    return Object.hash(runtimeType, kind, id);
  }

  @override
  String toString() {
    return 'PlaybackContext(kind: $kind, id: $id)';
  }
}

/// @nodoc
abstract mixin class _$PlaybackContextCopyWith<$Res>
    implements $PlaybackContextCopyWith<$Res> {
  factory _$PlaybackContextCopyWith(
    _PlaybackContext value,
    $Res Function(_PlaybackContext) _then,
  ) = __$PlaybackContextCopyWithImpl;
  @override
  @useResult
  $Res call({@JsonKey(name: 'type') ContextType kind, String? id});
}

/// @nodoc
class __$PlaybackContextCopyWithImpl<$Res>
    implements _$PlaybackContextCopyWith<$Res> {
  __$PlaybackContextCopyWithImpl(this._self, this._then);

  final _PlaybackContext _self;
  final $Res Function(_PlaybackContext) _then;

  /// Create a copy of PlaybackContext
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $Res call({Object? kind = null, Object? id = freezed}) {
    return _then(
      _PlaybackContext(
        kind: null == kind
            ? _self.kind
            : kind // ignore: cast_nullable_to_non_nullable
                  as ContextType,
        id: freezed == id
            ? _self.id
            : id // ignore: cast_nullable_to_non_nullable
                  as String?,
      ),
    );
  }
}

/// @nodoc
mixin _$PlaybackAvailability {
  bool get available;

  /// `playback_disabled`, `not_licensed`, `media_origin_unavailable`,
  /// `song_unavailable`.
  String? get reason;
  String? get message;
  List<Quality> get qualities;

  /// Create a copy of PlaybackAvailability
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $PlaybackAvailabilityCopyWith<PlaybackAvailability> get copyWith =>
      _$PlaybackAvailabilityCopyWithImpl<PlaybackAvailability>(
        this as PlaybackAvailability,
        _$identity,
      );

  /// Serializes this PlaybackAvailability to a JSON map.
  Map<String, dynamic> toJson();

  @override
  bool operator ==(Object other) {
    final _this = this as PlaybackAvailability;
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is PlaybackAvailability &&
            (identical(other.available, _this.available) ||
                other.available == _this.available) &&
            (identical(other.reason, _this.reason) ||
                other.reason == _this.reason) &&
            (identical(other.message, _this.message) ||
                other.message == _this.message) &&
            const DeepCollectionEquality().equals(
              other.qualities,
              _this.qualities,
            ));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode {
    final _this = this as PlaybackAvailability;
    return Object.hash(
      runtimeType,
      _this.available,
      _this.reason,
      _this.message,
      const DeepCollectionEquality().hash(_this.qualities),
    );
  }

  @override
  String toString() {
    final _this = this as PlaybackAvailability;
    return 'PlaybackAvailability(available: ${_this.available}, reason: ${_this.reason}, message: ${_this.message}, qualities: ${_this.qualities})';
  }
}

/// @nodoc
abstract mixin class $PlaybackAvailabilityCopyWith<$Res> {
  factory $PlaybackAvailabilityCopyWith(
    PlaybackAvailability value,
    $Res Function(PlaybackAvailability) _then,
  ) = _$PlaybackAvailabilityCopyWithImpl;
  @useResult
  $Res call({
    bool available,
    String? reason,
    String? message,
    List<Quality> qualities,
  });
}

/// @nodoc
class _$PlaybackAvailabilityCopyWithImpl<$Res>
    implements $PlaybackAvailabilityCopyWith<$Res> {
  _$PlaybackAvailabilityCopyWithImpl(this._self, this._then);

  final PlaybackAvailability _self;
  final $Res Function(PlaybackAvailability) _then;

  /// Create a copy of PlaybackAvailability
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? available = null,
    Object? reason = freezed,
    Object? message = freezed,
    Object? qualities = null,
  }) {
    return _then(
      PlaybackAvailability(
        available: null == available
            ? _self.available
            : available // ignore: cast_nullable_to_non_nullable
                  as bool,
        reason: freezed == reason
            ? _self.reason
            : reason // ignore: cast_nullable_to_non_nullable
                  as String?,
        message: freezed == message
            ? _self.message
            : message // ignore: cast_nullable_to_non_nullable
                  as String?,
        qualities: null == qualities
            ? _self.qualities
            : qualities // ignore: cast_nullable_to_non_nullable
                  as List<Quality>,
      ),
    );
  }
}

/// Adds pattern-matching-related methods to [PlaybackAvailability].
extension PlaybackAvailabilityPatterns on PlaybackAvailability {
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
    TResult Function(_PlaybackAvailability value)? $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _PlaybackAvailability() when $default != null:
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
    TResult Function(_PlaybackAvailability value) $default,
  ) {
    final _that = this;
    switch (_that) {
      case _PlaybackAvailability():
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
    TResult? Function(_PlaybackAvailability value)? $default,
  ) {
    final _that = this;
    switch (_that) {
      case _PlaybackAvailability() when $default != null:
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
      bool available,
      String? reason,
      String? message,
      List<Quality> qualities,
    )?
    $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _PlaybackAvailability() when $default != null:
        return $default(
          _that.available,
          _that.reason,
          _that.message,
          _that.qualities,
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
      bool available,
      String? reason,
      String? message,
      List<Quality> qualities,
    )
    $default,
  ) {
    final _that = this;
    switch (_that) {
      case _PlaybackAvailability():
        return $default(
          _that.available,
          _that.reason,
          _that.message,
          _that.qualities,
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
      bool available,
      String? reason,
      String? message,
      List<Quality> qualities,
    )?
    $default,
  ) {
    final _that = this;
    switch (_that) {
      case _PlaybackAvailability() when $default != null:
        return $default(
          _that.available,
          _that.reason,
          _that.message,
          _that.qualities,
        );
      case _:
        return null;
    }
  }
}

/// @nodoc
@JsonSerializable()
class _PlaybackAvailability implements PlaybackAvailability {
  const _PlaybackAvailability({
    required this.available,
    this.reason,
    this.message,
    List<Quality> qualities = const <Quality>[],
  }) : _qualities = qualities;
  factory _PlaybackAvailability.fromJson(Map<String, dynamic> json) =>
      _$PlaybackAvailabilityFromJson(json);

  @override
  final bool available;

  /// `playback_disabled`, `not_licensed`, `media_origin_unavailable`,
  /// `song_unavailable`.
  @override
  final String? reason;
  @override
  final String? message;
  final List<Quality> _qualities;
  @override
  @JsonKey()
  List<Quality> get qualities {
    if (_qualities is EqualUnmodifiableListView) return _qualities;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_qualities);
  }

  /// Create a copy of PlaybackAvailability
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  _$PlaybackAvailabilityCopyWith<_PlaybackAvailability> get copyWith =>
      __$PlaybackAvailabilityCopyWithImpl<_PlaybackAvailability>(
        this,
        _$identity,
      );

  @override
  Map<String, dynamic> toJson() {
    return _$PlaybackAvailabilityToJson(this);
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _PlaybackAvailability &&
            (identical(other.available, available) ||
                other.available == available) &&
            (identical(other.reason, reason) || other.reason == reason) &&
            (identical(other.message, message) || other.message == message) &&
            const DeepCollectionEquality().equals(other.qualities, _qualities));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode {
    return Object.hash(
      runtimeType,
      available,
      reason,
      message,
      const DeepCollectionEquality().hash(_qualities),
    );
  }

  @override
  String toString() {
    return 'PlaybackAvailability(available: $available, reason: $reason, message: $message, qualities: $qualities)';
  }
}

/// @nodoc
abstract mixin class _$PlaybackAvailabilityCopyWith<$Res>
    implements $PlaybackAvailabilityCopyWith<$Res> {
  factory _$PlaybackAvailabilityCopyWith(
    _PlaybackAvailability value,
    $Res Function(_PlaybackAvailability) _then,
  ) = __$PlaybackAvailabilityCopyWithImpl;
  @override
  @useResult
  $Res call({
    bool available,
    String? reason,
    String? message,
    List<Quality> qualities,
  });
}

/// @nodoc
class __$PlaybackAvailabilityCopyWithImpl<$Res>
    implements _$PlaybackAvailabilityCopyWith<$Res> {
  __$PlaybackAvailabilityCopyWithImpl(this._self, this._then);

  final _PlaybackAvailability _self;
  final $Res Function(_PlaybackAvailability) _then;

  /// Create a copy of PlaybackAvailability
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $Res call({
    Object? available = null,
    Object? reason = freezed,
    Object? message = freezed,
    Object? qualities = null,
  }) {
    return _then(
      _PlaybackAvailability(
        available: null == available
            ? _self.available
            : available // ignore: cast_nullable_to_non_nullable
                  as bool,
        reason: freezed == reason
            ? _self.reason
            : reason // ignore: cast_nullable_to_non_nullable
                  as String?,
        message: freezed == message
            ? _self.message
            : message // ignore: cast_nullable_to_non_nullable
                  as String?,
        qualities: null == qualities
            ? _self._qualities
            : qualities // ignore: cast_nullable_to_non_nullable
                  as List<Quality>,
      ),
    );
  }
}

/// @nodoc
mixin _$PlaybackSource {
  String get url;
  StreamFormat get format;
  String get mimeType;
  Quality get quality;
  DateTime get expiresAt;
  String get provider;

  /// Create a copy of PlaybackSource
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $PlaybackSourceCopyWith<PlaybackSource> get copyWith =>
      _$PlaybackSourceCopyWithImpl<PlaybackSource>(
        this as PlaybackSource,
        _$identity,
      );

  /// Serializes this PlaybackSource to a JSON map.
  Map<String, dynamic> toJson();

  @override
  bool operator ==(Object other) {
    final _this = this as PlaybackSource;
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is PlaybackSource &&
            (identical(other.url, _this.url) || other.url == _this.url) &&
            (identical(other.format, _this.format) ||
                other.format == _this.format) &&
            (identical(other.mimeType, _this.mimeType) ||
                other.mimeType == _this.mimeType) &&
            (identical(other.quality, _this.quality) ||
                other.quality == _this.quality) &&
            (identical(other.expiresAt, _this.expiresAt) ||
                other.expiresAt == _this.expiresAt) &&
            (identical(other.provider, _this.provider) ||
                other.provider == _this.provider));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode {
    final _this = this as PlaybackSource;
    return Object.hash(
      runtimeType,
      _this.url,
      _this.format,
      _this.mimeType,
      _this.quality,
      _this.expiresAt,
      _this.provider,
    );
  }

  @override
  String toString() {
    final _this = this as PlaybackSource;
    return 'PlaybackSource(url: ${_this.url}, format: ${_this.format}, mimeType: ${_this.mimeType}, quality: ${_this.quality}, expiresAt: ${_this.expiresAt}, provider: ${_this.provider})';
  }
}

/// @nodoc
abstract mixin class $PlaybackSourceCopyWith<$Res> {
  factory $PlaybackSourceCopyWith(
    PlaybackSource value,
    $Res Function(PlaybackSource) _then,
  ) = _$PlaybackSourceCopyWithImpl;
  @useResult
  $Res call({
    String url,
    StreamFormat format,
    String mimeType,
    Quality quality,
    DateTime expiresAt,
    String provider,
  });
}

/// @nodoc
class _$PlaybackSourceCopyWithImpl<$Res>
    implements $PlaybackSourceCopyWith<$Res> {
  _$PlaybackSourceCopyWithImpl(this._self, this._then);

  final PlaybackSource _self;
  final $Res Function(PlaybackSource) _then;

  /// Create a copy of PlaybackSource
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? url = null,
    Object? format = null,
    Object? mimeType = null,
    Object? quality = null,
    Object? expiresAt = null,
    Object? provider = null,
  }) {
    return _then(
      PlaybackSource(
        url: null == url
            ? _self.url
            : url // ignore: cast_nullable_to_non_nullable
                  as String,
        format: null == format
            ? _self.format
            : format // ignore: cast_nullable_to_non_nullable
                  as StreamFormat,
        mimeType: null == mimeType
            ? _self.mimeType
            : mimeType // ignore: cast_nullable_to_non_nullable
                  as String,
        quality: null == quality
            ? _self.quality
            : quality // ignore: cast_nullable_to_non_nullable
                  as Quality,
        expiresAt: null == expiresAt
            ? _self.expiresAt
            : expiresAt // ignore: cast_nullable_to_non_nullable
                  as DateTime,
        provider: null == provider
            ? _self.provider
            : provider // ignore: cast_nullable_to_non_nullable
                  as String,
      ),
    );
  }
}

/// Adds pattern-matching-related methods to [PlaybackSource].
extension PlaybackSourcePatterns on PlaybackSource {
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
    TResult Function(_PlaybackSource value)? $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _PlaybackSource() when $default != null:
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
    TResult Function(_PlaybackSource value) $default,
  ) {
    final _that = this;
    switch (_that) {
      case _PlaybackSource():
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
    TResult? Function(_PlaybackSource value)? $default,
  ) {
    final _that = this;
    switch (_that) {
      case _PlaybackSource() when $default != null:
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
      String url,
      StreamFormat format,
      String mimeType,
      Quality quality,
      DateTime expiresAt,
      String provider,
    )?
    $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _PlaybackSource() when $default != null:
        return $default(
          _that.url,
          _that.format,
          _that.mimeType,
          _that.quality,
          _that.expiresAt,
          _that.provider,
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
      String url,
      StreamFormat format,
      String mimeType,
      Quality quality,
      DateTime expiresAt,
      String provider,
    )
    $default,
  ) {
    final _that = this;
    switch (_that) {
      case _PlaybackSource():
        return $default(
          _that.url,
          _that.format,
          _that.mimeType,
          _that.quality,
          _that.expiresAt,
          _that.provider,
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
      String url,
      StreamFormat format,
      String mimeType,
      Quality quality,
      DateTime expiresAt,
      String provider,
    )?
    $default,
  ) {
    final _that = this;
    switch (_that) {
      case _PlaybackSource() when $default != null:
        return $default(
          _that.url,
          _that.format,
          _that.mimeType,
          _that.quality,
          _that.expiresAt,
          _that.provider,
        );
      case _:
        return null;
    }
  }
}

/// @nodoc
@JsonSerializable()
class _PlaybackSource extends PlaybackSource {
  const _PlaybackSource({
    required this.url,
    required this.format,
    required this.mimeType,
    required this.quality,
    required this.expiresAt,
    required this.provider,
  }) : super._();
  factory _PlaybackSource.fromJson(Map<String, dynamic> json) =>
      _$PlaybackSourceFromJson(json);

  @override
  final String url;
  @override
  final StreamFormat format;
  @override
  final String mimeType;
  @override
  final Quality quality;
  @override
  final DateTime expiresAt;
  @override
  final String provider;

  /// Create a copy of PlaybackSource
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  _$PlaybackSourceCopyWith<_PlaybackSource> get copyWith =>
      __$PlaybackSourceCopyWithImpl<_PlaybackSource>(this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$PlaybackSourceToJson(this);
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _PlaybackSource &&
            (identical(other.url, url) || other.url == url) &&
            (identical(other.format, format) || other.format == format) &&
            (identical(other.mimeType, mimeType) ||
                other.mimeType == mimeType) &&
            (identical(other.quality, quality) || other.quality == quality) &&
            (identical(other.expiresAt, expiresAt) ||
                other.expiresAt == expiresAt) &&
            (identical(other.provider, provider) ||
                other.provider == provider));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode {
    return Object.hash(
      runtimeType,
      url,
      format,
      mimeType,
      quality,
      expiresAt,
      provider,
    );
  }

  @override
  String toString() {
    return 'PlaybackSource(url: $url, format: $format, mimeType: $mimeType, quality: $quality, expiresAt: $expiresAt, provider: $provider)';
  }
}

/// @nodoc
abstract mixin class _$PlaybackSourceCopyWith<$Res>
    implements $PlaybackSourceCopyWith<$Res> {
  factory _$PlaybackSourceCopyWith(
    _PlaybackSource value,
    $Res Function(_PlaybackSource) _then,
  ) = __$PlaybackSourceCopyWithImpl;
  @override
  @useResult
  $Res call({
    String url,
    StreamFormat format,
    String mimeType,
    Quality quality,
    DateTime expiresAt,
    String provider,
  });
}

/// @nodoc
class __$PlaybackSourceCopyWithImpl<$Res>
    implements _$PlaybackSourceCopyWith<$Res> {
  __$PlaybackSourceCopyWithImpl(this._self, this._then);

  final _PlaybackSource _self;
  final $Res Function(_PlaybackSource) _then;

  /// Create a copy of PlaybackSource
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $Res call({
    Object? url = null,
    Object? format = null,
    Object? mimeType = null,
    Object? quality = null,
    Object? expiresAt = null,
    Object? provider = null,
  }) {
    return _then(
      _PlaybackSource(
        url: null == url
            ? _self.url
            : url // ignore: cast_nullable_to_non_nullable
                  as String,
        format: null == format
            ? _self.format
            : format // ignore: cast_nullable_to_non_nullable
                  as StreamFormat,
        mimeType: null == mimeType
            ? _self.mimeType
            : mimeType // ignore: cast_nullable_to_non_nullable
                  as String,
        quality: null == quality
            ? _self.quality
            : quality // ignore: cast_nullable_to_non_nullable
                  as Quality,
        expiresAt: null == expiresAt
            ? _self.expiresAt
            : expiresAt // ignore: cast_nullable_to_non_nullable
                  as DateTime,
        provider: null == provider
            ? _self.provider
            : provider // ignore: cast_nullable_to_non_nullable
                  as String,
      ),
    );
  }
}

/// @nodoc
mixin _$PlaybackResolution {
  PlaybackAvailability get availability;
  PlaybackSource? get source;

  /// Create a copy of PlaybackResolution
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $PlaybackResolutionCopyWith<PlaybackResolution> get copyWith =>
      _$PlaybackResolutionCopyWithImpl<PlaybackResolution>(
        this as PlaybackResolution,
        _$identity,
      );

  /// Serializes this PlaybackResolution to a JSON map.
  Map<String, dynamic> toJson();

  @override
  bool operator ==(Object other) {
    final _this = this as PlaybackResolution;
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is PlaybackResolution &&
            (identical(other.availability, _this.availability) ||
                other.availability == _this.availability) &&
            (identical(other.source, _this.source) ||
                other.source == _this.source));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode {
    final _this = this as PlaybackResolution;
    return Object.hash(runtimeType, _this.availability, _this.source);
  }

  @override
  String toString() {
    final _this = this as PlaybackResolution;
    return 'PlaybackResolution(availability: ${_this.availability}, source: ${_this.source})';
  }
}

/// @nodoc
abstract mixin class $PlaybackResolutionCopyWith<$Res> {
  factory $PlaybackResolutionCopyWith(
    PlaybackResolution value,
    $Res Function(PlaybackResolution) _then,
  ) = _$PlaybackResolutionCopyWithImpl;
  @useResult
  $Res call({PlaybackAvailability availability, PlaybackSource? source});

  $PlaybackAvailabilityCopyWith<$Res> get availability;
  $PlaybackSourceCopyWith<$Res>? get source;
}

/// @nodoc
class _$PlaybackResolutionCopyWithImpl<$Res>
    implements $PlaybackResolutionCopyWith<$Res> {
  _$PlaybackResolutionCopyWithImpl(this._self, this._then);

  final PlaybackResolution _self;
  final $Res Function(PlaybackResolution) _then;

  /// Create a copy of PlaybackResolution
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({Object? availability = null, Object? source = freezed}) {
    return _then(
      PlaybackResolution(
        availability: null == availability
            ? _self.availability
            : availability // ignore: cast_nullable_to_non_nullable
                  as PlaybackAvailability,
        source: freezed == source
            ? _self.source
            : source // ignore: cast_nullable_to_non_nullable
                  as PlaybackSource?,
      ),
    );
  }

  /// Create a copy of PlaybackResolution
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $PlaybackAvailabilityCopyWith<$Res> get availability {
    return $PlaybackAvailabilityCopyWith<$Res>(_self.availability, (value) {
      return _then(_self.copyWith(availability: value));
    });
  }

  /// Create a copy of PlaybackResolution
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $PlaybackSourceCopyWith<$Res>? get source {
    if (_self.source == null) {
      return null;
    }

    return $PlaybackSourceCopyWith<$Res>(_self.source!, (value) {
      return _then(_self.copyWith(source: value));
    });
  }
}

/// Adds pattern-matching-related methods to [PlaybackResolution].
extension PlaybackResolutionPatterns on PlaybackResolution {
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
    TResult Function(_PlaybackResolution value)? $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _PlaybackResolution() when $default != null:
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
    TResult Function(_PlaybackResolution value) $default,
  ) {
    final _that = this;
    switch (_that) {
      case _PlaybackResolution():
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
    TResult? Function(_PlaybackResolution value)? $default,
  ) {
    final _that = this;
    switch (_that) {
      case _PlaybackResolution() when $default != null:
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
    TResult Function(PlaybackAvailability availability, PlaybackSource? source)?
    $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _PlaybackResolution() when $default != null:
        return $default(_that.availability, _that.source);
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
    TResult Function(PlaybackAvailability availability, PlaybackSource? source)
    $default,
  ) {
    final _that = this;
    switch (_that) {
      case _PlaybackResolution():
        return $default(_that.availability, _that.source);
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
      PlaybackAvailability availability,
      PlaybackSource? source,
    )?
    $default,
  ) {
    final _that = this;
    switch (_that) {
      case _PlaybackResolution() when $default != null:
        return $default(_that.availability, _that.source);
      case _:
        return null;
    }
  }
}

/// @nodoc
@JsonSerializable()
class _PlaybackResolution implements PlaybackResolution {
  const _PlaybackResolution({required this.availability, this.source});
  factory _PlaybackResolution.fromJson(Map<String, dynamic> json) =>
      _$PlaybackResolutionFromJson(json);

  @override
  final PlaybackAvailability availability;
  @override
  final PlaybackSource? source;

  /// Create a copy of PlaybackResolution
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  _$PlaybackResolutionCopyWith<_PlaybackResolution> get copyWith =>
      __$PlaybackResolutionCopyWithImpl<_PlaybackResolution>(this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$PlaybackResolutionToJson(this);
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _PlaybackResolution &&
            (identical(other.availability, availability) ||
                other.availability == availability) &&
            (identical(other.source, source) || other.source == source));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode {
    return Object.hash(runtimeType, availability, source);
  }

  @override
  String toString() {
    return 'PlaybackResolution(availability: $availability, source: $source)';
  }
}

/// @nodoc
abstract mixin class _$PlaybackResolutionCopyWith<$Res>
    implements $PlaybackResolutionCopyWith<$Res> {
  factory _$PlaybackResolutionCopyWith(
    _PlaybackResolution value,
    $Res Function(_PlaybackResolution) _then,
  ) = __$PlaybackResolutionCopyWithImpl;
  @override
  @useResult
  $Res call({PlaybackAvailability availability, PlaybackSource? source});

  @override
  $PlaybackAvailabilityCopyWith<$Res> get availability;
  @override
  $PlaybackSourceCopyWith<$Res>? get source;
}

/// @nodoc
class __$PlaybackResolutionCopyWithImpl<$Res>
    implements _$PlaybackResolutionCopyWith<$Res> {
  __$PlaybackResolutionCopyWithImpl(this._self, this._then);

  final _PlaybackResolution _self;
  final $Res Function(_PlaybackResolution) _then;

  /// Create a copy of PlaybackResolution
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $Res call({Object? availability = null, Object? source = freezed}) {
    return _then(
      _PlaybackResolution(
        availability: null == availability
            ? _self.availability
            : availability // ignore: cast_nullable_to_non_nullable
                  as PlaybackAvailability,
        source: freezed == source
            ? _self.source
            : source // ignore: cast_nullable_to_non_nullable
                  as PlaybackSource?,
      ),
    );
  }

  /// Create a copy of PlaybackResolution
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $PlaybackAvailabilityCopyWith<$Res> get availability {
    return $PlaybackAvailabilityCopyWith<$Res>(_self.availability, (value) {
      return _then(_self.copyWith(availability: value));
    });
  }

  /// Create a copy of PlaybackResolution
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $PlaybackSourceCopyWith<$Res>? get source {
    if (_self.source == null) {
      return null;
    }

    return $PlaybackSourceCopyWith<$Res>(_self.source!, (value) {
      return _then(_self.copyWith(source: value));
    });
  }
}

/// @nodoc
mixin _$PlaybackSessionDto {
  String get id;
  String get songSeokey;
  PlaybackState get state;
  int get progressSeconds;
  int? get durationSeconds;
  Quality get quality;

  /// Queue in its original (unshuffled) order.
  List<String> get queue;

  /// Index into [queue] of the current song.
  int? get queueIndex;

  /// Upcoming seokeys in play order (respects shuffle), at most 20.
  List<String> get upNext;
  int get upNextTotal;
  bool get shuffle;
  RepeatMode get repeatMode;
  PlaybackContext? get context;
  String? get deviceId;
  DateTime get startedAt;
  DateTime get updatedAt;

  /// Create a copy of PlaybackSessionDto
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $PlaybackSessionDtoCopyWith<PlaybackSessionDto> get copyWith =>
      _$PlaybackSessionDtoCopyWithImpl<PlaybackSessionDto>(
        this as PlaybackSessionDto,
        _$identity,
      );

  /// Serializes this PlaybackSessionDto to a JSON map.
  Map<String, dynamic> toJson();

  @override
  bool operator ==(Object other) {
    final _this = this as PlaybackSessionDto;
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is PlaybackSessionDto &&
            (identical(other.id, _this.id) || other.id == _this.id) &&
            (identical(other.songSeokey, _this.songSeokey) ||
                other.songSeokey == _this.songSeokey) &&
            (identical(other.state, _this.state) ||
                other.state == _this.state) &&
            (identical(other.progressSeconds, _this.progressSeconds) ||
                other.progressSeconds == _this.progressSeconds) &&
            (identical(other.durationSeconds, _this.durationSeconds) ||
                other.durationSeconds == _this.durationSeconds) &&
            (identical(other.quality, _this.quality) ||
                other.quality == _this.quality) &&
            const DeepCollectionEquality().equals(other.queue, _this.queue) &&
            (identical(other.queueIndex, _this.queueIndex) ||
                other.queueIndex == _this.queueIndex) &&
            const DeepCollectionEquality().equals(other.upNext, _this.upNext) &&
            (identical(other.upNextTotal, _this.upNextTotal) ||
                other.upNextTotal == _this.upNextTotal) &&
            (identical(other.shuffle, _this.shuffle) ||
                other.shuffle == _this.shuffle) &&
            (identical(other.repeatMode, _this.repeatMode) ||
                other.repeatMode == _this.repeatMode) &&
            (identical(other.context, _this.context) ||
                other.context == _this.context) &&
            (identical(other.deviceId, _this.deviceId) ||
                other.deviceId == _this.deviceId) &&
            (identical(other.startedAt, _this.startedAt) ||
                other.startedAt == _this.startedAt) &&
            (identical(other.updatedAt, _this.updatedAt) ||
                other.updatedAt == _this.updatedAt));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode {
    final _this = this as PlaybackSessionDto;
    return Object.hash(
      runtimeType,
      _this.id,
      _this.songSeokey,
      _this.state,
      _this.progressSeconds,
      _this.durationSeconds,
      _this.quality,
      const DeepCollectionEquality().hash(_this.queue),
      _this.queueIndex,
      const DeepCollectionEquality().hash(_this.upNext),
      _this.upNextTotal,
      _this.shuffle,
      _this.repeatMode,
      _this.context,
      _this.deviceId,
      _this.startedAt,
      _this.updatedAt,
    );
  }

  @override
  String toString() {
    final _this = this as PlaybackSessionDto;
    return 'PlaybackSessionDto(id: ${_this.id}, songSeokey: ${_this.songSeokey}, state: ${_this.state}, progressSeconds: ${_this.progressSeconds}, durationSeconds: ${_this.durationSeconds}, quality: ${_this.quality}, queue: ${_this.queue}, queueIndex: ${_this.queueIndex}, upNext: ${_this.upNext}, upNextTotal: ${_this.upNextTotal}, shuffle: ${_this.shuffle}, repeatMode: ${_this.repeatMode}, context: ${_this.context}, deviceId: ${_this.deviceId}, startedAt: ${_this.startedAt}, updatedAt: ${_this.updatedAt})';
  }
}

/// @nodoc
abstract mixin class $PlaybackSessionDtoCopyWith<$Res> {
  factory $PlaybackSessionDtoCopyWith(
    PlaybackSessionDto value,
    $Res Function(PlaybackSessionDto) _then,
  ) = _$PlaybackSessionDtoCopyWithImpl;
  @useResult
  $Res call({
    String id,
    String songSeokey,
    PlaybackState state,
    int progressSeconds,
    int? durationSeconds,
    Quality quality,
    List<String> queue,
    int? queueIndex,
    List<String> upNext,
    int upNextTotal,
    bool shuffle,
    RepeatMode repeatMode,
    PlaybackContext? context,
    String? deviceId,
    DateTime startedAt,
    DateTime updatedAt,
  });

  $PlaybackContextCopyWith<$Res>? get context;
}

/// @nodoc
class _$PlaybackSessionDtoCopyWithImpl<$Res>
    implements $PlaybackSessionDtoCopyWith<$Res> {
  _$PlaybackSessionDtoCopyWithImpl(this._self, this._then);

  final PlaybackSessionDto _self;
  final $Res Function(PlaybackSessionDto) _then;

  /// Create a copy of PlaybackSessionDto
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? songSeokey = null,
    Object? state = null,
    Object? progressSeconds = null,
    Object? durationSeconds = freezed,
    Object? quality = null,
    Object? queue = null,
    Object? queueIndex = freezed,
    Object? upNext = null,
    Object? upNextTotal = null,
    Object? shuffle = null,
    Object? repeatMode = null,
    Object? context = freezed,
    Object? deviceId = freezed,
    Object? startedAt = null,
    Object? updatedAt = null,
  }) {
    return _then(
      PlaybackSessionDto(
        id: null == id
            ? _self.id
            : id // ignore: cast_nullable_to_non_nullable
                  as String,
        songSeokey: null == songSeokey
            ? _self.songSeokey
            : songSeokey // ignore: cast_nullable_to_non_nullable
                  as String,
        state: null == state
            ? _self.state
            : state // ignore: cast_nullable_to_non_nullable
                  as PlaybackState,
        progressSeconds: null == progressSeconds
            ? _self.progressSeconds
            : progressSeconds // ignore: cast_nullable_to_non_nullable
                  as int,
        durationSeconds: freezed == durationSeconds
            ? _self.durationSeconds
            : durationSeconds // ignore: cast_nullable_to_non_nullable
                  as int?,
        quality: null == quality
            ? _self.quality
            : quality // ignore: cast_nullable_to_non_nullable
                  as Quality,
        queue: null == queue
            ? _self.queue
            : queue // ignore: cast_nullable_to_non_nullable
                  as List<String>,
        queueIndex: freezed == queueIndex
            ? _self.queueIndex
            : queueIndex // ignore: cast_nullable_to_non_nullable
                  as int?,
        upNext: null == upNext
            ? _self.upNext
            : upNext // ignore: cast_nullable_to_non_nullable
                  as List<String>,
        upNextTotal: null == upNextTotal
            ? _self.upNextTotal
            : upNextTotal // ignore: cast_nullable_to_non_nullable
                  as int,
        shuffle: null == shuffle
            ? _self.shuffle
            : shuffle // ignore: cast_nullable_to_non_nullable
                  as bool,
        repeatMode: null == repeatMode
            ? _self.repeatMode
            : repeatMode // ignore: cast_nullable_to_non_nullable
                  as RepeatMode,
        context: freezed == context
            ? _self.context
            : context // ignore: cast_nullable_to_non_nullable
                  as PlaybackContext?,
        deviceId: freezed == deviceId
            ? _self.deviceId
            : deviceId // ignore: cast_nullable_to_non_nullable
                  as String?,
        startedAt: null == startedAt
            ? _self.startedAt
            : startedAt // ignore: cast_nullable_to_non_nullable
                  as DateTime,
        updatedAt: null == updatedAt
            ? _self.updatedAt
            : updatedAt // ignore: cast_nullable_to_non_nullable
                  as DateTime,
      ),
    );
  }

  /// Create a copy of PlaybackSessionDto
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $PlaybackContextCopyWith<$Res>? get context {
    if (_self.context == null) {
      return null;
    }

    return $PlaybackContextCopyWith<$Res>(_self.context!, (value) {
      return _then(_self.copyWith(context: value));
    });
  }
}

/// Adds pattern-matching-related methods to [PlaybackSessionDto].
extension PlaybackSessionDtoPatterns on PlaybackSessionDto {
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
    TResult Function(_PlaybackSessionDto value)? $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _PlaybackSessionDto() when $default != null:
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
    TResult Function(_PlaybackSessionDto value) $default,
  ) {
    final _that = this;
    switch (_that) {
      case _PlaybackSessionDto():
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
    TResult? Function(_PlaybackSessionDto value)? $default,
  ) {
    final _that = this;
    switch (_that) {
      case _PlaybackSessionDto() when $default != null:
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
      PlaybackState state,
      int progressSeconds,
      int? durationSeconds,
      Quality quality,
      List<String> queue,
      int? queueIndex,
      List<String> upNext,
      int upNextTotal,
      bool shuffle,
      RepeatMode repeatMode,
      PlaybackContext? context,
      String? deviceId,
      DateTime startedAt,
      DateTime updatedAt,
    )?
    $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _PlaybackSessionDto() when $default != null:
        return $default(
          _that.id,
          _that.songSeokey,
          _that.state,
          _that.progressSeconds,
          _that.durationSeconds,
          _that.quality,
          _that.queue,
          _that.queueIndex,
          _that.upNext,
          _that.upNextTotal,
          _that.shuffle,
          _that.repeatMode,
          _that.context,
          _that.deviceId,
          _that.startedAt,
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
      String songSeokey,
      PlaybackState state,
      int progressSeconds,
      int? durationSeconds,
      Quality quality,
      List<String> queue,
      int? queueIndex,
      List<String> upNext,
      int upNextTotal,
      bool shuffle,
      RepeatMode repeatMode,
      PlaybackContext? context,
      String? deviceId,
      DateTime startedAt,
      DateTime updatedAt,
    )
    $default,
  ) {
    final _that = this;
    switch (_that) {
      case _PlaybackSessionDto():
        return $default(
          _that.id,
          _that.songSeokey,
          _that.state,
          _that.progressSeconds,
          _that.durationSeconds,
          _that.quality,
          _that.queue,
          _that.queueIndex,
          _that.upNext,
          _that.upNextTotal,
          _that.shuffle,
          _that.repeatMode,
          _that.context,
          _that.deviceId,
          _that.startedAt,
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
      String songSeokey,
      PlaybackState state,
      int progressSeconds,
      int? durationSeconds,
      Quality quality,
      List<String> queue,
      int? queueIndex,
      List<String> upNext,
      int upNextTotal,
      bool shuffle,
      RepeatMode repeatMode,
      PlaybackContext? context,
      String? deviceId,
      DateTime startedAt,
      DateTime updatedAt,
    )?
    $default,
  ) {
    final _that = this;
    switch (_that) {
      case _PlaybackSessionDto() when $default != null:
        return $default(
          _that.id,
          _that.songSeokey,
          _that.state,
          _that.progressSeconds,
          _that.durationSeconds,
          _that.quality,
          _that.queue,
          _that.queueIndex,
          _that.upNext,
          _that.upNextTotal,
          _that.shuffle,
          _that.repeatMode,
          _that.context,
          _that.deviceId,
          _that.startedAt,
          _that.updatedAt,
        );
      case _:
        return null;
    }
  }
}

/// @nodoc
@JsonSerializable()
class _PlaybackSessionDto implements PlaybackSessionDto {
  const _PlaybackSessionDto({
    required this.id,
    required this.songSeokey,
    required this.state,
    this.progressSeconds = 0,
    this.durationSeconds,
    this.quality = Quality.auto,
    List<String> queue = const <String>[],
    this.queueIndex,
    List<String> upNext = const <String>[],
    this.upNextTotal = 0,
    this.shuffle = false,
    this.repeatMode = RepeatMode.off,
    this.context,
    this.deviceId,
    required this.startedAt,
    required this.updatedAt,
  }) : _queue = queue,
       _upNext = upNext;
  factory _PlaybackSessionDto.fromJson(Map<String, dynamic> json) =>
      _$PlaybackSessionDtoFromJson(json);

  @override
  final String id;
  @override
  final String songSeokey;
  @override
  final PlaybackState state;
  @override
  @JsonKey()
  final int progressSeconds;
  @override
  final int? durationSeconds;
  @override
  @JsonKey()
  final Quality quality;

  /// Queue in its original (unshuffled) order.
  final List<String> _queue;

  /// Queue in its original (unshuffled) order.
  @override
  @JsonKey()
  List<String> get queue {
    if (_queue is EqualUnmodifiableListView) return _queue;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_queue);
  }

  /// Index into [queue] of the current song.
  @override
  final int? queueIndex;

  /// Upcoming seokeys in play order (respects shuffle), at most 20.
  final List<String> _upNext;

  /// Upcoming seokeys in play order (respects shuffle), at most 20.
  @override
  @JsonKey()
  List<String> get upNext {
    if (_upNext is EqualUnmodifiableListView) return _upNext;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_upNext);
  }

  @override
  @JsonKey()
  final int upNextTotal;
  @override
  @JsonKey()
  final bool shuffle;
  @override
  @JsonKey()
  final RepeatMode repeatMode;
  @override
  final PlaybackContext? context;
  @override
  final String? deviceId;
  @override
  final DateTime startedAt;
  @override
  final DateTime updatedAt;

  /// Create a copy of PlaybackSessionDto
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  _$PlaybackSessionDtoCopyWith<_PlaybackSessionDto> get copyWith =>
      __$PlaybackSessionDtoCopyWithImpl<_PlaybackSessionDto>(this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$PlaybackSessionDtoToJson(this);
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _PlaybackSessionDto &&
            (identical(other.id, id) || other.id == id) &&
            (identical(other.songSeokey, songSeokey) ||
                other.songSeokey == songSeokey) &&
            (identical(other.state, state) || other.state == state) &&
            (identical(other.progressSeconds, progressSeconds) ||
                other.progressSeconds == progressSeconds) &&
            (identical(other.durationSeconds, durationSeconds) ||
                other.durationSeconds == durationSeconds) &&
            (identical(other.quality, quality) || other.quality == quality) &&
            const DeepCollectionEquality().equals(other.queue, _queue) &&
            (identical(other.queueIndex, queueIndex) ||
                other.queueIndex == queueIndex) &&
            const DeepCollectionEquality().equals(other.upNext, _upNext) &&
            (identical(other.upNextTotal, upNextTotal) ||
                other.upNextTotal == upNextTotal) &&
            (identical(other.shuffle, shuffle) || other.shuffle == shuffle) &&
            (identical(other.repeatMode, repeatMode) ||
                other.repeatMode == repeatMode) &&
            (identical(other.context, context) || other.context == context) &&
            (identical(other.deviceId, deviceId) ||
                other.deviceId == deviceId) &&
            (identical(other.startedAt, startedAt) ||
                other.startedAt == startedAt) &&
            (identical(other.updatedAt, updatedAt) ||
                other.updatedAt == updatedAt));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode {
    return Object.hash(
      runtimeType,
      id,
      songSeokey,
      state,
      progressSeconds,
      durationSeconds,
      quality,
      const DeepCollectionEquality().hash(_queue),
      queueIndex,
      const DeepCollectionEquality().hash(_upNext),
      upNextTotal,
      shuffle,
      repeatMode,
      context,
      deviceId,
      startedAt,
      updatedAt,
    );
  }

  @override
  String toString() {
    return 'PlaybackSessionDto(id: $id, songSeokey: $songSeokey, state: $state, progressSeconds: $progressSeconds, durationSeconds: $durationSeconds, quality: $quality, queue: $queue, queueIndex: $queueIndex, upNext: $upNext, upNextTotal: $upNextTotal, shuffle: $shuffle, repeatMode: $repeatMode, context: $context, deviceId: $deviceId, startedAt: $startedAt, updatedAt: $updatedAt)';
  }
}

/// @nodoc
abstract mixin class _$PlaybackSessionDtoCopyWith<$Res>
    implements $PlaybackSessionDtoCopyWith<$Res> {
  factory _$PlaybackSessionDtoCopyWith(
    _PlaybackSessionDto value,
    $Res Function(_PlaybackSessionDto) _then,
  ) = __$PlaybackSessionDtoCopyWithImpl;
  @override
  @useResult
  $Res call({
    String id,
    String songSeokey,
    PlaybackState state,
    int progressSeconds,
    int? durationSeconds,
    Quality quality,
    List<String> queue,
    int? queueIndex,
    List<String> upNext,
    int upNextTotal,
    bool shuffle,
    RepeatMode repeatMode,
    PlaybackContext? context,
    String? deviceId,
    DateTime startedAt,
    DateTime updatedAt,
  });

  @override
  $PlaybackContextCopyWith<$Res>? get context;
}

/// @nodoc
class __$PlaybackSessionDtoCopyWithImpl<$Res>
    implements _$PlaybackSessionDtoCopyWith<$Res> {
  __$PlaybackSessionDtoCopyWithImpl(this._self, this._then);

  final _PlaybackSessionDto _self;
  final $Res Function(_PlaybackSessionDto) _then;

  /// Create a copy of PlaybackSessionDto
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $Res call({
    Object? id = null,
    Object? songSeokey = null,
    Object? state = null,
    Object? progressSeconds = null,
    Object? durationSeconds = freezed,
    Object? quality = null,
    Object? queue = null,
    Object? queueIndex = freezed,
    Object? upNext = null,
    Object? upNextTotal = null,
    Object? shuffle = null,
    Object? repeatMode = null,
    Object? context = freezed,
    Object? deviceId = freezed,
    Object? startedAt = null,
    Object? updatedAt = null,
  }) {
    return _then(
      _PlaybackSessionDto(
        id: null == id
            ? _self.id
            : id // ignore: cast_nullable_to_non_nullable
                  as String,
        songSeokey: null == songSeokey
            ? _self.songSeokey
            : songSeokey // ignore: cast_nullable_to_non_nullable
                  as String,
        state: null == state
            ? _self.state
            : state // ignore: cast_nullable_to_non_nullable
                  as PlaybackState,
        progressSeconds: null == progressSeconds
            ? _self.progressSeconds
            : progressSeconds // ignore: cast_nullable_to_non_nullable
                  as int,
        durationSeconds: freezed == durationSeconds
            ? _self.durationSeconds
            : durationSeconds // ignore: cast_nullable_to_non_nullable
                  as int?,
        quality: null == quality
            ? _self.quality
            : quality // ignore: cast_nullable_to_non_nullable
                  as Quality,
        queue: null == queue
            ? _self._queue
            : queue // ignore: cast_nullable_to_non_nullable
                  as List<String>,
        queueIndex: freezed == queueIndex
            ? _self.queueIndex
            : queueIndex // ignore: cast_nullable_to_non_nullable
                  as int?,
        upNext: null == upNext
            ? _self._upNext
            : upNext // ignore: cast_nullable_to_non_nullable
                  as List<String>,
        upNextTotal: null == upNextTotal
            ? _self.upNextTotal
            : upNextTotal // ignore: cast_nullable_to_non_nullable
                  as int,
        shuffle: null == shuffle
            ? _self.shuffle
            : shuffle // ignore: cast_nullable_to_non_nullable
                  as bool,
        repeatMode: null == repeatMode
            ? _self.repeatMode
            : repeatMode // ignore: cast_nullable_to_non_nullable
                  as RepeatMode,
        context: freezed == context
            ? _self.context
            : context // ignore: cast_nullable_to_non_nullable
                  as PlaybackContext?,
        deviceId: freezed == deviceId
            ? _self.deviceId
            : deviceId // ignore: cast_nullable_to_non_nullable
                  as String?,
        startedAt: null == startedAt
            ? _self.startedAt
            : startedAt // ignore: cast_nullable_to_non_nullable
                  as DateTime,
        updatedAt: null == updatedAt
            ? _self.updatedAt
            : updatedAt // ignore: cast_nullable_to_non_nullable
                  as DateTime,
      ),
    );
  }

  /// Create a copy of PlaybackSessionDto
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $PlaybackContextCopyWith<$Res>? get context {
    if (_self.context == null) {
      return null;
    }

    return $PlaybackContextCopyWith<$Res>(_self.context!, (value) {
      return _then(_self.copyWith(context: value));
    });
  }
}

/// @nodoc
mixin _$PlaybackSessionView {
  PlaybackSessionDto get session;
  Song? get currentSong;
  PlaybackResolution get playback;

  /// True when the queue finished (repeat off) after this request.
  bool get queueEnded;

  /// Create a copy of PlaybackSessionView
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $PlaybackSessionViewCopyWith<PlaybackSessionView> get copyWith =>
      _$PlaybackSessionViewCopyWithImpl<PlaybackSessionView>(
        this as PlaybackSessionView,
        _$identity,
      );

  /// Serializes this PlaybackSessionView to a JSON map.
  Map<String, dynamic> toJson();

  @override
  bool operator ==(Object other) {
    final _this = this as PlaybackSessionView;
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is PlaybackSessionView &&
            (identical(other.session, _this.session) ||
                other.session == _this.session) &&
            (identical(other.currentSong, _this.currentSong) ||
                other.currentSong == _this.currentSong) &&
            (identical(other.playback, _this.playback) ||
                other.playback == _this.playback) &&
            (identical(other.queueEnded, _this.queueEnded) ||
                other.queueEnded == _this.queueEnded));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode {
    final _this = this as PlaybackSessionView;
    return Object.hash(
      runtimeType,
      _this.session,
      _this.currentSong,
      _this.playback,
      _this.queueEnded,
    );
  }

  @override
  String toString() {
    final _this = this as PlaybackSessionView;
    return 'PlaybackSessionView(session: ${_this.session}, currentSong: ${_this.currentSong}, playback: ${_this.playback}, queueEnded: ${_this.queueEnded})';
  }
}

/// @nodoc
abstract mixin class $PlaybackSessionViewCopyWith<$Res> {
  factory $PlaybackSessionViewCopyWith(
    PlaybackSessionView value,
    $Res Function(PlaybackSessionView) _then,
  ) = _$PlaybackSessionViewCopyWithImpl;
  @useResult
  $Res call({
    PlaybackSessionDto session,
    Song? currentSong,
    PlaybackResolution playback,
    bool queueEnded,
  });

  $PlaybackSessionDtoCopyWith<$Res> get session;
  $SongCopyWith<$Res>? get currentSong;
  $PlaybackResolutionCopyWith<$Res> get playback;
}

/// @nodoc
class _$PlaybackSessionViewCopyWithImpl<$Res>
    implements $PlaybackSessionViewCopyWith<$Res> {
  _$PlaybackSessionViewCopyWithImpl(this._self, this._then);

  final PlaybackSessionView _self;
  final $Res Function(PlaybackSessionView) _then;

  /// Create a copy of PlaybackSessionView
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? session = null,
    Object? currentSong = freezed,
    Object? playback = null,
    Object? queueEnded = null,
  }) {
    return _then(
      PlaybackSessionView(
        session: null == session
            ? _self.session
            : session // ignore: cast_nullable_to_non_nullable
                  as PlaybackSessionDto,
        currentSong: freezed == currentSong
            ? _self.currentSong
            : currentSong // ignore: cast_nullable_to_non_nullable
                  as Song?,
        playback: null == playback
            ? _self.playback
            : playback // ignore: cast_nullable_to_non_nullable
                  as PlaybackResolution,
        queueEnded: null == queueEnded
            ? _self.queueEnded
            : queueEnded // ignore: cast_nullable_to_non_nullable
                  as bool,
      ),
    );
  }

  /// Create a copy of PlaybackSessionView
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $PlaybackSessionDtoCopyWith<$Res> get session {
    return $PlaybackSessionDtoCopyWith<$Res>(_self.session, (value) {
      return _then(_self.copyWith(session: value));
    });
  }

  /// Create a copy of PlaybackSessionView
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $SongCopyWith<$Res>? get currentSong {
    if (_self.currentSong == null) {
      return null;
    }

    return $SongCopyWith<$Res>(_self.currentSong!, (value) {
      return _then(_self.copyWith(currentSong: value));
    });
  }

  /// Create a copy of PlaybackSessionView
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $PlaybackResolutionCopyWith<$Res> get playback {
    return $PlaybackResolutionCopyWith<$Res>(_self.playback, (value) {
      return _then(_self.copyWith(playback: value));
    });
  }
}

/// Adds pattern-matching-related methods to [PlaybackSessionView].
extension PlaybackSessionViewPatterns on PlaybackSessionView {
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
    TResult Function(_PlaybackSessionView value)? $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _PlaybackSessionView() when $default != null:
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
    TResult Function(_PlaybackSessionView value) $default,
  ) {
    final _that = this;
    switch (_that) {
      case _PlaybackSessionView():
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
    TResult? Function(_PlaybackSessionView value)? $default,
  ) {
    final _that = this;
    switch (_that) {
      case _PlaybackSessionView() when $default != null:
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
      PlaybackSessionDto session,
      Song? currentSong,
      PlaybackResolution playback,
      bool queueEnded,
    )?
    $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _PlaybackSessionView() when $default != null:
        return $default(
          _that.session,
          _that.currentSong,
          _that.playback,
          _that.queueEnded,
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
      PlaybackSessionDto session,
      Song? currentSong,
      PlaybackResolution playback,
      bool queueEnded,
    )
    $default,
  ) {
    final _that = this;
    switch (_that) {
      case _PlaybackSessionView():
        return $default(
          _that.session,
          _that.currentSong,
          _that.playback,
          _that.queueEnded,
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
      PlaybackSessionDto session,
      Song? currentSong,
      PlaybackResolution playback,
      bool queueEnded,
    )?
    $default,
  ) {
    final _that = this;
    switch (_that) {
      case _PlaybackSessionView() when $default != null:
        return $default(
          _that.session,
          _that.currentSong,
          _that.playback,
          _that.queueEnded,
        );
      case _:
        return null;
    }
  }
}

/// @nodoc
@JsonSerializable()
class _PlaybackSessionView implements PlaybackSessionView {
  const _PlaybackSessionView({
    required this.session,
    this.currentSong,
    required this.playback,
    this.queueEnded = false,
  });
  factory _PlaybackSessionView.fromJson(Map<String, dynamic> json) =>
      _$PlaybackSessionViewFromJson(json);

  @override
  final PlaybackSessionDto session;
  @override
  final Song? currentSong;
  @override
  final PlaybackResolution playback;

  /// True when the queue finished (repeat off) after this request.
  @override
  @JsonKey()
  final bool queueEnded;

  /// Create a copy of PlaybackSessionView
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  _$PlaybackSessionViewCopyWith<_PlaybackSessionView> get copyWith =>
      __$PlaybackSessionViewCopyWithImpl<_PlaybackSessionView>(
        this,
        _$identity,
      );

  @override
  Map<String, dynamic> toJson() {
    return _$PlaybackSessionViewToJson(this);
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _PlaybackSessionView &&
            (identical(other.session, session) || other.session == session) &&
            (identical(other.currentSong, currentSong) ||
                other.currentSong == currentSong) &&
            (identical(other.playback, playback) ||
                other.playback == playback) &&
            (identical(other.queueEnded, queueEnded) ||
                other.queueEnded == queueEnded));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode {
    return Object.hash(runtimeType, session, currentSong, playback, queueEnded);
  }

  @override
  String toString() {
    return 'PlaybackSessionView(session: $session, currentSong: $currentSong, playback: $playback, queueEnded: $queueEnded)';
  }
}

/// @nodoc
abstract mixin class _$PlaybackSessionViewCopyWith<$Res>
    implements $PlaybackSessionViewCopyWith<$Res> {
  factory _$PlaybackSessionViewCopyWith(
    _PlaybackSessionView value,
    $Res Function(_PlaybackSessionView) _then,
  ) = __$PlaybackSessionViewCopyWithImpl;
  @override
  @useResult
  $Res call({
    PlaybackSessionDto session,
    Song? currentSong,
    PlaybackResolution playback,
    bool queueEnded,
  });

  @override
  $PlaybackSessionDtoCopyWith<$Res> get session;
  @override
  $SongCopyWith<$Res>? get currentSong;
  @override
  $PlaybackResolutionCopyWith<$Res> get playback;
}

/// @nodoc
class __$PlaybackSessionViewCopyWithImpl<$Res>
    implements _$PlaybackSessionViewCopyWith<$Res> {
  __$PlaybackSessionViewCopyWithImpl(this._self, this._then);

  final _PlaybackSessionView _self;
  final $Res Function(_PlaybackSessionView) _then;

  /// Create a copy of PlaybackSessionView
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $Res call({
    Object? session = null,
    Object? currentSong = freezed,
    Object? playback = null,
    Object? queueEnded = null,
  }) {
    return _then(
      _PlaybackSessionView(
        session: null == session
            ? _self.session
            : session // ignore: cast_nullable_to_non_nullable
                  as PlaybackSessionDto,
        currentSong: freezed == currentSong
            ? _self.currentSong
            : currentSong // ignore: cast_nullable_to_non_nullable
                  as Song?,
        playback: null == playback
            ? _self.playback
            : playback // ignore: cast_nullable_to_non_nullable
                  as PlaybackResolution,
        queueEnded: null == queueEnded
            ? _self.queueEnded
            : queueEnded // ignore: cast_nullable_to_non_nullable
                  as bool,
      ),
    );
  }

  /// Create a copy of PlaybackSessionView
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $PlaybackSessionDtoCopyWith<$Res> get session {
    return $PlaybackSessionDtoCopyWith<$Res>(_self.session, (value) {
      return _then(_self.copyWith(session: value));
    });
  }

  /// Create a copy of PlaybackSessionView
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $SongCopyWith<$Res>? get currentSong {
    if (_self.currentSong == null) {
      return null;
    }

    return $SongCopyWith<$Res>(_self.currentSong!, (value) {
      return _then(_self.copyWith(currentSong: value));
    });
  }

  /// Create a copy of PlaybackSessionView
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $PlaybackResolutionCopyWith<$Res> get playback {
    return $PlaybackResolutionCopyWith<$Res>(_self.playback, (value) {
      return _then(_self.copyWith(playback: value));
    });
  }
}

/// @nodoc
mixin _$PlaybackProgressResponse {
  String get sessionId;
  int get progressSeconds;
  PlaybackState get state;
  DateTime get updatedAt;

  /// Create a copy of PlaybackProgressResponse
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $PlaybackProgressResponseCopyWith<PlaybackProgressResponse> get copyWith =>
      _$PlaybackProgressResponseCopyWithImpl<PlaybackProgressResponse>(
        this as PlaybackProgressResponse,
        _$identity,
      );

  /// Serializes this PlaybackProgressResponse to a JSON map.
  Map<String, dynamic> toJson();

  @override
  bool operator ==(Object other) {
    final _this = this as PlaybackProgressResponse;
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is PlaybackProgressResponse &&
            (identical(other.sessionId, _this.sessionId) ||
                other.sessionId == _this.sessionId) &&
            (identical(other.progressSeconds, _this.progressSeconds) ||
                other.progressSeconds == _this.progressSeconds) &&
            (identical(other.state, _this.state) ||
                other.state == _this.state) &&
            (identical(other.updatedAt, _this.updatedAt) ||
                other.updatedAt == _this.updatedAt));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode {
    final _this = this as PlaybackProgressResponse;
    return Object.hash(
      runtimeType,
      _this.sessionId,
      _this.progressSeconds,
      _this.state,
      _this.updatedAt,
    );
  }

  @override
  String toString() {
    final _this = this as PlaybackProgressResponse;
    return 'PlaybackProgressResponse(sessionId: ${_this.sessionId}, progressSeconds: ${_this.progressSeconds}, state: ${_this.state}, updatedAt: ${_this.updatedAt})';
  }
}

/// @nodoc
abstract mixin class $PlaybackProgressResponseCopyWith<$Res> {
  factory $PlaybackProgressResponseCopyWith(
    PlaybackProgressResponse value,
    $Res Function(PlaybackProgressResponse) _then,
  ) = _$PlaybackProgressResponseCopyWithImpl;
  @useResult
  $Res call({
    String sessionId,
    int progressSeconds,
    PlaybackState state,
    DateTime updatedAt,
  });
}

/// @nodoc
class _$PlaybackProgressResponseCopyWithImpl<$Res>
    implements $PlaybackProgressResponseCopyWith<$Res> {
  _$PlaybackProgressResponseCopyWithImpl(this._self, this._then);

  final PlaybackProgressResponse _self;
  final $Res Function(PlaybackProgressResponse) _then;

  /// Create a copy of PlaybackProgressResponse
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? sessionId = null,
    Object? progressSeconds = null,
    Object? state = null,
    Object? updatedAt = null,
  }) {
    return _then(
      PlaybackProgressResponse(
        sessionId: null == sessionId
            ? _self.sessionId
            : sessionId // ignore: cast_nullable_to_non_nullable
                  as String,
        progressSeconds: null == progressSeconds
            ? _self.progressSeconds
            : progressSeconds // ignore: cast_nullable_to_non_nullable
                  as int,
        state: null == state
            ? _self.state
            : state // ignore: cast_nullable_to_non_nullable
                  as PlaybackState,
        updatedAt: null == updatedAt
            ? _self.updatedAt
            : updatedAt // ignore: cast_nullable_to_non_nullable
                  as DateTime,
      ),
    );
  }
}

/// Adds pattern-matching-related methods to [PlaybackProgressResponse].
extension PlaybackProgressResponsePatterns on PlaybackProgressResponse {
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
    TResult Function(_PlaybackProgressResponse value)? $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _PlaybackProgressResponse() when $default != null:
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
    TResult Function(_PlaybackProgressResponse value) $default,
  ) {
    final _that = this;
    switch (_that) {
      case _PlaybackProgressResponse():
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
    TResult? Function(_PlaybackProgressResponse value)? $default,
  ) {
    final _that = this;
    switch (_that) {
      case _PlaybackProgressResponse() when $default != null:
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
      String sessionId,
      int progressSeconds,
      PlaybackState state,
      DateTime updatedAt,
    )?
    $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _PlaybackProgressResponse() when $default != null:
        return $default(
          _that.sessionId,
          _that.progressSeconds,
          _that.state,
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
      String sessionId,
      int progressSeconds,
      PlaybackState state,
      DateTime updatedAt,
    )
    $default,
  ) {
    final _that = this;
    switch (_that) {
      case _PlaybackProgressResponse():
        return $default(
          _that.sessionId,
          _that.progressSeconds,
          _that.state,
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
      String sessionId,
      int progressSeconds,
      PlaybackState state,
      DateTime updatedAt,
    )?
    $default,
  ) {
    final _that = this;
    switch (_that) {
      case _PlaybackProgressResponse() when $default != null:
        return $default(
          _that.sessionId,
          _that.progressSeconds,
          _that.state,
          _that.updatedAt,
        );
      case _:
        return null;
    }
  }
}

/// @nodoc
@JsonSerializable()
class _PlaybackProgressResponse implements PlaybackProgressResponse {
  const _PlaybackProgressResponse({
    required this.sessionId,
    required this.progressSeconds,
    required this.state,
    required this.updatedAt,
  });
  factory _PlaybackProgressResponse.fromJson(Map<String, dynamic> json) =>
      _$PlaybackProgressResponseFromJson(json);

  @override
  final String sessionId;
  @override
  final int progressSeconds;
  @override
  final PlaybackState state;
  @override
  final DateTime updatedAt;

  /// Create a copy of PlaybackProgressResponse
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  _$PlaybackProgressResponseCopyWith<_PlaybackProgressResponse> get copyWith =>
      __$PlaybackProgressResponseCopyWithImpl<_PlaybackProgressResponse>(
        this,
        _$identity,
      );

  @override
  Map<String, dynamic> toJson() {
    return _$PlaybackProgressResponseToJson(this);
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _PlaybackProgressResponse &&
            (identical(other.sessionId, sessionId) ||
                other.sessionId == sessionId) &&
            (identical(other.progressSeconds, progressSeconds) ||
                other.progressSeconds == progressSeconds) &&
            (identical(other.state, state) || other.state == state) &&
            (identical(other.updatedAt, updatedAt) ||
                other.updatedAt == updatedAt));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode {
    return Object.hash(
      runtimeType,
      sessionId,
      progressSeconds,
      state,
      updatedAt,
    );
  }

  @override
  String toString() {
    return 'PlaybackProgressResponse(sessionId: $sessionId, progressSeconds: $progressSeconds, state: $state, updatedAt: $updatedAt)';
  }
}

/// @nodoc
abstract mixin class _$PlaybackProgressResponseCopyWith<$Res>
    implements $PlaybackProgressResponseCopyWith<$Res> {
  factory _$PlaybackProgressResponseCopyWith(
    _PlaybackProgressResponse value,
    $Res Function(_PlaybackProgressResponse) _then,
  ) = __$PlaybackProgressResponseCopyWithImpl;
  @override
  @useResult
  $Res call({
    String sessionId,
    int progressSeconds,
    PlaybackState state,
    DateTime updatedAt,
  });
}

/// @nodoc
class __$PlaybackProgressResponseCopyWithImpl<$Res>
    implements _$PlaybackProgressResponseCopyWith<$Res> {
  __$PlaybackProgressResponseCopyWithImpl(this._self, this._then);

  final _PlaybackProgressResponse _self;
  final $Res Function(_PlaybackProgressResponse) _then;

  /// Create a copy of PlaybackProgressResponse
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $Res call({
    Object? sessionId = null,
    Object? progressSeconds = null,
    Object? state = null,
    Object? updatedAt = null,
  }) {
    return _then(
      _PlaybackProgressResponse(
        sessionId: null == sessionId
            ? _self.sessionId
            : sessionId // ignore: cast_nullable_to_non_nullable
                  as String,
        progressSeconds: null == progressSeconds
            ? _self.progressSeconds
            : progressSeconds // ignore: cast_nullable_to_non_nullable
                  as int,
        state: null == state
            ? _self.state
            : state // ignore: cast_nullable_to_non_nullable
                  as PlaybackState,
        updatedAt: null == updatedAt
            ? _self.updatedAt
            : updatedAt // ignore: cast_nullable_to_non_nullable
                  as DateTime,
      ),
    );
  }
}
