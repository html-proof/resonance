// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'music.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$Artwork {
  String? get small;
  String? get medium;
  String? get large;

  /// Create a copy of Artwork
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $ArtworkCopyWith<Artwork> get copyWith =>
      _$ArtworkCopyWithImpl<Artwork>(this as Artwork, _$identity);

  /// Serializes this Artwork to a JSON map.
  Map<String, dynamic> toJson();

  @override
  bool operator ==(Object other) {
    final _this = this as Artwork;
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is Artwork &&
            (identical(other.small, _this.small) ||
                other.small == _this.small) &&
            (identical(other.medium, _this.medium) ||
                other.medium == _this.medium) &&
            (identical(other.large, _this.large) ||
                other.large == _this.large));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode {
    final _this = this as Artwork;
    return Object.hash(runtimeType, _this.small, _this.medium, _this.large);
  }

  @override
  String toString() {
    final _this = this as Artwork;
    return 'Artwork(small: ${_this.small}, medium: ${_this.medium}, large: ${_this.large})';
  }
}

/// @nodoc
abstract mixin class $ArtworkCopyWith<$Res> {
  factory $ArtworkCopyWith(Artwork value, $Res Function(Artwork) _then) =
      _$ArtworkCopyWithImpl;
  @useResult
  $Res call({String? small, String? medium, String? large});
}

/// @nodoc
class _$ArtworkCopyWithImpl<$Res> implements $ArtworkCopyWith<$Res> {
  _$ArtworkCopyWithImpl(this._self, this._then);

  final Artwork _self;
  final $Res Function(Artwork) _then;

  /// Create a copy of Artwork
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? small = freezed,
    Object? medium = freezed,
    Object? large = freezed,
  }) {
    return _then(
      Artwork(
        small: freezed == small
            ? _self.small
            : small // ignore: cast_nullable_to_non_nullable
                  as String?,
        medium: freezed == medium
            ? _self.medium
            : medium // ignore: cast_nullable_to_non_nullable
                  as String?,
        large: freezed == large
            ? _self.large
            : large // ignore: cast_nullable_to_non_nullable
                  as String?,
      ),
    );
  }
}

/// Adds pattern-matching-related methods to [Artwork].
extension ArtworkPatterns on Artwork {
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
    TResult Function(_Artwork value)? $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _Artwork() when $default != null:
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
    TResult Function(_Artwork value) $default,
  ) {
    final _that = this;
    switch (_that) {
      case _Artwork():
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
    TResult? Function(_Artwork value)? $default,
  ) {
    final _that = this;
    switch (_that) {
      case _Artwork() when $default != null:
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
    TResult Function(String? small, String? medium, String? large)? $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _Artwork() when $default != null:
        return $default(_that.small, _that.medium, _that.large);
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
    TResult Function(String? small, String? medium, String? large) $default,
  ) {
    final _that = this;
    switch (_that) {
      case _Artwork():
        return $default(_that.small, _that.medium, _that.large);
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
    TResult? Function(String? small, String? medium, String? large)? $default,
  ) {
    final _that = this;
    switch (_that) {
      case _Artwork() when $default != null:
        return $default(_that.small, _that.medium, _that.large);
      case _:
        return null;
    }
  }
}

/// @nodoc
@JsonSerializable()
class _Artwork extends Artwork {
  const _Artwork({this.small, this.medium, this.large}) : super._();
  factory _Artwork.fromJson(Map<String, dynamic> json) =>
      _$ArtworkFromJson(json);

  @override
  final String? small;
  @override
  final String? medium;
  @override
  final String? large;

  /// Create a copy of Artwork
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  _$ArtworkCopyWith<_Artwork> get copyWith =>
      __$ArtworkCopyWithImpl<_Artwork>(this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$ArtworkToJson(this);
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _Artwork &&
            (identical(other.small, small) || other.small == small) &&
            (identical(other.medium, medium) || other.medium == medium) &&
            (identical(other.large, large) || other.large == large));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode {
    return Object.hash(runtimeType, small, medium, large);
  }

  @override
  String toString() {
    return 'Artwork(small: $small, medium: $medium, large: $large)';
  }
}

/// @nodoc
abstract mixin class _$ArtworkCopyWith<$Res> implements $ArtworkCopyWith<$Res> {
  factory _$ArtworkCopyWith(_Artwork value, $Res Function(_Artwork) _then) =
      __$ArtworkCopyWithImpl;
  @override
  @useResult
  $Res call({String? small, String? medium, String? large});
}

/// @nodoc
class __$ArtworkCopyWithImpl<$Res> implements _$ArtworkCopyWith<$Res> {
  __$ArtworkCopyWithImpl(this._self, this._then);

  final _Artwork _self;
  final $Res Function(_Artwork) _then;

  /// Create a copy of Artwork
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $Res call({
    Object? small = freezed,
    Object? medium = freezed,
    Object? large = freezed,
  }) {
    return _then(
      _Artwork(
        small: freezed == small
            ? _self.small
            : small // ignore: cast_nullable_to_non_nullable
                  as String?,
        medium: freezed == medium
            ? _self.medium
            : medium // ignore: cast_nullable_to_non_nullable
                  as String?,
        large: freezed == large
            ? _self.large
            : large // ignore: cast_nullable_to_non_nullable
                  as String?,
      ),
    );
  }
}

/// @nodoc
mixin _$ArtistRef {
  String get seokey;
  String? get id;
  String get name;

  /// Create a copy of ArtistRef
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $ArtistRefCopyWith<ArtistRef> get copyWith =>
      _$ArtistRefCopyWithImpl<ArtistRef>(this as ArtistRef, _$identity);

  /// Serializes this ArtistRef to a JSON map.
  Map<String, dynamic> toJson();

  @override
  bool operator ==(Object other) {
    final _this = this as ArtistRef;
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is ArtistRef &&
            (identical(other.seokey, _this.seokey) ||
                other.seokey == _this.seokey) &&
            (identical(other.id, _this.id) || other.id == _this.id) &&
            (identical(other.name, _this.name) || other.name == _this.name));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode {
    final _this = this as ArtistRef;
    return Object.hash(runtimeType, _this.seokey, _this.id, _this.name);
  }

  @override
  String toString() {
    final _this = this as ArtistRef;
    return 'ArtistRef(seokey: ${_this.seokey}, id: ${_this.id}, name: ${_this.name})';
  }
}

/// @nodoc
abstract mixin class $ArtistRefCopyWith<$Res> {
  factory $ArtistRefCopyWith(ArtistRef value, $Res Function(ArtistRef) _then) =
      _$ArtistRefCopyWithImpl;
  @useResult
  $Res call({String seokey, String? id, String name});
}

/// @nodoc
class _$ArtistRefCopyWithImpl<$Res> implements $ArtistRefCopyWith<$Res> {
  _$ArtistRefCopyWithImpl(this._self, this._then);

  final ArtistRef _self;
  final $Res Function(ArtistRef) _then;

  /// Create a copy of ArtistRef
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? seokey = null,
    Object? id = freezed,
    Object? name = null,
  }) {
    return _then(
      ArtistRef(
        seokey: null == seokey
            ? _self.seokey
            : seokey // ignore: cast_nullable_to_non_nullable
                  as String,
        id: freezed == id
            ? _self.id
            : id // ignore: cast_nullable_to_non_nullable
                  as String?,
        name: null == name
            ? _self.name
            : name // ignore: cast_nullable_to_non_nullable
                  as String,
      ),
    );
  }
}

/// Adds pattern-matching-related methods to [ArtistRef].
extension ArtistRefPatterns on ArtistRef {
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
    TResult Function(_ArtistRef value)? $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _ArtistRef() when $default != null:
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
    TResult Function(_ArtistRef value) $default,
  ) {
    final _that = this;
    switch (_that) {
      case _ArtistRef():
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
    TResult? Function(_ArtistRef value)? $default,
  ) {
    final _that = this;
    switch (_that) {
      case _ArtistRef() when $default != null:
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
    TResult Function(String seokey, String? id, String name)? $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _ArtistRef() when $default != null:
        return $default(_that.seokey, _that.id, _that.name);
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
    TResult Function(String seokey, String? id, String name) $default,
  ) {
    final _that = this;
    switch (_that) {
      case _ArtistRef():
        return $default(_that.seokey, _that.id, _that.name);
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
    TResult? Function(String seokey, String? id, String name)? $default,
  ) {
    final _that = this;
    switch (_that) {
      case _ArtistRef() when $default != null:
        return $default(_that.seokey, _that.id, _that.name);
      case _:
        return null;
    }
  }
}

/// @nodoc
@JsonSerializable()
class _ArtistRef implements ArtistRef {
  const _ArtistRef({required this.seokey, this.id, required this.name});
  factory _ArtistRef.fromJson(Map<String, dynamic> json) =>
      _$ArtistRefFromJson(json);

  @override
  final String seokey;
  @override
  final String? id;
  @override
  final String name;

  /// Create a copy of ArtistRef
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  _$ArtistRefCopyWith<_ArtistRef> get copyWith =>
      __$ArtistRefCopyWithImpl<_ArtistRef>(this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$ArtistRefToJson(this);
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _ArtistRef &&
            (identical(other.seokey, seokey) || other.seokey == seokey) &&
            (identical(other.id, id) || other.id == id) &&
            (identical(other.name, name) || other.name == name));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode {
    return Object.hash(runtimeType, seokey, id, name);
  }

  @override
  String toString() {
    return 'ArtistRef(seokey: $seokey, id: $id, name: $name)';
  }
}

/// @nodoc
abstract mixin class _$ArtistRefCopyWith<$Res>
    implements $ArtistRefCopyWith<$Res> {
  factory _$ArtistRefCopyWith(
    _ArtistRef value,
    $Res Function(_ArtistRef) _then,
  ) = __$ArtistRefCopyWithImpl;
  @override
  @useResult
  $Res call({String seokey, String? id, String name});
}

/// @nodoc
class __$ArtistRefCopyWithImpl<$Res> implements _$ArtistRefCopyWith<$Res> {
  __$ArtistRefCopyWithImpl(this._self, this._then);

  final _ArtistRef _self;
  final $Res Function(_ArtistRef) _then;

  /// Create a copy of ArtistRef
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $Res call({
    Object? seokey = null,
    Object? id = freezed,
    Object? name = null,
  }) {
    return _then(
      _ArtistRef(
        seokey: null == seokey
            ? _self.seokey
            : seokey // ignore: cast_nullable_to_non_nullable
                  as String,
        id: freezed == id
            ? _self.id
            : id // ignore: cast_nullable_to_non_nullable
                  as String?,
        name: null == name
            ? _self.name
            : name // ignore: cast_nullable_to_non_nullable
                  as String,
      ),
    );
  }
}

/// @nodoc
mixin _$AlbumRef {
  String get seokey;
  String? get id;
  String get title;

  /// Create a copy of AlbumRef
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $AlbumRefCopyWith<AlbumRef> get copyWith =>
      _$AlbumRefCopyWithImpl<AlbumRef>(this as AlbumRef, _$identity);

  /// Serializes this AlbumRef to a JSON map.
  Map<String, dynamic> toJson();

  @override
  bool operator ==(Object other) {
    final _this = this as AlbumRef;
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is AlbumRef &&
            (identical(other.seokey, _this.seokey) ||
                other.seokey == _this.seokey) &&
            (identical(other.id, _this.id) || other.id == _this.id) &&
            (identical(other.title, _this.title) ||
                other.title == _this.title));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode {
    final _this = this as AlbumRef;
    return Object.hash(runtimeType, _this.seokey, _this.id, _this.title);
  }

  @override
  String toString() {
    final _this = this as AlbumRef;
    return 'AlbumRef(seokey: ${_this.seokey}, id: ${_this.id}, title: ${_this.title})';
  }
}

/// @nodoc
abstract mixin class $AlbumRefCopyWith<$Res> {
  factory $AlbumRefCopyWith(AlbumRef value, $Res Function(AlbumRef) _then) =
      _$AlbumRefCopyWithImpl;
  @useResult
  $Res call({String seokey, String? id, String title});
}

/// @nodoc
class _$AlbumRefCopyWithImpl<$Res> implements $AlbumRefCopyWith<$Res> {
  _$AlbumRefCopyWithImpl(this._self, this._then);

  final AlbumRef _self;
  final $Res Function(AlbumRef) _then;

  /// Create a copy of AlbumRef
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? seokey = null,
    Object? id = freezed,
    Object? title = null,
  }) {
    return _then(
      AlbumRef(
        seokey: null == seokey
            ? _self.seokey
            : seokey // ignore: cast_nullable_to_non_nullable
                  as String,
        id: freezed == id
            ? _self.id
            : id // ignore: cast_nullable_to_non_nullable
                  as String?,
        title: null == title
            ? _self.title
            : title // ignore: cast_nullable_to_non_nullable
                  as String,
      ),
    );
  }
}

