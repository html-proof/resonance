// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'player_state.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$PlayerState {
  String? get sessionId;

  /// Server queue in its original (unshuffled) order.
  List<String> get queue;

  /// Index into [queue] of the current song.
  int? get currentIndex;

  /// Upcoming seokeys in play order (shuffle-aware), at most 20.
  List<String> get upNext;
  int get upNextTotal;
  bool get shuffle;
  RepeatMode get repeatMode;
  Quality get quality;
  String? get currentSeokey;
  Song? get currentSong;
  PlaybackAvailability? get availability;
  PlaybackSource? get source;
  PlaybackContext? get context;
  PlayerStatus get status;
  bool get playing;
  Duration? get duration;
  double get volume;
  double get speed;
  String? get errorMessage;

  /// A server command is in flight.
  bool get busy;

  /// Create a copy of PlayerState
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $PlayerStateCopyWith<PlayerState> get copyWith =>
      _$PlayerStateCopyWithImpl<PlayerState>(this as PlayerState, _$identity);

  @override
  bool operator ==(Object other) {
    final _this = this as PlayerState;
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is PlayerState &&
            (identical(other.sessionId, _this.sessionId) ||
                other.sessionId == _this.sessionId) &&
            const DeepCollectionEquality().equals(other.queue, _this.queue) &&
            (identical(other.currentIndex, _this.currentIndex) ||
                other.currentIndex == _this.currentIndex) &&
            const DeepCollectionEquality().equals(other.upNext, _this.upNext) &&
            (identical(other.upNextTotal, _this.upNextTotal) ||
                other.upNextTotal == _this.upNextTotal) &&
            (identical(other.shuffle, _this.shuffle) ||
                other.shuffle == _this.shuffle) &&
            (identical(other.repeatMode, _this.repeatMode) ||
                other.repeatMode == _this.repeatMode) &&
            (identical(other.quality, _this.quality) ||
                other.quality == _this.quality) &&
            (identical(other.currentSeokey, _this.currentSeokey) ||
                other.currentSeokey == _this.currentSeokey) &&
            (identical(other.currentSong, _this.currentSong) ||
                other.currentSong == _this.currentSong) &&
            (identical(other.availability, _this.availability) ||
                other.availability == _this.availability) &&
            (identical(other.source, _this.source) ||
                other.source == _this.source) &&
            (identical(other.context, _this.context) ||
                other.context == _this.context) &&
            (identical(other.status, _this.status) ||
                other.status == _this.status) &&
            (identical(other.playing, _this.playing) ||
                other.playing == _this.playing) &&
            (identical(other.duration, _this.duration) ||
                other.duration == _this.duration) &&
            (identical(other.volume, _this.volume) ||
                other.volume == _this.volume) &&
            (identical(other.speed, _this.speed) ||
                other.speed == _this.speed) &&
            (identical(other.errorMessage, _this.errorMessage) ||
                other.errorMessage == _this.errorMessage) &&
            (identical(other.busy, _this.busy) || other.busy == _this.busy));
  }

  @override
  int get hashCode {
    final _this = this as PlayerState;
    return Object.hashAll([
      runtimeType,
      _this.sessionId,
      const DeepCollectionEquality().hash(_this.queue),
      _this.currentIndex,
      const DeepCollectionEquality().hash(_this.upNext),
      _this.upNextTotal,
      _this.shuffle,
      _this.repeatMode,
      _this.quality,
      _this.currentSeokey,
      _this.currentSong,
      _this.availability,
      _this.source,
      _this.context,
      _this.status,
      _this.playing,
      _this.duration,
      _this.volume,
      _this.speed,
      _this.errorMessage,
      _this.busy,
    ]);
  }

  @override
  String toString() {
    final _this = this as PlayerState;
    return 'PlayerState(sessionId: ${_this.sessionId}, queue: ${_this.queue}, currentIndex: ${_this.currentIndex}, upNext: ${_this.upNext}, upNextTotal: ${_this.upNextTotal}, shuffle: ${_this.shuffle}, repeatMode: ${_this.repeatMode}, quality: ${_this.quality}, currentSeokey: ${_this.currentSeokey}, currentSong: ${_this.currentSong}, availability: ${_this.availability}, source: ${_this.source}, context: ${_this.context}, status: ${_this.status}, playing: ${_this.playing}, duration: ${_this.duration}, volume: ${_this.volume}, speed: ${_this.speed}, errorMessage: ${_this.errorMessage}, busy: ${_this.busy})';
  }
}

