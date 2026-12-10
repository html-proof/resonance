// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'requests.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$GoogleSignInRequest {
  String get idToken;
  String get platform;
  String? get deviceName;

  /// Create a copy of GoogleSignInRequest
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $GoogleSignInRequestCopyWith<GoogleSignInRequest> get copyWith =>
      _$GoogleSignInRequestCopyWithImpl<GoogleSignInRequest>(
        this as GoogleSignInRequest,
        _$identity,
      );

  /// Serializes this GoogleSignInRequest to a JSON map.
  Map<String, dynamic> toJson();

  @override
  bool operator ==(Object other) {
    final _this = this as GoogleSignInRequest;
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is GoogleSignInRequest &&
            (identical(other.idToken, _this.idToken) ||
                other.idToken == _this.idToken) &&
            (identical(other.platform, _this.platform) ||
                other.platform == _this.platform) &&
            (identical(other.deviceName, _this.deviceName) ||
                other.deviceName == _this.deviceName));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode {
    final _this = this as GoogleSignInRequest;
    return Object.hash(
      runtimeType,
      _this.idToken,
      _this.platform,
      _this.deviceName,
    );
  }

  @override
  String toString() {
    final _this = this as GoogleSignInRequest;
    return 'GoogleSignInRequest(idToken: ${_this.idToken}, platform: ${_this.platform}, deviceName: ${_this.deviceName})';
  }
}

/// @nodoc
abstract mixin class $GoogleSignInRequestCopyWith<$Res> {
  factory $GoogleSignInRequestCopyWith(
    GoogleSignInRequest value,
    $Res Function(GoogleSignInRequest) _then,
  ) = _$GoogleSignInRequestCopyWithImpl;
  @useResult
  $Res call({String idToken, String platform, String? deviceName});
}

/// @nodoc
class _$GoogleSignInRequestCopyWithImpl<$Res>
    implements $GoogleSignInRequestCopyWith<$Res> {
  _$GoogleSignInRequestCopyWithImpl(this._self, this._then);

  final GoogleSignInRequest _self;
  final $Res Function(GoogleSignInRequest) _then;

  /// Create a copy of GoogleSignInRequest
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? idToken = null,
    Object? platform = null,
    Object? deviceName = freezed,
  }) {
    return _then(
      GoogleSignInRequest(
        idToken: null == idToken
            ? _self.idToken
            : idToken // ignore: cast_nullable_to_non_nullable
                  as String,
        platform: null == platform
            ? _self.platform
            : platform // ignore: cast_nullable_to_non_nullable
                  as String,
        deviceName: freezed == deviceName
            ? _self.deviceName
            : deviceName // ignore: cast_nullable_to_non_nullable
                  as String?,
      ),
    );
  }
}

/// Adds pattern-matching-related methods to [GoogleSignInRequest].
extension GoogleSignInRequestPatterns on GoogleSignInRequest {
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
    TResult Function(_GoogleSignInRequest value)? $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _GoogleSignInRequest() when $default != null:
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
    TResult Function(_GoogleSignInRequest value) $default,
  ) {
    final _that = this;
    switch (_that) {
      case _GoogleSignInRequest():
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
    TResult? Function(_GoogleSignInRequest value)? $default,
  ) {
    final _that = this;
    switch (_that) {
      case _GoogleSignInRequest() when $default != null:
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
    TResult Function(String idToken, String platform, String? deviceName)?
    $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _GoogleSignInRequest() when $default != null:
        return $default(_that.idToken, _that.platform, _that.deviceName);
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
    TResult Function(String idToken, String platform, String? deviceName)
    $default,
  ) {
    final _that = this;
    switch (_that) {
      case _GoogleSignInRequest():
        return $default(_that.idToken, _that.platform, _that.deviceName);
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
    TResult? Function(String idToken, String platform, String? deviceName)?
    $default,
  ) {
    final _that = this;
    switch (_that) {
      case _GoogleSignInRequest() when $default != null:
        return $default(_that.idToken, _that.platform, _that.deviceName);
      case _:
        return null;
    }
  }
}

/// @nodoc
@JsonSerializable(createFactory: false)
class _GoogleSignInRequest implements GoogleSignInRequest {
  const _GoogleSignInRequest({
    required this.idToken,
    required this.platform,
    this.deviceName,
  });

  @override
  final String idToken;
  @override
  final String platform;
  @override
  final String? deviceName;

  /// Create a copy of GoogleSignInRequest
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  _$GoogleSignInRequestCopyWith<_GoogleSignInRequest> get copyWith =>
      __$GoogleSignInRequestCopyWithImpl<_GoogleSignInRequest>(
        this,
        _$identity,
      );

  @override
  Map<String, dynamic> toJson() {
    return _$GoogleSignInRequestToJson(this);
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _GoogleSignInRequest &&
            (identical(other.idToken, idToken) || other.idToken == idToken) &&
            (identical(other.platform, platform) ||
                other.platform == platform) &&
            (identical(other.deviceName, deviceName) ||
                other.deviceName == deviceName));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode {
    return Object.hash(runtimeType, idToken, platform, deviceName);
  }

  @override
  String toString() {
    return 'GoogleSignInRequest(idToken: $idToken, platform: $platform, deviceName: $deviceName)';
  }
}

/// @nodoc
abstract mixin class _$GoogleSignInRequestCopyWith<$Res>
    implements $GoogleSignInRequestCopyWith<$Res> {
  factory _$GoogleSignInRequestCopyWith(
    _GoogleSignInRequest value,
    $Res Function(_GoogleSignInRequest) _then,
  ) = __$GoogleSignInRequestCopyWithImpl;
  @override
  @useResult
  $Res call({String idToken, String platform, String? deviceName});
}

/// @nodoc
class __$GoogleSignInRequestCopyWithImpl<$Res>
    implements _$GoogleSignInRequestCopyWith<$Res> {
  __$GoogleSignInRequestCopyWithImpl(this._self, this._then);

  final _GoogleSignInRequest _self;
  final $Res Function(_GoogleSignInRequest) _then;

  /// Create a copy of GoogleSignInRequest
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $Res call({
    Object? idToken = null,
    Object? platform = null,
    Object? deviceName = freezed,
  }) {
    return _then(
      _GoogleSignInRequest(
        idToken: null == idToken
            ? _self.idToken
            : idToken // ignore: cast_nullable_to_non_nullable
                  as String,
        platform: null == platform
            ? _self.platform
            : platform // ignore: cast_nullable_to_non_nullable
                  as String,
        deviceName: freezed == deviceName
            ? _self.deviceName
            : deviceName // ignore: cast_nullable_to_non_nullable
                  as String?,
      ),
    );
  }
}

/// @nodoc
mixin _$UpdatePreferencesRequest {
  List<String>? get languages;
  List<String>? get genres;
  List<String> get artistSeokeys;
  bool get completeOnboarding;

  /// Create a copy of UpdatePreferencesRequest
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $UpdatePreferencesRequestCopyWith<UpdatePreferencesRequest> get copyWith =>
      _$UpdatePreferencesRequestCopyWithImpl<UpdatePreferencesRequest>(
        this as UpdatePreferencesRequest,
        _$identity,
      );

  /// Serializes this UpdatePreferencesRequest to a JSON map.
  Map<String, dynamic> toJson();

  @override
  bool operator ==(Object other) {
    final _this = this as UpdatePreferencesRequest;
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is UpdatePreferencesRequest &&
            const DeepCollectionEquality().equals(
              other.languages,
              _this.languages,
            ) &&
            const DeepCollectionEquality().equals(other.genres, _this.genres) &&
            const DeepCollectionEquality().equals(
              other.artistSeokeys,
              _this.artistSeokeys,
            ) &&
            (identical(other.completeOnboarding, _this.completeOnboarding) ||
                other.completeOnboarding == _this.completeOnboarding));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode {
    final _this = this as UpdatePreferencesRequest;
    return Object.hash(
      runtimeType,
      const DeepCollectionEquality().hash(_this.languages),
      const DeepCollectionEquality().hash(_this.genres),
      const DeepCollectionEquality().hash(_this.artistSeokeys),
      _this.completeOnboarding,
    );
  }

  @override
  String toString() {
    final _this = this as UpdatePreferencesRequest;
    return 'UpdatePreferencesRequest(languages: ${_this.languages}, genres: ${_this.genres}, artistSeokeys: ${_this.artistSeokeys}, completeOnboarding: ${_this.completeOnboarding})';
  }
}

/// @nodoc
abstract mixin class $UpdatePreferencesRequestCopyWith<$Res> {
  factory $UpdatePreferencesRequestCopyWith(
    UpdatePreferencesRequest value,
    $Res Function(UpdatePreferencesRequest) _then,
  ) = _$UpdatePreferencesRequestCopyWithImpl;
  @useResult
  $Res call({
    List<String>? languages,
    List<String>? genres,
    List<String> artistSeokeys,
    bool completeOnboarding,
  });
}

/// @nodoc
class _$UpdatePreferencesRequestCopyWithImpl<$Res>
    implements $UpdatePreferencesRequestCopyWith<$Res> {
  _$UpdatePreferencesRequestCopyWithImpl(this._self, this._then);

  final UpdatePreferencesRequest _self;
  final $Res Function(UpdatePreferencesRequest) _then;

  /// Create a copy of UpdatePreferencesRequest
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? languages = freezed,
    Object? genres = freezed,
    Object? artistSeokeys = null,
    Object? completeOnboarding = null,
  }) {
    return _then(
      UpdatePreferencesRequest(
        languages: freezed == languages
            ? _self.languages
            : languages // ignore: cast_nullable_to_non_nullable
                  as List<String>?,
        genres: freezed == genres
            ? _self.genres
            : genres // ignore: cast_nullable_to_non_nullable
                  as List<String>?,
        artistSeokeys: null == artistSeokeys
            ? _self.artistSeokeys
            : artistSeokeys // ignore: cast_nullable_to_non_nullable
                  as List<String>,
        completeOnboarding: null == completeOnboarding
            ? _self.completeOnboarding
            : completeOnboarding // ignore: cast_nullable_to_non_nullable
                  as bool,
      ),
    );
  }
}