/// Adds pattern-matching-related methods to [AlbumRef].
extension AlbumRefPatterns on AlbumRef {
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
    TResult Function(_AlbumRef value)? $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _AlbumRef() when $default != null:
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
    TResult Function(_AlbumRef value) $default,
  ) {
    final _that = this;
    switch (_that) {
      case _AlbumRef():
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
    TResult? Function(_AlbumRef value)? $default,
  ) {
    final _that = this;
    switch (_that) {
      case _AlbumRef() when $default != null:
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
    TResult Function(String seokey, String? id, String title)? $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _AlbumRef() when $default != null:
        return $default(_that.seokey, _that.id, _that.title);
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
    TResult Function(String seokey, String? id, String title) $default,
  ) {
    final _that = this;
    switch (_that) {
      case _AlbumRef():
        return $default(_that.seokey, _that.id, _that.title);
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
    TResult? Function(String seokey, String? id, String title)? $default,
  ) {
    final _that = this;
    switch (_that) {
      case _AlbumRef() when $default != null:
        return $default(_that.seokey, _that.id, _that.title);
      case _:
        return null;
    }
  }
}

/// @nodoc
@JsonSerializable()
class _AlbumRef implements AlbumRef {
  const _AlbumRef({required this.seokey, this.id, required this.title});
  factory _AlbumRef.fromJson(Map<String, dynamic> json) =>
      _$AlbumRefFromJson(json);

  @override
  final String seokey;
  @override
  final String? id;
  @override
  final String title;

  /// Create a copy of AlbumRef
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  _$AlbumRefCopyWith<_AlbumRef> get copyWith =>
      __$AlbumRefCopyWithImpl<_AlbumRef>(this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$AlbumRefToJson(this);
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _AlbumRef &&
            (identical(other.seokey, seokey) || other.seokey == seokey) &&
            (identical(other.id, id) || other.id == id) &&
            (identical(other.title, title) || other.title == title));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode {
    return Object.hash(runtimeType, seokey, id, title);
  }

  @override
  String toString() {
    return 'AlbumRef(seokey: $seokey, id: $id, title: $title)';
  }
}

/// @nodoc
abstract mixin class _$AlbumRefCopyWith<$Res>
    implements $AlbumRefCopyWith<$Res> {
  factory _$AlbumRefCopyWith(_AlbumRef value, $Res Function(_AlbumRef) _then) =
      __$AlbumRefCopyWithImpl;
  @override
  @useResult
  $Res call({String seokey, String? id, String title});
}

/// @nodoc
class __$AlbumRefCopyWithImpl<$Res> implements _$AlbumRefCopyWith<$Res> {
  __$AlbumRefCopyWithImpl(this._self, this._then);

  final _AlbumRef _self;
  final $Res Function(_AlbumRef) _then;

  /// Create a copy of AlbumRef
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $Res call({
    Object? seokey = null,
    Object? id = freezed,
    Object? title = null,
  }) {
    return _then(
      _AlbumRef(
        seokey: null == seokey
            ? _self.seokey
            : seokey // ignore: cast_nullable_to_non_nullable
                  as String,
        id: freezed == id
            ? _self.id
            : id // ignore: cast_nullable_to_non_nullable
                  as String?,
        title: null == title
            ? _self.title
            : title // ignore: cast_nullable_to_non_nullable
                  as String,
      ),
    );
  }
}

/// @nodoc
mixin _$Song {
  String get seokey;
  String? get trackId;
  String get title;
  String get artistNames;
  List<ArtistRef> get artists;
  AlbumRef? get album;
  int? get durationSeconds;
  List<String> get genres;
  String? get language;
  String? get label;
  String? get releaseDate;
  bool get isExplicit;
  String? get playCount;
  int? get favoriteCount;
  Artwork get artwork;
  String? get artistImage;
  String? get providerUrl;

  /// Create a copy of Song
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $SongCopyWith<Song> get copyWith =>
      _$SongCopyWithImpl<Song>(this as Song, _$identity);

  /// Serializes this Song to a JSON map.
  Map<String, dynamic> toJson();

  @override
  bool operator ==(Object other) {
    final _this = this as Song;
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is Song &&
            (identical(other.seokey, _this.seokey) ||
                other.seokey == _this.seokey) &&
            (identical(other.trackId, _this.trackId) ||
                other.trackId == _this.trackId) &&
            (identical(other.title, _this.title) ||
                other.title == _this.title) &&
            (identical(other.artistNames, _this.artistNames) ||
                other.artistNames == _this.artistNames) &&
            const DeepCollectionEquality().equals(
              other.artists,
              _this.artists,
            ) &&
            (identical(other.album, _this.album) ||
                other.album == _this.album) &&
            (identical(other.durationSeconds, _this.durationSeconds) ||
                other.durationSeconds == _this.durationSeconds) &&
            const DeepCollectionEquality().equals(other.genres, _this.genres) &&
            (identical(other.language, _this.language) ||
                other.language == _this.language) &&
            (identical(other.label, _this.label) ||
                other.label == _this.label) &&
            (identical(other.releaseDate, _this.releaseDate) ||
                other.releaseDate == _this.releaseDate) &&
            (identical(other.isExplicit, _this.isExplicit) ||
                other.isExplicit == _this.isExplicit) &&
            (identical(other.playCount, _this.playCount) ||
                other.playCount == _this.playCount) &&
            (identical(other.favoriteCount, _this.favoriteCount) ||
                other.favoriteCount == _this.favoriteCount) &&
            (identical(other.artwork, _this.artwork) ||
                other.artwork == _this.artwork) &&
            (identical(other.artistImage, _this.artistImage) ||
                other.artistImage == _this.artistImage) &&
            (identical(other.providerUrl, _this.providerUrl) ||
                other.providerUrl == _this.providerUrl));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode {
    final _this = this as Song;
    return Object.hash(
      runtimeType,
      _this.seokey,
      _this.trackId,
      _this.title,
      _this.artistNames,
      const DeepCollectionEquality().hash(_this.artists),
      _this.album,
      _this.durationSeconds,
      const DeepCollectionEquality().hash(_this.genres),
      _this.language,
      _this.label,
      _this.releaseDate,
      _this.isExplicit,
      _this.playCount,
      _this.favoriteCount,
      _this.artwork,
      _this.artistImage,
      _this.providerUrl,
    );
  }

  @override
  String toString() {
    final _this = this as Song;
    return 'Song(seokey: ${_this.seokey}, trackId: ${_this.trackId}, title: ${_this.title}, artistNames: ${_this.artistNames}, artists: ${_this.artists}, album: ${_this.album}, durationSeconds: ${_this.durationSeconds}, genres: ${_this.genres}, language: ${_this.language}, label: ${_this.label}, releaseDate: ${_this.releaseDate}, isExplicit: ${_this.isExplicit}, playCount: ${_this.playCount}, favoriteCount: ${_this.favoriteCount}, artwork: ${_this.artwork}, artistImage: ${_this.artistImage}, providerUrl: ${_this.providerUrl})';
  }
}

/// @nodoc
abstract mixin class $SongCopyWith<$Res> {
  factory $SongCopyWith(Song value, $Res Function(Song) _then) =
      _$SongCopyWithImpl;
  @useResult
  $Res call({
    String seokey,
    String? trackId,
    String title,
    String artistNames,
    List<ArtistRef> artists,
    AlbumRef? album,
    int? durationSeconds,
    List<String> genres,
    String? language,
    String? label,
    String? releaseDate,
    bool isExplicit,
    String? playCount,
    int? favoriteCount,
    Artwork artwork,
    String? artistImage,
    String? providerUrl,
  });

  $AlbumRefCopyWith<$Res>? get album;
  $ArtworkCopyWith<$Res> get artwork;
}

/// @nodoc
class _$SongCopyWithImpl<$Res> implements $SongCopyWith<$Res> {
  _$SongCopyWithImpl(this._self, this._then);

  final Song _self;
  final $Res Function(Song) _then;

  /// Create a copy of Song
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? seokey = null,
    Object? trackId = freezed,
    Object? title = null,
    Object? artistNames = null,
    Object? artists = null,
    Object? album = freezed,
    Object? durationSeconds = freezed,
    Object? genres = null,
    Object? language = freezed,
    Object? label = freezed,
    Object? releaseDate = freezed,
    Object? isExplicit = null,
    Object? playCount = freezed,
    Object? favoriteCount = freezed,
    Object? artwork = null,
    Object? artistImage = freezed,
    Object? providerUrl = freezed,
  }) {
    return _then(
      Song(
        seokey: null == seokey
            ? _self.seokey
            : seokey // ignore: cast_nullable_to_non_nullable
                  as String,
        trackId: freezed == trackId
            ? _self.trackId
            : trackId // ignore: cast_nullable_to_non_nullable
                  as String?,
        title: null == title
            ? _self.title
            : title // ignore: cast_nullable_to_non_nullable
                  as String,
        artistNames: null == artistNames
            ? _self.artistNames
            : artistNames // ignore: cast_nullable_to_non_nullable
                  as String,
        artists: null == artists
            ? _self.artists
            : artists // ignore: cast_nullable_to_non_nullable
                  as List<ArtistRef>,
        album: freezed == album
            ? _self.album
            : album // ignore: cast_nullable_to_non_nullable
                  as AlbumRef?,
        durationSeconds: freezed == durationSeconds
            ? _self.durationSeconds
            : durationSeconds // ignore: cast_nullable_to_non_nullable
                  as int?,
        genres: null == genres
            ? _self.genres
            : genres // ignore: cast_nullable_to_non_nullable
                  as List<String>,
        language: freezed == language
            ? _self.language
            : language // ignore: cast_nullable_to_non_nullable
                  as String?,
        label: freezed == label
            ? _self.label
            : label // ignore: cast_nullable_to_non_nullable
                  as String?,
        releaseDate: freezed == releaseDate
            ? _self.releaseDate
            : releaseDate // ignore: cast_nullable_to_non_nullable
                  as String?,
        isExplicit: null == isExplicit
            ? _self.isExplicit
            : isExplicit // ignore: cast_nullable_to_non_nullable
                  as bool,
        playCount: freezed == playCount
            ? _self.playCount
            : playCount // ignore: cast_nullable_to_non_nullable
                  as String?,
        favoriteCount: freezed == favoriteCount
            ? _self.favoriteCount
            : favoriteCount // ignore: cast_nullable_to_non_nullable
                  as int?,
        artwork: null == artwork
            ? _self.artwork
            : artwork // ignore: cast_nullable_to_non_nullable
                  as Artwork,
        artistImage: freezed == artistImage
            ? _self.artistImage
            : artistImage // ignore: cast_nullable_to_non_nullable
                  as String?,
        providerUrl: freezed == providerUrl
            ? _self.providerUrl
            : providerUrl // ignore: cast_nullable_to_non_nullable
                  as String?,
      ),
    );
  }

  /// Create a copy of Song
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $AlbumRefCopyWith<$Res>? get album {
    if (_self.album == null) {
      return null;
    }

    return $AlbumRefCopyWith<$Res>(_self.album!, (value) {
      return _then(_self.copyWith(album: value));
    });
  }

  /// Create a copy of Song
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $ArtworkCopyWith<$Res> get artwork {
    return $ArtworkCopyWith<$Res>(_self.artwork, (value) {
      return _then(_self.copyWith(artwork: value));
    });
  }
}

/// Adds pattern-matching-related methods to [Song].
extension SongPatterns on Song {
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
    TResult Function(_Song value)? $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _Song() when $default != null:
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
  TResult map<TResult extends Object?>(TResult Function(_Song value) $default) {
    final _that = this;
    switch (_that) {
      case _Song():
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
    TResult? Function(_Song value)? $default,
  ) {
    final _that = this;
    switch (_that) {
      case _Song() when $default != null:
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
      String seokey,
      String? trackId,
      String title,
      String artistNames,
      List<ArtistRef> artists,
      AlbumRef? album,
      int? durationSeconds,
      List<String> genres,
      String? language,
      String? label,
      String? releaseDate,
      bool isExplicit,
      String? playCount,
      int? favoriteCount,
      Artwork artwork,
      String? artistImage,
      String? providerUrl,
    )?
    $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _Song() when $default != null:
        return $default(
          _that.seokey,
          _that.trackId,
          _that.title,
          _that.artistNames,
          _that.artists,
          _that.album,
          _that.durationSeconds,
          _that.genres,
          _that.language,
          _that.label,
          _that.releaseDate,
          _that.isExplicit,
          _that.playCount,
          _that.favoriteCount,
          _that.artwork,
          _that.artistImage,
          _that.providerUrl,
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
      String seokey,
      String? trackId,
      String title,
      String artistNames,
      List<ArtistRef> artists,
      AlbumRef? album,
      int? durationSeconds,
      List<String> genres,
      String? language,
      String? label,
      String? releaseDate,
      bool isExplicit,
      String? playCount,
      int? favoriteCount,
      Artwork artwork,
      String? artistImage,
      String? providerUrl,
    )
    $default,
  ) {
    final _that = this;
    switch (_that) {
      case _Song():
        return $default(
          _that.seokey,
          _that.trackId,
          _that.title,
          _that.artistNames,
          _that.artists,
          _that.album,
          _that.durationSeconds,
          _that.genres,
          _that.language,
          _that.label,
          _that.releaseDate,
          _that.isExplicit,
          _that.playCount,
          _that.favoriteCount,
          _that.artwork,
          _that.artistImage,
          _that.providerUrl,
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
      String seokey,
      String? trackId,
      String title,
      String artistNames,
      List<ArtistRef> artists,
      AlbumRef? album,
      int? durationSeconds,
      List<String> genres,
      String? language,
      String? label,
      String? releaseDate,
      bool isExplicit,
      String? playCount,
      int? favoriteCount,
      Artwork artwork,
      String? artistImage,
      String? providerUrl,
    )?
    $default,
  ) {
    final _that = this;
    switch (_that) {
      case _Song() when $default != null:
        return $default(
          _that.seokey,
          _that.trackId,
          _that.title,
          _that.artistNames,
          _that.artists,
          _that.album,
          _that.durationSeconds,
          _that.genres,
          _that.language,
          _that.label,
          _that.releaseDate,
          _that.isExplicit,
          _that.playCount,
          _that.favoriteCount,
          _that.artwork,
          _that.artistImage,
          _that.providerUrl,
        );
      case _:
        return null;
    }
  }
}

/// @nodoc
@JsonSerializable()
class _Song extends Song {
  const _Song({
    required this.seokey,
    this.trackId,
    required this.title,
    this.artistNames = '',
    List<ArtistRef> artists = const <ArtistRef>[],
    this.album,
    this.durationSeconds,
    List<String> genres = const <String>[],
    this.language,
    this.label,
    this.releaseDate,
    this.isExplicit = false,
    this.playCount,
    this.favoriteCount,
    this.artwork = const Artwork(),
    this.artistImage,
    this.providerUrl,
  }) : _artists = artists,
       _genres = genres,
       super._();
  factory _Song.fromJson(Map<String, dynamic> json) => _$SongFromJson(json);

  @override
  final String seokey;
  @override
  final String? trackId;
  @override
  final String title;
  @override
  @JsonKey()
  final String artistNames;
  final List<ArtistRef> _artists;
  @override
  @JsonKey()
  List<ArtistRef> get artists {
    if (_artists is EqualUnmodifiableListView) return _artists;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_artists);
  }

  @override
  final AlbumRef? album;
  @override
  final int? durationSeconds;
  final List<String> _genres;
  @override
  @JsonKey()
  List<String> get genres {
    if (_genres is EqualUnmodifiableListView) return _genres;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_genres);
  }

  @override
  final String? language;
  @override
  final String? label;
  @override
  final String? releaseDate;
  @override
  @JsonKey()
  final bool isExplicit;
  @override
  final String? playCount;
  @override
  final int? favoriteCount;
  @override
  @JsonKey()
  final Artwork artwork;
  @override
  final String? artistImage;
  @override
  final String? providerUrl;

  /// Create a copy of Song
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  _$SongCopyWith<_Song> get copyWith =>
      __$SongCopyWithImpl<_Song>(this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$SongToJson(this);
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _Song &&
            (identical(other.seokey, seokey) || other.seokey == seokey) &&
            (identical(other.trackId, trackId) || other.trackId == trackId) &&
            (identical(other.title, title) || other.title == title) &&
            (identical(other.artistNames, artistNames) ||
                other.artistNames == artistNames) &&
            const DeepCollectionEquality().equals(other.artists, _artists) &&
            (identical(other.album, album) || other.album == album) &&
            (identical(other.durationSeconds, durationSeconds) ||
                other.durationSeconds == durationSeconds) &&
            const DeepCollectionEquality().equals(other.genres, _genres) &&
            (identical(other.language, language) ||
                other.language == language) &&
            (identical(other.label, label) || other.label == label) &&
            (identical(other.releaseDate, releaseDate) ||
                other.releaseDate == releaseDate) &&
            (identical(other.isExplicit, isExplicit) ||
                other.isExplicit == isExplicit) &&
            (identical(other.playCount, playCount) ||
                other.playCount == playCount) &&
            (identical(other.favoriteCount, favoriteCount) ||
                other.favoriteCount == favoriteCount) &&
            (identical(other.artwork, artwork) || other.artwork == artwork) &&
            (identical(other.artistImage, artistImage) ||
                other.artistImage == artistImage) &&
            (identical(other.providerUrl, providerUrl) ||
                other.providerUrl == providerUrl));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode {
    return Object.hash(
      runtimeType,
      seokey,
      trackId,
      title,
      artistNames,
      const DeepCollectionEquality().hash(_artists),
      album,
      durationSeconds,
      const DeepCollectionEquality().hash(_genres),
      language,
      label,
      releaseDate,
      isExplicit,
      playCount,
      favoriteCount,
      artwork,
      artistImage,
      providerUrl,
    );
  }

  @override
  String toString() {
    return 'Song(seokey: $seokey, trackId: $trackId, title: $title, artistNames: $artistNames, artists: $artists, album: $album, durationSeconds: $durationSeconds, genres: $genres, language: $language, label: $label, releaseDate: $releaseDate, isExplicit: $isExplicit, playCount: $playCount, favoriteCount: $favoriteCount, artwork: $artwork, artistImage: $artistImage, providerUrl: $providerUrl)';
  }
}

/// @nodoc
abstract mixin class _$SongCopyWith<$Res> implements $SongCopyWith<$Res> {
  factory _$SongCopyWith(_Song value, $Res Function(_Song) _then) =
      __$SongCopyWithImpl;
  @override
  @useResult
  $Res call({
    String seokey,
    String? trackId,
    String title,
    String artistNames,
    List<ArtistRef> artists,
    AlbumRef? album,
    int? durationSeconds,
    List<String> genres,
    String? language,
    String? label,
    String? releaseDate,
    bool isExplicit,
    String? playCount,
    int? favoriteCount,
    Artwork artwork,
    String? artistImage,
    String? providerUrl,
  });

  @override
  $AlbumRefCopyWith<$Res>? get album;
  @override
  $ArtworkCopyWith<$Res> get artwork;
}

/// @nodoc
class __$SongCopyWithImpl<$Res> implements _$SongCopyWith<$Res> {
  __$SongCopyWithImpl(this._self, this._then);

  final _Song _self;
  final $Res Function(_Song) _then;

