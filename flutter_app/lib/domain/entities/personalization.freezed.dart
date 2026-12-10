// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'personalization.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$LanguageOption {
  /// Provider language name; this is the value saved in preferences.
  String get name;

  /// Name in the language's own script.
  String get nativeName;

  /// A representative letter for the card.
  String get glyph;

  /// `#RRGGBB` accent.
  String get color;

  /// Create a copy of LanguageOption
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $LanguageOptionCopyWith<LanguageOption> get copyWith =>
      _$LanguageOptionCopyWithImpl<LanguageOption>(
        this as LanguageOption,
        _$identity,
      );

  /// Serializes this LanguageOption to a JSON map.
  Map<String, dynamic> toJson();

  @override
  bool operator ==(Object other) {
    final _this = this as LanguageOption;
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is LanguageOption &&
            (identical(other.name, _this.name) || other.name == _this.name) &&
            (identical(other.nativeName, _this.nativeName) ||
                other.nativeName == _this.nativeName) &&
            (identical(other.glyph, _this.glyph) ||
                other.glyph == _this.glyph) &&
            (identical(other.color, _this.color) ||
                other.color == _this.color));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode {
    final _this = this as LanguageOption;
    return Object.hash(
      runtimeType,
      _this.name,
      _this.nativeName,
      _this.glyph,
      _this.color,
    );
  }

  @override
  String toString() {
    final _this = this as LanguageOption;
    return 'LanguageOption(name: ${_this.name}, nativeName: ${_this.nativeName}, glyph: ${_this.glyph}, color: ${_this.color})';
  }
}

/// @nodoc
abstract mixin class $LanguageOptionCopyWith<$Res> {
  factory $LanguageOptionCopyWith(
    LanguageOption value,
    $Res Function(LanguageOption) _then,
  ) = _$LanguageOptionCopyWithImpl;
  @useResult
  $Res call({String name, String nativeName, String glyph, String color});
}

/// @nodoc
class _$LanguageOptionCopyWithImpl<$Res>
    implements $LanguageOptionCopyWith<$Res> {
  _$LanguageOptionCopyWithImpl(this._self, this._then);

  final LanguageOption _self;
  final $Res Function(LanguageOption) _then;

  /// Create a copy of LanguageOption
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? name = null,
    Object? nativeName = null,
    Object? glyph = null,
    Object? color = null,
  }) {
    return _then(
      LanguageOption(
        name: null == name
            ? _self.name
            : name // ignore: cast_nullable_to_non_nullable
                  as String,
        nativeName: null == nativeName
            ? _self.nativeName
            : nativeName // ignore: cast_nullable_to_non_nullable
                  as String,
        glyph: null == glyph
            ? _self.glyph
            : glyph // ignore: cast_nullable_to_non_nullable
                  as String,
        color: null == color
            ? _self.color
            : color // ignore: cast_nullable_to_non_nullable
                  as String,
      ),
    );
  }
}

/// Adds pattern-matching-related methods to [LanguageOption].
extension LanguageOptionPatterns on LanguageOption {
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
    TResult Function(_LanguageOption value)? $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _LanguageOption() when $default != null:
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
    TResult Function(_LanguageOption value) $default,
  ) {
    final _that = this;
    switch (_that) {
      case _LanguageOption():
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
    TResult? Function(_LanguageOption value)? $default,
  ) {
    final _that = this;
    switch (_that) {
      case _LanguageOption() when $default != null:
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
      String name,
      String nativeName,
      String glyph,
      String color,
    )?
    $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _LanguageOption() when $default != null:
        return $default(_that.name, _that.nativeName, _that.glyph, _that.color);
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
    TResult Function(String name, String nativeName, String glyph, String color)
    $default,
  ) {
    final _that = this;
    switch (_that) {
      case _LanguageOption():
        return $default(_that.name, _that.nativeName, _that.glyph, _that.color);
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
      String name,
      String nativeName,
      String glyph,
      String color,
    )?
    $default,
  ) {
    final _that = this;
    switch (_that) {
      case _LanguageOption() when $default != null:
        return $default(_that.name, _that.nativeName, _that.glyph, _that.color);
      case _:
        return null;
    }
  }
}

/// @nodoc
@JsonSerializable()
class _LanguageOption extends LanguageOption {
  const _LanguageOption({
    required this.name,
    required this.nativeName,
    required this.glyph,
    required this.color,
  }) : super._();
  factory _LanguageOption.fromJson(Map<String, dynamic> json) =>
      _$LanguageOptionFromJson(json);

  /// Provider language name; this is the value saved in preferences.
  @override
  final String name;

  /// Name in the language's own script.
  @override
  final String nativeName;

  /// A representative letter for the card.
  @override
  final String glyph;

  /// `#RRGGBB` accent.
  @override
  final String color;

  /// Create a copy of LanguageOption
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  _$LanguageOptionCopyWith<_LanguageOption> get copyWith =>
      __$LanguageOptionCopyWithImpl<_LanguageOption>(this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$LanguageOptionToJson(this);
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _LanguageOption &&
            (identical(other.name, name) || other.name == name) &&
            (identical(other.nativeName, nativeName) ||
                other.nativeName == nativeName) &&
            (identical(other.glyph, glyph) || other.glyph == glyph) &&
            (identical(other.color, color) || other.color == color));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode {
    return Object.hash(runtimeType, name, nativeName, glyph, color);
  }

  @override
  String toString() {
    return 'LanguageOption(name: $name, nativeName: $nativeName, glyph: $glyph, color: $color)';
  }
}

/// @nodoc
abstract mixin class _$LanguageOptionCopyWith<$Res>
    implements $LanguageOptionCopyWith<$Res> {
  factory _$LanguageOptionCopyWith(
    _LanguageOption value,
    $Res Function(_LanguageOption) _then,
  ) = __$LanguageOptionCopyWithImpl;
  @override
  @useResult
  $Res call({String name, String nativeName, String glyph, String color});
}

/// @nodoc
class __$LanguageOptionCopyWithImpl<$Res>
    implements _$LanguageOptionCopyWith<$Res> {
  __$LanguageOptionCopyWithImpl(this._self, this._then);

  final _LanguageOption _self;
  final $Res Function(_LanguageOption) _then;

  /// Create a copy of LanguageOption
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $Res call({
    Object? name = null,
    Object? nativeName = null,
    Object? glyph = null,
    Object? color = null,
  }) {
    return _then(
      _LanguageOption(
        name: null == name
            ? _self.name
            : name // ignore: cast_nullable_to_non_nullable
                  as String,
        nativeName: null == nativeName
            ? _self.nativeName
            : nativeName // ignore: cast_nullable_to_non_nullable
                  as String,
        glyph: null == glyph
            ? _self.glyph
            : glyph // ignore: cast_nullable_to_non_nullable
                  as String,
        color: null == color
            ? _self.color
            : color // ignore: cast_nullable_to_non_nullable
                  as String,
      ),
    );
  }
}

/// @nodoc
mixin _$GenreOption {
  String get id;
  String get label;
  String get description;
  String get color;

  /// Create a copy of GenreOption
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $GenreOptionCopyWith<GenreOption> get copyWith =>
      _$GenreOptionCopyWithImpl<GenreOption>(this as GenreOption, _$identity);

  /// Serializes this GenreOption to a JSON map.
  Map<String, dynamic> toJson();

  @override
  bool operator ==(Object other) {
    final _this = this as GenreOption;
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is GenreOption &&
            (identical(other.id, _this.id) || other.id == _this.id) &&
            (identical(other.label, _this.label) ||
                other.label == _this.label) &&
            (identical(other.description, _this.description) ||
                other.description == _this.description) &&
            (identical(other.color, _this.color) ||
                other.color == _this.color));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode {
    final _this = this as GenreOption;
    return Object.hash(
      runtimeType,
      _this.id,
      _this.label,
      _this.description,
      _this.color,
    );
  }

  @override
  String toString() {
    final _this = this as GenreOption;
    return 'GenreOption(id: ${_this.id}, label: ${_this.label}, description: ${_this.description}, color: ${_this.color})';
  }
}

/// @nodoc
abstract mixin class $GenreOptionCopyWith<$Res> {
  factory $GenreOptionCopyWith(
    GenreOption value,
    $Res Function(GenreOption) _then,
  ) = _$GenreOptionCopyWithImpl;
  @useResult
  $Res call({String id, String label, String description, String color});
}

/// @nodoc
class _$GenreOptionCopyWithImpl<$Res> implements $GenreOptionCopyWith<$Res> {
  _$GenreOptionCopyWithImpl(this._self, this._then);

  final GenreOption _self;
  final $Res Function(GenreOption) _then;

  /// Create a copy of GenreOption
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? label = null,
    Object? description = null,
    Object? color = null,
  }) {
    return _then(
      GenreOption(
        id: null == id
            ? _self.id
            : id // ignore: cast_nullable_to_non_nullable
                  as String,
        label: null == label
            ? _self.label
            : label // ignore: cast_nullable_to_non_nullable
                  as String,
        description: null == description
            ? _self.description
            : description // ignore: cast_nullable_to_non_nullable
                  as String,
        color: null == color
            ? _self.color
            : color // ignore: cast_nullable_to_non_nullable
                  as String,
      ),
    );
  }
}

/// Adds pattern-matching-related methods to [GenreOption].
extension GenreOptionPatterns on GenreOption {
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
    TResult Function(_GenreOption value)? $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _GenreOption() when $default != null:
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
    TResult Function(_GenreOption value) $default,
  ) {
    final _that = this;
    switch (_that) {
      case _GenreOption():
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
    TResult? Function(_GenreOption value)? $default,
  ) {
    final _that = this;
    switch (_that) {
      case _GenreOption() when $default != null:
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
    TResult Function(String id, String label, String description, String color)?
    $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _GenreOption() when $default != null:
        return $default(_that.id, _that.label, _that.description, _that.color);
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
    TResult Function(String id, String label, String description, String color)
    $default,
  ) {
    final _that = this;
    switch (_that) {
      case _GenreOption():
        return $default(_that.id, _that.label, _that.description, _that.color);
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
      String label,
      String description,
      String color,
    )?
    $default,
  ) {
    final _that = this;
    switch (_that) {
      case _GenreOption() when $default != null:
        return $default(_that.id, _that.label, _that.description, _that.color);
      case _:
        return null;
    }
  }
}

/// @nodoc
@JsonSerializable()
class _GenreOption extends GenreOption {
  const _GenreOption({
    required this.id,
    required this.label,
    this.description = '',
    required this.color,
  }) : super._();
  factory _GenreOption.fromJson(Map<String, dynamic> json) =>
      _$GenreOptionFromJson(json);

  @override
  final String id;
  @override
  final String label;
  @override
  @JsonKey()
  final String description;
  @override
  final String color;

  /// Create a copy of GenreOption
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  _$GenreOptionCopyWith<_GenreOption> get copyWith =>
      __$GenreOptionCopyWithImpl<_GenreOption>(this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$GenreOptionToJson(this);
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _GenreOption &&
            (identical(other.id, id) || other.id == id) &&
            (identical(other.label, label) || other.label == label) &&
            (identical(other.description, description) ||
                other.description == description) &&
            (identical(other.color, color) || other.color == color));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode {
    return Object.hash(runtimeType, id, label, description, color);
  }

  @override
  String toString() {
    return 'GenreOption(id: $id, label: $label, description: $description, color: $color)';
  }
}

/// @nodoc
abstract mixin class _$GenreOptionCopyWith<$Res>
    implements $GenreOptionCopyWith<$Res> {
  factory _$GenreOptionCopyWith(
    _GenreOption value,
    $Res Function(_GenreOption) _then,
  ) = __$GenreOptionCopyWithImpl;
  @override
  @useResult
  $Res call({String id, String label, String description, String color});
}

/// @nodoc
class __$GenreOptionCopyWithImpl<$Res> implements _$GenreOptionCopyWith<$Res> {
  __$GenreOptionCopyWithImpl(this._self, this._then);

  final _GenreOption _self;
  final $Res Function(_GenreOption) _then;

  /// Create a copy of GenreOption
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $Res call({
    Object? id = null,
    Object? label = null,
    Object? description = null,
    Object? color = null,
  }) {
    return _then(
      _GenreOption(
        id: null == id
            ? _self.id
            : id // ignore: cast_nullable_to_non_nullable
                  as String,
        label: null == label
            ? _self.label
            : label // ignore: cast_nullable_to_non_nullable
                  as String,
        description: null == description
            ? _self.description
            : description // ignore: cast_nullable_to_non_nullable
                  as String,
        color: null == color
            ? _self.color
            : color // ignore: cast_nullable_to_non_nullable
                  as String,
      ),
    );
  }
}

/// @nodoc
mixin _$OnboardingArtist {
  String get seokey;
  String get name;
  String? get image;

  /// Language the artist was found through.
  String? get language;

  /// Create a copy of OnboardingArtist
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $OnboardingArtistCopyWith<OnboardingArtist> get copyWith =>
      _$OnboardingArtistCopyWithImpl<OnboardingArtist>(
        this as OnboardingArtist,
        _$identity,
      );

  /// Serializes this OnboardingArtist to a JSON map.
  Map<String, dynamic> toJson();

  @override
  bool operator ==(Object other) {
    final _this = this as OnboardingArtist;
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is OnboardingArtist &&
            (identical(other.seokey, _this.seokey) ||
                other.seokey == _this.seokey) &&
            (identical(other.name, _this.name) || other.name == _this.name) &&
            (identical(other.image, _this.image) ||
                other.image == _this.image) &&
            (identical(other.language, _this.language) ||
                other.language == _this.language));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode {
    final _this = this as OnboardingArtist;
    return Object.hash(
      runtimeType,
      _this.seokey,
      _this.name,
      _this.image,
      _this.language,
    );
  }

  @override
  String toString() {
    final _this = this as OnboardingArtist;
    return 'OnboardingArtist(seokey: ${_this.seokey}, name: ${_this.name}, image: ${_this.image}, language: ${_this.language})';
  }
}

/// @nodoc
abstract mixin class $OnboardingArtistCopyWith<$Res> {
  factory $OnboardingArtistCopyWith(
    OnboardingArtist value,
    $Res Function(OnboardingArtist) _then,
  ) = _$OnboardingArtistCopyWithImpl;
  @useResult
  $Res call({String seokey, String name, String? image, String? language});
}

/// @nodoc
class _$OnboardingArtistCopyWithImpl<$Res>
    implements $OnboardingArtistCopyWith<$Res> {
  _$OnboardingArtistCopyWithImpl(this._self, this._then);

  final OnboardingArtist _self;
  final $Res Function(OnboardingArtist) _then;

  /// Create a copy of OnboardingArtist
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? seokey = null,
    Object? name = null,
    Object? image = freezed,
    Object? language = freezed,
  }) {
    return _then(
      OnboardingArtist(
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
        language: freezed == language
            ? _self.language
            : language // ignore: cast_nullable_to_non_nullable
                  as String?,
      ),
    );
  }
}