/// @nodoc
abstract mixin class $PlayerStateCopyWith<$Res> {
  factory $PlayerStateCopyWith(
    PlayerState value,
    $Res Function(PlayerState) _then,
  ) = _$PlayerStateCopyWithImpl;
  @useResult
  $Res call({
    String? sessionId,
    List<String> queue,
    int? currentIndex,
    List<String> upNext,
    int upNextTotal,
    bool shuffle,
    RepeatMode repeatMode,
    Quality quality,
    String? currentSeokey,
    Song? currentSong,
    PlaybackAvailability? availability,
    PlaybackSource? source,
    PlaybackContext? context,
    PlayerStatus status,
    bool playing,
    Duration? duration,
    double volume,
    double speed,
    String? errorMessage,
    bool busy,
  });

  $SongCopyWith<$Res>? get currentSong;
  $PlaybackAvailabilityCopyWith<$Res>? get availability;
  $PlaybackSourceCopyWith<$Res>? get source;
  $PlaybackContextCopyWith<$Res>? get context;
}

/// @nodoc
class _$PlayerStateCopyWithImpl<$Res> implements $PlayerStateCopyWith<$Res> {
  _$PlayerStateCopyWithImpl(this._self, this._then);

  final PlayerState _self;
  final $Res Function(PlayerState) _then;

  /// Create a copy of PlayerState
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? sessionId = freezed,
    Object? queue = null,
    Object? currentIndex = freezed,
    Object? upNext = null,
    Object? upNextTotal = null,
    Object? shuffle = null,
    Object? repeatMode = null,
    Object? quality = null,
    Object? currentSeokey = freezed,
    Object? currentSong = freezed,
    Object? availability = freezed,
    Object? source = freezed,
    Object? context = freezed,
    Object? status = null,
    Object? playing = null,
    Object? duration = freezed,
    Object? volume = null,
    Object? speed = null,
    Object? errorMessage = freezed,
    Object? busy = null,
  }) {
    return _then(
      PlayerState(
        sessionId: freezed == sessionId
            ? _self.sessionId
            : sessionId // ignore: cast_nullable_to_non_nullable
                  as String?,
        queue: null == queue
            ? _self.queue
            : queue // ignore: cast_nullable_to_non_nullable
                  as List<String>,
        currentIndex: freezed == currentIndex
            ? _self.currentIndex
            : currentIndex // ignore: cast_nullable_to_non_nullable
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
        quality: null == quality
            ? _self.quality
            : quality // ignore: cast_nullable_to_non_nullable
                  as Quality,
        currentSeokey: freezed == currentSeokey
            ? _self.currentSeokey
            : currentSeokey // ignore: cast_nullable_to_non_nullable
                  as String?,
        currentSong: freezed == currentSong
            ? _self.currentSong
            : currentSong // ignore: cast_nullable_to_non_nullable
                  as Song?,
        availability: freezed == availability
            ? _self.availability
            : availability // ignore: cast_nullable_to_non_nullable
                  as PlaybackAvailability?,
        source: freezed == source
            ? _self.source
            : source // ignore: cast_nullable_to_non_nullable
                  as PlaybackSource?,
        context: freezed == context
            ? _self.context
            : context // ignore: cast_nullable_to_non_nullable
                  as PlaybackContext?,
        status: null == status
            ? _self.status
            : status // ignore: cast_nullable_to_non_nullable
                  as PlayerStatus,
        playing: null == playing
            ? _self.playing
            : playing // ignore: cast_nullable_to_non_nullable
                  as bool,
        duration: freezed == duration
            ? _self.duration
            : duration // ignore: cast_nullable_to_non_nullable
                  as Duration?,
        volume: null == volume
            ? _self.volume
            : volume // ignore: cast_nullable_to_non_nullable
                  as double,
        speed: null == speed
            ? _self.speed
            : speed // ignore: cast_nullable_to_non_nullable
                  as double,
        errorMessage: freezed == errorMessage
            ? _self.errorMessage
            : errorMessage // ignore: cast_nullable_to_non_nullable
                  as String?,
        busy: null == busy
            ? _self.busy
            : busy // ignore: cast_nullable_to_non_nullable
                  as bool,
      ),
    );
  }

  /// Create a copy of PlayerState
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

  /// Create a copy of PlayerState
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $PlaybackAvailabilityCopyWith<$Res>? get availability {
    if (_self.availability == null) {
      return null;
    }

    return $PlaybackAvailabilityCopyWith<$Res>(_self.availability!, (value) {
      return _then(_self.copyWith(availability: value));
    });
  }

  /// Create a copy of PlayerState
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

  /// Create a copy of PlayerState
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