  /// Create a copy of Song
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $Res call({
    Object? seokey = null,
    Object? trackId = freezed,
    Object? title = null,
    Object? artistNames = null,
    Object? artists = null,
    Object? album = freezed,
    Object? durationSeconds = freezed,
    Object? genres = null,
    Object? language = freezed,
    Object? label = freezed,
    Object? releaseDate = freezed,
    Object? isExplicit = null,
    Object? playCount = freezed,
    Object? favoriteCount = freezed,
    Object? artwork = null,
    Object? artistImage = freezed,
    Object? providerUrl = freezed,
  }) {
    return _then(
      _Song(
        seokey: null == seokey
            ? _self.seokey
            : seokey // ignore: cast_nullable_to_non_nullable
                  as String,
        trackId: freezed == trackId
            ? _self.trackId
            : trackId // ignore: cast_nullable_to_non_nullable
                  as String?,
        title: null == title
            ? _self.title
            : title // ignore: cast_nullable_to_non_nullable
                  as String,
        artistNames: null == artistNames
            ? _self.artistNames
            : artistNames // ignore: cast_nullable_to_non_nullable
                  as String,
        artists: null == artists
            ? _self._artists
            : artists // ignore: cast_nullable_to_non_nullable
                  as List<ArtistRef>,
        album: freezed == album
            ? _self.album
            : album // ignore: cast_nullable_to_non_nullable
                  as AlbumRef?,
        durationSeconds: freezed == durationSeconds
            ? _self.durationSeconds
            : durationSeconds // ignore: cast_nullable_to_non_nullable
                  as int?,
        genres: null == genres
            ? _self._genres
            : genres // ignore: cast_nullable_to_non_nullable
                  as List<String>,
        language: freezed == language
            ? _self.language
            : language // ignore: cast_nullable_to_non_nullable
                  as String?,
        label: freezed == label
            ? _self.label
            : label // ignore: cast_nullable_to_non_nullable
                  as String?,
        releaseDate: freezed == releaseDate
            ? _self.releaseDate
            : releaseDate // ignore: cast_nullable_to_non_nullable
                  as String?,
        isExplicit: null == isExplicit
            ? _self.isExplicit
            : isExplicit // ignore: cast_nullable_to_non_nullable
                  as bool,
        playCount: freezed == playCount
            ? _self.playCount
            : playCount // ignore: cast_nullable_to_non_nullable
                  as String?,
        favoriteCount: freezed == favoriteCount
            ? _self.favoriteCount
            : favoriteCount // ignore: cast_nullable_to_non_nullable
                  as int?,
        artwork: null == artwork
            ? _self.artwork
            : artwork // ignore: cast_nullable_to_non_nullable
                  as Artwork,
        artistImage: freezed == artistImage
            ? _self.artistImage
            : artistImage // ignore: cast_nullable_to_non_nullable
                  as String?,
        providerUrl: freezed == providerUrl
            ? _self.providerUrl
            : providerUrl // ignore: cast_nullable_to_non_nullable
                  as String?,
      ),
    );
  }

  /// Create a copy of Song
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $AlbumRefCopyWith<$Res>? get album {
    if (_self.album == null) {
      return null;
    }

    return $AlbumRefCopyWith<$Res>(_self.album!, (value) {
      return _then(_self.copyWith(album: value));
    });
  }

  /// Create a copy of Song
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
mixin _$Album {
  String get seokey;
  String? get albumId;
  String get title;
  String get artistNames;
  List<ArtistRef> get artists;
  int? get durationSeconds;
  bool get isExplicit;
  String? get language;
  String? get label;
  int? get trackCount;
  String? get releaseDate;
  String? get playCount;
  int? get favoriteCount;
  Artwork get artwork;
  String? get providerUrl;

  /// Only populated by the album details endpoint.
  List<Song>? get tracks;

  /// Create a copy of Album
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $AlbumCopyWith<Album> get copyWith =>
      _$AlbumCopyWithImpl<Album>(this as Album, _$identity);

  /// Serializes this Album to a JSON map.
  Map<String, dynamic> toJson();

  @override
  bool operator ==(Object other) {
    final _this = this as Album;
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is Album &&
            (identical(other.seokey, _this.seokey) ||
                other.seokey == _this.seokey) &&
            (identical(other.albumId, _this.albumId) ||
                other.albumId == _this.albumId) &&
            (identical(other.title, _this.title) ||
                other.title == _this.title) &&
            (identical(other.artistNames, _this.artistNames) ||
                other.artistNames == _this.artistNames) &&
            const DeepCollectionEquality().equals(
              other.artists,
              _this.artists,
            ) &&
            (identical(other.durationSeconds, _this.durationSeconds) ||
                other.durationSeconds == _this.durationSeconds) &&
            (identical(other.isExplicit, _this.isExplicit) ||
                other.isExplicit == _this.isExplicit) &&
            (identical(other.language, _this.language) ||
                other.language == _this.language) &&
            (identical(other.label, _this.label) ||
                other.label == _this.label) &&
            (identical(other.trackCount, _this.trackCount) ||
                other.trackCount == _this.trackCount) &&
            (identical(other.releaseDate, _this.releaseDate) ||
                other.releaseDate == _this.releaseDate) &&
            (identical(other.playCount, _this.playCount) ||
                other.playCount == _this.playCount) &&
            (identical(other.favoriteCount, _this.favoriteCount) ||
                other.favoriteCount == _this.favoriteCount) &&
            (identical(other.artwork, _this.artwork) ||
                other.artwork == _this.artwork) &&
            (identical(other.providerUrl, _this.providerUrl) ||
                other.providerUrl == _this.providerUrl) &&
            const DeepCollectionEquality().equals(other.tracks, _this.tracks));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode {
    final _this = this as Album;
    return Object.hash(
      runtimeType,
      _this.seokey,
      _this.albumId,
      _this.title,
      _this.artistNames,
      const DeepCollectionEquality().hash(_this.artists),
      _this.durationSeconds,
      _this.isExplicit,
      _this.language,
      _this.label,
      _this.trackCount,
      _this.releaseDate,
      _this.playCount,
      _this.favoriteCount,
      _this.artwork,
      _this.providerUrl,
      const DeepCollectionEquality().hash(_this.tracks),
    );
  }

  @override
  String toString() {
    final _this = this as Album;
    return 'Album(seokey: ${_this.seokey}, albumId: ${_this.albumId}, title: ${_this.title}, artistNames: ${_this.artistNames}, artists: ${_this.artists}, durationSeconds: ${_this.durationSeconds}, isExplicit: ${_this.isExplicit}, language: ${_this.language}, label: ${_this.label}, trackCount: ${_this.trackCount}, releaseDate: ${_this.releaseDate}, playCount: ${_this.playCount}, favoriteCount: ${_this.favoriteCount}, artwork: ${_this.artwork}, providerUrl: ${_this.providerUrl}, tracks: ${_this.tracks})';
  }
}

/// @nodoc
abstract mixin class $AlbumCopyWith<$Res> {
  factory $AlbumCopyWith(Album value, $Res Function(Album) _then) =
      _$AlbumCopyWithImpl;
  @useResult
  $Res call({
    String seokey,
    String? albumId,
    String title,
    String artistNames,
    List<ArtistRef> artists,
    int? durationSeconds,
    bool isExplicit,
    String? language,
    String? label,
    int? trackCount,
    String? releaseDate,
    String? playCount,
    int? favoriteCount,
    Artwork artwork,
    String? providerUrl,
    List<Song>? tracks,
  });

  $ArtworkCopyWith<$Res> get artwork;
}

/// @nodoc
class _$AlbumCopyWithImpl<$Res> implements $AlbumCopyWith<$Res> {
  _$AlbumCopyWithImpl(this._self, this._then);

  final Album _self;
  final $Res Function(Album) _then;

  /// Create a copy of Album
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? seokey = null,
    Object? albumId = freezed,
    Object? title = null,
    Object? artistNames = null,
    Object? artists = null,
    Object? durationSeconds = freezed,
    Object? isExplicit = null,
    Object? language = freezed,
    Object? label = freezed,
    Object? trackCount = freezed,
    Object? releaseDate = freezed,
    Object? playCount = freezed,
    Object? favoriteCount = freezed,
    Object? artwork = null,
    Object? providerUrl = freezed,
    Object? tracks = freezed,
  }) {
    return _then(
      Album(
        seokey: null == seokey
            ? _self.seokey
            : seokey // ignore: cast_nullable_to_non_nullable
                  as String,
        albumId: freezed == albumId
            ? _self.albumId
            : albumId // ignore: cast_nullable_to_non_nullable
                  as String?,
        title: null == title
            ? _self.title
            : title // ignore: cast_nullable_to_non_nullable
                  as String,
        artistNames: null == artistNames
            ? _self.artistNames
            : artistNames // ignore: cast_nullable_to_non_nullable
                  as String,
        artists: null == artists
            ? _self.artists
            : artists // ignore: cast_nullable_to_non_nullable
                  as List<ArtistRef>,
        durationSeconds: freezed == durationSeconds
            ? _self.durationSeconds
            : durationSeconds // ignore: cast_nullable_to_non_nullable
                  as int?,
        isExplicit: null == isExplicit
            ? _self.isExplicit
            : isExplicit // ignore: cast_nullable_to_non_nullable
                  as bool,
        language: freezed == language
            ? _self.language
            : language // ignore: cast_nullable_to_non_nullable
                  as String?,
        label: freezed == label
            ? _self.label
            : label // ignore: cast_nullable_to_non_nullable
                  as String?,
        trackCount: freezed == trackCount
            ? _self.trackCount
            : trackCount // ignore: cast_nullable_to_non_nullable
                  as int?,
        releaseDate: freezed == releaseDate
            ? _self.releaseDate
            : releaseDate // ignore: cast_nullable_to_non_nullable
                  as String?,
        playCount: freezed == playCount
            ? _self.playCount
            : playCount // ignore: cast_nullable_to_non_nullable
                  as String?,
        favoriteCount: freezed == favoriteCount
            ? _self.favoriteCount
            : favoriteCount // ignore: cast_nullable_to_non_nullable
                  as int?,
        artwork: null == artwork
            ? _self.artwork
            : artwork // ignore: cast_nullable_to_non_nullable
                  as Artwork,
        providerUrl: freezed == providerUrl
            ? _self.providerUrl
            : providerUrl // ignore: cast_nullable_to_non_nullable
                  as String?,
        tracks: freezed == tracks
            ? _self.tracks
            : tracks // ignore: cast_nullable_to_non_nullable
                  as List<Song>?,
      ),
    );
  }

  /// Create a copy of Album
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $ArtworkCopyWith<$Res> get artwork {
    return $ArtworkCopyWith<$Res>(_self.artwork, (value) {
      return _then(_self.copyWith(artwork: value));
    });
  }
}

/// Adds pattern-matching-related methods to [Album].
extension AlbumPatterns on Album {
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
    TResult Function(_Album value)? $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _Album() when $default != null:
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
    TResult Function(_Album value) $default,
  ) {
    final _that = this;
    switch (_that) {
      case _Album():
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
    TResult? Function(_Album value)? $default,
  ) {
    final _that = this;
    switch (_that) {
      case _Album() when $default != null:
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
      String seokey,
      String? albumId,
      String title,
      String artistNames,
      List<ArtistRef> artists,
      int? durationSeconds,
      bool isExplicit,
      String? language,
      String? label,
      int? trackCount,
      String? releaseDate,
      String? playCount,
      int? favoriteCount,
      Artwork artwork,
      String? providerUrl,
      List<Song>? tracks,
    )?
    $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _Album() when $default != null:
        return $default(
          _that.seokey,
          _that.albumId,
          _that.title,
          _that.artistNames,
          _that.artists,
          _that.durationSeconds,
          _that.isExplicit,
          _that.language,
          _that.label,
          _that.trackCount,
          _that.releaseDate,
          _that.playCount,
          _that.favoriteCount,
          _that.artwork,
          _that.providerUrl,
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
      String seokey,
      String? albumId,
      String title,
      String artistNames,
      List<ArtistRef> artists,
      int? durationSeconds,
      bool isExplicit,
      String? language,
      String? label,
      int? trackCount,
      String? releaseDate,
      String? playCount,
      int? favoriteCount,
      Artwork artwork,
      String? providerUrl,
      List<Song>? tracks,
    )
    $default,
  ) {
    final _that = this;
    switch (_that) {
      case _Album():
        return $default(
          _that.seokey,
          _that.albumId,
          _that.title,
          _that.artistNames,
          _that.artists,
          _that.durationSeconds,
          _that.isExplicit,
          _that.language,
          _that.label,
          _that.trackCount,
          _that.releaseDate,
          _that.playCount,
          _that.favoriteCount,
          _that.artwork,
          _that.providerUrl,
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
      String seokey,
      String? albumId,
      String title,
      String artistNames,
      List<ArtistRef> artists,
      int? durationSeconds,
      bool isExplicit,
      String? language,
      String? label,
      int? trackCount,
      String? releaseDate,
      String? playCount,
      int? favoriteCount,
      Artwork artwork,
      String? providerUrl,
      List<Song>? tracks,
    )?
    $default,
  ) {
    final _that = this;
    switch (_that) {
      case _Album() when $default != null:
        return $default(
          _that.seokey,
          _that.albumId,
          _that.title,
          _that.artistNames,
          _that.artists,
          _that.durationSeconds,
          _that.isExplicit,
          _that.language,
          _that.label,
          _that.trackCount,
          _that.releaseDate,
          _that.playCount,
          _that.favoriteCount,
          _that.artwork,
          _that.providerUrl,
          _that.tracks,
        );
      case _:
        return null;
    }
  }
}

/// @nodoc
@JsonSerializable()
class _Album extends Album {
  const _Album({
    required this.seokey,
    this.albumId,
    required this.title,
    this.artistNames = '',
    List<ArtistRef> artists = const <ArtistRef>[],
    this.durationSeconds,
    this.isExplicit = false,
    this.language,
    this.label,
    this.trackCount,
    this.releaseDate,
    this.playCount,
    this.favoriteCount,
    this.artwork = const Artwork(),
    this.providerUrl,
    List<Song>? tracks,
  }) : _artists = artists,
       _tracks = tracks,
       super._();
  factory _Album.fromJson(Map<String, dynamic> json) => _$AlbumFromJson(json);

  @override
  final String seokey;
  @override
  final String? albumId;
  @override
  final String title;
  @override
  @JsonKey()
  final String artistNames;
  final List<ArtistRef> _artists;
  @override
  @JsonKey()
  List<ArtistRef> get artists {
    if (_artists is EqualUnmodifiableListView) return _artists;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_artists);
  }

  @override
  final int? durationSeconds;
  @override
  @JsonKey()
  final bool isExplicit;
  @override
  final String? language;
  @override
  final String? label;
  @override
  final int? trackCount;
  @override
  final String? releaseDate;
  @override
  final String? playCount;
  @override
  final int? favoriteCount;
  @override
  @JsonKey()
  final Artwork artwork;
  @override
  final String? providerUrl;

  /// Only populated by the album details endpoint.
  final List<Song>? _tracks;

  /// Only populated by the album details endpoint.
  @override
  List<Song>? get tracks {
    final value = _tracks;
    if (value == null) return null;
    if (_tracks is EqualUnmodifiableListView) return _tracks;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(value);
  }

  /// Create a copy of Album
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  _$AlbumCopyWith<_Album> get copyWith =>
      __$AlbumCopyWithImpl<_Album>(this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$AlbumToJson(this);
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _Album &&
            (identical(other.seokey, seokey) || other.seokey == seokey) &&
            (identical(other.albumId, albumId) || other.albumId == albumId) &&
            (identical(other.title, title) || other.title == title) &&
            (identical(other.artistNames, artistNames) ||
                other.artistNames == artistNames) &&
            const DeepCollectionEquality().equals(other.artists, _artists) &&
            (identical(other.durationSeconds, durationSeconds) ||
                other.durationSeconds == durationSeconds) &&
            (identical(other.isExplicit, isExplicit) ||
                other.isExplicit == isExplicit) &&
            (identical(other.language, language) ||
                other.language == language) &&
            (identical(other.label, label) || other.label == label) &&
            (identical(other.trackCount, trackCount) ||
                other.trackCount == trackCount) &&
            (identical(other.releaseDate, releaseDate) ||
                other.releaseDate == releaseDate) &&
            (identical(other.playCount, playCount) ||
                other.playCount == playCount) &&
            (identical(other.favoriteCount, favoriteCount) ||
                other.favoriteCount == favoriteCount) &&
            (identical(other.artwork, artwork) || other.artwork == artwork) &&
            (identical(other.providerUrl, providerUrl) ||
                other.providerUrl == providerUrl) &&
            const DeepCollectionEquality().equals(other.tracks, _tracks));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode {
    return Object.hash(
      runtimeType,
      seokey,
      albumId,
      title,
      artistNames,
      const DeepCollectionEquality().hash(_artists),
      durationSeconds,
      isExplicit,
      language,
      label,
      trackCount,
      releaseDate,
      playCount,
      favoriteCount,
      artwork,
      providerUrl,
      const DeepCollectionEquality().hash(_tracks),
    );
  }

  @override
  String toString() {
    return 'Album(seokey: $seokey, albumId: $albumId, title: $title, artistNames: $artistNames, artists: $artists, durationSeconds: $durationSeconds, isExplicit: $isExplicit, language: $language, label: $label, trackCount: $trackCount, releaseDate: $releaseDate, playCount: $playCount, favoriteCount: $favoriteCount, artwork: $artwork, providerUrl: $providerUrl, tracks: $tracks)';
  }
}