/// Adds pattern-matching-related methods to [OnboardingArtist].
extension OnboardingArtistPatterns on OnboardingArtist {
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
    TResult Function(_OnboardingArtist value)? $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _OnboardingArtist() when $default != null:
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
    TResult Function(_OnboardingArtist value) $default,
  ) {
    final _that = this;
    switch (_that) {
      case _OnboardingArtist():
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
    TResult? Function(_OnboardingArtist value)? $default,
  ) {
    final _that = this;
    switch (_that) {
      case _OnboardingArtist() when $default != null:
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
      String name,
      String? image,
      String? language,
    )?
    $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _OnboardingArtist() when $default != null:
        return $default(_that.seokey, _that.name, _that.image, _that.language);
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
      String name,
      String? image,
      String? language,
    )
    $default,
  ) {
    final _that = this;
    switch (_that) {
      case _OnboardingArtist():
        return $default(_that.seokey, _that.name, _that.image, _that.language);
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
      String name,
      String? image,
      String? language,
    )?
    $default,
  ) {
    final _that = this;
    switch (_that) {
      case _OnboardingArtist() when $default != null:
        return $default(_that.seokey, _that.name, _that.image, _that.language);
      case _:
        return null;
    }
  }
}

/// @nodoc
@JsonSerializable()
class _OnboardingArtist implements OnboardingArtist {
  const _OnboardingArtist({
    required this.seokey,
    required this.name,
    this.image,
    this.language,
  });
  factory _OnboardingArtist.fromJson(Map<String, dynamic> json) =>
      _$OnboardingArtistFromJson(json);

  @override
  final String seokey;
  @override
  final String name;
  @override
  final String? image;

  /// Language the artist was found through.
  @override
  final String? language;

  /// Create a copy of OnboardingArtist
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  _$OnboardingArtistCopyWith<_OnboardingArtist> get copyWith =>
      __$OnboardingArtistCopyWithImpl<_OnboardingArtist>(this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$OnboardingArtistToJson(this);
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _OnboardingArtist &&
            (identical(other.seokey, seokey) || other.seokey == seokey) &&
            (identical(other.name, name) || other.name == name) &&
            (identical(other.image, image) || other.image == image) &&
            (identical(other.language, language) ||
                other.language == language));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode {
    return Object.hash(runtimeType, seokey, name, image, language);
  }

  @override
  String toString() {
    return 'OnboardingArtist(seokey: $seokey, name: $name, image: $image, language: $language)';
  }
}

/// @nodoc
abstract mixin class _$OnboardingArtistCopyWith<$Res>
    implements $OnboardingArtistCopyWith<$Res> {
  factory _$OnboardingArtistCopyWith(
    _OnboardingArtist value,
    $Res Function(_OnboardingArtist) _then,
  ) = __$OnboardingArtistCopyWithImpl;
  @override
  @useResult
  $Res call({String seokey, String name, String? image, String? language});
}

/// @nodoc
class __$OnboardingArtistCopyWithImpl<$Res>
    implements _$OnboardingArtistCopyWith<$Res> {
  __$OnboardingArtistCopyWithImpl(this._self, this._then);

  final _OnboardingArtist _self;
  final $Res Function(_OnboardingArtist) _then;

  /// Create a copy of OnboardingArtist
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $Res call({
    Object? seokey = null,
    Object? name = null,
    Object? image = freezed,
    Object? language = freezed,
  }) {
    return _then(
      _OnboardingArtist(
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
        language: freezed == language
            ? _self.language
            : language // ignore: cast_nullable_to_non_nullable
                  as String?,
      ),
    );
  }
}

/// @nodoc
mixin _$OnboardingArtistPage {
  List<OnboardingArtist> get artists;
  int get page;
  bool get hasMore;

  /// Create a copy of OnboardingArtistPage
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $OnboardingArtistPageCopyWith<OnboardingArtistPage> get copyWith =>
      _$OnboardingArtistPageCopyWithImpl<OnboardingArtistPage>(
        this as OnboardingArtistPage,
        _$identity,
      );

  /// Serializes this OnboardingArtistPage to a JSON map.
  Map<String, dynamic> toJson();

  @override
  bool operator ==(Object other) {
    final _this = this as OnboardingArtistPage;
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is OnboardingArtistPage &&
            const DeepCollectionEquality().equals(
              other.artists,
              _this.artists,
            ) &&
            (identical(other.page, _this.page) || other.page == _this.page) &&
            (identical(other.hasMore, _this.hasMore) ||
                other.hasMore == _this.hasMore));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode {
    final _this = this as OnboardingArtistPage;
    return Object.hash(
      runtimeType,
      const DeepCollectionEquality().hash(_this.artists),
      _this.page,
      _this.hasMore,
    );
  }

  @override
  String toString() {
    final _this = this as OnboardingArtistPage;
    return 'OnboardingArtistPage(artists: ${_this.artists}, page: ${_this.page}, hasMore: ${_this.hasMore})';
  }
}

/// @nodoc
abstract mixin class $OnboardingArtistPageCopyWith<$Res> {
  factory $OnboardingArtistPageCopyWith(
    OnboardingArtistPage value,
    $Res Function(OnboardingArtistPage) _then,
  ) = _$OnboardingArtistPageCopyWithImpl;
  @useResult
  $Res call({List<OnboardingArtist> artists, int page, bool hasMore});
}

/// @nodoc
class _$OnboardingArtistPageCopyWithImpl<$Res>
    implements $OnboardingArtistPageCopyWith<$Res> {
  _$OnboardingArtistPageCopyWithImpl(this._self, this._then);

  final OnboardingArtistPage _self;
  final $Res Function(OnboardingArtistPage) _then;

  /// Create a copy of OnboardingArtistPage
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? artists = null,
    Object? page = null,
    Object? hasMore = null,
  }) {
    return _then(
      OnboardingArtistPage(
        artists: null == artists
            ? _self.artists
            : artists // ignore: cast_nullable_to_non_nullable
                  as List<OnboardingArtist>,
        page: null == page
            ? _self.page
            : page // ignore: cast_nullable_to_non_nullable
                  as int,
        hasMore: null == hasMore
            ? _self.hasMore
            : hasMore // ignore: cast_nullable_to_non_nullable
                  as bool,
      ),
    );
  }
}