/// Adds pattern-matching-related methods to [UpdatePreferencesRequest].
extension UpdatePreferencesRequestPatterns on UpdatePreferencesRequest {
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
    TResult Function(_UpdatePreferencesRequest value)? $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _UpdatePreferencesRequest() when $default != null:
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
    TResult Function(_UpdatePreferencesRequest value) $default,
  ) {
    final _that = this;
    switch (_that) {
      case _UpdatePreferencesRequest():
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
    TResult? Function(_UpdatePreferencesRequest value)? $default,
  ) {
    final _that = this;
    switch (_that) {
      case _UpdatePreferencesRequest() when $default != null:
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
      List<String>? languages,
      List<String>? genres,
      List<String> artistSeokeys,
      bool completeOnboarding,
    )?
    $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _UpdatePreferencesRequest() when $default != null:
        return $default(
          _that.languages,
          _that.genres,
          _that.artistSeokeys,
          _that.completeOnboarding,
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
      List<String>? languages,
      List<String>? genres,
      List<String> artistSeokeys,
      bool completeOnboarding,
    )
    $default,
  ) {
    final _that = this;
    switch (_that) {
      case _UpdatePreferencesRequest():
        return $default(
          _that.languages,
          _that.genres,
          _that.artistSeokeys,
          _that.completeOnboarding,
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
      List<String>? languages,
      List<String>? genres,
      List<String> artistSeokeys,
      bool completeOnboarding,
    )?
    $default,
  ) {
    final _that = this;
    switch (_that) {
      case _UpdatePreferencesRequest() when $default != null:
        return $default(
          _that.languages,
          _that.genres,
          _that.artistSeokeys,
          _that.completeOnboarding,
        );
      case _:
        return null;
    }
  }
}

/// @nodoc
@JsonSerializable(createFactory: false)
class _UpdatePreferencesRequest implements UpdatePreferencesRequest {
  const _UpdatePreferencesRequest({
    List<String>? languages,
    List<String>? genres,
    List<String> artistSeokeys = const <String>[],
    this.completeOnboarding = false,
  }) : _languages = languages,
       _genres = genres,
       _artistSeokeys = artistSeokeys;

  final List<String>? _languages;
  @override
  List<String>? get languages {
    final value = _languages;
    if (value == null) return null;
    if (_languages is EqualUnmodifiableListView) return _languages;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(value);
  }

  final List<String>? _genres;
  @override
  List<String>? get genres {
    final value = _genres;
    if (value == null) return null;
    if (_genres is EqualUnmodifiableListView) return _genres;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(value);
  }

  final List<String> _artistSeokeys;
  @override
  @JsonKey()
  List<String> get artistSeokeys {
    if (_artistSeokeys is EqualUnmodifiableListView) return _artistSeokeys;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_artistSeokeys);
  }

  @override
  @JsonKey()
  final bool completeOnboarding;

  /// Create a copy of UpdatePreferencesRequest
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  _$UpdatePreferencesRequestCopyWith<_UpdatePreferencesRequest> get copyWith =>
      __$UpdatePreferencesRequestCopyWithImpl<_UpdatePreferencesRequest>(
        this,
        _$identity,
      );

  @override
  Map<String, dynamic> toJson() {
    return _$UpdatePreferencesRequestToJson(this);
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _UpdatePreferencesRequest &&
            const DeepCollectionEquality().equals(
              other.languages,
              _languages,
            ) &&
            const DeepCollectionEquality().equals(other.genres, _genres) &&
            const DeepCollectionEquality().equals(
              other.artistSeokeys,
              _artistSeokeys,
            ) &&
            (identical(other.completeOnboarding, completeOnboarding) ||
                other.completeOnboarding == completeOnboarding));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode {
    return Object.hash(
      runtimeType,
      const DeepCollectionEquality().hash(_languages),
      const DeepCollectionEquality().hash(_genres),
      const DeepCollectionEquality().hash(_artistSeokeys),
      completeOnboarding,
    );
  }

  @override
  String toString() {
    return 'UpdatePreferencesRequest(languages: $languages, genres: $genres, artistSeokeys: $artistSeokeys, completeOnboarding: $completeOnboarding)';
  }
}

/// @nodoc
abstract mixin class _$UpdatePreferencesRequestCopyWith<$Res>
    implements $UpdatePreferencesRequestCopyWith<$Res> {
  factory _$UpdatePreferencesRequestCopyWith(
    _UpdatePreferencesRequest value,
    $Res Function(_UpdatePreferencesRequest) _then,
  ) = __$UpdatePreferencesRequestCopyWithImpl;
  @override
  @useResult
  $Res call({
    List<String>? languages,
    List<String>? genres,
    List<String> artistSeokeys,
    bool completeOnboarding,
  });
}

/// @nodoc
class __$UpdatePreferencesRequestCopyWithImpl<$Res>
    implements _$UpdatePreferencesRequestCopyWith<$Res> {
  __$UpdatePreferencesRequestCopyWithImpl(this._self, this._then);

  final _UpdatePreferencesRequest _self;
  final $Res Function(_UpdatePreferencesRequest) _then;

  /// Create a copy of UpdatePreferencesRequest
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $Res call({
    Object? languages = freezed,
    Object? genres = freezed,
    Object? artistSeokeys = null,
    Object? completeOnboarding = null,
  }) {
    return _then(
      _UpdatePreferencesRequest(
        languages: freezed == languages
            ? _self._languages
            : languages // ignore: cast_nullable_to_non_nullable
                  as List<String>?,
        genres: freezed == genres
            ? _self._genres
            : genres // ignore: cast_nullable_to_non_nullable
                  as List<String>?,
        artistSeokeys: null == artistSeokeys
            ? _self._artistSeokeys
            : artistSeokeys // ignore: cast_nullable_to_non_nullable
                  as List<String>,
        completeOnboarding: null == completeOnboarding
            ? _self.completeOnboarding
            : completeOnboarding // ignore: cast_nullable_to_non_nullable
                  as bool,
      ),
    );
  }
}

/// @nodoc
mixin _$UpdateProfileRequest {
  String? get username;
  String? get displayName;
  String? get bio;
  String? get avatarUrl;
  String? get country;

  /// Create a copy of UpdateProfileRequest
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $UpdateProfileRequestCopyWith<UpdateProfileRequest> get copyWith =>
      _$UpdateProfileRequestCopyWithImpl<UpdateProfileRequest>(
        this as UpdateProfileRequest,
        _$identity,
      );

  /// Serializes this UpdateProfileRequest to a JSON map.
  Map<String, dynamic> toJson();

  @override
  bool operator ==(Object other) {
    final _this = this as UpdateProfileRequest;
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is UpdateProfileRequest &&
            (identical(other.username, _this.username) ||
                other.username == _this.username) &&
            (identical(other.displayName, _this.displayName) ||
                other.displayName == _this.displayName) &&
            (identical(other.bio, _this.bio) || other.bio == _this.bio) &&
            (identical(other.avatarUrl, _this.avatarUrl) ||
                other.avatarUrl == _this.avatarUrl) &&
            (identical(other.country, _this.country) ||
                other.country == _this.country));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode {
    final _this = this as UpdateProfileRequest;
    return Object.hash(
      runtimeType,
      _this.username,
      _this.displayName,
      _this.bio,
      _this.avatarUrl,
      _this.country,
    );
  }

  @override
  String toString() {
    final _this = this as UpdateProfileRequest;
    return 'UpdateProfileRequest(username: ${_this.username}, displayName: ${_this.displayName}, bio: ${_this.bio}, avatarUrl: ${_this.avatarUrl}, country: ${_this.country})';
  }
}

/// @nodoc
abstract mixin class $UpdateProfileRequestCopyWith<$Res> {
  factory $UpdateProfileRequestCopyWith(
    UpdateProfileRequest value,
    $Res Function(UpdateProfileRequest) _then,
  ) = _$UpdateProfileRequestCopyWithImpl;
  @useResult
  $Res call({
    String? username,
    String? displayName,
    String? bio,
    String? avatarUrl,
    String? country,
  });
}

/// @nodoc
class _$UpdateProfileRequestCopyWithImpl<$Res>
    implements $UpdateProfileRequestCopyWith<$Res> {
  _$UpdateProfileRequestCopyWithImpl(this._self, this._then);

  final UpdateProfileRequest _self;
  final $Res Function(UpdateProfileRequest) _then;

  /// Create a copy of UpdateProfileRequest
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? username = freezed,
    Object? displayName = freezed,
    Object? bio = freezed,
    Object? avatarUrl = freezed,
    Object? country = freezed,
  }) {
    return _then(
      UpdateProfileRequest(
        username: freezed == username
            ? _self.username
            : username // ignore: cast_nullable_to_non_nullable
                  as String?,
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
      ),
    );
  }
}

/// Adds pattern-matching-related methods to [UpdateProfileRequest].
extension UpdateProfileRequestPatterns on UpdateProfileRequest {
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
    TResult Function(_UpdateProfileRequest value)? $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _UpdateProfileRequest() when $default != null:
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
    TResult Function(_UpdateProfileRequest value) $default,
  ) {
    final _that = this;
    switch (_that) {
      case _UpdateProfileRequest():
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
    TResult? Function(_UpdateProfileRequest value)? $default,
  ) {
    final _that = this;
    switch (_that) {
      case _UpdateProfileRequest() when $default != null:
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
      String? username,
      String? displayName,
      String? bio,
      String? avatarUrl,
      String? country,
    )?
    $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _UpdateProfileRequest() when $default != null:
        return $default(
          _that.username,
          _that.displayName,
          _that.bio,
          _that.avatarUrl,
          _that.country,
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
      String? username,
      String? displayName,
      String? bio,
      String? avatarUrl,
      String? country,
    )
    $default,
  ) {
    final _that = this;
    switch (_that) {
      case _UpdateProfileRequest():
        return $default(
          _that.username,
          _that.displayName,
          _that.bio,
          _that.avatarUrl,
          _that.country,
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
      String? username,
      String? displayName,
      String? bio,
      String? avatarUrl,
      String? country,
    )?
    $default,
  ) {
    final _that = this;
    switch (_that) {
      case _UpdateProfileRequest() when $default != null:
        return $default(
          _that.username,
          _that.displayName,
          _that.bio,
          _that.avatarUrl,
          _that.country,
        );
      case _:
        return null;
    }
  }
}

/// @nodoc
@JsonSerializable(createFactory: false)
class _UpdateProfileRequest implements UpdateProfileRequest {
  const _UpdateProfileRequest({
    this.username,
    this.displayName,
    this.bio,
    this.avatarUrl,
    this.country,
  });

  @override
  final String? username;
  @override
  final String? displayName;
  @override
  final String? bio;
  @override
  final String? avatarUrl;
  @override
  final String? country;

  /// Create a copy of UpdateProfileRequest
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  _$UpdateProfileRequestCopyWith<_UpdateProfileRequest> get copyWith =>
      __$UpdateProfileRequestCopyWithImpl<_UpdateProfileRequest>(
        this,
        _$identity,
      );

  @override
  Map<String, dynamic> toJson() {
    return _$UpdateProfileRequestToJson(this);
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _UpdateProfileRequest &&
            (identical(other.username, username) ||
                other.username == username) &&
            (identical(other.displayName, displayName) ||
                other.displayName == displayName) &&
            (identical(other.bio, bio) || other.bio == bio) &&
            (identical(other.avatarUrl, avatarUrl) ||
                other.avatarUrl == avatarUrl) &&
            (identical(other.country, country) || other.country == country));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode {
    return Object.hash(
      runtimeType,
      username,
      displayName,
      bio,
      avatarUrl,
      country,
    );
  }

  @override
  String toString() {
    return 'UpdateProfileRequest(username: $username, displayName: $displayName, bio: $bio, avatarUrl: $avatarUrl, country: $country)';
  }
}

/// @nodoc
abstract mixin class _$UpdateProfileRequestCopyWith<$Res>
    implements $UpdateProfileRequestCopyWith<$Res> {
  factory _$UpdateProfileRequestCopyWith(
    _UpdateProfileRequest value,
    $Res Function(_UpdateProfileRequest) _then,
  ) = __$UpdateProfileRequestCopyWithImpl;
  @override
  @useResult
  $Res call({
    String? username,
    String? displayName,
    String? bio,
    String? avatarUrl,
    String? country,
  });
}

/// @nodoc
class __$UpdateProfileRequestCopyWithImpl<$Res>
    implements _$UpdateProfileRequestCopyWith<$Res> {
  __$UpdateProfileRequestCopyWithImpl(this._self, this._then);

  final _UpdateProfileRequest _self;
  final $Res Function(_UpdateProfileRequest) _then;

  /// Create a copy of UpdateProfileRequest
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $Res call({
    Object? username = freezed,
    Object? displayName = freezed,
    Object? bio = freezed,
    Object? avatarUrl = freezed,
    Object? country = freezed,
  }) {
    return _then(
      _UpdateProfileRequest(
        username: freezed == username
            ? _self.username
            : username // ignore: cast_nullable_to_non_nullable
                  as String?,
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
      ),
    );
  }
}

/// @nodoc
mixin _$CreatePlaylistRequest {
  String get name;
  String? get description;
  String? get coverImage;
  bool get isPublic;

  /// Create a copy of CreatePlaylistRequest
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $CreatePlaylistRequestCopyWith<CreatePlaylistRequest> get copyWith =>
      _$CreatePlaylistRequestCopyWithImpl<CreatePlaylistRequest>(
        this as CreatePlaylistRequest,
        _$identity,
      );

  /// Serializes this CreatePlaylistRequest to a JSON map.
  Map<String, dynamic> toJson();

  @override
  bool operator ==(Object other) {
    final _this = this as CreatePlaylistRequest;
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is CreatePlaylistRequest &&
            (identical(other.name, _this.name) || other.name == _this.name) &&
            (identical(other.description, _this.description) ||
                other.description == _this.description) &&
            (identical(other.coverImage, _this.coverImage) ||
                other.coverImage == _this.coverImage) &&
            (identical(other.isPublic, _this.isPublic) ||
                other.isPublic == _this.isPublic));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode {
    final _this = this as CreatePlaylistRequest;
    return Object.hash(
      runtimeType,
      _this.name,
      _this.description,
      _this.coverImage,
      _this.isPublic,
    );
  }

  @override
  String toString() {
    final _this = this as CreatePlaylistRequest;
    return 'CreatePlaylistRequest(name: ${_this.name}, description: ${_this.description}, coverImage: ${_this.coverImage}, isPublic: ${_this.isPublic})';
  }
}

/// @nodoc
abstract mixin class $CreatePlaylistRequestCopyWith<$Res> {
  factory $CreatePlaylistRequestCopyWith(
    CreatePlaylistRequest value,
    $Res Function(CreatePlaylistRequest) _then,
  ) = _$CreatePlaylistRequestCopyWithImpl;
  @useResult
  $Res call({
    String name,
    String? description,
    String? coverImage,
    bool isPublic,
  });
}

/// @nodoc
class _$CreatePlaylistRequestCopyWithImpl<$Res>
    implements $CreatePlaylistRequestCopyWith<$Res> {
  _$CreatePlaylistRequestCopyWithImpl(this._self, this._then);

  final CreatePlaylistRequest _self;
  final $Res Function(CreatePlaylistRequest) _then;

  /// Create a copy of CreatePlaylistRequest
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? name = null,
    Object? description = freezed,
    Object? coverImage = freezed,
    Object? isPublic = null,
  }) {
    return _then(
      CreatePlaylistRequest(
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
      ),
    );
  }
}