/// Adds pattern-matching-related methods to [PlayerState].
extension PlayerStatePatterns on PlayerState {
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
    TResult Function(_PlayerState value)? $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _PlayerState() when $default != null:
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
    TResult Function(_PlayerState value) $default,
  ) {
    final _that = this;
    switch (_that) {
      case _PlayerState():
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
    TResult? Function(_PlayerState value)? $default,
  ) {
    final _that = this;
    switch (_that) {
      case _PlayerState() when $default != null:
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
      String? sessionId,
      List<String> queue,
      int? currentIndex,
      List<String> upNext,
      int upNextTotal,
      bool shuffle,
      RepeatMode repeatMode,
      Quality quality,
      String? currentSeokey,
      Song? currentSong,
      PlaybackAvailability? availability,
      PlaybackSource? source,
      PlaybackContext? context,
      PlayerStatus status,
      bool playing,
      Duration? duration,
      double volume,
      double speed,
      String? errorMessage,
      bool busy,
    )?
    $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _PlayerState() when $default != null:
        return $default(
          _that.sessionId,
          _that.queue,
          _that.currentIndex,
          _that.upNext,
          _that.upNextTotal,
          _that.shuffle,
          _that.repeatMode,
          _that.quality,
          _that.currentSeokey,
          _that.currentSong,
          _that.availability,
          _that.source,
          _that.context,
          _that.status,
          _that.playing,
          _that.duration,
          _that.volume,
          _that.speed,
          _that.errorMessage,
          _that.busy,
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
      String? sessionId,
      List<String> queue,
      int? currentIndex,
      List<String> upNext,
      int upNextTotal,
      bool shuffle,
      RepeatMode repeatMode,
      Quality quality,
      String? currentSeokey,
      Song? currentSong,
      PlaybackAvailability? availability,
      PlaybackSource? source,
      PlaybackContext? context,
      PlayerStatus status,
      bool playing,
      Duration? duration,
      double volume,
      double speed,
      String? errorMessage,
      bool busy,
    )
    $default,
  ) {
    final _that = this;
    switch (_that) {
      case _PlayerState():
        return $default(
          _that.sessionId,
          _that.queue,
          _that.currentIndex,
          _that.upNext,
          _that.upNextTotal,
          _that.shuffle,
          _that.repeatMode,
          _that.quality,
          _that.currentSeokey,
          _that.currentSong,
          _that.availability,
          _that.source,
          _that.context,
          _that.status,
          _that.playing,
          _that.duration,
          _that.volume,
          _that.speed,
          _that.errorMessage,
          _that.busy,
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
      String? sessionId,
      List<String> queue,
      int? currentIndex,
      List<String> upNext,
      int upNextTotal,
      bool shuffle,
      RepeatMode repeatMode,
      Quality quality,
      String? currentSeokey,
      Song? currentSong,
      PlaybackAvailability? availability,
      PlaybackSource? source,
      PlaybackContext? context,
      PlayerStatus status,
      bool playing,
      Duration? duration,
      double volume,
      double speed,
      String? errorMessage,
      bool busy,
    )?
    $default,
  ) {
    final _that = this;
    switch (_that) {
      case _PlayerState() when $default != null:
        return $default(
          _that.sessionId,
          _that.queue,
          _that.currentIndex,
          _that.upNext,
          _that.upNextTotal,
          _that.shuffle,
          _that.repeatMode,
          _that.quality,
          _that.currentSeokey,
          _that.currentSong,
          _that.availability,
          _that.source,
          _that.context,
          _that.status,
          _that.playing,
          _that.duration,
          _that.volume,
          _that.speed,
          _that.errorMessage,
          _that.busy,
        );
      case _:
        return null;
    }
  }
}

/// @nodoc

class _PlayerState extends PlayerState {
  const _PlayerState({
    this.sessionId,
    List<String> queue = const <String>[],
    this.currentIndex,
    List<String> upNext = const <String>[],
    this.upNextTotal = 0,
    this.shuffle = false,
    this.repeatMode = RepeatMode.off,
    this.quality = Quality.auto,
    this.currentSeokey,
    this.currentSong,
    this.availability,
    this.source,
    this.context,
    this.status = PlayerStatus.idle,
    this.playing = false,
    this.duration,
    this.volume = 1.0,
    this.speed = 1.0,
    this.errorMessage,
    this.busy = false,
  }) : _queue = queue,
       _upNext = upNext,
       super._();

  @override
  final String? sessionId;

  /// Server queue in its original (unshuffled) order.
  final List<String> _queue;

  /// Server queue in its original (unshuffled) order.
  @override
  @JsonKey()
  List<String> get queue {
    if (_queue is EqualUnmodifiableListView) return _queue;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_queue);
  }

  /// Index into [queue] of the current song.
  @override
  final int? currentIndex;

  /// Upcoming seokeys in play order (shuffle-aware), at most 20.
  final List<String> _upNext;

  /// Upcoming seokeys in play order (shuffle-aware), at most 20.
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
  @JsonKey()
  final Quality quality;
  @override
  final String? currentSeokey;
  @override
  final Song? currentSong;
  @override
  final PlaybackAvailability? availability;
  @override
  final PlaybackSource? source;
  @override
  final PlaybackContext? context;
  @override
  @JsonKey()
  final PlayerStatus status;
  @override
  @JsonKey()
  final bool playing;
  @override
  final Duration? duration;
  @override
  @JsonKey()
  final double volume;
  @override
  @JsonKey()
  final double speed;
  @override
  final String? errorMessage;

  /// A server command is in flight.
  @override
  @JsonKey()
  final bool busy;

  /// Create a copy of PlayerState
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  _$PlayerStateCopyWith<_PlayerState> get copyWith =>
      __$PlayerStateCopyWithImpl<_PlayerState>(this, _$identity);

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _PlayerState &&
            (identical(other.sessionId, sessionId) ||
                other.sessionId == sessionId) &&
            const DeepCollectionEquality().equals(other.queue, _queue) &&
            (identical(other.currentIndex, currentIndex) ||
                other.currentIndex == currentIndex) &&
            const DeepCollectionEquality().equals(other.upNext, _upNext) &&
            (identical(other.upNextTotal, upNextTotal) ||
                other.upNextTotal == upNextTotal) &&
            (identical(other.shuffle, shuffle) || other.shuffle == shuffle) &&
            (identical(other.repeatMode, repeatMode) ||
                other.repeatMode == repeatMode) &&
            (identical(other.quality, quality) || other.quality == quality) &&
            (identical(other.currentSeokey, currentSeokey) ||
                other.currentSeokey == currentSeokey) &&
            (identical(other.currentSong, currentSong) ||
                other.currentSong == currentSong) &&
            (identical(other.availability, availability) ||
                other.availability == availability) &&
            (identical(other.source, source) || other.source == source) &&
            (identical(other.context, context) || other.context == context) &&
            (identical(other.status, status) || other.status == status) &&
            (identical(other.playing, playing) || other.playing == playing) &&
            (identical(other.duration, duration) ||
                other.duration == duration) &&
            (identical(other.volume, volume) || other.volume == volume) &&
            (identical(other.speed, speed) || other.speed == speed) &&
            (identical(other.errorMessage, errorMessage) ||
                other.errorMessage == errorMessage) &&
            (identical(other.busy, busy) || other.busy == busy));
  }

  @override
  int get hashCode {
    return Object.hashAll([
      runtimeType,
      sessionId,
      const DeepCollectionEquality().hash(_queue),
      currentIndex,
      const DeepCollectionEquality().hash(_upNext),
      upNextTotal,
      shuffle,
      repeatMode,
      quality,
      currentSeokey,
      currentSong,
      availability,
      source,
      context,
      status,
      playing,
      duration,
      volume,
      speed,
      errorMessage,
      busy,
    ]);
  }

  @override
  String toString() {
    return 'PlayerState(sessionId: $sessionId, queue: $queue, currentIndex: $currentIndex, upNext: $upNext, upNextTotal: $upNextTotal, shuffle: $shuffle, repeatMode: $repeatMode, quality: $quality, currentSeokey: $currentSeokey, currentSong: $currentSong, availability: $availability, source: $source, context: $context, status: $status, playing: $playing, duration: $duration, volume: $volume, speed: $speed, errorMessage: $errorMessage, busy: $busy)';
  }
}