/// Adds pattern-matching-related methods to [OnboardingArtistPage].
extension OnboardingArtistPagePatterns on OnboardingArtistPage {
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
    TResult Function(_OnboardingArtistPage value)? $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _OnboardingArtistPage() when $default != null:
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
    TResult Function(_OnboardingArtistPage value) $default,
  ) {
    final _that = this;
    switch (_that) {
      case _OnboardingArtistPage():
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
    TResult? Function(_OnboardingArtistPage value)? $default,
  ) {
    final _that = this;
    switch (_that) {
      case _OnboardingArtistPage() when $default != null:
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
    TResult Function(List<OnboardingArtist> artists, int page, bool hasMore)?
    $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _OnboardingArtistPage() when $default != null:
        return $default(_that.artists, _that.page, _that.hasMore);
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
    TResult Function(List<OnboardingArtist> artists, int page, bool hasMore)
    $default,
  ) {
    final _that = this;
    switch (_that) {
      case _OnboardingArtistPage():
        return $default(_that.artists, _that.page, _that.hasMore);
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
    TResult? Function(List<OnboardingArtist> artists, int page, bool hasMore)?
    $default,
  ) {
    final _that = this;
    switch (_that) {
      case _OnboardingArtistPage() when $default != null:
        return $default(_that.artists, _that.page, _that.hasMore);
      case _:
        return null;
    }
  }
}

/// @nodoc
@JsonSerializable()
class _OnboardingArtistPage implements OnboardingArtistPage {
  const _OnboardingArtistPage({
    List<OnboardingArtist> artists = const <OnboardingArtist>[],
    this.page = 1,
    this.hasMore = false,
  }) : _artists = artists;
  factory _OnboardingArtistPage.fromJson(Map<String, dynamic> json) =>
      _$OnboardingArtistPageFromJson(json);

  final List<OnboardingArtist> _artists;
  @override
  @JsonKey()
  List<OnboardingArtist> get artists {
    if (_artists is EqualUnmodifiableListView) return _artists;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_artists);
  }

  @override
  @JsonKey()
  final int page;
  @override
  @JsonKey()
  final bool hasMore;

  /// Create a copy of OnboardingArtistPage
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  _$OnboardingArtistPageCopyWith<_OnboardingArtistPage> get copyWith =>
      __$OnboardingArtistPageCopyWithImpl<_OnboardingArtistPage>(
        this,
        _$identity,
      );

  @override
  Map<String, dynamic> toJson() {
    return _$OnboardingArtistPageToJson(this);
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _OnboardingArtistPage &&
            const DeepCollectionEquality().equals(other.artists, _artists) &&
            (identical(other.page, page) || other.page == page) &&
            (identical(other.hasMore, hasMore) || other.hasMore == hasMore));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode {
    return Object.hash(
      runtimeType,
      const DeepCollectionEquality().hash(_artists),
      page,
      hasMore,
    );
  }

  @override
  String toString() {
    return 'OnboardingArtistPage(artists: $artists, page: $page, hasMore: $hasMore)';
  }
}

/// @nodoc
abstract mixin class _$OnboardingArtistPageCopyWith<$Res>
    implements $OnboardingArtistPageCopyWith<$Res> {
  factory _$OnboardingArtistPageCopyWith(
    _OnboardingArtistPage value,
    $Res Function(_OnboardingArtistPage) _then,
  ) = __$OnboardingArtistPageCopyWithImpl;
  @override
  @useResult
  $Res call({List<OnboardingArtist> artists, int page, bool hasMore});
}

/// @nodoc
class __$OnboardingArtistPageCopyWithImpl<$Res>
    implements _$OnboardingArtistPageCopyWith<$Res> {
  __$OnboardingArtistPageCopyWithImpl(this._self, this._then);

  final _OnboardingArtistPage _self;
  final $Res Function(_OnboardingArtistPage) _then;

  /// Create a copy of OnboardingArtistPage
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $Res call({
    Object? artists = null,
    Object? page = null,
    Object? hasMore = null,
  }) {
    return _then(
      _OnboardingArtistPage(
        artists: null == artists
            ? _self._artists
            : artists // ignore: cast_nullable_to_non_nullable
                  as List<OnboardingArtist>,
        page: null == page
            ? _self.page
            : page // ignore: cast_nullable_to_non_nullable
                  as int,
        hasMore: null == hasMore
            ? _self.hasMore
            : hasMore // ignore: cast_nullable_to_non_nullable
                  as bool,
      ),
    );
  }
}

/// @nodoc
mixin _$MusicPreferences {
  List<String> get languages;
  List<String> get genres;

  /// Followed artist seokeys, newest first.
  List<String> get favoriteArtists;
  bool get onboardingCompleted;
  DateTime? get onboardingCompletedAt;
  DateTime? get updatedAt;

  /// Create a copy of MusicPreferences
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $MusicPreferencesCopyWith<MusicPreferences> get copyWith =>
      _$MusicPreferencesCopyWithImpl<MusicPreferences>(
        this as MusicPreferences,
        _$identity,
      );

  /// Serializes this MusicPreferences to a JSON map.
  Map<String, dynamic> toJson();

  @override
  bool operator ==(Object other) {
    final _this = this as MusicPreferences;
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is MusicPreferences &&
            const DeepCollectionEquality().equals(
              other.languages,
              _this.languages,
            ) &&
            const DeepCollectionEquality().equals(other.genres, _this.genres) &&
            const DeepCollectionEquality().equals(
              other.favoriteArtists,
              _this.favoriteArtists,
            ) &&
            (identical(other.onboardingCompleted, _this.onboardingCompleted) ||
                other.onboardingCompleted == _this.onboardingCompleted) &&
            (identical(
                  other.onboardingCompletedAt,
                  _this.onboardingCompletedAt,
                ) ||
                other.onboardingCompletedAt == _this.onboardingCompletedAt) &&
            (identical(other.updatedAt, _this.updatedAt) ||
                other.updatedAt == _this.updatedAt));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode {
    final _this = this as MusicPreferences;
    return Object.hash(
      runtimeType,
      const DeepCollectionEquality().hash(_this.languages),
      const DeepCollectionEquality().hash(_this.genres),
      const DeepCollectionEquality().hash(_this.favoriteArtists),
      _this.onboardingCompleted,
      _this.onboardingCompletedAt,
      _this.updatedAt,
    );
  }

  @override
  String toString() {
    final _this = this as MusicPreferences;
    return 'MusicPreferences(languages: ${_this.languages}, genres: ${_this.genres}, favoriteArtists: ${_this.favoriteArtists}, onboardingCompleted: ${_this.onboardingCompleted}, onboardingCompletedAt: ${_this.onboardingCompletedAt}, updatedAt: ${_this.updatedAt})';
  }
}

/// @nodoc
abstract mixin class $MusicPreferencesCopyWith<$Res> {
  factory $MusicPreferencesCopyWith(
    MusicPreferences value,
    $Res Function(MusicPreferences) _then,
  ) = _$MusicPreferencesCopyWithImpl;
  @useResult
  $Res call({
    List<String> languages,
    List<String> genres,
    List<String> favoriteArtists,
    bool onboardingCompleted,
    DateTime? onboardingCompletedAt,
    DateTime? updatedAt,
  });
}

/// @nodoc
class _$MusicPreferencesCopyWithImpl<$Res>
    implements $MusicPreferencesCopyWith<$Res> {
  _$MusicPreferencesCopyWithImpl(this._self, this._then);

  final MusicPreferences _self;
  final $Res Function(MusicPreferences) _then;

  /// Create a copy of MusicPreferences
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? languages = null,
    Object? genres = null,
    Object? favoriteArtists = null,
    Object? onboardingCompleted = null,
    Object? onboardingCompletedAt = freezed,
    Object? updatedAt = freezed,
  }) {
    return _then(
      MusicPreferences(
        languages: null == languages
            ? _self.languages
            : languages // ignore: cast_nullable_to_non_nullable
                  as List<String>,
        genres: null == genres
            ? _self.genres
            : genres // ignore: cast_nullable_to_non_nullable
                  as List<String>,
        favoriteArtists: null == favoriteArtists
            ? _self.favoriteArtists
            : favoriteArtists // ignore: cast_nullable_to_non_nullable
                  as List<String>,
        onboardingCompleted: null == onboardingCompleted
            ? _self.onboardingCompleted
            : onboardingCompleted // ignore: cast_nullable_to_non_nullable
                  as bool,
        onboardingCompletedAt: freezed == onboardingCompletedAt
            ? _self.onboardingCompletedAt
            : onboardingCompletedAt // ignore: cast_nullable_to_non_nullable
                  as DateTime?,
        updatedAt: freezed == updatedAt
            ? _self.updatedAt
            : updatedAt // ignore: cast_nullable_to_non_nullable
                  as DateTime?,
      ),
    );
  }
}

/// Adds pattern-matching-related methods to [MusicPreferences].
extension MusicPreferencesPatterns on MusicPreferences {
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
    TResult Function(_MusicPreferences value)? $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _MusicPreferences() when $default != null:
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
    TResult Function(_MusicPreferences value) $default,
  ) {
    final _that = this;
    switch (_that) {
      case _MusicPreferences():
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
    TResult? Function(_MusicPreferences value)? $default,
  ) {
    final _that = this;
    switch (_that) {
      case _MusicPreferences() when $default != null:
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
      List<String> languages,
      List<String> genres,
      List<String> favoriteArtists,
      bool onboardingCompleted,
      DateTime? onboardingCompletedAt,
      DateTime? updatedAt,
    )?
    $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _MusicPreferences() when $default != null:
        return $default(
          _that.languages,
          _that.genres,
          _that.favoriteArtists,
          _that.onboardingCompleted,
          _that.onboardingCompletedAt,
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
      List<String> languages,
      List<String> genres,
      List<String> favoriteArtists,
      bool onboardingCompleted,
      DateTime? onboardingCompletedAt,
      DateTime? updatedAt,
    )
    $default,
  ) {
    final _that = this;
    switch (_that) {
      case _MusicPreferences():
        return $default(
          _that.languages,
          _that.genres,
          _that.favoriteArtists,
          _that.onboardingCompleted,
          _that.onboardingCompletedAt,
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
      List<String> languages,
      List<String> genres,
      List<String> favoriteArtists,
      bool onboardingCompleted,
      DateTime? onboardingCompletedAt,
      DateTime? updatedAt,
    )?
    $default,
  ) {
    final _that = this;
    switch (_that) {
      case _MusicPreferences() when $default != null:
        return $default(
          _that.languages,
          _that.genres,
          _that.favoriteArtists,
          _that.onboardingCompleted,
          _that.onboardingCompletedAt,
          _that.updatedAt,
        );
      case _:
        return null;
    }
  }
}

/// @nodoc
@JsonSerializable()
class _MusicPreferences implements MusicPreferences {
  const _MusicPreferences({
    List<String> languages = const <String>[],
    List<String> genres = const <String>[],
    List<String> favoriteArtists = const <String>[],
    this.onboardingCompleted = false,
    this.onboardingCompletedAt,
    this.updatedAt,
  }) : _languages = languages,
       _genres = genres,
       _favoriteArtists = favoriteArtists;
  factory _MusicPreferences.fromJson(Map<String, dynamic> json) =>
      _$MusicPreferencesFromJson(json);

  final List<String> _languages;
  @override
  @JsonKey()
  List<String> get languages {
    if (_languages is EqualUnmodifiableListView) return _languages;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_languages);
  }

  final List<String> _genres;
  @override
  @JsonKey()
  List<String> get genres {
    if (_genres is EqualUnmodifiableListView) return _genres;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_genres);
  }

  /// Followed artist seokeys, newest first.
  final List<String> _favoriteArtists;

  /// Followed artist seokeys, newest first.
  @override
  @JsonKey()
  List<String> get favoriteArtists {
    if (_favoriteArtists is EqualUnmodifiableListView) return _favoriteArtists;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_favoriteArtists);
  }

  @override
  @JsonKey()
  final bool onboardingCompleted;
  @override
  final DateTime? onboardingCompletedAt;
  @override
  final DateTime? updatedAt;

  /// Create a copy of MusicPreferences
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  _$MusicPreferencesCopyWith<_MusicPreferences> get copyWith =>
      __$MusicPreferencesCopyWithImpl<_MusicPreferences>(this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$MusicPreferencesToJson(this);
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _MusicPreferences &&
            const DeepCollectionEquality().equals(
              other.languages,
              _languages,
            ) &&
            const DeepCollectionEquality().equals(other.genres, _genres) &&
            const DeepCollectionEquality().equals(
              other.favoriteArtists,
              _favoriteArtists,
            ) &&
            (identical(other.onboardingCompleted, onboardingCompleted) ||
                other.onboardingCompleted == onboardingCompleted) &&
            (identical(other.onboardingCompletedAt, onboardingCompletedAt) ||
                other.onboardingCompletedAt == onboardingCompletedAt) &&
            (identical(other.updatedAt, updatedAt) ||
                other.updatedAt == updatedAt));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode {
    return Object.hash(
      runtimeType,
      const DeepCollectionEquality().hash(_languages),
      const DeepCollectionEquality().hash(_genres),
      const DeepCollectionEquality().hash(_favoriteArtists),
      onboardingCompleted,
      onboardingCompletedAt,
      updatedAt,
    );
  }

  @override
  String toString() {
    return 'MusicPreferences(languages: $languages, genres: $genres, favoriteArtists: $favoriteArtists, onboardingCompleted: $onboardingCompleted, onboardingCompletedAt: $onboardingCompletedAt, updatedAt: $updatedAt)';
  }
}

/// @nodoc
abstract mixin class _$MusicPreferencesCopyWith<$Res>
    implements $MusicPreferencesCopyWith<$Res> {
  factory _$MusicPreferencesCopyWith(
    _MusicPreferences value,
    $Res Function(_MusicPreferences) _then,
  ) = __$MusicPreferencesCopyWithImpl;
  @override
  @useResult
  $Res call({
    List<String> languages,
    List<String> genres,
    List<String> favoriteArtists,
    bool onboardingCompleted,
    DateTime? onboardingCompletedAt,
    DateTime? updatedAt,
  });
}

/// @nodoc
class __$MusicPreferencesCopyWithImpl<$Res>
    implements _$MusicPreferencesCopyWith<$Res> {
  __$MusicPreferencesCopyWithImpl(this._self, this._then);

  final _MusicPreferences _self;
  final $Res Function(_MusicPreferences) _then;

  /// Create a copy of MusicPreferences
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $Res call({
    Object? languages = null,
    Object? genres = null,
    Object? favoriteArtists = null,
    Object? onboardingCompleted = null,
    Object? onboardingCompletedAt = freezed,
    Object? updatedAt = freezed,
  }) {
    return _then(
      _MusicPreferences(
        languages: null == languages
            ? _self._languages
            : languages // ignore: cast_nullable_to_non_nullable
                  as List<String>,
        genres: null == genres
            ? _self._genres
            : genres // ignore: cast_nullable_to_non_nullable
                  as List<String>,
        favoriteArtists: null == favoriteArtists
            ? _self._favoriteArtists
            : favoriteArtists // ignore: cast_nullable_to_non_nullable
                  as List<String>,
        onboardingCompleted: null == onboardingCompleted
            ? _self.onboardingCompleted
            : onboardingCompleted // ignore: cast_nullable_to_non_nullable
                  as bool,
        onboardingCompletedAt: freezed == onboardingCompletedAt
            ? _self.onboardingCompletedAt
            : onboardingCompletedAt // ignore: cast_nullable_to_non_nullable
                  as DateTime?,
        updatedAt: freezed == updatedAt
            ? _self.updatedAt
            : updatedAt // ignore: cast_nullable_to_non_nullable
                  as DateTime?,
      ),
    );
  }
}