/// Adds pattern-matching-related methods to [CreatePlaylistRequest].
extension CreatePlaylistRequestPatterns on CreatePlaylistRequest {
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
    TResult Function(_CreatePlaylistRequest value)? $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _CreatePlaylistRequest() when $default != null:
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
    TResult Function(_CreatePlaylistRequest value) $default,
  ) {
    final _that = this;
    switch (_that) {
      case _CreatePlaylistRequest():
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
    TResult? Function(_CreatePlaylistRequest value)? $default,
  ) {
    final _that = this;
    switch (_that) {
      case _CreatePlaylistRequest() when $default != null:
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
      String? description,
      String? coverImage,
      bool isPublic,
    )?
    $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _CreatePlaylistRequest() when $default != null:
        return $default(
          _that.name,
          _that.description,
          _that.coverImage,
          _that.isPublic,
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
      String name,
      String? description,
      String? coverImage,
      bool isPublic,
    )
    $default,
  ) {
    final _that = this;
    switch (_that) {
      case _CreatePlaylistRequest():
        return $default(
          _that.name,
          _that.description,
          _that.coverImage,
          _that.isPublic,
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
      String name,
      String? description,
      String? coverImage,
      bool isPublic,
    )?
    $default,
  ) {
    final _that = this;
    switch (_that) {
      case _CreatePlaylistRequest() when $default != null:
        return $default(
          _that.name,
          _that.description,
          _that.coverImage,
          _that.isPublic,
        );
      case _:
        return null;
    }
  }
}

/// @nodoc
@JsonSerializable(createFactory: false)
class _CreatePlaylistRequest implements CreatePlaylistRequest {
  const _CreatePlaylistRequest({
    required this.name,
    this.description,
    this.coverImage,
    this.isPublic = false,
  });

  @override
  final String name;
  @override
  final String? description;
  @override
  final String? coverImage;
  @override
  @JsonKey()
  final bool isPublic;

  /// Create a copy of CreatePlaylistRequest
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  _$CreatePlaylistRequestCopyWith<_CreatePlaylistRequest> get copyWith =>
      __$CreatePlaylistRequestCopyWithImpl<_CreatePlaylistRequest>(
        this,
        _$identity,
      );

  @override
  Map<String, dynamic> toJson() {
    return _$CreatePlaylistRequestToJson(this);
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _CreatePlaylistRequest &&
            (identical(other.name, name) || other.name == name) &&
            (identical(other.description, description) ||
                other.description == description) &&
            (identical(other.coverImage, coverImage) ||
                other.coverImage == coverImage) &&
            (identical(other.isPublic, isPublic) ||
                other.isPublic == isPublic));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode {
    return Object.hash(runtimeType, name, description, coverImage, isPublic);
  }

  @override
  String toString() {
    return 'CreatePlaylistRequest(name: $name, description: $description, coverImage: $coverImage, isPublic: $isPublic)';
  }
}

/// @nodoc
abstract mixin class _$CreatePlaylistRequestCopyWith<$Res>
    implements $CreatePlaylistRequestCopyWith<$Res> {
  factory _$CreatePlaylistRequestCopyWith(
    _CreatePlaylistRequest value,
    $Res Function(_CreatePlaylistRequest) _then,
  ) = __$CreatePlaylistRequestCopyWithImpl;
  @override
  @useResult
  $Res call({
    String name,
    String? description,
    String? coverImage,
    bool isPublic,
  });
}

/// @nodoc
class __$CreatePlaylistRequestCopyWithImpl<$Res>
    implements _$CreatePlaylistRequestCopyWith<$Res> {
  __$CreatePlaylistRequestCopyWithImpl(this._self, this._then);

  final _CreatePlaylistRequest _self;
  final $Res Function(_CreatePlaylistRequest) _then;

  /// Create a copy of CreatePlaylistRequest
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $Res call({
    Object? name = null,
    Object? description = freezed,
    Object? coverImage = freezed,
    Object? isPublic = null,
  }) {
    return _then(
      _CreatePlaylistRequest(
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
      ),
    );
  }
}

/// @nodoc
mixin _$UpdatePlaylistRequest {
  String? get name;
  String? get description;
  String? get coverImage;
  bool? get isPublic;

  /// Create a copy of UpdatePlaylistRequest
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $UpdatePlaylistRequestCopyWith<UpdatePlaylistRequest> get copyWith =>
      _$UpdatePlaylistRequestCopyWithImpl<UpdatePlaylistRequest>(
        this as UpdatePlaylistRequest,
        _$identity,
      );

  /// Serializes this UpdatePlaylistRequest to a JSON map.
  Map<String, dynamic> toJson();

  @override
  bool operator ==(Object other) {
    final _this = this as UpdatePlaylistRequest;
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is UpdatePlaylistRequest &&
            (identical(other.name, _this.name) || other.name == _this.name) &&
            (identical(other.description, _this.description) ||
                other.description == _this.description) &&
            (identical(other.coverImage, _this.coverImage) ||
                other.coverImage == _this.coverImage) &&
            (identical(other.isPublic, _this.isPublic) ||
                other.isPublic == _this.isPublic));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode {
    final _this = this as UpdatePlaylistRequest;
    return Object.hash(
      runtimeType,
      _this.name,
      _this.description,
      _this.coverImage,
      _this.isPublic,
    );
  }

  @override
  String toString() {
    final _this = this as UpdatePlaylistRequest;
    return 'UpdatePlaylistRequest(name: ${_this.name}, description: ${_this.description}, coverImage: ${_this.coverImage}, isPublic: ${_this.isPublic})';
  }
}

/// @nodoc
abstract mixin class $UpdatePlaylistRequestCopyWith<$Res> {
  factory $UpdatePlaylistRequestCopyWith(
    UpdatePlaylistRequest value,
    $Res Function(UpdatePlaylistRequest) _then,
  ) = _$UpdatePlaylistRequestCopyWithImpl;
  @useResult
  $Res call({
    String? name,
    String? description,
    String? coverImage,
    bool? isPublic,
  });
}

/// @nodoc
class _$UpdatePlaylistRequestCopyWithImpl<$Res>
    implements $UpdatePlaylistRequestCopyWith<$Res> {
  _$UpdatePlaylistRequestCopyWithImpl(this._self, this._then);

  final UpdatePlaylistRequest _self;
  final $Res Function(UpdatePlaylistRequest) _then;

  /// Create a copy of UpdatePlaylistRequest
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? name = freezed,
    Object? description = freezed,
    Object? coverImage = freezed,
    Object? isPublic = freezed,
  }) {
    return _then(
      UpdatePlaylistRequest(
        name: freezed == name
            ? _self.name
            : name // ignore: cast_nullable_to_non_nullable
                  as String?,
        description: freezed == description
            ? _self.description
            : description // ignore: cast_nullable_to_non_nullable
                  as String?,
        coverImage: freezed == coverImage
            ? _self.coverImage
            : coverImage // ignore: cast_nullable_to_non_nullable
                  as String?,
        isPublic: freezed == isPublic
            ? _self.isPublic
            : isPublic // ignore: cast_nullable_to_non_nullable
                  as bool?,
      ),
    );
  }
}