/// @nodoc
abstract mixin class _$AlbumCopyWith<$Res> implements $AlbumCopyWith<$Res> {
  factory _$AlbumCopyWith(_Album value, $Res Function(_Album) _then) =
      __$AlbumCopyWithImpl;
  @override
  @useResult
  $Res call({
    String seokey,
    String? albumId,
    String title,
    String artistNames,
    List<ArtistRef> artists,
    int? durationSeconds,
    bool isExplicit,
    String? language,
    String? label,
    int? trackCount,
    String? releaseDate,
    String? playCount,
    int? favoriteCount,
    Artwork artwork,
    String? providerUrl,
    List<Song>? tracks,
  });

  @override
  $ArtworkCopyWith<$Res> get artwork;
}

/// @nodoc
class __$AlbumCopyWithImpl<$Res> implements _$AlbumCopyWith<$Res> {
  __$AlbumCopyWithImpl(this._self, this._then);

  final _Album _self;
  final $Res Function(_Album) _then;

  /// Create a copy of Album
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $Res call({
    Object? seokey = null,
    Object? albumId = freezed,
    Object? title = null,
    Object? artistNames = null,
    Object? artists = null,
    Object? durationSeconds = freezed,
    Object? isExplicit = null,
    Object? language = freezed,
    Object? label = freezed,
    Object? trackCount = freezed,
    Object? releaseDate = freezed,
    Object? playCount = freezed,
    Object? favoriteCount = freezed,
    Object? artwork = null,
    Object? providerUrl = freezed,
    Object? tracks = freezed,
  }) {
    return _then(
      _Album(
        seokey: null == seokey
            ? _self.seokey
            : seokey // ignore: cast_nullable_to_non_nullable
                  as String,
        albumId: freezed == albumId
            ? _self.albumId
            : albumId // ignore: cast_nullable_to_non_nullable
                  as String?,
        title: null == title
            ? _self.title
            : title // ignore: cast_nullable_to_non_nullable
                  as String,
        artistNames: null == artistNames
            ? _self.artistNames
            : artistNames // ignore: cast_nullable_to_non_nullable
                  as String,
        artists: null == artists
            ? _self._artists
            : artists // ignore: cast_nullable_to_non_nullable
                  as List<ArtistRef>,
        durationSeconds: freezed == durationSeconds
            ? _self.durationSeconds
            : durationSeconds // ignore: cast_nullable_to_non_nullable
                  as int?,
        isExplicit: null == isExplicit
            ? _self.isExplicit
            : isExplicit // ignore: cast_nullable_to_non_nullable
                  as bool,
        language: freezed == language
            ? _self.language
            : language // ignore: cast_nullable_to_non_nullable
                  as String?,
        label: freezed == label
            ? _self.label
            : label // ignore: cast_nullable_to_non_nullable
                  as String?,
        trackCount: freezed == trackCount
            ? _self.trackCount
            : trackCount // ignore: cast_nullable_to_non_nullable
                  as int?,
        releaseDate: freezed == releaseDate
            ? _self.releaseDate
            : releaseDate // ignore: cast_nullable_to_non_nullable
                  as String?,
        playCount: freezed == playCount
            ? _self.playCount
            : playCount // ignore: cast_nullable_to_non_nullable
                  as String?,
        favoriteCount: freezed == favoriteCount
            ? _self.favoriteCount
            : favoriteCount // ignore: cast_nullable_to_non_nullable
                  as int?,
        artwork: null == artwork
            ? _self.artwork
            : artwork // ignore: cast_nullable_to_non_nullable
                  as Artwork,
        providerUrl: freezed == providerUrl
            ? _self.providerUrl
            : providerUrl // ignore: cast_nullable_to_non_nullable
                  as String?,
        tracks: freezed == tracks
            ? _self._tracks
            : tracks // ignore: cast_nullable_to_non_nullable
                  as List<Song>?,
      ),
    );
  }

  /// Create a copy of Album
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
mixin _$Artist {
  String get seokey;
  String? get artistId;
  String get name;
  int? get songCount;
  int? get albumCount;
  int? get favoriteCount;
  Artwork get artwork;
  String? get providerUrl;

  /// Only populated by the artist details endpoint.
  List<Song>? get topTracks;
  int? get totalTracks;

  /// Create a copy of Artist
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $ArtistCopyWith<Artist> get copyWith =>
      _$ArtistCopyWithImpl<Artist>(this as Artist, _$identity);

  /// Serializes this Artist to a JSON map.
  Map<String, dynamic> toJson();

  @override
  bool operator ==(Object other) {
    final _this = this as Artist;
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is Artist &&
            (identical(other.seokey, _this.seokey) ||
                other.seokey == _this.seokey) &&
            (identical(other.artistId, _this.artistId) ||
                other.artistId == _this.artistId) &&
            (identical(other.name, _this.name) || other.name == _this.name) &&
            (identical(other.songCount, _this.songCount) ||
                other.songCount == _this.songCount) &&
            (identical(other.albumCount, _this.albumCount) ||
                other.albumCount == _this.albumCount) &&
            (identical(other.favoriteCount, _this.favoriteCount) ||
                other.favoriteCount == _this.favoriteCount) &&
            (identical(other.artwork, _this.artwork) ||
                other.artwork == _this.artwork) &&
            (identical(other.providerUrl, _this.providerUrl) ||
                other.providerUrl == _this.providerUrl) &&
            const DeepCollectionEquality().equals(
              other.topTracks,
              _this.topTracks,
            ) &&
            (identical(other.totalTracks, _this.totalTracks) ||
                other.totalTracks == _this.totalTracks));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode {
    final _this = this as Artist;
    return Object.hash(
      runtimeType,
      _this.seokey,
      _this.artistId,
      _this.name,
      _this.songCount,
      _this.albumCount,
      _this.favoriteCount,
      _this.artwork,
      _this.providerUrl,
      const DeepCollectionEquality().hash(_this.topTracks),
      _this.totalTracks,
    );
  }

  @override
  String toString() {
    final _this = this as Artist;
    return 'Artist(seokey: ${_this.seokey}, artistId: ${_this.artistId}, name: ${_this.name}, songCount: ${_this.songCount}, albumCount: ${_this.albumCount}, favoriteCount: ${_this.favoriteCount}, artwork: ${_this.artwork}, providerUrl: ${_this.providerUrl}, topTracks: ${_this.topTracks}, totalTracks: ${_this.totalTracks})';
  }
}

/// @nodoc
abstract mixin class $ArtistCopyWith<$Res> {
  factory $ArtistCopyWith(Artist value, $Res Function(Artist) _then) =
      _$ArtistCopyWithImpl;
  @useResult
  $Res call({
    String seokey,
    String? artistId,
    String name,
    int? songCount,
    int? albumCount,
    int? favoriteCount,
    Artwork artwork,
    String? providerUrl,
    List<Song>? topTracks,
    int? totalTracks,
  });

  $ArtworkCopyWith<$Res> get artwork;
}

/// @nodoc
class _$ArtistCopyWithImpl<$Res> implements $ArtistCopyWith<$Res> {
  _$ArtistCopyWithImpl(this._self, this._then);

  final Artist _self;
  final $Res Function(Artist) _then;

  /// Create a copy of Artist
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? seokey = null,
    Object? artistId = freezed,
    Object? name = null,
    Object? songCount = freezed,
    Object? albumCount = freezed,
    Object? favoriteCount = freezed,
    Object? artwork = null,
    Object? providerUrl = freezed,
    Object? topTracks = freezed,
    Object? totalTracks = freezed,
  }) {
    return _then(
      Artist(
        seokey: null == seokey
            ? _self.seokey
            : seokey // ignore: cast_nullable_to_non_nullable
                  as String,
        artistId: freezed == artistId
            ? _self.artistId
            : artistId // ignore: cast_nullable_to_non_nullable
                  as String?,
        name: null == name
            ? _self.name
            : name // ignore: cast_nullable_to_non_nullable
                  as String,
        songCount: freezed == songCount
            ? _self.songCount
            : songCount // ignore: cast_nullable_to_non_nullable
                  as int?,
        albumCount: freezed == albumCount
            ? _self.albumCount
            : albumCount // ignore: cast_nullable_to_non_nullable
                  as int?,
        favoriteCount: freezed == favoriteCount
            ? _self.favoriteCount
            : favoriteCount // ignore: cast_nullable_to_non_nullable
                  as int?,
        artwork: null == artwork
            ? _self.artwork
            : artwork // ignore: cast_nullable_to_non_nullable
                  as Artwork,
        providerUrl: freezed == providerUrl
            ? _self.providerUrl
            : providerUrl // ignore: cast_nullable_to_non_nullable
                  as String?,
        topTracks: freezed == topTracks
            ? _self.topTracks
            : topTracks // ignore: cast_nullable_to_non_nullable
                  as List<Song>?,
        totalTracks: freezed == totalTracks
            ? _self.totalTracks
            : totalTracks // ignore: cast_nullable_to_non_nullable
                  as int?,
      ),
    );
  }

  /// Create a copy of Artist
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $ArtworkCopyWith<$Res> get artwork {
    return $ArtworkCopyWith<$Res>(_self.artwork, (value) {
      return _then(_self.copyWith(artwork: value));
    });
  }
}

/// Adds pattern-matching-related methods to [Artist].
extension ArtistPatterns on Artist {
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
    TResult Function(_Artist value)? $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _Artist() when $default != null:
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
    TResult Function(_Artist value) $default,
  ) {
    final _that = this;
    switch (_that) {
      case _Artist():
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
    TResult? Function(_Artist value)? $default,
  ) {
    final _that = this;
    switch (_that) {
      case _Artist() when $default != null:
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
      String seokey,
      String? artistId,
      String name,
      int? songCount,
      int? albumCount,
      int? favoriteCount,
      Artwork artwork,
      String? providerUrl,
      List<Song>? topTracks,
      int? totalTracks,
    )?
    $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _Artist() when $default != null:
        return $default(
          _that.seokey,
          _that.artistId,
          _that.name,
          _that.songCount,
          _that.albumCount,
          _that.favoriteCount,
          _that.artwork,
          _that.providerUrl,
          _that.topTracks,
          _that.totalTracks,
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
      String seokey,
      String? artistId,
      String name,
      int? songCount,
      int? albumCount,
      int? favoriteCount,
      Artwork artwork,
      String? providerUrl,
      List<Song>? topTracks,
      int? totalTracks,
    )
    $default,
  ) {
    final _that = this;
    switch (_that) {
      case _Artist():
        return $default(
          _that.seokey,
          _that.artistId,
          _that.name,
          _that.songCount,
          _that.albumCount,
          _that.favoriteCount,
          _that.artwork,
          _that.providerUrl,
          _that.topTracks,
          _that.totalTracks,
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
      String seokey,
      String? artistId,
      String name,
      int? songCount,
      int? albumCount,
      int? favoriteCount,
      Artwork artwork,
      String? providerUrl,
      List<Song>? topTracks,
      int? totalTracks,
    )?
    $default,
  ) {
    final _that = this;
    switch (_that) {
      case _Artist() when $default != null:
        return $default(
          _that.seokey,
          _that.artistId,
          _that.name,
          _that.songCount,
          _that.albumCount,
          _that.favoriteCount,
          _that.artwork,
          _that.providerUrl,
          _that.topTracks,
          _that.totalTracks,
        );
      case _:
        return null;
    }
  }
}

/// @nodoc
@JsonSerializable()
class _Artist implements Artist {
  const _Artist({
    required this.seokey,
    this.artistId,
    required this.name,
    this.songCount,
    this.albumCount,
    this.favoriteCount,
    this.artwork = const Artwork(),
    this.providerUrl,
    List<Song>? topTracks,
    this.totalTracks,
  }) : _topTracks = topTracks;
  factory _Artist.fromJson(Map<String, dynamic> json) => _$ArtistFromJson(json);

  @override
  final String seokey;
  @override
  final String? artistId;
  @override
  final String name;
  @override
  final int? songCount;
  @override
  final int? albumCount;
  @override
  final int? favoriteCount;
  @override
  @JsonKey()
  final Artwork artwork;
  @override
  final String? providerUrl;

  /// Only populated by the artist details endpoint.
  final List<Song>? _topTracks;

  /// Only populated by the artist details endpoint.
  @override
  List<Song>? get topTracks {
    final value = _topTracks;
    if (value == null) return null;
    if (_topTracks is EqualUnmodifiableListView) return _topTracks;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(value);
  }

  @override
  final int? totalTracks;

  /// Create a copy of Artist
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  _$ArtistCopyWith<_Artist> get copyWith =>
      __$ArtistCopyWithImpl<_Artist>(this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$ArtistToJson(this);
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _Artist &&
            (identical(other.seokey, seokey) || other.seokey == seokey) &&
            (identical(other.artistId, artistId) ||
                other.artistId == artistId) &&
            (identical(other.name, name) || other.name == name) &&
            (identical(other.songCount, songCount) ||
                other.songCount == songCount) &&
            (identical(other.albumCount, albumCount) ||
                other.albumCount == albumCount) &&
            (identical(other.favoriteCount, favoriteCount) ||
                other.favoriteCount == favoriteCount) &&
            (identical(other.artwork, artwork) || other.artwork == artwork) &&
            (identical(other.providerUrl, providerUrl) ||
                other.providerUrl == providerUrl) &&
            const DeepCollectionEquality().equals(
              other.topTracks,
              _topTracks,
            ) &&
            (identical(other.totalTracks, totalTracks) ||
                other.totalTracks == totalTracks));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode {
    return Object.hash(
      runtimeType,
      seokey,
      artistId,
      name,
      songCount,
      albumCount,
      favoriteCount,
      artwork,
      providerUrl,
      const DeepCollectionEquality().hash(_topTracks),
      totalTracks,
    );
  }

  @override
  String toString() {
    return 'Artist(seokey: $seokey, artistId: $artistId, name: $name, songCount: $songCount, albumCount: $albumCount, favoriteCount: $favoriteCount, artwork: $artwork, providerUrl: $providerUrl, topTracks: $topTracks, totalTracks: $totalTracks)';
  }
}

/// @nodoc
abstract mixin class _$ArtistCopyWith<$Res> implements $ArtistCopyWith<$Res> {
  factory _$ArtistCopyWith(_Artist value, $Res Function(_Artist) _then) =
      __$ArtistCopyWithImpl;
  @override
  @useResult
  $Res call({
    String seokey,
    String? artistId,
    String name,
    int? songCount,
    int? albumCount,
    int? favoriteCount,
    Artwork artwork,
    String? providerUrl,
    List<Song>? topTracks,
    int? totalTracks,
  });

  @override
  $ArtworkCopyWith<$Res> get artwork;
}

/// @nodoc
class __$ArtistCopyWithImpl<$Res> implements _$ArtistCopyWith<$Res> {
  __$ArtistCopyWithImpl(this._self, this._then);

  final _Artist _self;
  final $Res Function(_Artist) _then;

  /// Create a copy of Artist
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $Res call({
    Object? seokey = null,
    Object? artistId = freezed,
    Object? name = null,
    Object? songCount = freezed,
    Object? albumCount = freezed,
    Object? favoriteCount = freezed,
    Object? artwork = null,
    Object? providerUrl = freezed,
    Object? topTracks = freezed,
    Object? totalTracks = freezed,
  }) {
    return _then(
      _Artist(
        seokey: null == seokey
            ? _self.seokey
            : seokey // ignore: cast_nullable_to_non_nullable
                  as String,
        artistId: freezed == artistId
            ? _self.artistId
            : artistId // ignore: cast_nullable_to_non_nullable
                  as String?,
        name: null == name
            ? _self.name
            : name // ignore: cast_nullable_to_non_nullable
                  as String,
        songCount: freezed == songCount
            ? _self.songCount
            : songCount // ignore: cast_nullable_to_non_nullable
                  as int?,
        albumCount: freezed == albumCount
            ? _self.albumCount
            : albumCount // ignore: cast_nullable_to_non_nullable
                  as int?,
        favoriteCount: freezed == favoriteCount
            ? _self.favoriteCount
            : favoriteCount // ignore: cast_nullable_to_non_nullable
                  as int?,
        artwork: null == artwork
            ? _self.artwork
            : artwork // ignore: cast_nullable_to_non_nullable
                  as Artwork,
        providerUrl: freezed == providerUrl
            ? _self.providerUrl
            : providerUrl // ignore: cast_nullable_to_non_nullable
                  as String?,
        topTracks: freezed == topTracks
            ? _self._topTracks
            : topTracks // ignore: cast_nullable_to_non_nullable
                  as List<Song>?,
        totalTracks: freezed == totalTracks
            ? _self.totalTracks
            : totalTracks // ignore: cast_nullable_to_non_nullable
                  as int?,
      ),
    );
  }

  /// Create a copy of Artist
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
mixin _$ArtistTracks {
  ArtistRef get artist;
  List<Song> get tracks;
  int? get total;
  int get page;
  int get limit;

  /// Create a copy of ArtistTracks
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $ArtistTracksCopyWith<ArtistTracks> get copyWith =>
      _$ArtistTracksCopyWithImpl<ArtistTracks>(
        this as ArtistTracks,
        _$identity,
      );

  /// Serializes this ArtistTracks to a JSON map.
  Map<String, dynamic> toJson();

  @override
  bool operator ==(Object other) {
    final _this = this as ArtistTracks;
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is ArtistTracks &&
            (identical(other.artist, _this.artist) ||
                other.artist == _this.artist) &&
            const DeepCollectionEquality().equals(other.tracks, _this.tracks) &&
            (identical(other.total, _this.total) ||
                other.total == _this.total) &&
            (identical(other.page, _this.page) || other.page == _this.page) &&
            (identical(other.limit, _this.limit) ||
                other.limit == _this.limit));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode {
    final _this = this as ArtistTracks;
    return Object.hash(
      runtimeType,
      _this.artist,
      const DeepCollectionEquality().hash(_this.tracks),
      _this.total,
      _this.page,
      _this.limit,
    );
  }

  @override
  String toString() {
    final _this = this as ArtistTracks;
    return 'ArtistTracks(artist: ${_this.artist}, tracks: ${_this.tracks}, total: ${_this.total}, page: ${_this.page}, limit: ${_this.limit})';
  }
}

/// @nodoc
abstract mixin class $ArtistTracksCopyWith<$Res> {
  factory $ArtistTracksCopyWith(
    ArtistTracks value,
    $Res Function(ArtistTracks) _then,
  ) = _$ArtistTracksCopyWithImpl;
  @useResult
  $Res call({
    ArtistRef artist,
    List<Song> tracks,
    int? total,
    int page,
    int limit,
  });

  $ArtistRefCopyWith<$Res> get artist;
}

/// @nodoc
class _$ArtistTracksCopyWithImpl<$Res> implements $ArtistTracksCopyWith<$Res> {
  _$ArtistTracksCopyWithImpl(this._self, this._then);

  final ArtistTracks _self;
  final $Res Function(ArtistTracks) _then;

  /// Create a copy of ArtistTracks
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? artist = null,
    Object? tracks = null,
    Object? total = freezed,
    Object? page = null,
    Object? limit = null,
  }) {
    return _then(
      ArtistTracks(
        artist: null == artist
            ? _self.artist
            : artist // ignore: cast_nullable_to_non_nullable
                  as ArtistRef,
        tracks: null == tracks
            ? _self.tracks
            : tracks // ignore: cast_nullable_to_non_nullable
                  as List<Song>,
        total: freezed == total
            ? _self.total
            : total // ignore: cast_nullable_to_non_nullable
                  as int?,
        page: null == page
            ? _self.page
            : page // ignore: cast_nullable_to_non_nullable
                  as int,
        limit: null == limit
            ? _self.limit
            : limit // ignore: cast_nullable_to_non_nullable
                  as int,
      ),
    );
  }

  /// Create a copy of ArtistTracks
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $ArtistRefCopyWith<$Res> get artist {
    return $ArtistRefCopyWith<$Res>(_self.artist, (value) {
      return _then(_self.copyWith(artist: value));
    });
  }
}