/// @nodoc
mixin _$RecommendedSong {
  Song get song;

  /// Why it was picked, e.g. "Because you like Arijit Singh".
  String get reason;
  double get score;

  /// Create a copy of RecommendedSong
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $RecommendedSongCopyWith<RecommendedSong> get copyWith =>
      _$RecommendedSongCopyWithImpl<RecommendedSong>(
        this as RecommendedSong,
        _$identity,
      );

  /// Serializes this RecommendedSong to a JSON map.
  Map<String, dynamic> toJson();

  @override
  bool operator ==(Object other) {
    final _this = this as RecommendedSong;
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is RecommendedSong &&
            (identical(other.song, _this.song) || other.song == _this.song) &&
            (identical(other.reason, _this.reason) ||
                other.reason == _this.reason) &&
            (identical(other.score, _this.score) ||
                other.score == _this.score));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode {
    final _this = this as RecommendedSong;
    return Object.hash(runtimeType, _this.song, _this.reason, _this.score);
  }

  @override
  String toString() {
    final _this = this as RecommendedSong;
    return 'RecommendedSong(song: ${_this.song}, reason: ${_this.reason}, score: ${_this.score})';
  }
}

/// @nodoc
abstract mixin class $RecommendedSongCopyWith<$Res> {
  factory $RecommendedSongCopyWith(
    RecommendedSong value,
    $Res Function(RecommendedSong) _then,
  ) = _$RecommendedSongCopyWithImpl;
  @useResult
  $Res call({Song song, String reason, double score});

  $SongCopyWith<$Res> get song;
}

/// @nodoc
class _$RecommendedSongCopyWithImpl<$Res>
    implements $RecommendedSongCopyWith<$Res> {
  _$RecommendedSongCopyWithImpl(this._self, this._then);

  final RecommendedSong _self;
  final $Res Function(RecommendedSong) _then;

  /// Create a copy of RecommendedSong
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? song = null,
    Object? reason = null,
    Object? score = null,
  }) {
    return _then(
      RecommendedSong(
        song: null == song
            ? _self.song
            : song // ignore: cast_nullable_to_non_nullable
                  as Song,
        reason: null == reason
            ? _self.reason
            : reason // ignore: cast_nullable_to_non_nullable
                  as String,
        score: null == score
            ? _self.score
            : score // ignore: cast_nullable_to_non_nullable
                  as double,
      ),
    );
  }

  /// Create a copy of RecommendedSong
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $SongCopyWith<$Res> get song {
    return $SongCopyWith<$Res>(_self.song, (value) {
      return _then(_self.copyWith(song: value));
    });
  }
}

/// Adds pattern-matching-related methods to [RecommendedSong].
extension RecommendedSongPatterns on RecommendedSong {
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
    TResult Function(_RecommendedSong value)? $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _RecommendedSong() when $default != null:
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
    TResult Function(_RecommendedSong value) $default,
  ) {
    final _that = this;
    switch (_that) {
      case _RecommendedSong():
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
    TResult? Function(_RecommendedSong value)? $default,
  ) {
    final _that = this;
    switch (_that) {
      case _RecommendedSong() when $default != null:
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
    TResult Function(Song song, String reason, double score)? $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _RecommendedSong() when $default != null:
        return $default(_that.song, _that.reason, _that.score);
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
    TResult Function(Song song, String reason, double score) $default,
  ) {
    final _that = this;
    switch (_that) {
      case _RecommendedSong():
        return $default(_that.song, _that.reason, _that.score);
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
    TResult? Function(Song song, String reason, double score)? $default,
  ) {
    final _that = this;
    switch (_that) {
      case _RecommendedSong() when $default != null:
        return $default(_that.song, _that.reason, _that.score);
      case _:
        return null;
    }
  }
}

/// @nodoc
@JsonSerializable()
class _RecommendedSong implements RecommendedSong {
  const _RecommendedSong({
    required this.song,
    required this.reason,
    this.score = 0,
  });
  factory _RecommendedSong.fromJson(Map<String, dynamic> json) =>
      _$RecommendedSongFromJson(json);

  @override
  final Song song;

  /// Why it was picked, e.g. "Because you like Arijit Singh".
  @override
  final String reason;
  @override
  @JsonKey()
  final double score;

  /// Create a copy of RecommendedSong
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  _$RecommendedSongCopyWith<_RecommendedSong> get copyWith =>
      __$RecommendedSongCopyWithImpl<_RecommendedSong>(this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$RecommendedSongToJson(this);
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _RecommendedSong &&
            (identical(other.song, song) || other.song == song) &&
            (identical(other.reason, reason) || other.reason == reason) &&
            (identical(other.score, score) || other.score == score));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode {
    return Object.hash(runtimeType, song, reason, score);
  }

  @override
  String toString() {
    return 'RecommendedSong(song: $song, reason: $reason, score: $score)';
  }
}

/// @nodoc
abstract mixin class _$RecommendedSongCopyWith<$Res>
    implements $RecommendedSongCopyWith<$Res> {
  factory _$RecommendedSongCopyWith(
    _RecommendedSong value,
    $Res Function(_RecommendedSong) _then,
  ) = __$RecommendedSongCopyWithImpl;
  @override
  @useResult
  $Res call({Song song, String reason, double score});

  @override
  $SongCopyWith<$Res> get song;
}

/// @nodoc
class __$RecommendedSongCopyWithImpl<$Res>
    implements _$RecommendedSongCopyWith<$Res> {
  __$RecommendedSongCopyWithImpl(this._self, this._then);

  final _RecommendedSong _self;
  final $Res Function(_RecommendedSong) _then;

  /// Create a copy of RecommendedSong
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $Res call({
    Object? song = null,
    Object? reason = null,
    Object? score = null,
  }) {
    return _then(
      _RecommendedSong(
        song: null == song
            ? _self.song
            : song // ignore: cast_nullable_to_non_nullable
                  as Song,
        reason: null == reason
            ? _self.reason
            : reason // ignore: cast_nullable_to_non_nullable
                  as String,
        score: null == score
            ? _self.score
            : score // ignore: cast_nullable_to_non_nullable
                  as double,
      ),
    );
  }

  /// Create a copy of RecommendedSong
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $SongCopyWith<$Res> get song {
    return $SongCopyWith<$Res>(_self.song, (value) {
      return _then(_self.copyWith(song: value));
    });
  }
}

/// @nodoc
mixin _$RecommendedArtist {
  String get seokey;
  String get name;
  Artwork get artwork;
  String get reason;

  /// Create a copy of RecommendedArtist
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $RecommendedArtistCopyWith<RecommendedArtist> get copyWith =>
      _$RecommendedArtistCopyWithImpl<RecommendedArtist>(
        this as RecommendedArtist,
        _$identity,
      );

  /// Serializes this RecommendedArtist to a JSON map.
  Map<String, dynamic> toJson();

  @override
  bool operator ==(Object other) {
    final _this = this as RecommendedArtist;
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is RecommendedArtist &&
            (identical(other.seokey, _this.seokey) ||
                other.seokey == _this.seokey) &&
            (identical(other.name, _this.name) || other.name == _this.name) &&
            (identical(other.artwork, _this.artwork) ||
                other.artwork == _this.artwork) &&
            (identical(other.reason, _this.reason) ||
                other.reason == _this.reason));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode {
    final _this = this as RecommendedArtist;
    return Object.hash(
      runtimeType,
      _this.seokey,
      _this.name,
      _this.artwork,
      _this.reason,
    );
  }

  @override
  String toString() {
    final _this = this as RecommendedArtist;
    return 'RecommendedArtist(seokey: ${_this.seokey}, name: ${_this.name}, artwork: ${_this.artwork}, reason: ${_this.reason})';
  }
}

/// @nodoc
abstract mixin class $RecommendedArtistCopyWith<$Res> {
  factory $RecommendedArtistCopyWith(
    RecommendedArtist value,
    $Res Function(RecommendedArtist) _then,
  ) = _$RecommendedArtistCopyWithImpl;
  @useResult
  $Res call({String seokey, String name, Artwork artwork, String reason});

  $ArtworkCopyWith<$Res> get artwork;
}

/// @nodoc
class _$RecommendedArtistCopyWithImpl<$Res>
    implements $RecommendedArtistCopyWith<$Res> {
  _$RecommendedArtistCopyWithImpl(this._self, this._then);

  final RecommendedArtist _self;
  final $Res Function(RecommendedArtist) _then;

  /// Create a copy of RecommendedArtist
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? seokey = null,
    Object? name = null,
    Object? artwork = null,
    Object? reason = null,
  }) {
    return _then(
      RecommendedArtist(
        seokey: null == seokey
            ? _self.seokey
            : seokey // ignore: cast_nullable_to_non_nullable
                  as String,
        name: null == name
            ? _self.name
            : name // ignore: cast_nullable_to_non_nullable
                  as String,
        artwork: null == artwork
            ? _self.artwork
            : artwork // ignore: cast_nullable_to_non_nullable
                  as Artwork,
        reason: null == reason
            ? _self.reason
            : reason // ignore: cast_nullable_to_non_nullable
                  as String,
      ),
    );
  }

  /// Create a copy of RecommendedArtist
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $ArtworkCopyWith<$Res> get artwork {
    return $ArtworkCopyWith<$Res>(_self.artwork, (value) {
      return _then(_self.copyWith(artwork: value));
    });
  }
}

/// Adds pattern-matching-related methods to [RecommendedArtist].
extension RecommendedArtistPatterns on RecommendedArtist {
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
    TResult Function(_RecommendedArtist value)? $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _RecommendedArtist() when $default != null:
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
    TResult Function(_RecommendedArtist value) $default,
  ) {
    final _that = this;
    switch (_that) {
      case _RecommendedArtist():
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
    TResult? Function(_RecommendedArtist value)? $default,
  ) {
    final _that = this;
    switch (_that) {
      case _RecommendedArtist() when $default != null:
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
      String name,
      Artwork artwork,
      String reason,
    )?
    $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _RecommendedArtist() when $default != null:
        return $default(_that.seokey, _that.name, _that.artwork, _that.reason);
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
    TResult Function(String seokey, String name, Artwork artwork, String reason)
    $default,
  ) {
    final _that = this;
    switch (_that) {
      case _RecommendedArtist():
        return $default(_that.seokey, _that.name, _that.artwork, _that.reason);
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
      String name,
      Artwork artwork,
      String reason,
    )?
    $default,
  ) {
    final _that = this;
    switch (_that) {
      case _RecommendedArtist() when $default != null:
        return $default(_that.seokey, _that.name, _that.artwork, _that.reason);
      case _:
        return null;
    }
  }
}

/// @nodoc
@JsonSerializable()
class _RecommendedArtist implements RecommendedArtist {
  const _RecommendedArtist({
    required this.seokey,
    required this.name,
    this.artwork = const Artwork(),
    this.reason = '',
  });
  factory _RecommendedArtist.fromJson(Map<String, dynamic> json) =>
      _$RecommendedArtistFromJson(json);

  @override
  final String seokey;
  @override
  final String name;
  @override
  @JsonKey()
  final Artwork artwork;
  @override
  @JsonKey()
  final String reason;

  /// Create a copy of RecommendedArtist
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  _$RecommendedArtistCopyWith<_RecommendedArtist> get copyWith =>
      __$RecommendedArtistCopyWithImpl<_RecommendedArtist>(this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$RecommendedArtistToJson(this);
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _RecommendedArtist &&
            (identical(other.seokey, seokey) || other.seokey == seokey) &&
            (identical(other.name, name) || other.name == name) &&
            (identical(other.artwork, artwork) || other.artwork == artwork) &&
            (identical(other.reason, reason) || other.reason == reason));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode {
    return Object.hash(runtimeType, seokey, name, artwork, reason);
  }

  @override
  String toString() {
    return 'RecommendedArtist(seokey: $seokey, name: $name, artwork: $artwork, reason: $reason)';
  }
}

/// @nodoc
abstract mixin class _$RecommendedArtistCopyWith<$Res>
    implements $RecommendedArtistCopyWith<$Res> {
  factory _$RecommendedArtistCopyWith(
    _RecommendedArtist value,
    $Res Function(_RecommendedArtist) _then,
  ) = __$RecommendedArtistCopyWithImpl;
  @override
  @useResult
  $Res call({String seokey, String name, Artwork artwork, String reason});

  @override
  $ArtworkCopyWith<$Res> get artwork;
}