/// Adds pattern-matching-related methods to [UpdatePlaylistRequest].
extension UpdatePlaylistRequestPatterns on UpdatePlaylistRequest {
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
    TResult Function(_UpdatePlaylistRequest value)? $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _UpdatePlaylistRequest() when $default != null:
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
    TResult Function(_UpdatePlaylistRequest value) $default,
  ) {
    final _that = this;
    switch (_that) {
      case _UpdatePlaylistRequest():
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
    TResult? Function(_UpdatePlaylistRequest value)? $default,
  ) {
    final _that = this;
    switch (_that) {
      case _UpdatePlaylistRequest() when $default != null:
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
      String? name,
      String? description,
      String? coverImage,
      bool? isPublic,
    )?
    $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _UpdatePlaylistRequest() when $default != null:
        return $default(
          _that.name,
          _that.description,
          _that.coverImage,
          _that.isPublic,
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
      String? name,
      String? description,
      String? coverImage,
      bool? isPublic,
    )
    $default,
  ) {
    final _that = this;
    switch (_that) {
      case _UpdatePlaylistRequest():
        return $default(
          _that.name,
          _that.description,
          _that.coverImage,
          _that.isPublic,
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
      String? name,
      String? description,
      String? coverImage,
      bool? isPublic,
    )?
    $default,
  ) {
    final _that = this;
    switch (_that) {
      case _UpdatePlaylistRequest() when $default != null:
        return $default(
          _that.name,
          _that.description,
          _that.coverImage,
          _that.isPublic,
        );
      case _:
        return null;
    }
  }
}

/// @nodoc
@JsonSerializable(createFactory: false)
class _UpdatePlaylistRequest implements UpdatePlaylistRequest {
  const _UpdatePlaylistRequest({
    this.name,
    this.description,
    this.coverImage,
    this.isPublic,
  });

  @override
  final String? name;
  @override
  final String? description;
  @override
  final String? coverImage;
  @override
  final bool? isPublic;

  /// Create a copy of UpdatePlaylistRequest
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  _$UpdatePlaylistRequestCopyWith<_UpdatePlaylistRequest> get copyWith =>
      __$UpdatePlaylistRequestCopyWithImpl<_UpdatePlaylistRequest>(
        this,
        _$identity,
      );

  @override
  Map<String, dynamic> toJson() {
    return _$UpdatePlaylistRequestToJson(this);
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _UpdatePlaylistRequest &&
            (identical(other.name, name) || other.name == name) &&
            (identical(other.description, description) ||
                other.description == description) &&
            (identical(other.coverImage, coverImage) ||
                other.coverImage == coverImage) &&
            (identical(other.isPublic, isPublic) ||
                other.isPublic == isPublic));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode {
    return Object.hash(runtimeType, name, description, coverImage, isPublic);
  }

  @override
  String toString() {
    return 'UpdatePlaylistRequest(name: $name, description: $description, coverImage: $coverImage, isPublic: $isPublic)';
  }
}

/// @nodoc
abstract mixin class _$UpdatePlaylistRequestCopyWith<$Res>
    implements $UpdatePlaylistRequestCopyWith<$Res> {
  factory _$UpdatePlaylistRequestCopyWith(
    _UpdatePlaylistRequest value,
    $Res Function(_UpdatePlaylistRequest) _then,
  ) = __$UpdatePlaylistRequestCopyWithImpl;
  @override
  @useResult
  $Res call({
    String? name,
    String? description,
    String? coverImage,
    bool? isPublic,
  });
}

/// @nodoc
class __$UpdatePlaylistRequestCopyWithImpl<$Res>
    implements _$UpdatePlaylistRequestCopyWith<$Res> {
  __$UpdatePlaylistRequestCopyWithImpl(this._self, this._then);

  final _UpdatePlaylistRequest _self;
  final $Res Function(_UpdatePlaylistRequest) _then;

  /// Create a copy of UpdatePlaylistRequest
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $Res call({
    Object? name = freezed,
    Object? description = freezed,
    Object? coverImage = freezed,
    Object? isPublic = freezed,
  }) {
    return _then(
      _UpdatePlaylistRequest(
        name: freezed == name
            ? _self.name
            : name // ignore: cast_nullable_to_non_nullable
                  as String?,
        description: freezed == description
            ? _self.description
            : description // ignore: cast_nullable_to_non_nullable
                  as String?,
        coverImage: freezed == coverImage
            ? _self.coverImage
            : coverImage // ignore: cast_nullable_to_non_nullable
                  as String?,
        isPublic: freezed == isPublic
            ? _self.isPublic
            : isPublic // ignore: cast_nullable_to_non_nullable
                  as bool?,
      ),
    );
  }
}

/// @nodoc
mixin _$AddTracksRequest {
  List<String> get songSeokeys;

  /// 0-based insert position; defaults to the end.
  int? get position;

  /// Create a copy of AddTracksRequest
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $AddTracksRequestCopyWith<AddTracksRequest> get copyWith =>
      _$AddTracksRequestCopyWithImpl<AddTracksRequest>(
        this as AddTracksRequest,
        _$identity,
      );

  /// Serializes this AddTracksRequest to a JSON map.
  Map<String, dynamic> toJson();

  @override
  bool operator ==(Object other) {
    final _this = this as AddTracksRequest;
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is AddTracksRequest &&
            const DeepCollectionEquality().equals(
              other.songSeokeys,
              _this.songSeokeys,
            ) &&
            (identical(other.position, _this.position) ||
                other.position == _this.position));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode {
    final _this = this as AddTracksRequest;
    return Object.hash(
      runtimeType,
      const DeepCollectionEquality().hash(_this.songSeokeys),
      _this.position,
    );
  }

  @override
  String toString() {
    final _this = this as AddTracksRequest;
    return 'AddTracksRequest(songSeokeys: ${_this.songSeokeys}, position: ${_this.position})';
  }
}

/// @nodoc
abstract mixin class $AddTracksRequestCopyWith<$Res> {
  factory $AddTracksRequestCopyWith(
    AddTracksRequest value,
    $Res Function(AddTracksRequest) _then,
  ) = _$AddTracksRequestCopyWithImpl;
  @useResult
  $Res call({List<String> songSeokeys, int? position});
}

/// @nodoc
class _$AddTracksRequestCopyWithImpl<$Res>
    implements $AddTracksRequestCopyWith<$Res> {
  _$AddTracksRequestCopyWithImpl(this._self, this._then);

  final AddTracksRequest _self;
  final $Res Function(AddTracksRequest) _then;

  /// Create a copy of AddTracksRequest
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({Object? songSeokeys = null, Object? position = freezed}) {
    return _then(
      AddTracksRequest(
        songSeokeys: null == songSeokeys
            ? _self.songSeokeys
            : songSeokeys // ignore: cast_nullable_to_non_nullable
                  as List<String>,
        position: freezed == position
            ? _self.position
            : position // ignore: cast_nullable_to_non_nullable
                  as int?,
      ),
    );
  }
}

/// Adds pattern-matching-related methods to [AddTracksRequest].
extension AddTracksRequestPatterns on AddTracksRequest {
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
    TResult Function(_AddTracksRequest value)? $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _AddTracksRequest() when $default != null:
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
    TResult Function(_AddTracksRequest value) $default,
  ) {
    final _that = this;
    switch (_that) {
      case _AddTracksRequest():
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
    TResult? Function(_AddTracksRequest value)? $default,
  ) {
    final _that = this;
    switch (_that) {
      case _AddTracksRequest() when $default != null:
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
    TResult Function(List<String> songSeokeys, int? position)? $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _AddTracksRequest() when $default != null:
        return $default(_that.songSeokeys, _that.position);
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
    TResult Function(List<String> songSeokeys, int? position) $default,
  ) {
    final _that = this;
    switch (_that) {
      case _AddTracksRequest():
        return $default(_that.songSeokeys, _that.position);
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
    TResult? Function(List<String> songSeokeys, int? position)? $default,
  ) {
    final _that = this;
    switch (_that) {
      case _AddTracksRequest() when $default != null:
        return $default(_that.songSeokeys, _that.position);
      case _:
        return null;
    }
  }
}

/// @nodoc
@JsonSerializable(createFactory: false)
class _AddTracksRequest implements AddTracksRequest {
  const _AddTracksRequest({required List<String> songSeokeys, this.position})
    : _songSeokeys = songSeokeys;

  final List<String> _songSeokeys;
  @override
  List<String> get songSeokeys {
    if (_songSeokeys is EqualUnmodifiableListView) return _songSeokeys;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_songSeokeys);
  }

  /// 0-based insert position; defaults to the end.
  @override
  final int? position;

  /// Create a copy of AddTracksRequest
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  _$AddTracksRequestCopyWith<_AddTracksRequest> get copyWith =>
      __$AddTracksRequestCopyWithImpl<_AddTracksRequest>(this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$AddTracksRequestToJson(this);
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _AddTracksRequest &&
            const DeepCollectionEquality().equals(
              other.songSeokeys,
              _songSeokeys,
            ) &&
            (identical(other.position, position) ||
                other.position == position));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode {
    return Object.hash(
      runtimeType,
      const DeepCollectionEquality().hash(_songSeokeys),
      position,
    );
  }

  @override
  String toString() {
    return 'AddTracksRequest(songSeokeys: $songSeokeys, position: $position)';
  }
}

/// @nodoc
abstract mixin class _$AddTracksRequestCopyWith<$Res>
    implements $AddTracksRequestCopyWith<$Res> {
  factory _$AddTracksRequestCopyWith(
    _AddTracksRequest value,
    $Res Function(_AddTracksRequest) _then,
  ) = __$AddTracksRequestCopyWithImpl;
  @override
  @useResult
  $Res call({List<String> songSeokeys, int? position});
}

/// @nodoc
class __$AddTracksRequestCopyWithImpl<$Res>
    implements _$AddTracksRequestCopyWith<$Res> {
  __$AddTracksRequestCopyWithImpl(this._self, this._then);

  final _AddTracksRequest _self;
  final $Res Function(_AddTracksRequest) _then;

  /// Create a copy of AddTracksRequest
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $Res call({Object? songSeokeys = null, Object? position = freezed}) {
    return _then(
      _AddTracksRequest(
        songSeokeys: null == songSeokeys
            ? _self._songSeokeys
            : songSeokeys // ignore: cast_nullable_to_non_nullable
                  as List<String>,
        position: freezed == position
            ? _self.position
            : position // ignore: cast_nullable_to_non_nullable
                  as int?,
      ),
    );
  }
}

/// @nodoc
mixin _$ReorderTracksRequest {
  List<String>? get songSeokeys;
  int? get fromPosition;
  int? get toPosition;

  /// Create a copy of ReorderTracksRequest
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $ReorderTracksRequestCopyWith<ReorderTracksRequest> get copyWith =>
      _$ReorderTracksRequestCopyWithImpl<ReorderTracksRequest>(
        this as ReorderTracksRequest,
        _$identity,
      );

  /// Serializes this ReorderTracksRequest to a JSON map.
  Map<String, dynamic> toJson();

  @override
  bool operator ==(Object other) {
    final _this = this as ReorderTracksRequest;
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is ReorderTracksRequest &&
            const DeepCollectionEquality().equals(
              other.songSeokeys,
              _this.songSeokeys,
            ) &&
            (identical(other.fromPosition, _this.fromPosition) ||
                other.fromPosition == _this.fromPosition) &&
            (identical(other.toPosition, _this.toPosition) ||
                other.toPosition == _this.toPosition));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode {
    final _this = this as ReorderTracksRequest;
    return Object.hash(
      runtimeType,
      const DeepCollectionEquality().hash(_this.songSeokeys),
      _this.fromPosition,
      _this.toPosition,
    );
  }

  @override
  String toString() {
    final _this = this as ReorderTracksRequest;
    return 'ReorderTracksRequest(songSeokeys: ${_this.songSeokeys}, fromPosition: ${_this.fromPosition}, toPosition: ${_this.toPosition})';
  }
}

/// @nodoc
abstract mixin class $ReorderTracksRequestCopyWith<$Res> {
  factory $ReorderTracksRequestCopyWith(
    ReorderTracksRequest value,
    $Res Function(ReorderTracksRequest) _then,
  ) = _$ReorderTracksRequestCopyWithImpl;
  @useResult
  $Res call({List<String>? songSeokeys, int? fromPosition, int? toPosition});
}

/// @nodoc
class _$ReorderTracksRequestCopyWithImpl<$Res>
    implements $ReorderTracksRequestCopyWith<$Res> {
  _$ReorderTracksRequestCopyWithImpl(this._self, this._then);

  final ReorderTracksRequest _self;
  final $Res Function(ReorderTracksRequest) _then;

  /// Create a copy of ReorderTracksRequest
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? songSeokeys = freezed,
    Object? fromPosition = freezed,
    Object? toPosition = freezed,
  }) {
    return _then(
      ReorderTracksRequest(
        songSeokeys: freezed == songSeokeys
            ? _self.songSeokeys
            : songSeokeys // ignore: cast_nullable_to_non_nullable
                  as List<String>?,
        fromPosition: freezed == fromPosition
            ? _self.fromPosition
            : fromPosition // ignore: cast_nullable_to_non_nullable
                  as int?,
        toPosition: freezed == toPosition
            ? _self.toPosition
            : toPosition // ignore: cast_nullable_to_non_nullable
                  as int?,
      ),
    );
  }
}