/// Adds pattern-matching-related methods to [ArtistTracks].
extension ArtistTracksPatterns on ArtistTracks {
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
    TResult Function(_ArtistTracks value)? $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _ArtistTracks() when $default != null:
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
    TResult Function(_ArtistTracks value) $default,
  ) {
    final _that = this;
    switch (_that) {
      case _ArtistTracks():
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
    TResult? Function(_ArtistTracks value)? $default,
  ) {
    final _that = this;
    switch (_that) {
      case _ArtistTracks() when $default != null:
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
      ArtistRef artist,
      List<Song> tracks,
      int? total,
      int page,
      int limit,
    )?
    $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _ArtistTracks() when $default != null:
        return $default(
          _that.artist,
          _that.tracks,
          _that.total,
          _that.page,
          _that.limit,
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
      ArtistRef artist,
      List<Song> tracks,
      int? total,
      int page,
      int limit,
    )
    $default,
  ) {
    final _that = this;
    switch (_that) {
      case _ArtistTracks():
        return $default(
          _that.artist,
          _that.tracks,
          _that.total,
          _that.page,
          _that.limit,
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
      ArtistRef artist,
      List<Song> tracks,
      int? total,
      int page,
      int limit,
    )?
    $default,
  ) {
    final _that = this;
    switch (_that) {
      case _ArtistTracks() when $default != null:
        return $default(
          _that.artist,
          _that.tracks,
          _that.total,
          _that.page,
          _that.limit,
        );
      case _:
        return null;
    }
  }
}

/// @nodoc
@JsonSerializable()
class _ArtistTracks implements ArtistTracks {
  const _ArtistTracks({
    required this.artist,
    List<Song> tracks = const <Song>[],
    this.total,
    required this.page,
    required this.limit,
  }) : _tracks = tracks;
  factory _ArtistTracks.fromJson(Map<String, dynamic> json) =>
      _$ArtistTracksFromJson(json);

  @override
  final ArtistRef artist;
  final List<Song> _tracks;
  @override
  @JsonKey()
  List<Song> get tracks {
    if (_tracks is EqualUnmodifiableListView) return _tracks;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_tracks);
  }

  @override
  final int? total;
  @override
  final int page;
  @override
  final int limit;

  /// Create a copy of ArtistTracks
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  _$ArtistTracksCopyWith<_ArtistTracks> get copyWith =>
      __$ArtistTracksCopyWithImpl<_ArtistTracks>(this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$ArtistTracksToJson(this);
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _ArtistTracks &&
            (identical(other.artist, artist) || other.artist == artist) &&
            const DeepCollectionEquality().equals(other.tracks, _tracks) &&
            (identical(other.total, total) || other.total == total) &&
            (identical(other.page, page) || other.page == page) &&
            (identical(other.limit, limit) || other.limit == limit));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode {
    return Object.hash(
      runtimeType,
      artist,
      const DeepCollectionEquality().hash(_tracks),
      total,
      page,
      limit,
    );
  }

  @override
  String toString() {
    return 'ArtistTracks(artist: $artist, tracks: $tracks, total: $total, page: $page, limit: $limit)';
  }
}

/// @nodoc
abstract mixin class _$ArtistTracksCopyWith<$Res>
    implements $ArtistTracksCopyWith<$Res> {
  factory _$ArtistTracksCopyWith(
    _ArtistTracks value,
    $Res Function(_ArtistTracks) _then,
  ) = __$ArtistTracksCopyWithImpl;
  @override
  @useResult
  $Res call({
    ArtistRef artist,
    List<Song> tracks,
    int? total,
    int page,
    int limit,
  });

  @override
  $ArtistRefCopyWith<$Res> get artist;
}

/// @nodoc
class __$ArtistTracksCopyWithImpl<$Res>
    implements _$ArtistTracksCopyWith<$Res> {
  __$ArtistTracksCopyWithImpl(this._self, this._then);

  final _ArtistTracks _self;
  final $Res Function(_ArtistTracks) _then;

  /// Create a copy of ArtistTracks
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $Res call({
    Object? artist = null,
    Object? tracks = null,
    Object? total = freezed,
    Object? page = null,
    Object? limit = null,
  }) {
    return _then(
      _ArtistTracks(
        artist: null == artist
            ? _self.artist
            : artist // ignore: cast_nullable_to_non_nullable
                  as ArtistRef,
        tracks: null == tracks
            ? _self._tracks
            : tracks // ignore: cast_nullable_to_non_nullable
                  as List<Song>,
        total: freezed == total
            ? _self.total
            : total // ignore: cast_nullable_to_non_nullable
                  as int?,
        page: null == page
            ? _self.page
            : page // ignore: cast_nullable_to_non_nullable
                  as int,
        limit: null == limit
            ? _self.limit
            : limit // ignore: cast_nullable_to_non_nullable
                  as int,
      ),
    );
  }

  /// Create a copy of ArtistTracks
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $ArtistRefCopyWith<$Res> get artist {
    return $ArtistRefCopyWith<$Res>(_self.artist, (value) {
      return _then(_self.copyWith(artist: value));
    });
  }
}

/// @nodoc
mixin _$Chart {
  String get seokey;
  String? get playlistId;
  String get title;
  String? get language;
  int? get favoriteCount;
  bool get isExplicit;
  String? get playCount;
  Artwork get artwork;
  String? get providerUrl;

  /// Create a copy of Chart
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $ChartCopyWith<Chart> get copyWith =>
      _$ChartCopyWithImpl<Chart>(this as Chart, _$identity);

  /// Serializes this Chart to a JSON map.
  Map<String, dynamic> toJson();

  @override
  bool operator ==(Object other) {
    final _this = this as Chart;
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is Chart &&
            (identical(other.seokey, _this.seokey) ||
                other.seokey == _this.seokey) &&
            (identical(other.playlistId, _this.playlistId) ||
                other.playlistId == _this.playlistId) &&
            (identical(other.title, _this.title) ||
                other.title == _this.title) &&
            (identical(other.language, _this.language) ||
                other.language == _this.language) &&
            (identical(other.favoriteCount, _this.favoriteCount) ||
                other.favoriteCount == _this.favoriteCount) &&
            (identical(other.isExplicit, _this.isExplicit) ||
                other.isExplicit == _this.isExplicit) &&
            (identical(other.playCount, _this.playCount) ||
                other.playCount == _this.playCount) &&
            (identical(other.artwork, _this.artwork) ||
                other.artwork == _this.artwork) &&
            (identical(other.providerUrl, _this.providerUrl) ||
                other.providerUrl == _this.providerUrl));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode {
    final _this = this as Chart;
    return Object.hash(
      runtimeType,
      _this.seokey,
      _this.playlistId,
      _this.title,
      _this.language,
      _this.favoriteCount,
      _this.isExplicit,
      _this.playCount,
      _this.artwork,
      _this.providerUrl,
    );
  }

  @override
  String toString() {
    final _this = this as Chart;
    return 'Chart(seokey: ${_this.seokey}, playlistId: ${_this.playlistId}, title: ${_this.title}, language: ${_this.language}, favoriteCount: ${_this.favoriteCount}, isExplicit: ${_this.isExplicit}, playCount: ${_this.playCount}, artwork: ${_this.artwork}, providerUrl: ${_this.providerUrl})';
  }
}

/// @nodoc
abstract mixin class $ChartCopyWith<$Res> {
  factory $ChartCopyWith(Chart value, $Res Function(Chart) _then) =
      _$ChartCopyWithImpl;
  @useResult
  $Res call({
    String seokey,
    String? playlistId,
    String title,
    String? language,
    int? favoriteCount,
    bool isExplicit,
    String? playCount,
    Artwork artwork,
    String? providerUrl,
  });

  $ArtworkCopyWith<$Res> get artwork;
}

/// @nodoc
class _$ChartCopyWithImpl<$Res> implements $ChartCopyWith<$Res> {
  _$ChartCopyWithImpl(this._self, this._then);

  final Chart _self;
  final $Res Function(Chart) _then;

  /// Create a copy of Chart
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? seokey = null,
    Object? playlistId = freezed,
    Object? title = null,
    Object? language = freezed,
    Object? favoriteCount = freezed,
    Object? isExplicit = null,
    Object? playCount = freezed,
    Object? artwork = null,
    Object? providerUrl = freezed,
  }) {
    return _then(
      Chart(
        seokey: null == seokey
            ? _self.seokey
            : seokey // ignore: cast_nullable_to_non_nullable
                  as String,
        playlistId: freezed == playlistId
            ? _self.playlistId
            : playlistId // ignore: cast_nullable_to_non_nullable
                  as String?,
        title: null == title
            ? _self.title
            : title // ignore: cast_nullable_to_non_nullable
                  as String,
        language: freezed == language
            ? _self.language
            : language // ignore: cast_nullable_to_non_nullable
                  as String?,
        favoriteCount: freezed == favoriteCount
            ? _self.favoriteCount
            : favoriteCount // ignore: cast_nullable_to_non_nullable
                  as int?,
        isExplicit: null == isExplicit
            ? _self.isExplicit
            : isExplicit // ignore: cast_nullable_to_non_nullable
                  as bool,
        playCount: freezed == playCount
            ? _self.playCount
            : playCount // ignore: cast_nullable_to_non_nullable
                  as String?,
        artwork: null == artwork
            ? _self.artwork
            : artwork // ignore: cast_nullable_to_non_nullable
                  as Artwork,
        providerUrl: freezed == providerUrl
            ? _self.providerUrl
            : providerUrl // ignore: cast_nullable_to_non_nullable
                  as String?,
      ),
    );
  }

  /// Create a copy of Chart
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $ArtworkCopyWith<$Res> get artwork {
    return $ArtworkCopyWith<$Res>(_self.artwork, (value) {
      return _then(_self.copyWith(artwork: value));
    });
  }
}