/// @nodoc
class __$RecommendedArtistCopyWithImpl<$Res>
    implements _$RecommendedArtistCopyWith<$Res> {
  __$RecommendedArtistCopyWithImpl(this._self, this._then);

  final _RecommendedArtist _self;
  final $Res Function(_RecommendedArtist) _then;

  /// Create a copy of RecommendedArtist
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $Res call({
    Object? seokey = null,
    Object? name = null,
    Object? artwork = null,
    Object? reason = null,
  }) {
    return _then(
      _RecommendedArtist(
        seokey: null == seokey
            ? _self.seokey
            : seokey // ignore: cast_nullable_to_non_nullable
                  as String,
        name: null == name
            ? _self.name
            : name // ignore: cast_nullable_to_non_nullable
                  as String,
        artwork: null == artwork
            ? _self.artwork
            : artwork // ignore: cast_nullable_to_non_nullable
                  as Artwork,
        reason: null == reason
            ? _self.reason
            : reason // ignore: cast_nullable_to_non_nullable
                  as String,
      ),
    );
  }

  /// Create a copy of RecommendedArtist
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
mixin _$Mix {
  String get id;
  String get title;
  String get subtitle;
  Artwork get artwork;
  List<Song> get songs;

  /// Create a copy of Mix
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $MixCopyWith<Mix> get copyWith =>
      _$MixCopyWithImpl<Mix>(this as Mix, _$identity);

  /// Serializes this Mix to a JSON map.
  Map<String, dynamic> toJson();

  @override
  bool operator ==(Object other) {
    final _this = this as Mix;
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is Mix &&
            (identical(other.id, _this.id) || other.id == _this.id) &&
            (identical(other.title, _this.title) ||
                other.title == _this.title) &&
            (identical(other.subtitle, _this.subtitle) ||
                other.subtitle == _this.subtitle) &&
            (identical(other.artwork, _this.artwork) ||
                other.artwork == _this.artwork) &&
            const DeepCollectionEquality().equals(other.songs, _this.songs));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode {
    final _this = this as Mix;
    return Object.hash(
      runtimeType,
      _this.id,
      _this.title,
      _this.subtitle,
      _this.artwork,
      const DeepCollectionEquality().hash(_this.songs),
    );
  }

  @override
  String toString() {
    final _this = this as Mix;
    return 'Mix(id: ${_this.id}, title: ${_this.title}, subtitle: ${_this.subtitle}, artwork: ${_this.artwork}, songs: ${_this.songs})';
  }
}

/// @nodoc
abstract mixin class $MixCopyWith<$Res> {
  factory $MixCopyWith(Mix value, $Res Function(Mix) _then) = _$MixCopyWithImpl;
  @useResult
  $Res call({
    String id,
    String title,
    String subtitle,
    Artwork artwork,
    List<Song> songs,
  });

  $ArtworkCopyWith<$Res> get artwork;
}

/// @nodoc
class _$MixCopyWithImpl<$Res> implements $MixCopyWith<$Res> {
  _$MixCopyWithImpl(this._self, this._then);

  final Mix _self;
  final $Res Function(Mix) _then;

  /// Create a copy of Mix
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? title = null,
    Object? subtitle = null,
    Object? artwork = null,
    Object? songs = null,
  }) {
    return _then(
      Mix(
        id: null == id
            ? _self.id
            : id // ignore: cast_nullable_to_non_nullable
                  as String,
        title: null == title
            ? _self.title
            : title // ignore: cast_nullable_to_non_nullable
                  as String,
        subtitle: null == subtitle
            ? _self.subtitle
            : subtitle // ignore: cast_nullable_to_non_nullable
                  as String,
        artwork: null == artwork
            ? _self.artwork
            : artwork // ignore: cast_nullable_to_non_nullable
                  as Artwork,
        songs: null == songs
            ? _self.songs
            : songs // ignore: cast_nullable_to_non_nullable
                  as List<Song>,
      ),
    );
  }

  /// Create a copy of Mix
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $ArtworkCopyWith<$Res> get artwork {
    return $ArtworkCopyWith<$Res>(_self.artwork, (value) {
      return _then(_self.copyWith(artwork: value));
    });
  }
}

/// Adds pattern-matching-related methods to [Mix].
extension MixPatterns on Mix {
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
    TResult Function(_Mix value)? $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _Mix() when $default != null:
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
  TResult map<TResult extends Object?>(TResult Function(_Mix value) $default) {
    final _that = this;
    switch (_that) {
      case _Mix():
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
    TResult? Function(_Mix value)? $default,
  ) {
    final _that = this;
    switch (_that) {
      case _Mix() when $default != null:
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
      String title,
      String subtitle,
      Artwork artwork,
      List<Song> songs,
    )?
    $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _Mix() when $default != null:
        return $default(
          _that.id,
          _that.title,
          _that.subtitle,
          _that.artwork,
          _that.songs,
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
      String title,
      String subtitle,
      Artwork artwork,
      List<Song> songs,
    )
    $default,
  ) {
    final _that = this;
    switch (_that) {
      case _Mix():
        return $default(
          _that.id,
          _that.title,
          _that.subtitle,
          _that.artwork,
          _that.songs,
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
      String title,
      String subtitle,
      Artwork artwork,
      List<Song> songs,
    )?
    $default,
  ) {
    final _that = this;
    switch (_that) {
      case _Mix() when $default != null:
        return $default(
          _that.id,
          _that.title,
          _that.subtitle,
          _that.artwork,
          _that.songs,
        );
      case _:
        return null;
    }
  }
}

/// @nodoc
@JsonSerializable()
class _Mix implements Mix {
  const _Mix({
    required this.id,
    required this.title,
    this.subtitle = '',
    this.artwork = const Artwork(),
    List<Song> songs = const <Song>[],
  }) : _songs = songs;
  factory _Mix.fromJson(Map<String, dynamic> json) => _$MixFromJson(json);

  @override
  final String id;
  @override
  final String title;
  @override
  @JsonKey()
  final String subtitle;
  @override
  @JsonKey()
  final Artwork artwork;
  final List<Song> _songs;
  @override
  @JsonKey()
  List<Song> get songs {
    if (_songs is EqualUnmodifiableListView) return _songs;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_songs);
  }

  /// Create a copy of Mix
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  _$MixCopyWith<_Mix> get copyWith =>
      __$MixCopyWithImpl<_Mix>(this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$MixToJson(this);
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _Mix &&
            (identical(other.id, id) || other.id == id) &&
            (identical(other.title, title) || other.title == title) &&
            (identical(other.subtitle, subtitle) ||
                other.subtitle == subtitle) &&
            (identical(other.artwork, artwork) || other.artwork == artwork) &&
            const DeepCollectionEquality().equals(other.songs, _songs));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode {
    return Object.hash(
      runtimeType,
      id,
      title,
      subtitle,
      artwork,
      const DeepCollectionEquality().hash(_songs),
    );
  }

  @override
  String toString() {
    return 'Mix(id: $id, title: $title, subtitle: $subtitle, artwork: $artwork, songs: $songs)';
  }
}

/// @nodoc
abstract mixin class _$MixCopyWith<$Res> implements $MixCopyWith<$Res> {
  factory _$MixCopyWith(_Mix value, $Res Function(_Mix) _then) =
      __$MixCopyWithImpl;
  @override
  @useResult
  $Res call({
    String id,
    String title,
    String subtitle,
    Artwork artwork,
    List<Song> songs,
  });

  @override
  $ArtworkCopyWith<$Res> get artwork;
}

/// @nodoc
class __$MixCopyWithImpl<$Res> implements _$MixCopyWith<$Res> {
  __$MixCopyWithImpl(this._self, this._then);

  final _Mix _self;
  final $Res Function(_Mix) _then;

  /// Create a copy of Mix
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $Res call({
    Object? id = null,
    Object? title = null,
    Object? subtitle = null,
    Object? artwork = null,
    Object? songs = null,
  }) {
    return _then(
      _Mix(
        id: null == id
            ? _self.id
            : id // ignore: cast_nullable_to_non_nullable
                  as String,
        title: null == title
            ? _self.title
            : title // ignore: cast_nullable_to_non_nullable
                  as String,
        subtitle: null == subtitle
            ? _self.subtitle
            : subtitle // ignore: cast_nullable_to_non_nullable
                  as String,
        artwork: null == artwork
            ? _self.artwork
            : artwork // ignore: cast_nullable_to_non_nullable
                  as Artwork,
        songs: null == songs
            ? _self._songs
            : songs // ignore: cast_nullable_to_non_nullable
                  as List<Song>,
      ),
    );
  }

  /// Create a copy of Mix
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
mixin _$HomeSection {
  /// Stable id, also the `recommendation` playback context id.
  String get id;
  @JsonKey(unknownEnumValue: SectionKind.songs)
  SectionKind get kind;
  String get title;
  String? get subtitle;
  List<RecommendedSong> get songs;
  List<RecommendedArtist> get artists;
  List<Album> get albums;
  List<Mix> get mixes;

  /// Create a copy of HomeSection
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $HomeSectionCopyWith<HomeSection> get copyWith =>
      _$HomeSectionCopyWithImpl<HomeSection>(this as HomeSection, _$identity);

  /// Serializes this HomeSection to a JSON map.
  Map<String, dynamic> toJson();

  @override
  bool operator ==(Object other) {
    final _this = this as HomeSection;
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is HomeSection &&
            (identical(other.id, _this.id) || other.id == _this.id) &&
            (identical(other.kind, _this.kind) || other.kind == _this.kind) &&
            (identical(other.title, _this.title) ||
                other.title == _this.title) &&
            (identical(other.subtitle, _this.subtitle) ||
                other.subtitle == _this.subtitle) &&
            const DeepCollectionEquality().equals(other.songs, _this.songs) &&
            const DeepCollectionEquality().equals(
              other.artists,
              _this.artists,
            ) &&
            const DeepCollectionEquality().equals(other.albums, _this.albums) &&
            const DeepCollectionEquality().equals(other.mixes, _this.mixes));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode {
    final _this = this as HomeSection;
    return Object.hash(
      runtimeType,
      _this.id,
      _this.kind,
      _this.title,
      _this.subtitle,
      const DeepCollectionEquality().hash(_this.songs),
      const DeepCollectionEquality().hash(_this.artists),
      const DeepCollectionEquality().hash(_this.albums),
      const DeepCollectionEquality().hash(_this.mixes),
    );
  }

  @override
  String toString() {
    final _this = this as HomeSection;
    return 'HomeSection(id: ${_this.id}, kind: ${_this.kind}, title: ${_this.title}, subtitle: ${_this.subtitle}, songs: ${_this.songs}, artists: ${_this.artists}, albums: ${_this.albums}, mixes: ${_this.mixes})';
  }
}

/// @nodoc
abstract mixin class $HomeSectionCopyWith<$Res> {
  factory $HomeSectionCopyWith(
    HomeSection value,
    $Res Function(HomeSection) _then,
  ) = _$HomeSectionCopyWithImpl;
  @useResult
  $Res call({
    String id,
    @JsonKey(unknownEnumValue: SectionKind.songs) SectionKind kind,
    String title,
    String? subtitle,
    List<RecommendedSong> songs,
    List<RecommendedArtist> artists,
    List<Album> albums,
    List<Mix> mixes,
  });
}

/// @nodoc
class _$HomeSectionCopyWithImpl<$Res> implements $HomeSectionCopyWith<$Res> {
  _$HomeSectionCopyWithImpl(this._self, this._then);

  final HomeSection _self;
  final $Res Function(HomeSection) _then;

  /// Create a copy of HomeSection
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? kind = null,
    Object? title = null,
    Object? subtitle = freezed,
    Object? songs = null,
    Object? artists = null,
    Object? albums = null,
    Object? mixes = null,
  }) {
    return _then(
      HomeSection(
        id: null == id
            ? _self.id
            : id // ignore: cast_nullable_to_non_nullable
                  as String,
        kind: null == kind
            ? _self.kind
            : kind // ignore: cast_nullable_to_non_nullable
                  as SectionKind,
        title: null == title
            ? _self.title
            : title // ignore: cast_nullable_to_non_nullable
                  as String,
        subtitle: freezed == subtitle
            ? _self.subtitle
            : subtitle // ignore: cast_nullable_to_non_nullable
                  as String?,
        songs: null == songs
            ? _self.songs
            : songs // ignore: cast_nullable_to_non_nullable
                  as List<RecommendedSong>,
        artists: null == artists
            ? _self.artists
            : artists // ignore: cast_nullable_to_non_nullable
                  as List<RecommendedArtist>,
        albums: null == albums
            ? _self.albums
            : albums // ignore: cast_nullable_to_non_nullable
                  as List<Album>,
        mixes: null == mixes
            ? _self.mixes
            : mixes // ignore: cast_nullable_to_non_nullable
                  as List<Mix>,
      ),
    );
  }
}