/// Adds pattern-matching-related methods to [ReorderTracksRequest].
extension ReorderTracksRequestPatterns on ReorderTracksRequest {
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
    TResult Function(_ReorderTracksRequest value)? $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _ReorderTracksRequest() when $default != null:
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
    TResult Function(_ReorderTracksRequest value) $default,
  ) {
    final _that = this;
    switch (_that) {
      case _ReorderTracksRequest():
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
    TResult? Function(_ReorderTracksRequest value)? $default,
  ) {
    final _that = this;
    switch (_that) {
      case _ReorderTracksRequest() when $default != null:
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
      List<String>? songSeokeys,
      int? fromPosition,
      int? toPosition,
    )?
    $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _ReorderTracksRequest() when $default != null:
        return $default(
          _that.songSeokeys,
          _that.fromPosition,
          _that.toPosition,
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
      List<String>? songSeokeys,
      int? fromPosition,
      int? toPosition,
    )
    $default,
  ) {
    final _that = this;
    switch (_that) {
      case _ReorderTracksRequest():
        return $default(
          _that.songSeokeys,
          _that.fromPosition,
          _that.toPosition,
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
      List<String>? songSeokeys,
      int? fromPosition,
      int? toPosition,
    )?
    $default,
  ) {
    final _that = this;
    switch (_that) {
      case _ReorderTracksRequest() when $default != null:
        return $default(
          _that.songSeokeys,
          _that.fromPosition,
          _that.toPosition,
        );
      case _:
        return null;
    }
  }
}

/// @nodoc
@JsonSerializable(createFactory: false)
class _ReorderTracksRequest implements ReorderTracksRequest {
  const _ReorderTracksRequest({
    List<String>? songSeokeys,
    this.fromPosition,
    this.toPosition,
  }) : _songSeokeys = songSeokeys;

  final List<String>? _songSeokeys;
  @override
  List<String>? get songSeokeys {
    final value = _songSeokeys;
    if (value == null) return null;
    if (_songSeokeys is EqualUnmodifiableListView) return _songSeokeys;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(value);
  }

  @override
  final int? fromPosition;
  @override
  final int? toPosition;

  /// Create a copy of ReorderTracksRequest
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  _$ReorderTracksRequestCopyWith<_ReorderTracksRequest> get copyWith =>
      __$ReorderTracksRequestCopyWithImpl<_ReorderTracksRequest>(
        this,
        _$identity,
      );

  @override
  Map<String, dynamic> toJson() {
    return _$ReorderTracksRequestToJson(this);
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _ReorderTracksRequest &&
            const DeepCollectionEquality().equals(
              other.songSeokeys,
              _songSeokeys,
            ) &&
            (identical(other.fromPosition, fromPosition) ||
                other.fromPosition == fromPosition) &&
            (identical(other.toPosition, toPosition) ||
                other.toPosition == toPosition));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode {
    return Object.hash(
      runtimeType,
      const DeepCollectionEquality().hash(_songSeokeys),
      fromPosition,
      toPosition,
    );
  }

  @override
  String toString() {
    return 'ReorderTracksRequest(songSeokeys: $songSeokeys, fromPosition: $fromPosition, toPosition: $toPosition)';
  }
}

/// @nodoc
abstract mixin class _$ReorderTracksRequestCopyWith<$Res>
    implements $ReorderTracksRequestCopyWith<$Res> {
  factory _$ReorderTracksRequestCopyWith(
    _ReorderTracksRequest value,
    $Res Function(_ReorderTracksRequest) _then,
  ) = __$ReorderTracksRequestCopyWithImpl;
  @override
  @useResult
  $Res call({List<String>? songSeokeys, int? fromPosition, int? toPosition});
}

/// @nodoc
class __$ReorderTracksRequestCopyWithImpl<$Res>
    implements _$ReorderTracksRequestCopyWith<$Res> {
  __$ReorderTracksRequestCopyWithImpl(this._self, this._then);

  final _ReorderTracksRequest _self;
  final $Res Function(_ReorderTracksRequest) _then;

  /// Create a copy of ReorderTracksRequest
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $Res call({
    Object? songSeokeys = freezed,
    Object? fromPosition = freezed,
    Object? toPosition = freezed,
  }) {
    return _then(
      _ReorderTracksRequest(
        songSeokeys: freezed == songSeokeys
            ? _self._songSeokeys
            : songSeokeys // ignore: cast_nullable_to_non_nullable
                  as List<String>?,
        fromPosition: freezed == fromPosition
            ? _self.fromPosition
            : fromPosition // ignore: cast_nullable_to_non_nullable
                  as int?,
        toPosition: freezed == toPosition
            ? _self.toPosition
            : toPosition // ignore: cast_nullable_to_non_nullable
                  as int?,
      ),
    );
  }
}

/// @nodoc
mixin _$CreatePlaybackSessionRequest {
  String get songSeokey;
  List<String>? get queue;
  int? get queueIndex;
  Quality? get quality;
  bool get shuffle;
  RepeatMode get repeatMode;
  PlaybackContext? get context;
  int get progressSeconds;

  /// Create a copy of CreatePlaybackSessionRequest
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $CreatePlaybackSessionRequestCopyWith<CreatePlaybackSessionRequest>
  get copyWith =>
      _$CreatePlaybackSessionRequestCopyWithImpl<CreatePlaybackSessionRequest>(
        this as CreatePlaybackSessionRequest,
        _$identity,
      );

  /// Serializes this CreatePlaybackSessionRequest to a JSON map.
  Map<String, dynamic> toJson();

  @override
  bool operator ==(Object other) {
    final _this = this as CreatePlaybackSessionRequest;
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is CreatePlaybackSessionRequest &&
            (identical(other.songSeokey, _this.songSeokey) ||
                other.songSeokey == _this.songSeokey) &&
            const DeepCollectionEquality().equals(other.queue, _this.queue) &&
            (identical(other.queueIndex, _this.queueIndex) ||
                other.queueIndex == _this.queueIndex) &&
            (identical(other.quality, _this.quality) ||
                other.quality == _this.quality) &&
            (identical(other.shuffle, _this.shuffle) ||
                other.shuffle == _this.shuffle) &&
            (identical(other.repeatMode, _this.repeatMode) ||
                other.repeatMode == _this.repeatMode) &&
            (identical(other.context, _this.context) ||
                other.context == _this.context) &&
            (identical(other.progressSeconds, _this.progressSeconds) ||
                other.progressSeconds == _this.progressSeconds));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode {
    final _this = this as CreatePlaybackSessionRequest;
    return Object.hash(
      runtimeType,
      _this.songSeokey,
      const DeepCollectionEquality().hash(_this.queue),
      _this.queueIndex,
      _this.quality,
      _this.shuffle,
      _this.repeatMode,
      _this.context,
      _this.progressSeconds,
    );
  }

  @override
  String toString() {
    final _this = this as CreatePlaybackSessionRequest;
    return 'CreatePlaybackSessionRequest(songSeokey: ${_this.songSeokey}, queue: ${_this.queue}, queueIndex: ${_this.queueIndex}, quality: ${_this.quality}, shuffle: ${_this.shuffle}, repeatMode: ${_this.repeatMode}, context: ${_this.context}, progressSeconds: ${_this.progressSeconds})';
  }
}

/// @nodoc
abstract mixin class $CreatePlaybackSessionRequestCopyWith<$Res> {
  factory $CreatePlaybackSessionRequestCopyWith(
    CreatePlaybackSessionRequest value,
    $Res Function(CreatePlaybackSessionRequest) _then,
  ) = _$CreatePlaybackSessionRequestCopyWithImpl;
  @useResult
  $Res call({
    String songSeokey,
    List<String>? queue,
    int? queueIndex,
    Quality? quality,
    bool shuffle,
    RepeatMode repeatMode,
    PlaybackContext? context,
    int progressSeconds,
  });

  $PlaybackContextCopyWith<$Res>? get context;
}

/// @nodoc
class _$CreatePlaybackSessionRequestCopyWithImpl<$Res>
    implements $CreatePlaybackSessionRequestCopyWith<$Res> {
  _$CreatePlaybackSessionRequestCopyWithImpl(this._self, this._then);

  final CreatePlaybackSessionRequest _self;
  final $Res Function(CreatePlaybackSessionRequest) _then;

  /// Create a copy of CreatePlaybackSessionRequest
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? songSeokey = null,
    Object? queue = freezed,
    Object? queueIndex = freezed,
    Object? quality = freezed,
    Object? shuffle = null,
    Object? repeatMode = null,
    Object? context = freezed,
    Object? progressSeconds = null,
  }) {
    return _then(
      CreatePlaybackSessionRequest(
        songSeokey: null == songSeokey
            ? _self.songSeokey
            : songSeokey // ignore: cast_nullable_to_non_nullable
                  as String,
        queue: freezed == queue
            ? _self.queue
            : queue // ignore: cast_nullable_to_non_nullable
                  as List<String>?,
        queueIndex: freezed == queueIndex
            ? _self.queueIndex
            : queueIndex // ignore: cast_nullable_to_non_nullable
                  as int?,
        quality: freezed == quality
            ? _self.quality
            : quality // ignore: cast_nullable_to_non_nullable
                  as Quality?,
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
        progressSeconds: null == progressSeconds
            ? _self.progressSeconds
            : progressSeconds // ignore: cast_nullable_to_non_nullable
                  as int,
      ),
    );
  }

  /// Create a copy of CreatePlaybackSessionRequest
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