/// Adds pattern-matching-related methods to [Chart].
extension ChartPatterns on Chart {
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
    TResult Function(_Chart value)? $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _Chart() when $default != null:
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
    TResult Function(_Chart value) $default,
  ) {
    final _that = this;
    switch (_that) {
      case _Chart():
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
    TResult? Function(_Chart value)? $default,
  ) {
    final _that = this;
    switch (_that) {
      case _Chart() when $default != null:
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
      String seokey,
      String? playlistId,
      String title,
      String? language,
      int? favoriteCount,
      bool isExplicit,
      String? playCount,
      Artwork artwork,
      String? providerUrl,
    )?
    $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _Chart() when $default != null:
        return $default(
          _that.seokey,
          _that.playlistId,
          _that.title,
          _that.language,
          _that.favoriteCount,
          _that.isExplicit,
          _that.playCount,
          _that.artwork,
          _that.providerUrl,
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
      String seokey,
      String? playlistId,
      String title,
      String? language,
      int? favoriteCount,
      bool isExplicit,
      String? playCount,
      Artwork artwork,
      String? providerUrl,
    )
    $default,
  ) {
    final _that = this;
    switch (_that) {
      case _Chart():
        return $default(
          _that.seokey,
          _that.playlistId,
          _that.title,
          _that.language,
          _that.favoriteCount,
          _that.isExplicit,
          _that.playCount,
          _that.artwork,
          _that.providerUrl,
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
      String seokey,
      String? playlistId,
      String title,
      String? language,
      int? favoriteCount,
      bool isExplicit,
      String? playCount,
      Artwork artwork,
      String? providerUrl,
    )?
    $default,
  ) {
    final _that = this;
    switch (_that) {
      case _Chart() when $default != null:
        return $default(
          _that.seokey,
          _that.playlistId,
          _that.title,
          _that.language,
          _that.favoriteCount,
          _that.isExplicit,
          _that.playCount,
          _that.artwork,
          _that.providerUrl,
        );
      case _:
        return null;
    }
  }
}

/// @nodoc
@JsonSerializable()
class _Chart implements Chart {
  const _Chart({
    required this.seokey,
    this.playlistId,
    required this.title,
    this.language,
    this.favoriteCount,
    this.isExplicit = false,
    this.playCount,
    this.artwork = const Artwork(),
    this.providerUrl,
  });
  factory _Chart.fromJson(Map<String, dynamic> json) => _$ChartFromJson(json);

  @override
  final String seokey;
  @override
  final String? playlistId;
  @override
  final String title;
  @override
  final String? language;
  @override
  final int? favoriteCount;
  @override
  @JsonKey()
  final bool isExplicit;
  @override
  final String? playCount;
  @override
  @JsonKey()
  final Artwork artwork;
  @override
  final String? providerUrl;

  /// Create a copy of Chart
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  _$ChartCopyWith<_Chart> get copyWith =>
      __$ChartCopyWithImpl<_Chart>(this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$ChartToJson(this);
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _Chart &&
            (identical(other.seokey, seokey) || other.seokey == seokey) &&
            (identical(other.playlistId, playlistId) ||
                other.playlistId == playlistId) &&
            (identical(other.title, title) || other.title == title) &&
            (identical(other.language, language) ||
                other.language == language) &&
            (identical(other.favoriteCount, favoriteCount) ||
                other.favoriteCount == favoriteCount) &&
            (identical(other.isExplicit, isExplicit) ||
                other.isExplicit == isExplicit) &&
            (identical(other.playCount, playCount) ||
                other.playCount == playCount) &&
            (identical(other.artwork, artwork) || other.artwork == artwork) &&
            (identical(other.providerUrl, providerUrl) ||
                other.providerUrl == providerUrl));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode {
    return Object.hash(
      runtimeType,
      seokey,
      playlistId,
      title,
      language,
      favoriteCount,
      isExplicit,
      playCount,
      artwork,
      providerUrl,
    );
  }

  @override
  String toString() {
    return 'Chart(seokey: $seokey, playlistId: $playlistId, title: $title, language: $language, favoriteCount: $favoriteCount, isExplicit: $isExplicit, playCount: $playCount, artwork: $artwork, providerUrl: $providerUrl)';
  }
}

/// @nodoc
abstract mixin class _$ChartCopyWith<$Res> implements $ChartCopyWith<$Res> {
  factory _$ChartCopyWith(_Chart value, $Res Function(_Chart) _then) =
      __$ChartCopyWithImpl;
  @override
  @useResult
  $Res call({
    String seokey,
    String? playlistId,
    String title,
    String? language,
    int? favoriteCount,
    bool isExplicit,
    String? playCount,
    Artwork artwork,
    String? providerUrl,
  });

  @override
  $ArtworkCopyWith<$Res> get artwork;
}

/// @nodoc
class __$ChartCopyWithImpl<$Res> implements _$ChartCopyWith<$Res> {
  __$ChartCopyWithImpl(this._self, this._then);

  final _Chart _self;
  final $Res Function(_Chart) _then;

  /// Create a copy of Chart
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $Res call({
    Object? seokey = null,
    Object? playlistId = freezed,
    Object? title = null,
    Object? language = freezed,
    Object? favoriteCount = freezed,
    Object? isExplicit = null,
    Object? playCount = freezed,
    Object? artwork = null,
    Object? providerUrl = freezed,
  }) {
    return _then(
      _Chart(
        seokey: null == seokey
            ? _self.seokey
            : seokey // ignore: cast_nullable_to_non_nullable
                  as String,
        playlistId: freezed == playlistId
            ? _self.playlistId
            : playlistId // ignore: cast_nullable_to_non_nullable
                  as String?,
        title: null == title
            ? _self.title
            : title // ignore: cast_nullable_to_non_nullable
                  as String,
        language: freezed == language
            ? _self.language
            : language // ignore: cast_nullable_to_non_nullable
                  as String?,
        favoriteCount: freezed == favoriteCount
            ? _self.favoriteCount
            : favoriteCount // ignore: cast_nullable_to_non_nullable
                  as int?,
        isExplicit: null == isExplicit
            ? _self.isExplicit
            : isExplicit // ignore: cast_nullable_to_non_nullable
                  as bool,
        playCount: freezed == playCount
            ? _self.playCount
            : playCount // ignore: cast_nullable_to_non_nullable
                  as String?,
        artwork: null == artwork
            ? _self.artwork
            : artwork // ignore: cast_nullable_to_non_nullable
                  as Artwork,
        providerUrl: freezed == providerUrl
            ? _self.providerUrl
            : providerUrl // ignore: cast_nullable_to_non_nullable
                  as String?,
      ),
    );
  }

  /// Create a copy of Chart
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
mixin _$NewReleases {
  String get language;
  List<Song> get tracks;
  List<Album> get albums;

  /// Create a copy of NewReleases
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $NewReleasesCopyWith<NewReleases> get copyWith =>
      _$NewReleasesCopyWithImpl<NewReleases>(this as NewReleases, _$identity);

  /// Serializes this NewReleases to a JSON map.
  Map<String, dynamic> toJson();

  @override
  bool operator ==(Object other) {
    final _this = this as NewReleases;
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is NewReleases &&
            (identical(other.language, _this.language) ||
                other.language == _this.language) &&
            const DeepCollectionEquality().equals(other.tracks, _this.tracks) &&
            const DeepCollectionEquality().equals(other.albums, _this.albums));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode {
    final _this = this as NewReleases;
    return Object.hash(
      runtimeType,
      _this.language,
      const DeepCollectionEquality().hash(_this.tracks),
      const DeepCollectionEquality().hash(_this.albums),
    );
  }

  @override
  String toString() {
    final _this = this as NewReleases;
    return 'NewReleases(language: ${_this.language}, tracks: ${_this.tracks}, albums: ${_this.albums})';
  }
}

/// @nodoc
abstract mixin class $NewReleasesCopyWith<$Res> {
  factory $NewReleasesCopyWith(
    NewReleases value,
    $Res Function(NewReleases) _then,
  ) = _$NewReleasesCopyWithImpl;
  @useResult
  $Res call({String language, List<Song> tracks, List<Album> albums});
}

/// @nodoc
class _$NewReleasesCopyWithImpl<$Res> implements $NewReleasesCopyWith<$Res> {
  _$NewReleasesCopyWithImpl(this._self, this._then);

  final NewReleases _self;
  final $Res Function(NewReleases) _then;

  /// Create a copy of NewReleases
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? language = null,
    Object? tracks = null,
    Object? albums = null,
  }) {
    return _then(
      NewReleases(
        language: null == language
            ? _self.language
            : language // ignore: cast_nullable_to_non_nullable
                  as String,
        tracks: null == tracks
            ? _self.tracks
            : tracks // ignore: cast_nullable_to_non_nullable
                  as List<Song>,
        albums: null == albums
            ? _self.albums
            : albums // ignore: cast_nullable_to_non_nullable
                  as List<Album>,
      ),
    );
  }
}

/// Adds pattern-matching-related methods to [NewReleases].
extension NewReleasesPatterns on NewReleases {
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
    TResult Function(_NewReleases value)? $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _NewReleases() when $default != null:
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
    TResult Function(_NewReleases value) $default,
  ) {
    final _that = this;
    switch (_that) {
      case _NewReleases():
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
    TResult? Function(_NewReleases value)? $default,
  ) {
    final _that = this;
    switch (_that) {
      case _NewReleases() when $default != null:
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
    TResult Function(String language, List<Song> tracks, List<Album> albums)?
    $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _NewReleases() when $default != null:
        return $default(_that.language, _that.tracks, _that.albums);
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
    TResult Function(String language, List<Song> tracks, List<Album> albums)
    $default,
  ) {
    final _that = this;
    switch (_that) {
      case _NewReleases():
        return $default(_that.language, _that.tracks, _that.albums);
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
    TResult? Function(String language, List<Song> tracks, List<Album> albums)?
    $default,
  ) {
    final _that = this;
    switch (_that) {
      case _NewReleases() when $default != null:
        return $default(_that.language, _that.tracks, _that.albums);
      case _:
        return null;
    }
  }
}

/// @nodoc
@JsonSerializable()
class _NewReleases implements NewReleases {
  const _NewReleases({
    required this.language,
    List<Song> tracks = const <Song>[],
    List<Album> albums = const <Album>[],
  }) : _tracks = tracks,
       _albums = albums;
  factory _NewReleases.fromJson(Map<String, dynamic> json) =>
      _$NewReleasesFromJson(json);

  @override
  final String language;
  final List<Song> _tracks;
  @override
  @JsonKey()
  List<Song> get tracks {
    if (_tracks is EqualUnmodifiableListView) return _tracks;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_tracks);
  }

  final List<Album> _albums;
  @override
  @JsonKey()
  List<Album> get albums {
    if (_albums is EqualUnmodifiableListView) return _albums;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_albums);
  }

  /// Create a copy of NewReleases
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  _$NewReleasesCopyWith<_NewReleases> get copyWith =>
      __$NewReleasesCopyWithImpl<_NewReleases>(this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$NewReleasesToJson(this);
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _NewReleases &&
            (identical(other.language, language) ||
                other.language == language) &&
            const DeepCollectionEquality().equals(other.tracks, _tracks) &&
            const DeepCollectionEquality().equals(other.albums, _albums));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode {
    return Object.hash(
      runtimeType,
      language,
      const DeepCollectionEquality().hash(_tracks),
      const DeepCollectionEquality().hash(_albums),
    );
  }

  @override
  String toString() {
    return 'NewReleases(language: $language, tracks: $tracks, albums: $albums)';
  }
}

/// @nodoc
abstract mixin class _$NewReleasesCopyWith<$Res>
    implements $NewReleasesCopyWith<$Res> {
  factory _$NewReleasesCopyWith(
    _NewReleases value,
    $Res Function(_NewReleases) _then,
  ) = __$NewReleasesCopyWithImpl;
  @override
  @useResult
  $Res call({String language, List<Song> tracks, List<Album> albums});
}

/// @nodoc
class __$NewReleasesCopyWithImpl<$Res> implements _$NewReleasesCopyWith<$Res> {
  __$NewReleasesCopyWithImpl(this._self, this._then);

  final _NewReleases _self;
  final $Res Function(_NewReleases) _then;

  /// Create a copy of NewReleases
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $Res call({
    Object? language = null,
    Object? tracks = null,
    Object? albums = null,
  }) {
    return _then(
      _NewReleases(
        language: null == language
            ? _self.language
            : language // ignore: cast_nullable_to_non_nullable
                  as String,
        tracks: null == tracks
            ? _self._tracks
            : tracks // ignore: cast_nullable_to_non_nullable
                  as List<Song>,
        albums: null == albums
            ? _self._albums
            : albums // ignore: cast_nullable_to_non_nullable
                  as List<Album>,
      ),
    );
  }
}

/// @nodoc
mixin _$ProviderPlaylist {
  String get seokey;
  Chart? get chart;
  List<Song> get tracks;

  /// Create a copy of ProviderPlaylist
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $ProviderPlaylistCopyWith<ProviderPlaylist> get copyWith =>
      _$ProviderPlaylistCopyWithImpl<ProviderPlaylist>(
        this as ProviderPlaylist,
        _$identity,
      );

  /// Serializes this ProviderPlaylist to a JSON map.
  Map<String, dynamic> toJson();

  @override
  bool operator ==(Object other) {
    final _this = this as ProviderPlaylist;
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is ProviderPlaylist &&
            (identical(other.seokey, _this.seokey) ||
                other.seokey == _this.seokey) &&
            (identical(other.chart, _this.chart) ||
                other.chart == _this.chart) &&
            const DeepCollectionEquality().equals(other.tracks, _this.tracks));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode {
    final _this = this as ProviderPlaylist;
    return Object.hash(
      runtimeType,
      _this.seokey,
      _this.chart,
      const DeepCollectionEquality().hash(_this.tracks),
    );
  }

  @override
  String toString() {
    final _this = this as ProviderPlaylist;
    return 'ProviderPlaylist(seokey: ${_this.seokey}, chart: ${_this.chart}, tracks: ${_this.tracks})';
  }
}

/// @nodoc
abstract mixin class $ProviderPlaylistCopyWith<$Res> {
  factory $ProviderPlaylistCopyWith(
    ProviderPlaylist value,
    $Res Function(ProviderPlaylist) _then,
  ) = _$ProviderPlaylistCopyWithImpl;
  @useResult
  $Res call({String seokey, Chart? chart, List<Song> tracks});

  $ChartCopyWith<$Res>? get chart;
}

/// @nodoc
class _$ProviderPlaylistCopyWithImpl<$Res>
    implements $ProviderPlaylistCopyWith<$Res> {
  _$ProviderPlaylistCopyWithImpl(this._self, this._then);

  final ProviderPlaylist _self;
  final $Res Function(ProviderPlaylist) _then;

  /// Create a copy of ProviderPlaylist
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? seokey = null,
    Object? chart = freezed,
    Object? tracks = null,
  }) {
    return _then(
      ProviderPlaylist(
        seokey: null == seokey
            ? _self.seokey
            : seokey // ignore: cast_nullable_to_non_nullable
                  as String,
        chart: freezed == chart
            ? _self.chart
            : chart // ignore: cast_nullable_to_non_nullable
                  as Chart?,
        tracks: null == tracks
            ? _self.tracks
            : tracks // ignore: cast_nullable_to_non_nullable
                  as List<Song>,
      ),
    );
  }

  /// Create a copy of ProviderPlaylist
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

/// Adds pattern-matching-related methods to [ProviderPlaylist].
extension ProviderPlaylistPatterns on ProviderPlaylist {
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
    TResult Function(_ProviderPlaylist value)? $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _ProviderPlaylist() when $default != null:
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
    TResult Function(_ProviderPlaylist value) $default,
  ) {
    final _that = this;
    switch (_that) {
      case _ProviderPlaylist():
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
    TResult? Function(_ProviderPlaylist value)? $default,
  ) {
    final _that = this;
    switch (_that) {
      case _ProviderPlaylist() when $default != null:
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
    TResult Function(String seokey, Chart? chart, List<Song> tracks)?
    $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _ProviderPlaylist() when $default != null:
        return $default(_that.seokey, _that.chart, _that.tracks);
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
    TResult Function(String seokey, Chart? chart, List<Song> tracks) $default,
  ) {
    final _that = this;
    switch (_that) {
      case _ProviderPlaylist():
        return $default(_that.seokey, _that.chart, _that.tracks);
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
    TResult? Function(String seokey, Chart? chart, List<Song> tracks)? $default,
  ) {
    final _that = this;
    switch (_that) {
      case _ProviderPlaylist() when $default != null:
        return $default(_that.seokey, _that.chart, _that.tracks);
      case _:
        return null;
    }
  }
}

/// @nodoc
@JsonSerializable()
class _ProviderPlaylist implements ProviderPlaylist {
  const _ProviderPlaylist({
    required this.seokey,
    this.chart,
    List<Song> tracks = const <Song>[],
  }) : _tracks = tracks;
  factory _ProviderPlaylist.fromJson(Map<String, dynamic> json) =>
      _$ProviderPlaylistFromJson(json);

  @override
  final String seokey;
  @override
  final Chart? chart;
  final List<Song> _tracks;
  @override
  @JsonKey()
  List<Song> get tracks {
    if (_tracks is EqualUnmodifiableListView) return _tracks;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_tracks);
  }

  /// Create a copy of ProviderPlaylist
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  _$ProviderPlaylistCopyWith<_ProviderPlaylist> get copyWith =>
      __$ProviderPlaylistCopyWithImpl<_ProviderPlaylist>(this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$ProviderPlaylistToJson(this);
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _ProviderPlaylist &&
            (identical(other.seokey, seokey) || other.seokey == seokey) &&
            (identical(other.chart, chart) || other.chart == chart) &&
            const DeepCollectionEquality().equals(other.tracks, _tracks));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode {
    return Object.hash(
      runtimeType,
      seokey,
      chart,
      const DeepCollectionEquality().hash(_tracks),
    );
  }

  @override
  String toString() {
    return 'ProviderPlaylist(seokey: $seokey, chart: $chart, tracks: $tracks)';
  }
}

/// @nodoc
abstract mixin class _$ProviderPlaylistCopyWith<$Res>
    implements $ProviderPlaylistCopyWith<$Res> {
  factory _$ProviderPlaylistCopyWith(
    _ProviderPlaylist value,
    $Res Function(_ProviderPlaylist) _then,
  ) = __$ProviderPlaylistCopyWithImpl;
  @override
  @useResult
  $Res call({String seokey, Chart? chart, List<Song> tracks});

  @override
  $ChartCopyWith<$Res>? get chart;
}

/// @nodoc
class __$ProviderPlaylistCopyWithImpl<$Res>
    implements _$ProviderPlaylistCopyWith<$Res> {
  __$ProviderPlaylistCopyWithImpl(this._self, this._then);

  final _ProviderPlaylist _self;
  final $Res Function(_ProviderPlaylist) _then;

  /// Create a copy of ProviderPlaylist
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $Res call({
    Object? seokey = null,
    Object? chart = freezed,
    Object? tracks = null,
  }) {
    return _then(
      _ProviderPlaylist(
        seokey: null == seokey
            ? _self.seokey
            : seokey // ignore: cast_nullable_to_non_nullable
                  as String,
        chart: freezed == chart
            ? _self.chart
            : chart // ignore: cast_nullable_to_non_nullable
                  as Chart?,
        tracks: null == tracks
            ? _self._tracks
            : tracks // ignore: cast_nullable_to_non_nullable
                  as List<Song>,
      ),
    );
  }

  /// Create a copy of ProviderPlaylist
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
mixin _$SearchResults {
  String get query;
  List<Song> get songs;
  List<Album> get albums;
  List<Artist> get artists;

  /// Create a copy of SearchResults
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $SearchResultsCopyWith<SearchResults> get copyWith =>
      _$SearchResultsCopyWithImpl<SearchResults>(
        this as SearchResults,
        _$identity,
      );

  /// Serializes this SearchResults to a JSON map.
  Map<String, dynamic> toJson();

  @override
  bool operator ==(Object other) {
    final _this = this as SearchResults;
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is SearchResults &&
            (identical(other.query, _this.query) ||
                other.query == _this.query) &&
            const DeepCollectionEquality().equals(other.songs, _this.songs) &&
            const DeepCollectionEquality().equals(other.albums, _this.albums) &&
            const DeepCollectionEquality().equals(
              other.artists,
              _this.artists,
            ));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode {
    final _this = this as SearchResults;
    return Object.hash(
      runtimeType,
      _this.query,
      const DeepCollectionEquality().hash(_this.songs),
      const DeepCollectionEquality().hash(_this.albums),
      const DeepCollectionEquality().hash(_this.artists),
    );
  }

  @override
  String toString() {
    final _this = this as SearchResults;
    return 'SearchResults(query: ${_this.query}, songs: ${_this.songs}, albums: ${_this.albums}, artists: ${_this.artists})';
  }
}

/// @nodoc
abstract mixin class $SearchResultsCopyWith<$Res> {
  factory $SearchResultsCopyWith(
    SearchResults value,
    $Res Function(SearchResults) _then,
  ) = _$SearchResultsCopyWithImpl;
  @useResult
  $Res call({
    String query,
    List<Song> songs,
    List<Album> albums,
    List<Artist> artists,
  });
}

/// @nodoc
class _$SearchResultsCopyWithImpl<$Res>
    implements $SearchResultsCopyWith<$Res> {
  _$SearchResultsCopyWithImpl(this._self, this._then);

  final SearchResults _self;
  final $Res Function(SearchResults) _then;

  /// Create a copy of SearchResults
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? query = null,
    Object? songs = null,
    Object? albums = null,
    Object? artists = null,
  }) {
    return _then(
      SearchResults(
        query: null == query
            ? _self.query
            : query // ignore: cast_nullable_to_non_nullable
                  as String,
        songs: null == songs
            ? _self.songs
            : songs // ignore: cast_nullable_to_non_nullable
                  as List<Song>,
        albums: null == albums
            ? _self.albums
            : albums // ignore: cast_nullable_to_non_nullable
                  as List<Album>,
        artists: null == artists
            ? _self.artists
            : artists // ignore: cast_nullable_to_non_nullable
                  as List<Artist>,
      ),
    );
  }
}