/// Adds pattern-matching-related methods to [HomeSection].
extension HomeSectionPatterns on HomeSection {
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
    TResult Function(_HomeSection value)? $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _HomeSection() when $default != null:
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
    TResult Function(_HomeSection value) $default,
  ) {
    final _that = this;
    switch (_that) {
      case _HomeSection():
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
    TResult? Function(_HomeSection value)? $default,
  ) {
    final _that = this;
    switch (_that) {
      case _HomeSection() when $default != null:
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
      @JsonKey(unknownEnumValue: SectionKind.songs) SectionKind kind,
      String title,
      String? subtitle,
      List<RecommendedSong> songs,
      List<RecommendedArtist> artists,
      List<Album> albums,
      List<Mix> mixes,
    )?
    $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _HomeSection() when $default != null:
        return $default(
          _that.id,
          _that.kind,
          _that.title,
          _that.subtitle,
          _that.songs,
          _that.artists,
          _that.albums,
          _that.mixes,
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
      @JsonKey(unknownEnumValue: SectionKind.songs) SectionKind kind,
      String title,
      String? subtitle,
      List<RecommendedSong> songs,
      List<RecommendedArtist> artists,
      List<Album> albums,
      List<Mix> mixes,
    )
    $default,
  ) {
    final _that = this;
    switch (_that) {
      case _HomeSection():
        return $default(
          _that.id,
          _that.kind,
          _that.title,
          _that.subtitle,
          _that.songs,
          _that.artists,
          _that.albums,
          _that.mixes,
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
      @JsonKey(unknownEnumValue: SectionKind.songs) SectionKind kind,
      String title,
      String? subtitle,
      List<RecommendedSong> songs,
      List<RecommendedArtist> artists,
      List<Album> albums,
      List<Mix> mixes,
    )?
    $default,
  ) {
    final _that = this;
    switch (_that) {
      case _HomeSection() when $default != null:
        return $default(
          _that.id,
          _that.kind,
          _that.title,
          _that.subtitle,
          _that.songs,
          _that.artists,
          _that.albums,
          _that.mixes,
        );
      case _:
        return null;
    }
  }
}

/// @nodoc
@JsonSerializable()
class _HomeSection extends HomeSection {
  const _HomeSection({
    required this.id,
    @JsonKey(unknownEnumValue: SectionKind.songs) required this.kind,
    required this.title,
    this.subtitle,
    List<RecommendedSong> songs = const <RecommendedSong>[],
    List<RecommendedArtist> artists = const <RecommendedArtist>[],
    List<Album> albums = const <Album>[],
    List<Mix> mixes = const <Mix>[],
  }) : _songs = songs,
       _artists = artists,
       _albums = albums,
       _mixes = mixes,
       super._();
  factory _HomeSection.fromJson(Map<String, dynamic> json) =>
      _$HomeSectionFromJson(json);

  /// Stable id, also the `recommendation` playback context id.
  @override
  final String id;
  @override
  @JsonKey(unknownEnumValue: SectionKind.songs)
  final SectionKind kind;
  @override
  final String title;
  @override
  final String? subtitle;
  final List<RecommendedSong> _songs;
  @override
  @JsonKey()
  List<RecommendedSong> get songs {
    if (_songs is EqualUnmodifiableListView) return _songs;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_songs);
  }

  final List<RecommendedArtist> _artists;
  @override
  @JsonKey()
  List<RecommendedArtist> get artists {
    if (_artists is EqualUnmodifiableListView) return _artists;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_artists);
  }

  final List<Album> _albums;
  @override
  @JsonKey()
  List<Album> get albums {
    if (_albums is EqualUnmodifiableListView) return _albums;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_albums);
  }

  final List<Mix> _mixes;
  @override
  @JsonKey()
  List<Mix> get mixes {
    if (_mixes is EqualUnmodifiableListView) return _mixes;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_mixes);
  }

  /// Create a copy of HomeSection
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  _$HomeSectionCopyWith<_HomeSection> get copyWith =>
      __$HomeSectionCopyWithImpl<_HomeSection>(this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$HomeSectionToJson(this);
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _HomeSection &&
            (identical(other.id, id) || other.id == id) &&
            (identical(other.kind, kind) || other.kind == kind) &&
            (identical(other.title, title) || other.title == title) &&
            (identical(other.subtitle, subtitle) ||
                other.subtitle == subtitle) &&
            const DeepCollectionEquality().equals(other.songs, _songs) &&
            const DeepCollectionEquality().equals(other.artists, _artists) &&
            const DeepCollectionEquality().equals(other.albums, _albums) &&
            const DeepCollectionEquality().equals(other.mixes, _mixes));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode {
    return Object.hash(
      runtimeType,
      id,
      kind,
      title,
      subtitle,
      const DeepCollectionEquality().hash(_songs),
      const DeepCollectionEquality().hash(_artists),
      const DeepCollectionEquality().hash(_albums),
      const DeepCollectionEquality().hash(_mixes),
    );
  }

  @override
  String toString() {
    return 'HomeSection(id: $id, kind: $kind, title: $title, subtitle: $subtitle, songs: $songs, artists: $artists, albums: $albums, mixes: $mixes)';
  }
}

/// @nodoc
abstract mixin class _$HomeSectionCopyWith<$Res>
    implements $HomeSectionCopyWith<$Res> {
  factory _$HomeSectionCopyWith(
    _HomeSection value,
    $Res Function(_HomeSection) _then,
  ) = __$HomeSectionCopyWithImpl;
  @override
  @useResult
  $Res call({
    String id,
    @JsonKey(unknownEnumValue: SectionKind.songs) SectionKind kind,
    String title,
    String? subtitle,
    List<RecommendedSong> songs,
    List<RecommendedArtist> artists,
    List<Album> albums,
    List<Mix> mixes,
  });
}

/// @nodoc
class __$HomeSectionCopyWithImpl<$Res> implements _$HomeSectionCopyWith<$Res> {
  __$HomeSectionCopyWithImpl(this._self, this._then);

  final _HomeSection _self;
  final $Res Function(_HomeSection) _then;

  /// Create a copy of HomeSection
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $Res call({
    Object? id = null,
    Object? kind = null,
    Object? title = null,
    Object? subtitle = freezed,
    Object? songs = null,
    Object? artists = null,
    Object? albums = null,
    Object? mixes = null,
  }) {
    return _then(
      _HomeSection(
        id: null == id
            ? _self.id
            : id // ignore: cast_nullable_to_non_nullable
                  as String,
        kind: null == kind
            ? _self.kind
            : kind // ignore: cast_nullable_to_non_nullable
                  as SectionKind,
        title: null == title
            ? _self.title
            : title // ignore: cast_nullable_to_non_nullable
                  as String,
        subtitle: freezed == subtitle
            ? _self.subtitle
            : subtitle // ignore: cast_nullable_to_non_nullable
                  as String?,
        songs: null == songs
            ? _self._songs
            : songs // ignore: cast_nullable_to_non_nullable
                  as List<RecommendedSong>,
        artists: null == artists
            ? _self._artists
            : artists // ignore: cast_nullable_to_non_nullable
                  as List<RecommendedArtist>,
        albums: null == albums
            ? _self._albums
            : albums // ignore: cast_nullable_to_non_nullable
                  as List<Album>,
        mixes: null == mixes
            ? _self._mixes
            : mixes // ignore: cast_nullable_to_non_nullable
                  as List<Mix>,
      ),
    );
  }
}

/// @nodoc
mixin _$TasteSummary {
  List<String> get topArtists;
  List<String> get topGenres;
  List<String> get topLanguages;

  /// Create a copy of TasteSummary
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $TasteSummaryCopyWith<TasteSummary> get copyWith =>
      _$TasteSummaryCopyWithImpl<TasteSummary>(
        this as TasteSummary,
        _$identity,
      );

  /// Serializes this TasteSummary to a JSON map.
  Map<String, dynamic> toJson();

  @override
  bool operator ==(Object other) {
    final _this = this as TasteSummary;
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is TasteSummary &&
            const DeepCollectionEquality().equals(
              other.topArtists,
              _this.topArtists,
            ) &&
            const DeepCollectionEquality().equals(
              other.topGenres,
              _this.topGenres,
            ) &&
            const DeepCollectionEquality().equals(
              other.topLanguages,
              _this.topLanguages,
            ));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode {
    final _this = this as TasteSummary;
    return Object.hash(
      runtimeType,
      const DeepCollectionEquality().hash(_this.topArtists),
      const DeepCollectionEquality().hash(_this.topGenres),
      const DeepCollectionEquality().hash(_this.topLanguages),
    );
  }

  @override
  String toString() {
    final _this = this as TasteSummary;
    return 'TasteSummary(topArtists: ${_this.topArtists}, topGenres: ${_this.topGenres}, topLanguages: ${_this.topLanguages})';
  }
}

/// @nodoc
abstract mixin class $TasteSummaryCopyWith<$Res> {
  factory $TasteSummaryCopyWith(
    TasteSummary value,
    $Res Function(TasteSummary) _then,
  ) = _$TasteSummaryCopyWithImpl;
  @useResult
  $Res call({
    List<String> topArtists,
    List<String> topGenres,
    List<String> topLanguages,
  });
}

/// @nodoc
class _$TasteSummaryCopyWithImpl<$Res> implements $TasteSummaryCopyWith<$Res> {
  _$TasteSummaryCopyWithImpl(this._self, this._then);

  final TasteSummary _self;
  final $Res Function(TasteSummary) _then;

  /// Create a copy of TasteSummary
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? topArtists = null,
    Object? topGenres = null,
    Object? topLanguages = null,
  }) {
    return _then(
      TasteSummary(
        topArtists: null == topArtists
            ? _self.topArtists
            : topArtists // ignore: cast_nullable_to_non_nullable
                  as List<String>,
        topGenres: null == topGenres
            ? _self.topGenres
            : topGenres // ignore: cast_nullable_to_non_nullable
                  as List<String>,
        topLanguages: null == topLanguages
            ? _self.topLanguages
            : topLanguages // ignore: cast_nullable_to_non_nullable
                  as List<String>,
      ),
    );
  }
}

/// Adds pattern-matching-related methods to [TasteSummary].
extension TasteSummaryPatterns on TasteSummary {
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
    TResult Function(_TasteSummary value)? $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _TasteSummary() when $default != null:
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
    TResult Function(_TasteSummary value) $default,
  ) {
    final _that = this;
    switch (_that) {
      case _TasteSummary():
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
    TResult? Function(_TasteSummary value)? $default,
  ) {
    final _that = this;
    switch (_that) {
      case _TasteSummary() when $default != null:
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
      List<String> topArtists,
      List<String> topGenres,
      List<String> topLanguages,
    )?
    $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _TasteSummary() when $default != null:
        return $default(_that.topArtists, _that.topGenres, _that.topLanguages);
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
      List<String> topArtists,
      List<String> topGenres,
      List<String> topLanguages,
    )
    $default,
  ) {
    final _that = this;
    switch (_that) {
      case _TasteSummary():
        return $default(_that.topArtists, _that.topGenres, _that.topLanguages);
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
      List<String> topArtists,
      List<String> topGenres,
      List<String> topLanguages,
    )?
    $default,
  ) {
    final _that = this;
    switch (_that) {
      case _TasteSummary() when $default != null:
        return $default(_that.topArtists, _that.topGenres, _that.topLanguages);
      case _:
        return null;
    }
  }
}

/// @nodoc
@JsonSerializable()
class _TasteSummary implements TasteSummary {
  const _TasteSummary({
    List<String> topArtists = const <String>[],
    List<String> topGenres = const <String>[],
    List<String> topLanguages = const <String>[],
  }) : _topArtists = topArtists,
       _topGenres = topGenres,
       _topLanguages = topLanguages;
  factory _TasteSummary.fromJson(Map<String, dynamic> json) =>
      _$TasteSummaryFromJson(json);

  final List<String> _topArtists;
  @override
  @JsonKey()
  List<String> get topArtists {
    if (_topArtists is EqualUnmodifiableListView) return _topArtists;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_topArtists);
  }

  final List<String> _topGenres;
  @override
  @JsonKey()
  List<String> get topGenres {
    if (_topGenres is EqualUnmodifiableListView) return _topGenres;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_topGenres);
  }

  final List<String> _topLanguages;
  @override
  @JsonKey()
  List<String> get topLanguages {
    if (_topLanguages is EqualUnmodifiableListView) return _topLanguages;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_topLanguages);
  }

  /// Create a copy of TasteSummary
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  _$TasteSummaryCopyWith<_TasteSummary> get copyWith =>
      __$TasteSummaryCopyWithImpl<_TasteSummary>(this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$TasteSummaryToJson(this);
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _TasteSummary &&
            const DeepCollectionEquality().equals(
              other.topArtists,
              _topArtists,
            ) &&
            const DeepCollectionEquality().equals(
              other.topGenres,
              _topGenres,
            ) &&
            const DeepCollectionEquality().equals(
              other.topLanguages,
              _topLanguages,
            ));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode {
    return Object.hash(
      runtimeType,
      const DeepCollectionEquality().hash(_topArtists),
      const DeepCollectionEquality().hash(_topGenres),
      const DeepCollectionEquality().hash(_topLanguages),
    );
  }

  @override
  String toString() {
    return 'TasteSummary(topArtists: $topArtists, topGenres: $topGenres, topLanguages: $topLanguages)';
  }
}