/// Adds pattern-matching-related methods to [CreatePlaybackSessionRequest].
extension CreatePlaybackSessionRequestPatterns on CreatePlaybackSessionRequest {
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
    TResult Function(_CreatePlaybackSessionRequest value)? $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _CreatePlaybackSessionRequest() when $default != null:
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
    TResult Function(_CreatePlaybackSessionRequest value) $default,
  ) {
    final _that = this;
    switch (_that) {
      case _CreatePlaybackSessionRequest():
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
    TResult? Function(_CreatePlaybackSessionRequest value)? $default,
  ) {
    final _that = this;
    switch (_that) {
      case _CreatePlaybackSessionRequest() when $default != null:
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
      String songSeokey,
      List<String>? queue,
      int? queueIndex,
      Quality? quality,
      bool shuffle,
      RepeatMode repeatMode,
      PlaybackContext? context,
      int progressSeconds,
    )?
    $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _CreatePlaybackSessionRequest() when $default != null:
        return $default(
          _that.songSeokey,
          _that.queue,
          _that.queueIndex,
          _that.quality,
          _that.shuffle,
          _that.repeatMode,
          _that.context,
          _that.progressSeconds,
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
      String songSeokey,
      List<String>? queue,
      int? queueIndex,
      Quality? quality,
      bool shuffle,
      RepeatMode repeatMode,
      PlaybackContext? context,
      int progressSeconds,
    )
    $default,
  ) {
    final _that = this;
    switch (_that) {
      case _CreatePlaybackSessionRequest():
        return $default(
          _that.songSeokey,
          _that.queue,
          _that.queueIndex,
          _that.quality,
          _that.shuffle,
          _that.repeatMode,
          _that.context,
          _that.progressSeconds,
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
      String songSeokey,
      List<String>? queue,
      int? queueIndex,
      Quality? quality,
      bool shuffle,
      RepeatMode repeatMode,
      PlaybackContext? context,
      int progressSeconds,
    )?
    $default,
  ) {
    final _that = this;
    switch (_that) {
      case _CreatePlaybackSessionRequest() when $default != null:
        return $default(
          _that.songSeokey,
          _that.queue,
          _that.queueIndex,
          _that.quality,
          _that.shuffle,
          _that.repeatMode,
          _that.context,
          _that.progressSeconds,
        );
      case _:
        return null;
    }
  }
}

/// @nodoc
@JsonSerializable(createFactory: false)
class _CreatePlaybackSessionRequest implements CreatePlaybackSessionRequest {
  const _CreatePlaybackSessionRequest({
    required this.songSeokey,
    List<String>? queue,
    this.queueIndex,
    this.quality,
    this.shuffle = false,
    this.repeatMode = RepeatMode.off,
    this.context,
    this.progressSeconds = 0,
  }) : _queue = queue;

  @override
  final String songSeokey;
  final List<String>? _queue;
  @override
  List<String>? get queue {
    final value = _queue;
    if (value == null) return null;
    if (_queue is EqualUnmodifiableListView) return _queue;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(value);
  }

  @override
  final int? queueIndex;
  @override
  final Quality? quality;
  @override
  @JsonKey()
  final bool shuffle;
  @override
  @JsonKey()
  final RepeatMode repeatMode;
  @override
  final PlaybackContext? context;
  @override
  @JsonKey()
  final int progressSeconds;

  /// Create a copy of CreatePlaybackSessionRequest
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  _$CreatePlaybackSessionRequestCopyWith<_CreatePlaybackSessionRequest>
  get copyWith =>
      __$CreatePlaybackSessionRequestCopyWithImpl<
        _CreatePlaybackSessionRequest
      >(this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$CreatePlaybackSessionRequestToJson(this);
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _CreatePlaybackSessionRequest &&
            (identical(other.songSeokey, songSeokey) ||
                other.songSeokey == songSeokey) &&
            const DeepCollectionEquality().equals(other.queue, _queue) &&
            (identical(other.queueIndex, queueIndex) ||
                other.queueIndex == queueIndex) &&
            (identical(other.quality, quality) || other.quality == quality) &&
            (identical(other.shuffle, shuffle) || other.shuffle == shuffle) &&
            (identical(other.repeatMode, repeatMode) ||
                other.repeatMode == repeatMode) &&
            (identical(other.context, context) || other.context == context) &&
            (identical(other.progressSeconds, progressSeconds) ||
                other.progressSeconds == progressSeconds));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode {
    return Object.hash(
      runtimeType,
      songSeokey,
      const DeepCollectionEquality().hash(_queue),
      queueIndex,
      quality,
      shuffle,
      repeatMode,
      context,
      progressSeconds,
    );
  }

  @override
  String toString() {
    return 'CreatePlaybackSessionRequest(songSeokey: $songSeokey, queue: $queue, queueIndex: $queueIndex, quality: $quality, shuffle: $shuffle, repeatMode: $repeatMode, context: $context, progressSeconds: $progressSeconds)';
  }
}

/// @nodoc
abstract mixin class _$CreatePlaybackSessionRequestCopyWith<$Res>
    implements $CreatePlaybackSessionRequestCopyWith<$Res> {
  factory _$CreatePlaybackSessionRequestCopyWith(
    _CreatePlaybackSessionRequest value,
    $Res Function(_CreatePlaybackSessionRequest) _then,
  ) = __$CreatePlaybackSessionRequestCopyWithImpl;
  @override
  @useResult
  $Res call({
    String songSeokey,
    List<String>? queue,
    int? queueIndex,
    Quality? quality,
    bool shuffle,
    RepeatMode repeatMode,
    PlaybackContext? context,
    int progressSeconds,
  });

  @override
  $PlaybackContextCopyWith<$Res>? get context;
}

/// @nodoc
class __$CreatePlaybackSessionRequestCopyWithImpl<$Res>
    implements _$CreatePlaybackSessionRequestCopyWith<$Res> {
  __$CreatePlaybackSessionRequestCopyWithImpl(this._self, this._then);

  final _CreatePlaybackSessionRequest _self;
  final $Res Function(_CreatePlaybackSessionRequest) _then;

  /// Create a copy of CreatePlaybackSessionRequest
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $Res call({
    Object? songSeokey = null,
    Object? queue = freezed,
    Object? queueIndex = freezed,
    Object? quality = freezed,
    Object? shuffle = null,
    Object? repeatMode = null,
    Object? context = freezed,
    Object? progressSeconds = null,
  }) {
    return _then(
      _CreatePlaybackSessionRequest(
        songSeokey: null == songSeokey
            ? _self.songSeokey
            : songSeokey // ignore: cast_nullable_to_non_nullable
                  as String,
        queue: freezed == queue
            ? _self._queue
            : queue // ignore: cast_nullable_to_non_nullable
                  as List<String>?,
        queueIndex: freezed == queueIndex
            ? _self.queueIndex
            : queueIndex // ignore: cast_nullable_to_non_nullable
                  as int?,
        quality: freezed == quality
            ? _self.quality
            : quality // ignore: cast_nullable_to_non_nullable
                  as Quality?,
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
        progressSeconds: null == progressSeconds
            ? _self.progressSeconds
            : progressSeconds // ignore: cast_nullable_to_non_nullable
                  as int,
      ),
    );
  }

  /// Create a copy of CreatePlaybackSessionRequest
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
mixin _$UpdatePlaybackSessionRequest {
  PlaybackState? get state;
  int? get progressSeconds;
  int? get durationSeconds;
  Quality? get quality;
  bool? get shuffle;
  RepeatMode? get repeatMode;
  List<String>? get queue;
  int? get queueIndex;
  QueueAction? get action;

  /// Create a copy of UpdatePlaybackSessionRequest
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $UpdatePlaybackSessionRequestCopyWith<UpdatePlaybackSessionRequest>
  get copyWith =>
      _$UpdatePlaybackSessionRequestCopyWithImpl<UpdatePlaybackSessionRequest>(
        this as UpdatePlaybackSessionRequest,
        _$identity,
      );

  /// Serializes this UpdatePlaybackSessionRequest to a JSON map.
  Map<String, dynamic> toJson();

  @override
  bool operator ==(Object other) {
    final _this = this as UpdatePlaybackSessionRequest;
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is UpdatePlaybackSessionRequest &&
            (identical(other.state, _this.state) ||
                other.state == _this.state) &&
            (identical(other.progressSeconds, _this.progressSeconds) ||
                other.progressSeconds == _this.progressSeconds) &&
            (identical(other.durationSeconds, _this.durationSeconds) ||
                other.durationSeconds == _this.durationSeconds) &&
            (identical(other.quality, _this.quality) ||
                other.quality == _this.quality) &&
            (identical(other.shuffle, _this.shuffle) ||
                other.shuffle == _this.shuffle) &&
            (identical(other.repeatMode, _this.repeatMode) ||
                other.repeatMode == _this.repeatMode) &&
            const DeepCollectionEquality().equals(other.queue, _this.queue) &&
            (identical(other.queueIndex, _this.queueIndex) ||
                other.queueIndex == _this.queueIndex) &&
            (identical(other.action, _this.action) ||
                other.action == _this.action));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode {
    final _this = this as UpdatePlaybackSessionRequest;
    return Object.hash(
      runtimeType,
      _this.state,
      _this.progressSeconds,
      _this.durationSeconds,
      _this.quality,
      _this.shuffle,
      _this.repeatMode,
      const DeepCollectionEquality().hash(_this.queue),
      _this.queueIndex,
      _this.action,
    );
  }

  @override
  String toString() {
    final _this = this as UpdatePlaybackSessionRequest;
    return 'UpdatePlaybackSessionRequest(state: ${_this.state}, progressSeconds: ${_this.progressSeconds}, durationSeconds: ${_this.durationSeconds}, quality: ${_this.quality}, shuffle: ${_this.shuffle}, repeatMode: ${_this.repeatMode}, queue: ${_this.queue}, queueIndex: ${_this.queueIndex}, action: ${_this.action})';
  }
}

/// @nodoc
abstract mixin class $UpdatePlaybackSessionRequestCopyWith<$Res> {
  factory $UpdatePlaybackSessionRequestCopyWith(
    UpdatePlaybackSessionRequest value,
    $Res Function(UpdatePlaybackSessionRequest) _then,
  ) = _$UpdatePlaybackSessionRequestCopyWithImpl;
  @useResult
  $Res call({
    PlaybackState? state,
    int? progressSeconds,
    int? durationSeconds,
    Quality? quality,
    bool? shuffle,
    RepeatMode? repeatMode,
    List<String>? queue,
    int? queueIndex,
    QueueAction? action,
  });
}

/// @nodoc
class _$UpdatePlaybackSessionRequestCopyWithImpl<$Res>
    implements $UpdatePlaybackSessionRequestCopyWith<$Res> {
  _$UpdatePlaybackSessionRequestCopyWithImpl(this._self, this._then);

  final UpdatePlaybackSessionRequest _self;
  final $Res Function(UpdatePlaybackSessionRequest) _then;

  /// Create a copy of UpdatePlaybackSessionRequest
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? state = freezed,
    Object? progressSeconds = freezed,
    Object? durationSeconds = freezed,
    Object? quality = freezed,
    Object? shuffle = freezed,
    Object? repeatMode = freezed,
    Object? queue = freezed,
    Object? queueIndex = freezed,
    Object? action = freezed,
  }) {
    return _then(
      UpdatePlaybackSessionRequest(
        state: freezed == state
            ? _self.state
            : state // ignore: cast_nullable_to_non_nullable
                  as PlaybackState?,
        progressSeconds: freezed == progressSeconds
            ? _self.progressSeconds
            : progressSeconds // ignore: cast_nullable_to_non_nullable
                  as int?,
        durationSeconds: freezed == durationSeconds
            ? _self.durationSeconds
            : durationSeconds // ignore: cast_nullable_to_non_nullable
                  as int?,
        quality: freezed == quality
            ? _self.quality
            : quality // ignore: cast_nullable_to_non_nullable
                  as Quality?,
        shuffle: freezed == shuffle
            ? _self.shuffle
            : shuffle // ignore: cast_nullable_to_non_nullable
                  as bool?,
        repeatMode: freezed == repeatMode
            ? _self.repeatMode
            : repeatMode // ignore: cast_nullable_to_non_nullable
                  as RepeatMode?,
        queue: freezed == queue
            ? _self.queue
            : queue // ignore: cast_nullable_to_non_nullable
                  as List<String>?,
        queueIndex: freezed == queueIndex
            ? _self.queueIndex
            : queueIndex // ignore: cast_nullable_to_non_nullable
                  as int?,
        action: freezed == action
            ? _self.action
            : action // ignore: cast_nullable_to_non_nullable
                  as QueueAction?,
      ),
    );
  }
}