/// Adds pattern-matching-related methods to [SearchResults].
extension SearchResultsPatterns on SearchResults {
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
    TResult Function(_SearchResults value)? $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _SearchResults() when $default != null:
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
    TResult Function(_SearchResults value) $default,
  ) {
    final _that = this;
    switch (_that) {
      case _SearchResults():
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
    TResult? Function(_SearchResults value)? $default,
  ) {
    final _that = this;
    switch (_that) {
      case _SearchResults() when $default != null:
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
      String query,
      List<Song> songs,
      List<Album> albums,
      List<Artist> artists,
    )?
    $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _SearchResults() when $default != null:
        return $default(_that.query, _that.songs, _that.albums, _that.artists);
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
      String query,
      List<Song> songs,
      List<Album> albums,
      List<Artist> artists,
    )
    $default,
  ) {
    final _that = this;
    switch (_that) {
      case _SearchResults():
        return $default(_that.query, _that.songs, _that.albums, _that.artists);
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
      String query,
      List<Song> songs,
      List<Album> albums,
      List<Artist> artists,
    )?
    $default,
  ) {
    final _that = this;
    switch (_that) {
      case _SearchResults() when $default != null:
        return $default(_that.query, _that.songs, _that.albums, _that.artists);
      case _:
        return null;
    }
  }
}

/// @nodoc
@JsonSerializable()
class _SearchResults extends SearchResults {
  const _SearchResults({
    required this.query,
    List<Song> songs = const <Song>[],
    List<Album> albums = const <Album>[],
    List<Artist> artists = const <Artist>[],
  }) : _songs = songs,
       _albums = albums,
       _artists = artists,
       super._();
  factory _SearchResults.fromJson(Map<String, dynamic> json) =>
      _$SearchResultsFromJson(json);

  @override
  final String query;
  final List<Song> _songs;
  @override
  @JsonKey()
  List<Song> get songs {
    if (_songs is EqualUnmodifiableListView) return _songs;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_songs);
  }

  final List<Album> _albums;
  @override
  @JsonKey()
  List<Album> get albums {
    if (_albums is EqualUnmodifiableListView) return _albums;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_albums);
  }

  final List<Artist> _artists;
  @override
  @JsonKey()
  List<Artist> get artists {
    if (_artists is EqualUnmodifiableListView) return _artists;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_artists);
  }

  /// Create a copy of SearchResults
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  _$SearchResultsCopyWith<_SearchResults> get copyWith =>
      __$SearchResultsCopyWithImpl<_SearchResults>(this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$SearchResultsToJson(this);
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _SearchResults &&
            (identical(other.query, query) || other.query == query) &&
            const DeepCollectionEquality().equals(other.songs, _songs) &&
            const DeepCollectionEquality().equals(other.albums, _albums) &&
            const DeepCollectionEquality().equals(other.artists, _artists));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode {
    return Object.hash(
      runtimeType,
      query,
      const DeepCollectionEquality().hash(_songs),
      const DeepCollectionEquality().hash(_albums),
      const DeepCollectionEquality().hash(_artists),
    );
  }

  @override
  String toString() {
    return 'SearchResults(query: $query, songs: $songs, albums: $albums, artists: $artists)';
  }
}

/// @nodoc
abstract mixin class _$SearchResultsCopyWith<$Res>
    implements $SearchResultsCopyWith<$Res> {
  factory _$SearchResultsCopyWith(
    _SearchResults value,
    $Res Function(_SearchResults) _then,
  ) = __$SearchResultsCopyWithImpl;
  @override
  @useResult
  $Res call({
    String query,
    List<Song> songs,
    List<Album> albums,
    List<Artist> artists,
  });
}

/// @nodoc
class __$SearchResultsCopyWithImpl<$Res>
    implements _$SearchResultsCopyWith<$Res> {
  __$SearchResultsCopyWithImpl(this._self, this._then);

  final _SearchResults _self;
  final $Res Function(_SearchResults) _then;

  /// Create a copy of SearchResults
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $Res call({
    Object? query = null,
    Object? songs = null,
    Object? albums = null,
    Object? artists = null,
  }) {
    return _then(
      _SearchResults(
        query: null == query
            ? _self.query
            : query // ignore: cast_nullable_to_non_nullable
                  as String,
        songs: null == songs
            ? _self._songs
            : songs // ignore: cast_nullable_to_non_nullable
                  as List<Song>,
        albums: null == albums
            ? _self._albums
            : albums // ignore: cast_nullable_to_non_nullable
                  as List<Album>,
        artists: null == artists
            ? _self._artists
            : artists // ignore: cast_nullable_to_non_nullable
                  as List<Artist>,
      ),
    );
  }
}

/// @nodoc
mixin _$PopularArtist {
  String get seokey;
  String get name;
  String? get image;

  /// Create a copy of PopularArtist
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $PopularArtistCopyWith<PopularArtist> get copyWith =>
      _$PopularArtistCopyWithImpl<PopularArtist>(
        this as PopularArtist,
        _$identity,
      );

  /// Serializes this PopularArtist to a JSON map.
  Map<String, dynamic> toJson();

  @override
  bool operator ==(Object other) {
    final _this = this as PopularArtist;
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is PopularArtist &&
            (identical(other.seokey, _this.seokey) ||
                other.seokey == _this.seokey) &&
            (identical(other.name, _this.name) || other.name == _this.name) &&
            (identical(other.image, _this.image) ||
                other.image == _this.image));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode {
    final _this = this as PopularArtist;
    return Object.hash(runtimeType, _this.seokey, _this.name, _this.image);
  }

  @override
  String toString() {
    final _this = this as PopularArtist;
    return 'PopularArtist(seokey: ${_this.seokey}, name: ${_this.name}, image: ${_this.image})';
  }
}

/// @nodoc
abstract mixin class $PopularArtistCopyWith<$Res> {
  factory $PopularArtistCopyWith(
    PopularArtist value,
    $Res Function(PopularArtist) _then,
  ) = _$PopularArtistCopyWithImpl;
  @useResult
  $Res call({String seokey, String name, String? image});
}

/// @nodoc
class _$PopularArtistCopyWithImpl<$Res>
    implements $PopularArtistCopyWith<$Res> {
  _$PopularArtistCopyWithImpl(this._self, this._then);

  final PopularArtist _self;
  final $Res Function(PopularArtist) _then;

  /// Create a copy of PopularArtist
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? seokey = null,
    Object? name = null,
    Object? image = freezed,
  }) {
    return _then(
      PopularArtist(
        seokey: null == seokey
            ? _self.seokey
            : seokey // ignore: cast_nullable_to_non_nullable
                  as String,
        name: null == name
            ? _self.name
            : name // ignore: cast_nullable_to_non_nullable
                  as String,
        image: freezed == image
            ? _self.image
            : image // ignore: cast_nullable_to_non_nullable
                  as String?,
      ),
    );
  }
}

/// Adds pattern-matching-related methods to [PopularArtist].
extension PopularArtistPatterns on PopularArtist {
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
    TResult Function(_PopularArtist value)? $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _PopularArtist() when $default != null:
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
    TResult Function(_PopularArtist value) $default,
  ) {
    final _that = this;
    switch (_that) {
      case _PopularArtist():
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
    TResult? Function(_PopularArtist value)? $default,
  ) {
    final _that = this;
    switch (_that) {
      case _PopularArtist() when $default != null:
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
    TResult Function(String seokey, String name, String? image)? $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _PopularArtist() when $default != null:
        return $default(_that.seokey, _that.name, _that.image);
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
    TResult Function(String seokey, String name, String? image) $default,
  ) {
    final _that = this;
    switch (_that) {
      case _PopularArtist():
        return $default(_that.seokey, _that.name, _that.image);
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
    TResult? Function(String seokey, String name, String? image)? $default,
  ) {
    final _that = this;
    switch (_that) {
      case _PopularArtist() when $default != null:
        return $default(_that.seokey, _that.name, _that.image);
      case _:
        return null;
    }
  }
}

/// @nodoc
@JsonSerializable()
class _PopularArtist implements PopularArtist {
  const _PopularArtist({required this.seokey, required this.name, this.image});
  factory _PopularArtist.fromJson(Map<String, dynamic> json) =>
      _$PopularArtistFromJson(json);

  @override
  final String seokey;
  @override
  final String name;
  @override
  final String? image;

  /// Create a copy of PopularArtist
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  _$PopularArtistCopyWith<_PopularArtist> get copyWith =>
      __$PopularArtistCopyWithImpl<_PopularArtist>(this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$PopularArtistToJson(this);
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _PopularArtist &&
            (identical(other.seokey, seokey) || other.seokey == seokey) &&
            (identical(other.name, name) || other.name == name) &&
            (identical(other.image, image) || other.image == image));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode {
    return Object.hash(runtimeType, seokey, name, image);
  }

  @override
  String toString() {
    return 'PopularArtist(seokey: $seokey, name: $name, image: $image)';
  }
}

/// @nodoc
abstract mixin class _$PopularArtistCopyWith<$Res>
    implements $PopularArtistCopyWith<$Res> {
  factory _$PopularArtistCopyWith(
    _PopularArtist value,
    $Res Function(_PopularArtist) _then,
  ) = __$PopularArtistCopyWithImpl;
  @override
  @useResult
  $Res call({String seokey, String name, String? image});
}

/// @nodoc
class __$PopularArtistCopyWithImpl<$Res>
    implements _$PopularArtistCopyWith<$Res> {
  __$PopularArtistCopyWithImpl(this._self, this._then);

  final _PopularArtist _self;
  final $Res Function(_PopularArtist) _then;

  /// Create a copy of PopularArtist
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $Res call({
    Object? seokey = null,
    Object? name = null,
    Object? image = freezed,
  }) {
    return _then(
      _PopularArtist(
        seokey: null == seokey
            ? _self.seokey
            : seokey // ignore: cast_nullable_to_non_nullable
                  as String,
        name: null == name
            ? _self.name
            : name // ignore: cast_nullable_to_non_nullable
                  as String,
        image: freezed == image
            ? _self.image
            : image // ignore: cast_nullable_to_non_nullable
                  as String?,
      ),
    );
  }
}

/// @nodoc
mixin _$HomeFeed {
  String get language;
  List<Song> get trending;
  List<Album> get newReleases;
  List<Song> get newTracks;
  List<Chart> get charts;
  List<PopularArtist> get popularArtists;

  /// Sections the provider could not serve.
  List<String> get unavailableSections;

  /// Create a copy of HomeFeed
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $HomeFeedCopyWith<HomeFeed> get copyWith =>
      _$HomeFeedCopyWithImpl<HomeFeed>(this as HomeFeed, _$identity);

  /// Serializes this HomeFeed to a JSON map.
  Map<String, dynamic> toJson();

  @override
  bool operator ==(Object other) {
    final _this = this as HomeFeed;
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is HomeFeed &&
            (identical(other.language, _this.language) ||
                other.language == _this.language) &&
            const DeepCollectionEquality().equals(
              other.trending,
              _this.trending,
            ) &&
            const DeepCollectionEquality().equals(
              other.newReleases,
              _this.newReleases,
            ) &&
            const DeepCollectionEquality().equals(
              other.newTracks,
              _this.newTracks,
            ) &&
            const DeepCollectionEquality().equals(other.charts, _this.charts) &&
            const DeepCollectionEquality().equals(
              other.popularArtists,
              _this.popularArtists,
            ) &&
            const DeepCollectionEquality().equals(
              other.unavailableSections,
              _this.unavailableSections,
            ));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode {
    final _this = this as HomeFeed;
    return Object.hash(
      runtimeType,
      _this.language,
      const DeepCollectionEquality().hash(_this.trending),
      const DeepCollectionEquality().hash(_this.newReleases),
      const DeepCollectionEquality().hash(_this.newTracks),
      const DeepCollectionEquality().hash(_this.charts),
      const DeepCollectionEquality().hash(_this.popularArtists),
      const DeepCollectionEquality().hash(_this.unavailableSections),
    );
  }

  @override
  String toString() {
    final _this = this as HomeFeed;
    return 'HomeFeed(language: ${_this.language}, trending: ${_this.trending}, newReleases: ${_this.newReleases}, newTracks: ${_this.newTracks}, charts: ${_this.charts}, popularArtists: ${_this.popularArtists}, unavailableSections: ${_this.unavailableSections})';
  }
}

/// @nodoc
abstract mixin class $HomeFeedCopyWith<$Res> {
  factory $HomeFeedCopyWith(HomeFeed value, $Res Function(HomeFeed) _then) =
      _$HomeFeedCopyWithImpl;
  @useResult
  $Res call({
    String language,
    List<Song> trending,
    List<Album> newReleases,
    List<Song> newTracks,
    List<Chart> charts,
    List<PopularArtist> popularArtists,
    List<String> unavailableSections,
  });
}

/// @nodoc
class _$HomeFeedCopyWithImpl<$Res> implements $HomeFeedCopyWith<$Res> {
  _$HomeFeedCopyWithImpl(this._self, this._then);

  final HomeFeed _self;
  final $Res Function(HomeFeed) _then;

  /// Create a copy of HomeFeed
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? language = null,
    Object? trending = null,
    Object? newReleases = null,
    Object? newTracks = null,
    Object? charts = null,
    Object? popularArtists = null,
    Object? unavailableSections = null,
  }) {
    return _then(
      HomeFeed(
        language: null == language
            ? _self.language
            : language // ignore: cast_nullable_to_non_nullable
                  as String,
        trending: null == trending
            ? _self.trending
            : trending // ignore: cast_nullable_to_non_nullable
                  as List<Song>,
        newReleases: null == newReleases
            ? _self.newReleases
            : newReleases // ignore: cast_nullable_to_non_nullable
                  as List<Album>,
        newTracks: null == newTracks
            ? _self.newTracks
            : newTracks // ignore: cast_nullable_to_non_nullable
                  as List<Song>,
        charts: null == charts
            ? _self.charts
            : charts // ignore: cast_nullable_to_non_nullable
                  as List<Chart>,
        popularArtists: null == popularArtists
            ? _self.popularArtists
            : popularArtists // ignore: cast_nullable_to_non_nullable
                  as List<PopularArtist>,
        unavailableSections: null == unavailableSections
            ? _self.unavailableSections
            : unavailableSections // ignore: cast_nullable_to_non_nullable
                  as List<String>,
      ),
    );
  }
}