/// @nodoc
abstract mixin class _$PlayerStateCopyWith<$Res>
    implements $PlayerStateCopyWith<$Res> {
  factory _$PlayerStateCopyWith(
    _PlayerState value,
    $Res Function(_PlayerState) _then,
  ) = __$PlayerStateCopyWithImpl;
  @override
  @useResult
  $Res call({
    String? sessionId,
    List<String> queue,
    int? currentIndex,
    List<String> upNext,
    int upNextTotal,
    bool shuffle,
    RepeatMode repeatMode,
    Quality quality,
    String? currentSeokey,
    Song? currentSong,
    PlaybackAvailability? availability,
    PlaybackSource? source,
    PlaybackContext? context,
    PlayerStatus status,
    bool playing,
    Duration? duration,
    double volume,
    double speed,
    String? errorMessage,
    bool busy,
  });

  @override
  $SongCopyWith<$Res>? get currentSong;
  @override
  $PlaybackAvailabilityCopyWith<$Res>? get availability;
  @override
  $PlaybackSourceCopyWith<$Res>? get source;
  @override
  $PlaybackContextCopyWith<$Res>? get context;
}

/// @nodoc
class __$PlayerStateCopyWithImpl<$Res> implements _$PlayerStateCopyWith<$Res> {
  __$PlayerStateCopyWithImpl(this._self, this._then);