/// Adds pattern-matching-related methods to [UpdatePlaybackSessionRequest].
extension UpdatePlaybackSessionRequestPatterns on UpdatePlaybackSessionRequest {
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
    TResult Function(_UpdatePlaybackSessionRequest value)? $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _UpdatePlaybackSessionRequest() when $default != null:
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
    TResult Function(_UpdatePlaybackSessionRequest value) $default,
  ) {
    final _that = this;
    switch (_that) {
      case _UpdatePlaybackSessionRequest():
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
    TResult? Function(_UpdatePlaybackSessionRequest value)? $default,
  ) {
    final _that = this;
    switch (_that) {
      case _UpdatePlaybackSessionRequest() when $default != null:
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
      PlaybackState? state,
      int? progressSeconds,
      int? durationSeconds,
      Quality? quality,
      bool? shuffle,
      RepeatMode? repeatMode,
      List<String>? queue,
      int? queueIndex,
      QueueAction? action,
    )?
    $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _UpdatePlaybackSessionRequest() when $default != null:
        return $default(
          _that.state,
          _that.progressSeconds,
          _that.durationSeconds,
          _that.quality,
          _that.shuffle,
          _that.repeatMode,
          _that.queue,
          _that.queueIndex,
          _that.action,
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
      PlaybackState? state,
      int? progressSeconds,
      int? durationSeconds,
      Quality? quality,
      bool? shuffle,
      RepeatMode? repeatMode,
      List<String>? queue,
      int? queueIndex,
      QueueAction? action,
    )
    $default,
  ) {
    final _that = this;
    switch (_that) {
      case _UpdatePlaybackSessionRequest():
        return $default(
          _that.state,
          _that.progressSeconds,
          _that.durationSeconds,
          _that.quality,
          _that.shuffle,
          _that.repeatMode,
          _that.queue,
          _that.queueIndex,
          _that.action,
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
      PlaybackState? state,
      int? progressSeconds,
      int? durationSeconds,
      Quality? quality,
      bool? shuffle,
      RepeatMode? repeatMode,
      List<String>? queue,
      int? queueIndex,
      QueueAction? action,
    )?
    $default,
  ) {
    final _that = this;
    switch (_that) {
      case _UpdatePlaybackSessionRequest() when $default != null:
        return $default(
          _that.state,
          _that.progressSeconds,
          _that.durationSeconds,
          _that.quality,
          _that.shuffle,
          _that.repeatMode,
          _that.queue,
          _that.queueIndex,
          _that.action,
        );
      case _:
        return null;
    }
  }
}

/// @nodoc
@JsonSerializable(createFactory: false)
class _UpdatePlaybackSessionRequest implements UpdatePlaybackSessionRequest {
  const _UpdatePlaybackSessionRequest({
    this.state,
    this.progressSeconds,
    this.durationSeconds,
    this.quality,
    this.shuffle,
    this.repeatMode,
    List<String>? queue,
    this.queueIndex,
    this.action,
  }) : _queue = queue;

  @override
  final PlaybackState? state;
  @override
  final int? progressSeconds;
  @override
  final int? durationSeconds;
  @override
  final Quality? quality;
  @override
  final bool? shuffle;
  @override
  final RepeatMode? repeatMode;
  final List<String>? _queue;
  @override
  List<String>? get queue {
    final value = _queue;
    if (value == null) return null;
    if (_queue is EqualUnmodifiableListView) return _queue;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(value);
  }

  @override
  final int? queueIndex;
  @override
  final QueueAction? action;

  /// Create a copy of UpdatePlaybackSessionRequest
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  _$UpdatePlaybackSessionRequestCopyWith<_UpdatePlaybackSessionRequest>
  get copyWith =>
      __$UpdatePlaybackSessionRequestCopyWithImpl<
        _UpdatePlaybackSessionRequest
      >(this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$UpdatePlaybackSessionRequestToJson(this);
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _UpdatePlaybackSessionRequest &&
            (identical(other.state, state) || other.state == state) &&
            (identical(other.progressSeconds, progressSeconds) ||
                other.progressSeconds == progressSeconds) &&
            (identical(other.durationSeconds, durationSeconds) ||
                other.durationSeconds == durationSeconds) &&
            (identical(other.quality, quality) || other.quality == quality) &&
            (identical(other.shuffle, shuffle) || other.shuffle == shuffle) &&
            (identical(other.repeatMode, repeatMode) ||
                other.repeatMode == repeatMode) &&
            const DeepCollectionEquality().equals(other.queue, _queue) &&
            (identical(other.queueIndex, queueIndex) ||
                other.queueIndex == queueIndex) &&
            (identical(other.action, action) || other.action == action));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode {
    return Object.hash(
      runtimeType,
      state,
      progressSeconds,
      durationSeconds,
      quality,
      shuffle,
      repeatMode,
      const DeepCollectionEquality().hash(_queue),
      queueIndex,
      action,
    );
  }

  @override
  String toString() {
    return 'UpdatePlaybackSessionRequest(state: $state, progressSeconds: $progressSeconds, durationSeconds: $durationSeconds, quality: $quality, shuffle: $shuffle, repeatMode: $repeatMode, queue: $queue, queueIndex: $queueIndex, action: $action)';
  }
}

/// @nodoc
abstract mixin class _$UpdatePlaybackSessionRequestCopyWith<$Res>
    implements $UpdatePlaybackSessionRequestCopyWith<$Res> {
  factory _$UpdatePlaybackSessionRequestCopyWith(
    _UpdatePlaybackSessionRequest value,
    $Res Function(_UpdatePlaybackSessionRequest) _then,
  ) = __$UpdatePlaybackSessionRequestCopyWithImpl;
  @override
  @useResult
  $Res call({
    PlaybackState? state,
    int? progressSeconds,
    int? durationSeconds,
    Quality? quality,
    bool? shuffle,
    RepeatMode? repeatMode,
    List<String>? queue,
    int? queueIndex,
    QueueAction? action,
  });
}

/// @nodoc
class __$UpdatePlaybackSessionRequestCopyWithImpl<$Res>
    implements _$UpdatePlaybackSessionRequestCopyWith<$Res> {
  __$UpdatePlaybackSessionRequestCopyWithImpl(this._self, this._then);

  final _UpdatePlaybackSessionRequest _self;
  final $Res Function(_UpdatePlaybackSessionRequest) _then;

  /// Create a copy of UpdatePlaybackSessionRequest
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $Res call({
    Object? state = freezed,
    Object? progressSeconds = freezed,
    Object? durationSeconds = freezed,
    Object? quality = freezed,
    Object? shuffle = freezed,
    Object? repeatMode = freezed,
    Object? queue = freezed,
    Object? queueIndex = freezed,
    Object? action = freezed,
  }) {
    return _then(
      _UpdatePlaybackSessionRequest(
        state: freezed == state
            ? _self.state
            : state // ignore: cast_nullable_to_non_nullable
                  as PlaybackState?,
        progressSeconds: freezed == progressSeconds
            ? _self.progressSeconds
            : progressSeconds // ignore: cast_nullable_to_non_nullable
                  as int?,
        durationSeconds: freezed == durationSeconds
            ? _self.durationSeconds
            : durationSeconds // ignore: cast_nullable_to_non_nullable
                  as int?,
        quality: freezed == quality
            ? _self.quality
            : quality // ignore: cast_nullable_to_non_nullable
                  as Quality?,
        shuffle: freezed == shuffle
            ? _self.shuffle
            : shuffle // ignore: cast_nullable_to_non_nullable
                  as bool?,
        repeatMode: freezed == repeatMode
            ? _self.repeatMode
            : repeatMode // ignore: cast_nullable_to_non_nullable
                  as RepeatMode?,
        queue: freezed == queue
            ? _self._queue
            : queue // ignore: cast_nullable_to_non_nullable
                  as List<String>?,
        queueIndex: freezed == queueIndex
            ? _self.queueIndex
            : queueIndex // ignore: cast_nullable_to_non_nullable
                  as int?,
        action: freezed == action
            ? _self.action
            : action // ignore: cast_nullable_to_non_nullable
                  as QueueAction?,
      ),
    );
  }
}

/// @nodoc
mixin _$PlaybackEventRequest {
  String get sessionId;
  PlaybackEventType get event;
  int get positionSeconds;
  int? get durationSeconds;

  /// Required for `error` events: 1-64 chars of `[a-z_]`.
  String? get errorCode;

  /// Create a copy of PlaybackEventRequest
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $PlaybackEventRequestCopyWith<PlaybackEventRequest> get copyWith =>
      _$PlaybackEventRequestCopyWithImpl<PlaybackEventRequest>(
        this as PlaybackEventRequest,
        _$identity,
      );

  /// Serializes this PlaybackEventRequest to a JSON map.
  Map<String, dynamic> toJson();

  @override
  bool operator ==(Object other) {
    final _this = this as PlaybackEventRequest;
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is PlaybackEventRequest &&
            (identical(other.sessionId, _this.sessionId) ||
                other.sessionId == _this.sessionId) &&
            (identical(other.event, _this.event) ||
                other.event == _this.event) &&
            (identical(other.positionSeconds, _this.positionSeconds) ||
                other.positionSeconds == _this.positionSeconds) &&
            (identical(other.durationSeconds, _this.durationSeconds) ||
                other.durationSeconds == _this.durationSeconds) &&
            (identical(other.errorCode, _this.errorCode) ||
                other.errorCode == _this.errorCode));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode {
    final _this = this as PlaybackEventRequest;
    return Object.hash(
      runtimeType,
      _this.sessionId,
      _this.event,
      _this.positionSeconds,
      _this.durationSeconds,
      _this.errorCode,
    );
  }

  @override
  String toString() {
    final _this = this as PlaybackEventRequest;
    return 'PlaybackEventRequest(sessionId: ${_this.sessionId}, event: ${_this.event}, positionSeconds: ${_this.positionSeconds}, durationSeconds: ${_this.durationSeconds}, errorCode: ${_this.errorCode})';
  }
}

/// @nodoc
abstract mixin class $PlaybackEventRequestCopyWith<$Res> {
  factory $PlaybackEventRequestCopyWith(
    PlaybackEventRequest value,
    $Res Function(PlaybackEventRequest) _then,
  ) = _$PlaybackEventRequestCopyWithImpl;
  @useResult
  $Res call({
    String sessionId,
    PlaybackEventType event,
    int positionSeconds,
    int? durationSeconds,
    String? errorCode,
  });
}

/// @nodoc
class _$PlaybackEventRequestCopyWithImpl<$Res>
    implements $PlaybackEventRequestCopyWith<$Res> {
  _$PlaybackEventRequestCopyWithImpl(this._self, this._then);

  final PlaybackEventRequest _self;
  final $Res Function(PlaybackEventRequest) _then;

  /// Create a copy of PlaybackEventRequest
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? sessionId = null,
    Object? event = null,
    Object? positionSeconds = null,
    Object? durationSeconds = freezed,
    Object? errorCode = freezed,
  }) {
    return _then(
      PlaybackEventRequest(
        sessionId: null == sessionId
            ? _self.sessionId
            : sessionId // ignore: cast_nullable_to_non_nullable
                  as String,
        event: null == event
            ? _self.event
            : event // ignore: cast_nullable_to_non_nullable
                  as PlaybackEventType,
        positionSeconds: null == positionSeconds
            ? _self.positionSeconds
            : positionSeconds // ignore: cast_nullable_to_non_nullable
                  as int,
        durationSeconds: freezed == durationSeconds
            ? _self.durationSeconds
            : durationSeconds // ignore: cast_nullable_to_non_nullable
                  as int?,
        errorCode: freezed == errorCode
            ? _self.errorCode
            : errorCode // ignore: cast_nullable_to_non_nullable
                  as String?,
      ),
    );
  }
}

