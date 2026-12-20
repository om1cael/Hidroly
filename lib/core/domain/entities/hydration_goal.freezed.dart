// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'hydration_goal.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$HydrationGoal {


/// Create a copy of HydrationGoal
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$HydrationGoalCopyWith<HydrationGoal> get copyWith => _$HydrationGoalCopyWithImpl<HydrationGoal>(this as HydrationGoal, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as HydrationGoal;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is HydrationGoal&&(identical(other.rawDailyGoal, _this.rawDailyGoal) || other.rawDailyGoal == _this.rawDailyGoal)&&(identical(other.clampedGoal, _this.clampedGoal) || other.clampedGoal == _this.clampedGoal));
}


@override
int get hashCode {
  final _this = this as HydrationGoal;
  return Object.hash(runtimeType,_this.rawDailyGoal,_this.clampedGoal);
}

@override
String toString() {
  final _this = this as HydrationGoal;
  return 'HydrationGoal(rawDailyGoal: ${_this.rawDailyGoal}, clampedGoal: ${_this.clampedGoal})';
}


}

/// @nodoc
abstract mixin class $HydrationGoalCopyWith<$Res>  {
  factory $HydrationGoalCopyWith(HydrationGoal value, $Res Function(HydrationGoal) _then) = _$HydrationGoalCopyWithImpl;
@useResult
$Res call({
 int rawDailyGoal, int clampedGoal
});




}
/// @nodoc
class _$HydrationGoalCopyWithImpl<$Res>
    implements $HydrationGoalCopyWith<$Res> {
  _$HydrationGoalCopyWithImpl(this._self, this._then);

  final HydrationGoal _self;
  final $Res Function(HydrationGoal) _then;

/// Create a copy of HydrationGoal
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? rawDailyGoal = null,Object? clampedGoal = null,}) {
  return _then(HydrationGoal(
rawDailyGoal: null == rawDailyGoal ? _self.rawDailyGoal : rawDailyGoal // ignore: cast_nullable_to_non_nullable
as int,clampedGoal: null == clampedGoal ? _self.clampedGoal : clampedGoal // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

}


/// Adds pattern-matching-related methods to [HydrationGoal].
extension HydrationGoalPatterns on HydrationGoal {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>({required TResult orElse(),}){
final _that = this;
switch (_that) {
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

@optionalTypeArgs TResult map<TResult extends Object?>(){
final _that = this;
switch (_that) {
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(){
final _that = this;
switch (_that) {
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({required TResult orElse(),}) {final _that = this;
switch (_that) {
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

@optionalTypeArgs TResult when<TResult extends Object?>() {final _that = this;
switch (_that) {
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>() {final _that = this;
switch (_that) {
case _:
  return null;

}
}

}

// dart format on