/// @nodoc
abstract mixin class _$TasteSummaryCopyWith<$Res>
    implements $TasteSummaryCopyWith<$Res> {
  factory _$TasteSummaryCopyWith(
    _TasteSummary value,
    $Res Function(_TasteSummary) _then,
  ) = __$TasteSummaryCopyWithImpl;
  @override
  @useResult
  $Res call({
    List<String> topArtists,
    List<String> topGenres,
    List<String> topLanguages,
  });
}

/// @nodoc
class __$TasteSummaryCopyWithImpl<$Res>
    implements _$TasteSummaryCopyWith<$Res> {
  __$TasteSummaryCopyWithImpl(this._self, this._then);

  final _TasteSummary _self;
  final $Res Function(_TasteSummary) _then;

  /// Create a copy of TasteSummary
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $Res call({
    Object? topArtists = null,
    Object? topGenres = null,
    Object? topLanguages = null,
  }) {
    return _then(
      _TasteSummary(
        topArtists: null == topArtists
            ? _self._topArtists
            : topArtists // ignore: cast_nullable_to_non_nullable
                  as List<String>,
        topGenres: null == topGenres
            ? _self._topGenres
            : topGenres // ignore: cast_nullable_to_non_nullable
                  as List<String>,
        topLanguages: null == topLanguages
            ? _self._topLanguages
            : topLanguages // ignore: cast_nullable_to_non_nullable
                  as List<String>,
      ),
    );
  }
}

/// @nodoc
mixin _$PersonalHome {
  DateTime get generatedAt;
  @JsonKey(unknownEnumValue: Daypart.morning)
  Daypart get daypart;
  List<String> get languages;

  /// True while nothing has been learned yet.
  bool get coldStart;
  TasteSummary get taste;
  List<HomeSection> get sections;

  /// Create a copy of PersonalHome
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $PersonalHomeCopyWith<PersonalHome> get copyWith =>
      _$PersonalHomeCopyWithImpl<PersonalHome>(
        this as PersonalHome,
        _$identity,
      );

  /// Serializes this PersonalHome to a JSON map.
  Map<String, dynamic> toJson();

  @override
  bool operator ==(Object other) {
    final _this = this as PersonalHome;
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is PersonalHome &&
            (identical(other.generatedAt, _this.generatedAt) ||
                other.generatedAt == _this.generatedAt) &&
            (identical(other.daypart, _this.daypart) ||
                other.daypart == _this.daypart) &&
            const DeepCollectionEquality().equals(
              other.languages,
              _this.languages,
            ) &&
            (identical(other.coldStart, _this.coldStart) ||
                other.coldStart == _this.coldStart) &&
            (identical(other.taste, _this.taste) ||
                other.taste == _this.taste) &&
            const DeepCollectionEquality().equals(
              other.sections,
              _this.sections,
            ));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode {
    final _this = this as PersonalHome;
    return Object.hash(
      runtimeType,
      _this.generatedAt,
      _this.daypart,
      const DeepCollectionEquality().hash(_this.languages),
      _this.coldStart,
      _this.taste,
      const DeepCollectionEquality().hash(_this.sections),
    );
  }

  @override
  String toString() {
    final _this = this as PersonalHome;
    return 'PersonalHome(generatedAt: ${_this.generatedAt}, daypart: ${_this.daypart}, languages: ${_this.languages}, coldStart: ${_this.coldStart}, taste: ${_this.taste}, sections: ${_this.sections})';
  }
}

/// @nodoc
abstract mixin class $PersonalHomeCopyWith<$Res> {
  factory $PersonalHomeCopyWith(
    PersonalHome value,
    $Res Function(PersonalHome) _then,
  ) = _$PersonalHomeCopyWithImpl;
  @useResult
  $Res call({
    DateTime generatedAt,
    @JsonKey(unknownEnumValue: Daypart.morning) Daypart daypart,
    List<String> languages,
    bool coldStart,
    TasteSummary taste,
    List<HomeSection> sections,
  });

  $TasteSummaryCopyWith<$Res> get taste;
}

/// @nodoc
class _$PersonalHomeCopyWithImpl<$Res> implements $PersonalHomeCopyWith<$Res> {
  _$PersonalHomeCopyWithImpl(this._self, this._then);

  final PersonalHome _self;
  final $Res Function(PersonalHome) _then;

  /// Create a copy of PersonalHome
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? generatedAt = null,
    Object? daypart = null,
    Object? languages = null,
    Object? coldStart = null,
    Object? taste = null,
    Object? sections = null,
  }) {
    return _then(
      PersonalHome(
        generatedAt: null == generatedAt
            ? _self.generatedAt
            : generatedAt // ignore: cast_nullable_to_non_nullable
                  as DateTime,
        daypart: null == daypart
            ? _self.daypart
            : daypart // ignore: cast_nullable_to_non_nullable
                  as Daypart,
        languages: null == languages
            ? _self.languages
            : languages // ignore: cast_nullable_to_non_nullable
                  as List<String>,
        coldStart: null == coldStart
            ? _self.coldStart
            : coldStart // ignore: cast_nullable_to_non_nullable
                  as bool,
        taste: null == taste
            ? _self.taste
            : taste // ignore: cast_nullable_to_non_nullable
                  as TasteSummary,
        sections: null == sections
            ? _self.sections
            : sections // ignore: cast_nullable_to_non_nullable
                  as List<HomeSection>,
      ),
    );
  }

  /// Create a copy of PersonalHome
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $TasteSummaryCopyWith<$Res> get taste {
    return $TasteSummaryCopyWith<$Res>(_self.taste, (value) {
      return _then(_self.copyWith(taste: value));
    });
  }
}

/// Adds pattern-matching-related methods to [PersonalHome].
extension PersonalHomePatterns on PersonalHome {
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
    TResult Function(_PersonalHome value)? $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _PersonalHome() when $default != null:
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
    TResult Function(_PersonalHome value) $default,
  ) {
    final _that = this;
    switch (_that) {
      case _PersonalHome():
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
    TResult? Function(_PersonalHome value)? $default,
  ) {
    final _that = this;
    switch (_that) {
      case _PersonalHome() when $default != null:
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
      DateTime generatedAt,
      @JsonKey(unknownEnumValue: Daypart.morning) Daypart daypart,
      List<String> languages,
      bool coldStart,
      TasteSummary taste,
      List<HomeSection> sections,
    )?
    $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _PersonalHome() when $default != null:
        return $default(
          _that.generatedAt,
          _that.daypart,
          _that.languages,
          _that.coldStart,
          _that.taste,
          _that.sections,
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
      DateTime generatedAt,
      @JsonKey(unknownEnumValue: Daypart.morning) Daypart daypart,
      List<String> languages,
      bool coldStart,
      TasteSummary taste,
      List<HomeSection> sections,
    )
    $default,
  ) {
    final _that = this;
    switch (_that) {
      case _PersonalHome():
        return $default(
          _that.generatedAt,
          _that.daypart,
          _that.languages,
          _that.coldStart,
          _that.taste,
          _that.sections,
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
      DateTime generatedAt,
      @JsonKey(unknownEnumValue: Daypart.morning) Daypart daypart,
      List<String> languages,
      bool coldStart,
      TasteSummary taste,
      List<HomeSection> sections,
    )?
    $default,
  ) {
    final _that = this;
    switch (_that) {
      case _PersonalHome() when $default != null:
        return $default(
          _that.generatedAt,
          _that.daypart,
          _that.languages,
          _that.coldStart,
          _that.taste,
          _that.sections,
        );
      case _:
        return null;
    }
  }
}

/// @nodoc
@JsonSerializable()
class _PersonalHome implements PersonalHome {
  const _PersonalHome({
    required this.generatedAt,
    @JsonKey(unknownEnumValue: Daypart.morning) required this.daypart,
    List<String> languages = const <String>[],
    this.coldStart = false,
    this.taste = const TasteSummary(),
    List<HomeSection> sections = const <HomeSection>[],
  }) : _languages = languages,
       _sections = sections;
  factory _PersonalHome.fromJson(Map<String, dynamic> json) =>
      _$PersonalHomeFromJson(json);

  @override
  final DateTime generatedAt;
  @override
  @JsonKey(unknownEnumValue: Daypart.morning)
  final Daypart daypart;
  final List<String> _languages;
  @override
  @JsonKey()
  List<String> get languages {
    if (_languages is EqualUnmodifiableListView) return _languages;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_languages);
  }

  /// True while nothing has been learned yet.
  @override
  @JsonKey()
  final bool coldStart;
  @override
  @JsonKey()
  final TasteSummary taste;
  final List<HomeSection> _sections;
  @override
  @JsonKey()
  List<HomeSection> get sections {
    if (_sections is EqualUnmodifiableListView) return _sections;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_sections);
  }

  /// Create a copy of PersonalHome
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  _$PersonalHomeCopyWith<_PersonalHome> get copyWith =>
      __$PersonalHomeCopyWithImpl<_PersonalHome>(this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$PersonalHomeToJson(this);
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _PersonalHome &&
            (identical(other.generatedAt, generatedAt) ||
                other.generatedAt == generatedAt) &&
            (identical(other.daypart, daypart) || other.daypart == daypart) &&
            const DeepCollectionEquality().equals(
              other.languages,
              _languages,
            ) &&
            (identical(other.coldStart, coldStart) ||
                other.coldStart == coldStart) &&
            (identical(other.taste, taste) || other.taste == taste) &&
            const DeepCollectionEquality().equals(other.sections, _sections));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode {
    return Object.hash(
      runtimeType,
      generatedAt,
      daypart,
      const DeepCollectionEquality().hash(_languages),
      coldStart,
      taste,
      const DeepCollectionEquality().hash(_sections),
    );
  }

  @override
  String toString() {
    return 'PersonalHome(generatedAt: $generatedAt, daypart: $daypart, languages: $languages, coldStart: $coldStart, taste: $taste, sections: $sections)';
  }
}

/// @nodoc
abstract mixin class _$PersonalHomeCopyWith<$Res>
    implements $PersonalHomeCopyWith<$Res> {
  factory _$PersonalHomeCopyWith(
    _PersonalHome value,
    $Res Function(_PersonalHome) _then,
  ) = __$PersonalHomeCopyWithImpl;
  @override
  @useResult
  $Res call({
    DateTime generatedAt,
    @JsonKey(unknownEnumValue: Daypart.morning) Daypart daypart,
    List<String> languages,
    bool coldStart,
    TasteSummary taste,
    List<HomeSection> sections,
  });

  @override
  $TasteSummaryCopyWith<$Res> get taste;
}

/// @nodoc
class __$PersonalHomeCopyWithImpl<$Res>
    implements _$PersonalHomeCopyWith<$Res> {
  __$PersonalHomeCopyWithImpl(this._self, this._then);

  final _PersonalHome _self;
  final $Res Function(_PersonalHome) _then;

  /// Create a copy of PersonalHome
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $Res call({
    Object? generatedAt = null,
    Object? daypart = null,
    Object? languages = null,
    Object? coldStart = null,
    Object? taste = null,
    Object? sections = null,
  }) {
    return _then(
      _PersonalHome(
        generatedAt: null == generatedAt
            ? _self.generatedAt
            : generatedAt // ignore: cast_nullable_to_non_nullable
                  as DateTime,
        daypart: null == daypart
            ? _self.daypart
            : daypart // ignore: cast_nullable_to_non_nullable
                  as Daypart,
        languages: null == languages
            ? _self._languages
            : languages // ignore: cast_nullable_to_non_nullable
                  as List<String>,
        coldStart: null == coldStart
            ? _self.coldStart
            : coldStart // ignore: cast_nullable_to_non_nullable
                  as bool,
        taste: null == taste
            ? _self.taste
            : taste // ignore: cast_nullable_to_non_nullable
                  as TasteSummary,
        sections: null == sections
            ? _self._sections
            : sections // ignore: cast_nullable_to_non_nullable
                  as List<HomeSection>,
      ),
    );
  }

  /// Create a copy of PersonalHome
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $TasteSummaryCopyWith<$Res> get taste {
    return $TasteSummaryCopyWith<$Res>(_self.taste, (value) {
      return _then(_self.copyWith(taste: value));
    });
  }
}