/// Adds pattern-matching-related methods to [PlaybackEventRequest].
extension PlaybackEventRequestPatterns on PlaybackEventRequest {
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
    TResult Function(_PlaybackEventRequest value)? $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _PlaybackEventRequest() when $default != null:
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
    TResult Function(_PlaybackEventRequest value) $default,
  ) {
    final _that = this;
    switch (_that) {
      case _PlaybackEventRequest():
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
    TResult? Function(_PlaybackEventRequest value)? $default,
  ) {
    final _that = this;
    switch (_that) {
      case _PlaybackEventRequest() when $default != null:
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
      PlaybackEventType event,
      int positionSeconds,
      int? durationSeconds,
      String? errorCode,
    )?
    $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _PlaybackEventRequest() when $default != null:
        return $default(
          _that.sessionId,
          _that.event,
          _that.positionSeconds,
          _that.durationSeconds,
          _that.errorCode,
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
      PlaybackEventType event,
      int positionSeconds,
      int? durationSeconds,
      String? errorCode,
    )
    $default,
  ) {
    final _that = this;
    switch (_that) {
      case _PlaybackEventRequest():
        return $default(
          _that.sessionId,
          _that.event,
          _that.positionSeconds,
          _that.durationSeconds,
          _that.errorCode,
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
      PlaybackEventType event,
      int positionSeconds,
      int? durationSeconds,
      String? errorCode,
    )?
    $default,
  ) {
    final _that = this;
    switch (_that) {
      case _PlaybackEventRequest() when $default != null:
        return $default(
          _that.sessionId,
          _that.event,
          _that.positionSeconds,
          _that.durationSeconds,
          _that.errorCode,
        );
      case _:
        return null;
    }
  }
}

/// @nodoc
@JsonSerializable(createFactory: false)
class _PlaybackEventRequest implements PlaybackEventRequest {
  const _PlaybackEventRequest({
    required this.sessionId,
    required this.event,
    required this.positionSeconds,
    this.durationSeconds,
    this.errorCode,
  });

  @override
  final String sessionId;
  @override
  final PlaybackEventType event;
  @override
  final int positionSeconds;
  @override
  final int? durationSeconds;

  /// Required for `error` events: 1-64 chars of `[a-z_]`.
  @override
  final String? errorCode;

  /// Create a copy of PlaybackEventRequest
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  _$PlaybackEventRequestCopyWith<_PlaybackEventRequest> get copyWith =>
      __$PlaybackEventRequestCopyWithImpl<_PlaybackEventRequest>(
        this,
        _$identity,
      );

  @override
  Map<String, dynamic> toJson() {
    return _$PlaybackEventRequestToJson(this);
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _PlaybackEventRequest &&
            (identical(other.sessionId, sessionId) ||
                other.sessionId == sessionId) &&
            (identical(other.event, event) || other.event == event) &&
            (identical(other.positionSeconds, positionSeconds) ||
                other.positionSeconds == positionSeconds) &&
            (identical(other.durationSeconds, durationSeconds) ||
                other.durationSeconds == durationSeconds) &&
            (identical(other.errorCode, errorCode) ||
                other.errorCode == errorCode));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode {
    return Object.hash(
      runtimeType,
      sessionId,
      event,
      positionSeconds,
      durationSeconds,
      errorCode,
    );
  }

  @override
  String toString() {
    return 'PlaybackEventRequest(sessionId: $sessionId, event: $event, positionSeconds: $positionSeconds, durationSeconds: $durationSeconds, errorCode: $errorCode)';
  }
}

/// @nodoc
abstract mixin class _$PlaybackEventRequestCopyWith<$Res>
    implements $PlaybackEventRequestCopyWith<$Res> {
  factory _$PlaybackEventRequestCopyWith(
    _PlaybackEventRequest value,
    $Res Function(_PlaybackEventRequest) _then,
  ) = __$PlaybackEventRequestCopyWithImpl;
  @override
  @useResult
  $Res call({
    String sessionId,
    PlaybackEventType event,
    int positionSeconds,
    int? durationSeconds,
    String? errorCode,
  });
}

/// @nodoc
class __$PlaybackEventRequestCopyWithImpl<$Res>
    implements _$PlaybackEventRequestCopyWith<$Res> {
  __$PlaybackEventRequestCopyWithImpl(this._self, this._then);

  final _PlaybackEventRequest _self;
  final $Res Function(_PlaybackEventRequest) _then;

  /// Create a copy of PlaybackEventRequest
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $Res call({
    Object? sessionId = null,
    Object? event = null,
    Object? positionSeconds = null,
    Object? durationSeconds = freezed,
    Object? errorCode = freezed,
  }) {
    return _then(
      _PlaybackEventRequest(
        sessionId: null == sessionId
            ? _self.sessionId
            : sessionId // ignore: cast_nullable_to_non_nullable
                  as String,
        event: null == event
            ? _self.event
            : event // ignore: cast_nullable_to_non_nullable
                  as PlaybackEventType,
        positionSeconds: null == positionSeconds
            ? _self.positionSeconds
            : positionSeconds // ignore: cast_nullable_to_non_nullable
                  as int,
        durationSeconds: freezed == durationSeconds
            ? _self.durationSeconds
            : durationSeconds // ignore: cast_nullable_to_non_nullable
                  as int?,
        errorCode: freezed == errorCode
            ? _self.errorCode
            : errorCode // ignore: cast_nullable_to_non_nullable
                  as String?,
      ),
    );
  }
}

/// @nodoc
mixin _$PlaybackProgressRequest {
  String get sessionId;
  int get positionSeconds;
  int? get durationSeconds;

  /// `playing` or `paused` only.
  PlaybackState? get state;

  /// Create a copy of PlaybackProgressRequest
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $PlaybackProgressRequestCopyWith<PlaybackProgressRequest> get copyWith =>
      _$PlaybackProgressRequestCopyWithImpl<PlaybackProgressRequest>(
        this as PlaybackProgressRequest,
        _$identity,
      );

  /// Serializes this PlaybackProgressRequest to a JSON map.
  Map<String, dynamic> toJson();

  @override
  bool operator ==(Object other) {
    final _this = this as PlaybackProgressRequest;
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is PlaybackProgressRequest &&
            (identical(other.sessionId, _this.sessionId) ||
                other.sessionId == _this.sessionId) &&
            (identical(other.positionSeconds, _this.positionSeconds) ||
                other.positionSeconds == _this.positionSeconds) &&
            (identical(other.durationSeconds, _this.durationSeconds) ||
                other.durationSeconds == _this.durationSeconds) &&
            (identical(other.state, _this.state) ||
                other.state == _this.state));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode {
    final _this = this as PlaybackProgressRequest;
    return Object.hash(
      runtimeType,
      _this.sessionId,
      _this.positionSeconds,
      _this.durationSeconds,
      _this.state,
    );
  }

  @override
  String toString() {
    final _this = this as PlaybackProgressRequest;
    return 'PlaybackProgressRequest(sessionId: ${_this.sessionId}, positionSeconds: ${_this.positionSeconds}, durationSeconds: ${_this.durationSeconds}, state: ${_this.state})';
  }
}

/// @nodoc
abstract mixin class $PlaybackProgressRequestCopyWith<$Res> {
  factory $PlaybackProgressRequestCopyWith(
    PlaybackProgressRequest value,
    $Res Function(PlaybackProgressRequest) _then,
  ) = _$PlaybackProgressRequestCopyWithImpl;
  @useResult
  $Res call({
    String sessionId,
    int positionSeconds,
    int? durationSeconds,
    PlaybackState? state,
  });
}

/// @nodoc
class _$PlaybackProgressRequestCopyWithImpl<$Res>
    implements $PlaybackProgressRequestCopyWith<$Res> {
  _$PlaybackProgressRequestCopyWithImpl(this._self, this._then);

  final PlaybackProgressRequest _self;
  final $Res Function(PlaybackProgressRequest) _then;

  /// Create a copy of PlaybackProgressRequest
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? sessionId = null,
    Object? positionSeconds = null,
    Object? durationSeconds = freezed,
    Object? state = freezed,
  }) {
    return _then(
      PlaybackProgressRequest(
        sessionId: null == sessionId
            ? _self.sessionId
            : sessionId // ignore: cast_nullable_to_non_nullable
                  as String,
        positionSeconds: null == positionSeconds
            ? _self.positionSeconds
            : positionSeconds // ignore: cast_nullable_to_non_nullable
                  as int,
        durationSeconds: freezed == durationSeconds
            ? _self.durationSeconds
            : durationSeconds // ignore: cast_nullable_to_non_nullable
                  as int?,
        state: freezed == state
            ? _self.state
            : state // ignore: cast_nullable_to_non_nullable
                  as PlaybackState?,
      ),
    );
  }
}

/// Adds pattern-matching-related methods to [PlaybackProgressRequest].
extension PlaybackProgressRequestPatterns on PlaybackProgressRequest {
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
    TResult Function(_PlaybackProgressRequest value)? $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _PlaybackProgressRequest() when $default != null:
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
    TResult Function(_PlaybackProgressRequest value) $default,
  ) {
    final _that = this;
    switch (_that) {
      case _PlaybackProgressRequest():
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
    TResult? Function(_PlaybackProgressRequest value)? $default,
  ) {
    final _that = this;
    switch (_that) {
      case _PlaybackProgressRequest() when $default != null:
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
      int positionSeconds,
      int? durationSeconds,
      PlaybackState? state,
    )?
    $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _PlaybackProgressRequest() when $default != null:
        return $default(
          _that.sessionId,
          _that.positionSeconds,
          _that.durationSeconds,
          _that.state,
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
      int positionSeconds,
      int? durationSeconds,
      PlaybackState? state,
    )
    $default,
  ) {
    final _that = this;
    switch (_that) {
      case _PlaybackProgressRequest():
        return $default(
          _that.sessionId,
          _that.positionSeconds,
          _that.durationSeconds,
          _that.state,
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
      int positionSeconds,
      int? durationSeconds,
      PlaybackState? state,
    )?
    $default,
  ) {
    final _that = this;
    switch (_that) {
      case _PlaybackProgressRequest() when $default != null:
        return $default(
          _that.sessionId,
          _that.positionSeconds,
          _that.durationSeconds,
          _that.state,
        );
      case _:
        return null;
    }
  }
}

/// @nodoc
@JsonSerializable(createFactory: false)
class _PlaybackProgressRequest implements PlaybackProgressRequest {
  const _PlaybackProgressRequest({
    required this.sessionId,
    required this.positionSeconds,
    this.durationSeconds,
    this.state,
  });

  @override
  final String sessionId;
  @override
  final int positionSeconds;
  @override
  final int? durationSeconds;

  /// `playing` or `paused` only.
  @override
  final PlaybackState? state;

  /// Create a copy of PlaybackProgressRequest
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  _$PlaybackProgressRequestCopyWith<_PlaybackProgressRequest> get copyWith =>
      __$PlaybackProgressRequestCopyWithImpl<_PlaybackProgressRequest>(
        this,
        _$identity,
      );

  @override
  Map<String, dynamic> toJson() {
    return _$PlaybackProgressRequestToJson(this);
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _PlaybackProgressRequest &&
            (identical(other.sessionId, sessionId) ||
                other.sessionId == sessionId) &&
            (identical(other.positionSeconds, positionSeconds) ||
                other.positionSeconds == positionSeconds) &&
            (identical(other.durationSeconds, durationSeconds) ||
                other.durationSeconds == durationSeconds) &&
            (identical(other.state, state) || other.state == state));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode {
    return Object.hash(
      runtimeType,
      sessionId,
      positionSeconds,
      durationSeconds,
      state,
    );
  }

  @override
  String toString() {
    return 'PlaybackProgressRequest(sessionId: $sessionId, positionSeconds: $positionSeconds, durationSeconds: $durationSeconds, state: $state)';
  }
}

/// @nodoc
abstract mixin class _$PlaybackProgressRequestCopyWith<$Res>
    implements $PlaybackProgressRequestCopyWith<$Res> {
  factory _$PlaybackProgressRequestCopyWith(
    _PlaybackProgressRequest value,
    $Res Function(_PlaybackProgressRequest) _then,
  ) = __$PlaybackProgressRequestCopyWithImpl;
  @override
  @useResult
  $Res call({
    String sessionId,
    int positionSeconds,
    int? durationSeconds,
    PlaybackState? state,
  });
}

/// @nodoc
class __$PlaybackProgressRequestCopyWithImpl<$Res>
    implements _$PlaybackProgressRequestCopyWith<$Res> {
  __$PlaybackProgressRequestCopyWithImpl(this._self, this._then);

  final _PlaybackProgressRequest _self;
  final $Res Function(_PlaybackProgressRequest) _then;

  /// Create a copy of PlaybackProgressRequest
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $Res call({
    Object? sessionId = null,
    Object? positionSeconds = null,
    Object? durationSeconds = freezed,
    Object? state = freezed,
  }) {
    return _then(
      _PlaybackProgressRequest(
        sessionId: null == sessionId
            ? _self.sessionId
            : sessionId // ignore: cast_nullable_to_non_nullable
                  as String,
        positionSeconds: null == positionSeconds
            ? _self.positionSeconds
            : positionSeconds // ignore: cast_nullable_to_non_nullable
                  as int,
        durationSeconds: freezed == durationSeconds
            ? _self.durationSeconds
            : durationSeconds // ignore: cast_nullable_to_non_nullable
                  as int?,
        state: freezed == state
            ? _self.state
            : state // ignore: cast_nullable_to_non_nullable
                  as PlaybackState?,
      ),
    );
  }
}