/// Adds pattern-matching-related methods to [HomeFeed].
extension HomeFeedPatterns on HomeFeed {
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
    TResult Function(_HomeFeed value)? $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _HomeFeed() when $default != null:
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
    TResult Function(_HomeFeed value) $default,
  ) {
    final _that = this;
    switch (_that) {
      case _HomeFeed():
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
    TResult? Function(_HomeFeed value)? $default,
  ) {
    final _that = this;
    switch (_that) {
      case _HomeFeed() when $default != null:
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
      String language,
      List<Song> trending,
      List<Album> newReleases,
      List<Song> newTracks,
      List<Chart> charts,
      List<PopularArtist> popularArtists,
      List<String> unavailableSections,
    )?
    $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _HomeFeed() when $default != null:
        return $default(
          _that.language,
          _that.trending,
          _that.newReleases,
          _that.newTracks,
          _that.charts,
          _that.popularArtists,
          _that.unavailableSections,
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
      String language,
      List<Song> trending,
      List<Album> newReleases,
      List<Song> newTracks,
      List<Chart> charts,
      List<PopularArtist> popularArtists,
      List<String> unavailableSections,
    )
    $default,
  ) {
    final _that = this;
    switch (_that) {
      case _HomeFeed():
        return $default(
          _that.language,
          _that.trending,
          _that.newReleases,
          _that.newTracks,
          _that.charts,
          _that.popularArtists,
          _that.unavailableSections,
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
      String language,
      List<Song> trending,
      List<Album> newReleases,
      List<Song> newTracks,
      List<Chart> charts,
      List<PopularArtist> popularArtists,
      List<String> unavailableSections,
    )?
    $default,
  ) {
    final _that = this;
    switch (_that) {
      case _HomeFeed() when $default != null:
        return $default(
          _that.language,
          _that.trending,
          _that.newReleases,
          _that.newTracks,
          _that.charts,
          _that.popularArtists,
          _that.unavailableSections,
        );
      case _:
        return null;
    }
  }
}

/// @nodoc
@JsonSerializable()
class _HomeFeed implements HomeFeed {
  const _HomeFeed({
    required this.language,
    List<Song> trending = const <Song>[],
    List<Album> newReleases = const <Album>[],
    List<Song> newTracks = const <Song>[],
    List<Chart> charts = const <Chart>[],
    List<PopularArtist> popularArtists = const <PopularArtist>[],
    List<String> unavailableSections = const <String>[],
  }) : _trending = trending,
       _newReleases = newReleases,
       _newTracks = newTracks,
       _charts = charts,
       _popularArtists = popularArtists,
       _unavailableSections = unavailableSections;
  factory _HomeFeed.fromJson(Map<String, dynamic> json) =>
      _$HomeFeedFromJson(json);

  @override
  final String language;
  final List<Song> _trending;
  @override
  @JsonKey()
  List<Song> get trending {
    if (_trending is EqualUnmodifiableListView) return _trending;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_trending);
  }

  final List<Album> _newReleases;
  @override
  @JsonKey()
  List<Album> get newReleases {
    if (_newReleases is EqualUnmodifiableListView) return _newReleases;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_newReleases);
  }

  final List<Song> _newTracks;
  @override
  @JsonKey()
  List<Song> get newTracks {
    if (_newTracks is EqualUnmodifiableListView) return _newTracks;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_newTracks);
  }

  final List<Chart> _charts;
  @override
  @JsonKey()
  List<Chart> get charts {
    if (_charts is EqualUnmodifiableListView) return _charts;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_charts);
  }

  final List<PopularArtist> _popularArtists;
  @override
  @JsonKey()
  List<PopularArtist> get popularArtists {
    if (_popularArtists is EqualUnmodifiableListView) return _popularArtists;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_popularArtists);
  }

  /// Sections the provider could not serve.
  final List<String> _unavailableSections;

  /// Sections the provider could not serve.
  @override
  @JsonKey()
  List<String> get unavailableSections {
    if (_unavailableSections is EqualUnmodifiableListView)
      return _unavailableSections;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_unavailableSections);
  }

  /// Create a copy of HomeFeed
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  _$HomeFeedCopyWith<_HomeFeed> get copyWith =>
      __$HomeFeedCopyWithImpl<_HomeFeed>(this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$HomeFeedToJson(this);
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _HomeFeed &&
            (identical(other.language, language) ||
                other.language == language) &&
            const DeepCollectionEquality().equals(other.trending, _trending) &&
            const DeepCollectionEquality().equals(
              other.newReleases,
              _newReleases,
            ) &&
            const DeepCollectionEquality().equals(
              other.newTracks,
              _newTracks,
            ) &&
            const DeepCollectionEquality().equals(other.charts, _charts) &&
            const DeepCollectionEquality().equals(
              other.popularArtists,
              _popularArtists,
            ) &&
            const DeepCollectionEquality().equals(
              other.unavailableSections,
              _unavailableSections,
            ));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode {
    return Object.hash(
      runtimeType,
      language,
      const DeepCollectionEquality().hash(_trending),
      const DeepCollectionEquality().hash(_newReleases),
      const DeepCollectionEquality().hash(_newTracks),
      const DeepCollectionEquality().hash(_charts),
      const DeepCollectionEquality().hash(_popularArtists),
      const DeepCollectionEquality().hash(_unavailableSections),
    );
  }

  @override
  String toString() {
    return 'HomeFeed(language: $language, trending: $trending, newReleases: $newReleases, newTracks: $newTracks, charts: $charts, popularArtists: $popularArtists, unavailableSections: $unavailableSections)';
  }
}

/// @nodoc
abstract mixin class _$HomeFeedCopyWith<$Res>
    implements $HomeFeedCopyWith<$Res> {
  factory _$HomeFeedCopyWith(_HomeFeed value, $Res Function(_HomeFeed) _then) =
      __$HomeFeedCopyWithImpl;
  @override
  @useResult
  $Res call({
    String language,
    List<Song> trending,
    List<Album> newReleases,
    List<Song> newTracks,
    List<Chart> charts,
    List<PopularArtist> popularArtists,
    List<String> unavailableSections,
  });
}

/// @nodoc
class __$HomeFeedCopyWithImpl<$Res> implements _$HomeFeedCopyWith<$Res> {
  __$HomeFeedCopyWithImpl(this._self, this._then);

  final _HomeFeed _self;
  final $Res Function(_HomeFeed) _then;

  /// Create a copy of HomeFeed
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $Res call({
    Object? language = null,
    Object? trending = null,
    Object? newReleases = null,
    Object? newTracks = null,
    Object? charts = null,
    Object? popularArtists = null,
    Object? unavailableSections = null,
  }) {
    return _then(
      _HomeFeed(
        language: null == language
            ? _self.language
            : language // ignore: cast_nullable_to_non_nullable
                  as String,
        trending: null == trending
            ? _self._trending
            : trending // ignore: cast_nullable_to_non_nullable
                  as List<Song>,
        newReleases: null == newReleases
            ? _self._newReleases
            : newReleases // ignore: cast_nullable_to_non_nullable
                  as List<Album>,
        newTracks: null == newTracks
            ? _self._newTracks
            : newTracks // ignore: cast_nullable_to_non_nullable
                  as List<Song>,
        charts: null == charts
            ? _self._charts
            : charts // ignore: cast_nullable_to_non_nullable
                  as List<Chart>,
        popularArtists: null == popularArtists
            ? _self._popularArtists
            : popularArtists // ignore: cast_nullable_to_non_nullable
                  as List<PopularArtist>,
        unavailableSections: null == unavailableSections
            ? _self._unavailableSections
            : unavailableSections // ignore: cast_nullable_to_non_nullable
                  as List<String>,
      ),
    );
  }
}

/// @nodoc
mixin _$Recommendations {
  Song? get basedOn;
  List<Album> get albums;
  List<Artist> get artists;
  List<Chart> get charts;

  /// Create a copy of Recommendations
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $RecommendationsCopyWith<Recommendations> get copyWith =>
      _$RecommendationsCopyWithImpl<Recommendations>(
        this as Recommendations,
        _$identity,
      );

  /// Serializes this Recommendations to a JSON map.
  Map<String, dynamic> toJson();

  @override
  bool operator ==(Object other) {
    final _this = this as Recommendations;
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is Recommendations &&
            (identical(other.basedOn, _this.basedOn) ||
                other.basedOn == _this.basedOn) &&
            const DeepCollectionEquality().equals(other.albums, _this.albums) &&
            const DeepCollectionEquality().equals(
              other.artists,
              _this.artists,
            ) &&
            const DeepCollectionEquality().equals(other.charts, _this.charts));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode {
    final _this = this as Recommendations;
    return Object.hash(
      runtimeType,
      _this.basedOn,
      const DeepCollectionEquality().hash(_this.albums),
      const DeepCollectionEquality().hash(_this.artists),
      const DeepCollectionEquality().hash(_this.charts),
    );
  }

  @override
  String toString() {
    final _this = this as Recommendations;
    return 'Recommendations(basedOn: ${_this.basedOn}, albums: ${_this.albums}, artists: ${_this.artists}, charts: ${_this.charts})';
  }
}

/// @nodoc
abstract mixin class $RecommendationsCopyWith<$Res> {
  factory $RecommendationsCopyWith(
    Recommendations value,
    $Res Function(Recommendations) _then,
  ) = _$RecommendationsCopyWithImpl;
  @useResult
  $Res call({
    Song? basedOn,
    List<Album> albums,
    List<Artist> artists,
    List<Chart> charts,
  });

  $SongCopyWith<$Res>? get basedOn;
}

/// @nodoc
class _$RecommendationsCopyWithImpl<$Res>
    implements $RecommendationsCopyWith<$Res> {
  _$RecommendationsCopyWithImpl(this._self, this._then);

  final Recommendations _self;
  final $Res Function(Recommendations) _then;

  /// Create a copy of Recommendations
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? basedOn = freezed,
    Object? albums = null,
    Object? artists = null,
    Object? charts = null,
  }) {
    return _then(
      Recommendations(
        basedOn: freezed == basedOn
            ? _self.basedOn
            : basedOn // ignore: cast_nullable_to_non_nullable
                  as Song?,
        albums: null == albums
            ? _self.albums
            : albums // ignore: cast_nullable_to_non_nullable
                  as List<Album>,
        artists: null == artists
            ? _self.artists
            : artists // ignore: cast_nullable_to_non_nullable
                  as List<Artist>,
        charts: null == charts
            ? _self.charts
            : charts // ignore: cast_nullable_to_non_nullable
                  as List<Chart>,
      ),
    );
  }

  /// Create a copy of Recommendations
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $SongCopyWith<$Res>? get basedOn {
    if (_self.basedOn == null) {
      return null;
    }

    return $SongCopyWith<$Res>(_self.basedOn!, (value) {
      return _then(_self.copyWith(basedOn: value));
    });
  }
}

/// Adds pattern-matching-related methods to [Recommendations].
extension RecommendationsPatterns on Recommendations {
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
    TResult Function(_Recommendations value)? $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _Recommendations() when $default != null:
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
    TResult Function(_Recommendations value) $default,
  ) {
    final _that = this;
    switch (_that) {
      case _Recommendations():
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
    TResult? Function(_Recommendations value)? $default,
  ) {
    final _that = this;
    switch (_that) {
      case _Recommendations() when $default != null:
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
      Song? basedOn,
      List<Album> albums,
      List<Artist> artists,
      List<Chart> charts,
    )?
    $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _Recommendations() when $default != null:
        return $default(
          _that.basedOn,
          _that.albums,
          _that.artists,
          _that.charts,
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
      Song? basedOn,
      List<Album> albums,
      List<Artist> artists,
      List<Chart> charts,
    )
    $default,
  ) {
    final _that = this;
    switch (_that) {
      case _Recommendations():
        return $default(
          _that.basedOn,
          _that.albums,
          _that.artists,
          _that.charts,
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
      Song? basedOn,
      List<Album> albums,
      List<Artist> artists,
      List<Chart> charts,
    )?
    $default,
  ) {
    final _that = this;
    switch (_that) {
      case _Recommendations() when $default != null:
        return $default(
          _that.basedOn,
          _that.albums,
          _that.artists,
          _that.charts,
        );
      case _:
        return null;
    }
  }
}

/// @nodoc
@JsonSerializable()
class _Recommendations implements Recommendations {
  const _Recommendations({
    this.basedOn,
    List<Album> albums = const <Album>[],
    List<Artist> artists = const <Artist>[],
    List<Chart> charts = const <Chart>[],
  }) : _albums = albums,
       _artists = artists,
       _charts = charts;
  factory _Recommendations.fromJson(Map<String, dynamic> json) =>
      _$RecommendationsFromJson(json);

  @override
  final Song? basedOn;
  final List<Album> _albums;
  @override
  @JsonKey()
  List<Album> get albums {
    if (_albums is EqualUnmodifiableListView) return _albums;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_albums);
  }

  final List<Artist> _artists;
  @override
  @JsonKey()
  List<Artist> get artists {
    if (_artists is EqualUnmodifiableListView) return _artists;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_artists);
  }

  final List<Chart> _charts;
  @override
  @JsonKey()
  List<Chart> get charts {
    if (_charts is EqualUnmodifiableListView) return _charts;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_charts);
  }

  /// Create a copy of Recommendations
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  _$RecommendationsCopyWith<_Recommendations> get copyWith =>
      __$RecommendationsCopyWithImpl<_Recommendations>(this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$RecommendationsToJson(this);
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _Recommendations &&
            (identical(other.basedOn, basedOn) || other.basedOn == basedOn) &&
            const DeepCollectionEquality().equals(other.albums, _albums) &&
            const DeepCollectionEquality().equals(other.artists, _artists) &&
            const DeepCollectionEquality().equals(other.charts, _charts));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode {
    return Object.hash(
      runtimeType,
      basedOn,
      const DeepCollectionEquality().hash(_albums),
      const DeepCollectionEquality().hash(_artists),
      const DeepCollectionEquality().hash(_charts),
    );
  }

  @override
  String toString() {
    return 'Recommendations(basedOn: $basedOn, albums: $albums, artists: $artists, charts: $charts)';
  }
}

/// @nodoc
abstract mixin class _$RecommendationsCopyWith<$Res>
    implements $RecommendationsCopyWith<$Res> {
  factory _$RecommendationsCopyWith(
    _Recommendations value,
    $Res Function(_Recommendations) _then,
  ) = __$RecommendationsCopyWithImpl;
  @override
  @useResult
  $Res call({
    Song? basedOn,
    List<Album> albums,
    List<Artist> artists,
    List<Chart> charts,
  });

  @override
  $SongCopyWith<$Res>? get basedOn;
}

/// @nodoc
class __$RecommendationsCopyWithImpl<$Res>
    implements _$RecommendationsCopyWith<$Res> {
  __$RecommendationsCopyWithImpl(this._self, this._then);

  final _Recommendations _self;
  final $Res Function(_Recommendations) _then;

  /// Create a copy of Recommendations
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $Res call({
    Object? basedOn = freezed,
    Object? albums = null,
    Object? artists = null,
    Object? charts = null,
  }) {
    return _then(
      _Recommendations(
        basedOn: freezed == basedOn
            ? _self.basedOn
            : basedOn // ignore: cast_nullable_to_non_nullable
                  as Song?,
        albums: null == albums
            ? _self._albums
            : albums // ignore: cast_nullable_to_non_nullable
                  as List<Album>,
        artists: null == artists
            ? _self._artists
            : artists // ignore: cast_nullable_to_non_nullable
                  as List<Artist>,
        charts: null == charts
            ? _self._charts
            : charts // ignore: cast_nullable_to_non_nullable
                  as List<Chart>,
      ),
    );
  }

  /// Create a copy of Recommendations
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $SongCopyWith<$Res>? get basedOn {
    if (_self.basedOn == null) {
      return null;
    }

    return $SongCopyWith<$Res>(_self.basedOn!, (value) {
      return _then(_self.copyWith(basedOn: value));
    });
  }
}