/// @nodoc
mixin _$TasteEntry {
  String get key;
  String get label;
  double get score;

  /// Create a copy of TasteEntry
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $TasteEntryCopyWith<TasteEntry> get copyWith =>
      _$TasteEntryCopyWithImpl<TasteEntry>(this as TasteEntry, _$identity);

  /// Serializes this TasteEntry to a JSON map.
  Map<String, dynamic> toJson();

  @override
  bool operator ==(Object other) {
    final _this = this as TasteEntry;
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is TasteEntry &&
            (identical(other.key, _this.key) || other.key == _this.key) &&
            (identical(other.label, _this.label) ||
                other.label == _this.label) &&
            (identical(other.score, _this.score) ||
                other.score == _this.score));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode {
    final _this = this as TasteEntry;
    return Object.hash(runtimeType, _this.key, _this.label, _this.score);
  }

  @override
  String toString() {
    final _this = this as TasteEntry;
    return 'TasteEntry(key: ${_this.key}, label: ${_this.label}, score: ${_this.score})';
  }
}

/// @nodoc
abstract mixin class $TasteEntryCopyWith<$Res> {
  factory $TasteEntryCopyWith(
    TasteEntry value,
    $Res Function(TasteEntry) _then,
  ) = _$TasteEntryCopyWithImpl;
  @useResult
  $Res call({String key, String label, double score});
}

/// @nodoc
class _$TasteEntryCopyWithImpl<$Res> implements $TasteEntryCopyWith<$Res> {
  _$TasteEntryCopyWithImpl(this._self, this._then);

  final TasteEntry _self;
  final $Res Function(TasteEntry) _then;

  /// Create a copy of TasteEntry
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({Object? key = null, Object? label = null, Object? score = null}) {
    return _then(
      TasteEntry(
        key: null == key
            ? _self.key
            : key // ignore: cast_nullable_to_non_nullable
                  as String,
        label: null == label
            ? _self.label
            : label // ignore: cast_nullable_to_non_nullable
                  as String,
        score: null == score
            ? _self.score
            : score // ignore: cast_nullable_to_non_nullable
                  as double,
      ),
    );
  }
}

/// Adds pattern-matching-related methods to [TasteEntry].
extension TasteEntryPatterns on TasteEntry {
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
    TResult Function(_TasteEntry value)? $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _TasteEntry() when $default != null:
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
    TResult Function(_TasteEntry value) $default,
  ) {
    final _that = this;
    switch (_that) {
      case _TasteEntry():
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
    TResult? Function(_TasteEntry value)? $default,
  ) {
    final _that = this;
    switch (_that) {
      case _TasteEntry() when $default != null:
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
    TResult Function(String key, String label, double score)? $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _TasteEntry() when $default != null:
        return $default(_that.key, _that.label, _that.score);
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
    TResult Function(String key, String label, double score) $default,
  ) {
    final _that = this;
    switch (_that) {
      case _TasteEntry():
        return $default(_that.key, _that.label, _that.score);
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
    TResult? Function(String key, String label, double score)? $default,
  ) {
    final _that = this;
    switch (_that) {
      case _TasteEntry() when $default != null:
        return $default(_that.key, _that.label, _that.score);
      case _:
        return null;
    }
  }
}

/// @nodoc
@JsonSerializable()
class _TasteEntry implements TasteEntry {
  const _TasteEntry({
    required this.key,
    required this.label,
    required this.score,
  });
  factory _TasteEntry.fromJson(Map<String, dynamic> json) =>
      _$TasteEntryFromJson(json);

  @override
  final String key;
  @override
  final String label;
  @override
  final double score;

  /// Create a copy of TasteEntry
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  _$TasteEntryCopyWith<_TasteEntry> get copyWith =>
      __$TasteEntryCopyWithImpl<_TasteEntry>(this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$TasteEntryToJson(this);
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _TasteEntry &&
            (identical(other.key, key) || other.key == key) &&
            (identical(other.label, label) || other.label == label) &&
            (identical(other.score, score) || other.score == score));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode {
    return Object.hash(runtimeType, key, label, score);
  }

  @override
  String toString() {
    return 'TasteEntry(key: $key, label: $label, score: $score)';
  }
}

/// @nodoc
abstract mixin class _$TasteEntryCopyWith<$Res>
    implements $TasteEntryCopyWith<$Res> {
  factory _$TasteEntryCopyWith(
    _TasteEntry value,
    $Res Function(_TasteEntry) _then,
  ) = __$TasteEntryCopyWithImpl;
  @override
  @useResult
  $Res call({String key, String label, double score});
}

/// @nodoc
class __$TasteEntryCopyWithImpl<$Res> implements _$TasteEntryCopyWith<$Res> {
  __$TasteEntryCopyWithImpl(this._self, this._then);

  final _TasteEntry _self;
  final $Res Function(_TasteEntry) _then;

  /// Create a copy of TasteEntry
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $Res call({Object? key = null, Object? label = null, Object? score = null}) {
    return _then(
      _TasteEntry(
        key: null == key
            ? _self.key
            : key // ignore: cast_nullable_to_non_nullable
                  as String,
        label: null == label
            ? _self.label
            : label // ignore: cast_nullable_to_non_nullable
                  as String,
        score: null == score
            ? _self.score
            : score // ignore: cast_nullable_to_non_nullable
                  as double,
      ),
    );
  }
}

/// @nodoc
mixin _$TasteProfile {
  List<TasteEntry> get artists;
  List<TasteEntry> get genres;
  List<TasteEntry> get languages;

  /// Create a copy of TasteProfile
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $TasteProfileCopyWith<TasteProfile> get copyWith =>
      _$TasteProfileCopyWithImpl<TasteProfile>(
        this as TasteProfile,
        _$identity,
      );

  /// Serializes this TasteProfile to a JSON map.
  Map<String, dynamic> toJson();

  @override
  bool operator ==(Object other) {
    final _this = this as TasteProfile;
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is TasteProfile &&
            const DeepCollectionEquality().equals(
              other.artists,
              _this.artists,
            ) &&
            const DeepCollectionEquality().equals(other.genres, _this.genres) &&
            const DeepCollectionEquality().equals(
              other.languages,
              _this.languages,
            ));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode {
    final _this = this as TasteProfile;
    return Object.hash(
      runtimeType,
      const DeepCollectionEquality().hash(_this.artists),
      const DeepCollectionEquality().hash(_this.genres),
      const DeepCollectionEquality().hash(_this.languages),
    );
  }

  @override
  String toString() {
    final _this = this as TasteProfile;
    return 'TasteProfile(artists: ${_this.artists}, genres: ${_this.genres}, languages: ${_this.languages})';
  }
}

/// @nodoc
abstract mixin class $TasteProfileCopyWith<$Res> {
  factory $TasteProfileCopyWith(
    TasteProfile value,
    $Res Function(TasteProfile) _then,
  ) = _$TasteProfileCopyWithImpl;
  @useResult
  $Res call({
    List<TasteEntry> artists,
    List<TasteEntry> genres,
    List<TasteEntry> languages,
  });
}

/// @nodoc
class _$TasteProfileCopyWithImpl<$Res> implements $TasteProfileCopyWith<$Res> {
  _$TasteProfileCopyWithImpl(this._self, this._then);

  final TasteProfile _self;
  final $Res Function(TasteProfile) _then;

  /// Create a copy of TasteProfile
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? artists = null,
    Object? genres = null,
    Object? languages = null,
  }) {
    return _then(
      TasteProfile(
        artists: null == artists
            ? _self.artists
            : artists // ignore: cast_nullable_to_non_nullable
                  as List<TasteEntry>,
        genres: null == genres
            ? _self.genres
            : genres // ignore: cast_nullable_to_non_nullable
                  as List<TasteEntry>,
        languages: null == languages
            ? _self.languages
            : languages // ignore: cast_nullable_to_non_nullable
                  as List<TasteEntry>,
      ),
    );
  }
}

/// Adds pattern-matching-related methods to [TasteProfile].
extension TasteProfilePatterns on TasteProfile {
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
    TResult Function(_TasteProfile value)? $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _TasteProfile() when $default != null:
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
    TResult Function(_TasteProfile value) $default,
  ) {
    final _that = this;
    switch (_that) {
      case _TasteProfile():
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
    TResult? Function(_TasteProfile value)? $default,
  ) {
    final _that = this;
    switch (_that) {
      case _TasteProfile() when $default != null:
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
      List<TasteEntry> artists,
      List<TasteEntry> genres,
      List<TasteEntry> languages,
    )?
    $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _TasteProfile() when $default != null:
        return $default(_that.artists, _that.genres, _that.languages);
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
      List<TasteEntry> artists,
      List<TasteEntry> genres,
      List<TasteEntry> languages,
    )
    $default,
  ) {
    final _that = this;
    switch (_that) {
      case _TasteProfile():
        return $default(_that.artists, _that.genres, _that.languages);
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
      List<TasteEntry> artists,
      List<TasteEntry> genres,
      List<TasteEntry> languages,
    )?
    $default,
  ) {
    final _that = this;
    switch (_that) {
      case _TasteProfile() when $default != null:
        return $default(_that.artists, _that.genres, _that.languages);
      case _:
        return null;
    }
  }
}

/// @nodoc
@JsonSerializable()
class _TasteProfile implements TasteProfile {
  const _TasteProfile({
    List<TasteEntry> artists = const <TasteEntry>[],
    List<TasteEntry> genres = const <TasteEntry>[],
    List<TasteEntry> languages = const <TasteEntry>[],
  }) : _artists = artists,
       _genres = genres,
       _languages = languages;
  factory _TasteProfile.fromJson(Map<String, dynamic> json) =>
      _$TasteProfileFromJson(json);

  final List<TasteEntry> _artists;
  @override
  @JsonKey()
  List<TasteEntry> get artists {
    if (_artists is EqualUnmodifiableListView) return _artists;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_artists);
  }

  final List<TasteEntry> _genres;
  @override
  @JsonKey()
  List<TasteEntry> get genres {
    if (_genres is EqualUnmodifiableListView) return _genres;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_genres);
  }

  final List<TasteEntry> _languages;
  @override
  @JsonKey()
  List<TasteEntry> get languages {
    if (_languages is EqualUnmodifiableListView) return _languages;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_languages);
  }

  /// Create a copy of TasteProfile
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  _$TasteProfileCopyWith<_TasteProfile> get copyWith =>
      __$TasteProfileCopyWithImpl<_TasteProfile>(this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$TasteProfileToJson(this);
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _TasteProfile &&
            const DeepCollectionEquality().equals(other.artists, _artists) &&
            const DeepCollectionEquality().equals(other.genres, _genres) &&
            const DeepCollectionEquality().equals(other.languages, _languages));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode {
    return Object.hash(
      runtimeType,
      const DeepCollectionEquality().hash(_artists),
      const DeepCollectionEquality().hash(_genres),
      const DeepCollectionEquality().hash(_languages),
    );
  }

  @override
  String toString() {
    return 'TasteProfile(artists: $artists, genres: $genres, languages: $languages)';
  }
}

/// @nodoc
abstract mixin class _$TasteProfileCopyWith<$Res>
    implements $TasteProfileCopyWith<$Res> {
  factory _$TasteProfileCopyWith(
    _TasteProfile value,
    $Res Function(_TasteProfile) _then,
  ) = __$TasteProfileCopyWithImpl;
  @override
  @useResult
  $Res call({
    List<TasteEntry> artists,
    List<TasteEntry> genres,
    List<TasteEntry> languages,
  });
}

/// @nodoc
class __$TasteProfileCopyWithImpl<$Res>
    implements _$TasteProfileCopyWith<$Res> {
  __$TasteProfileCopyWithImpl(this._self, this._then);

  final _TasteProfile _self;
  final $Res Function(_TasteProfile) _then;

  /// Create a copy of TasteProfile
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $Res call({
    Object? artists = null,
    Object? genres = null,
    Object? languages = null,
  }) {
    return _then(
      _TasteProfile(
        artists: null == artists
            ? _self._artists
            : artists // ignore: cast_nullable_to_non_nullable
                  as List<TasteEntry>,
        genres: null == genres
            ? _self._genres
            : genres // ignore: cast_nullable_to_non_nullable
                  as List<TasteEntry>,
        languages: null == languages
            ? _self._languages
            : languages // ignore: cast_nullable_to_non_nullable
                  as List<TasteEntry>,
      ),
    );
  }
}