  final _PlayerState _self;
  final $Res Function(_PlayerState) _then;

  /// Create a copy of PlayerState
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $Res call({
    Object? sessionId = freezed,
    Object? queue = null,
    Object? currentIndex = freezed,
    Object? upNext = null,
    Object? upNextTotal = null,
    Object? shuffle = null,
    Object? repeatMode = null,
    Object? quality = null,
    Object? currentSeokey = freezed,
    Object? currentSong = freezed,
    Object? availability = freezed,
    Object? source = freezed,
    Object? context = freezed,
    Object? status = null,
    Object? playing = null,
    Object? duration = freezed,
    Object? volume = null,
    Object? speed = null,
    Object? errorMessage = freezed,
    Object? busy = null,
  }) {
    return _then(
      _PlayerState(
        sessionId: freezed == sessionId
            ? _self.sessionId
            : sessionId // ignore: cast_nullable_to_non_nullable
                  as String?,
        queue: null == queue
            ? _self._queue
            : queue // ignore: cast_nullable_to_non_nullable
                  as List<String>,
        currentIndex: freezed == currentIndex
            ? _self.currentIndex
            : currentIndex // ignore: cast_nullable_to_non_nullable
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
        quality: null == quality
            ? _self.quality
            : quality // ignore: cast_nullable_to_non_nullable
                  as Quality,
        currentSeokey: freezed == currentSeokey
            ? _self.currentSeokey
            : currentSeokey // ignore: cast_nullable_to_non_nullable
                  as String?,
        currentSong: freezed == currentSong
            ? _self.currentSong
            : currentSong // ignore: cast_nullable_to_non_nullable
                  as Song?,
        availability: freezed == availability
            ? _self.availability
            : availability // ignore: cast_nullable_to_non_nullable
                  as PlaybackAvailability?,
        source: freezed == source
            ? _self.source
            : source // ignore: cast_nullable_to_non_nullable
                  as PlaybackSource?,
        context: freezed == context
            ? _self.context
            : context // ignore: cast_nullable_to_non_nullable
                  as PlaybackContext?,
        status: null == status
            ? _self.status
            : status // ignore: cast_nullable_to_non_nullable
                  as PlayerStatus,
        playing: null == playing
            ? _self.playing
            : playing // ignore: cast_nullable_to_non_nullable
                  as bool,
        duration: freezed == duration
            ? _self.duration
            : duration // ignore: cast_nullable_to_non_nullable
                  as Duration?,
        volume: null == volume
            ? _self.volume
            : volume // ignore: cast_nullable_to_non_nullable
                  as double,
        speed: null == speed
            ? _self.speed
            : speed // ignore: cast_nullable_to_non_nullable
                  as double,
        errorMessage: freezed == errorMessage
            ? _self.errorMessage
            : errorMessage // ignore: cast_nullable_to_non_nullable
                  as String?,
        busy: null == busy
            ? _self.busy
            : busy // ignore: cast_nullable_to_non_nullable
                  as bool,
      ),
    );
  }

  /// Create a copy of PlayerState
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

  /// Create a copy of PlayerState
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $PlaybackAvailabilityCopyWith<$Res>? get availability {
    if (_self.availability == null) {
      return null;
    }

    return $PlaybackAvailabilityCopyWith<$Res>(_self.availability!, (value) {
      return _then(_self.copyWith(availability: value));
    });
  }

  /// Create a copy of PlayerState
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

  /// Create a copy of PlayerState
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
