// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'summary_state.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$SummaryState {

 Water get totalDrunk; Water get dailyAverage; int get streak; UnitSystem get unitSystem; ChartSelection get chartSelection; List<Map<String, dynamic>> get chartData;
/// Create a copy of SummaryState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SummaryStateCopyWith<SummaryState> get copyWith => _$SummaryStateCopyWithImpl<SummaryState>(this as SummaryState, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as SummaryState;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is SummaryState&&(identical(other.totalDrunk, _this.totalDrunk) || other.totalDrunk == _this.totalDrunk)&&(identical(other.dailyAverage, _this.dailyAverage) || other.dailyAverage == _this.dailyAverage)&&(identical(other.streak, _this.streak) || other.streak == _this.streak)&&(identical(other.unitSystem, _this.unitSystem) || other.unitSystem == _this.unitSystem)&&(identical(other.chartSelection, _this.chartSelection) || other.chartSelection == _this.chartSelection)&&const DeepCollectionEquality().equals(other.chartData, _this.chartData));
}


@override
int get hashCode {
  final _this = this as SummaryState;
  return Object.hash(runtimeType,_this.totalDrunk,_this.dailyAverage,_this.streak,_this.unitSystem,_this.chartSelection,const DeepCollectionEquality().hash(_this.chartData));
}

@override
String toString() {
  final _this = this as SummaryState;
  return 'SummaryState(totalDrunk: ${_this.totalDrunk}, dailyAverage: ${_this.dailyAverage}, streak: ${_this.streak}, unitSystem: ${_this.unitSystem}, chartSelection: ${_this.chartSelection}, chartData: ${_this.chartData})';
}


}

/// @nodoc
abstract mixin class $SummaryStateCopyWith<$Res>  {
  factory $SummaryStateCopyWith(SummaryState value, $Res Function(SummaryState) _then) = _$SummaryStateCopyWithImpl;
@useResult
$Res call({
 Water totalDrunk, Water dailyAverage, int streak, UnitSystem unitSystem, ChartSelection chartSelection, List<Map<String, dynamic>> chartData
});




}
/// @nodoc
class _$SummaryStateCopyWithImpl<$Res>
    implements $SummaryStateCopyWith<$Res> {
  _$SummaryStateCopyWithImpl(this._self, this._then);

  final SummaryState _self;
  final $Res Function(SummaryState) _then;

/// Create a copy of SummaryState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? totalDrunk = null,Object? dailyAverage = null,Object? streak = null,Object? unitSystem = null,Object? chartSelection = null,Object? chartData = null,}) {
  return _then(SummaryState(
totalDrunk: null == totalDrunk ? _self.totalDrunk : totalDrunk // ignore: cast_nullable_to_non_nullable
as Water,dailyAverage: null == dailyAverage ? _self.dailyAverage : dailyAverage // ignore: cast_nullable_to_non_nullable
as Water,streak: null == streak ? _self.streak : streak // ignore: cast_nullable_to_non_nullable
as int,unitSystem: null == unitSystem ? _self.unitSystem : unitSystem // ignore: cast_nullable_to_non_nullable
as UnitSystem,chartSelection: null == chartSelection ? _self.chartSelection : chartSelection // ignore: cast_nullable_to_non_nullable
as ChartSelection,chartData: null == chartData ? _self.chartData : chartData // ignore: cast_nullable_to_non_nullable
as List<Map<String, dynamic>>,
  ));
}

}


/// Adds pattern-matching-related methods to [SummaryState].
extension SummaryStatePatterns on SummaryState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _SummaryState value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _SummaryState() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _SummaryState value)  $default,){
final _that = this;
switch (_that) {
case _SummaryState():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _SummaryState value)?  $default,){
final _that = this;
switch (_that) {
case _SummaryState() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( Water totalDrunk,  Water dailyAverage,  int streak,  UnitSystem unitSystem,  ChartSelection chartSelection,  List<Map<String, dynamic>> chartData)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _SummaryState() when $default != null:
return $default(_that.totalDrunk,_that.dailyAverage,_that.streak,_that.unitSystem,_that.chartSelection,_that.chartData);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( Water totalDrunk,  Water dailyAverage,  int streak,  UnitSystem unitSystem,  ChartSelection chartSelection,  List<Map<String, dynamic>> chartData)  $default,) {final _that = this;
switch (_that) {
case _SummaryState():
return $default(_that.totalDrunk,_that.dailyAverage,_that.streak,_that.unitSystem,_that.chartSelection,_that.chartData);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( Water totalDrunk,  Water dailyAverage,  int streak,  UnitSystem unitSystem,  ChartSelection chartSelection,  List<Map<String, dynamic>> chartData)?  $default,) {final _that = this;
switch (_that) {
case _SummaryState() when $default != null:
return $default(_that.totalDrunk,_that.dailyAverage,_that.streak,_that.unitSystem,_that.chartSelection,_that.chartData);case _:
  return null;

}
}

}

/// @nodoc


class _SummaryState implements SummaryState {
  const _SummaryState({this.totalDrunk = const Water.zero(), this.dailyAverage = const Water.zero(), this.streak = 0, this.unitSystem = UnitSystem.metric, this.chartSelection = ChartSelection.weekly, required  List<Map<String, dynamic>> chartData}): _chartData = chartData;
  

@override@JsonKey() final  Water totalDrunk;
@override@JsonKey() final  Water dailyAverage;
@override@JsonKey() final  int streak;
@override@JsonKey() final  UnitSystem unitSystem;
@override@JsonKey() final  ChartSelection chartSelection;
 final  List<Map<String, dynamic>> _chartData;
@override List<Map<String, dynamic>> get chartData {
  if (_chartData is EqualUnmodifiableListView) return _chartData;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_chartData);
}


/// Create a copy of SummaryState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$SummaryStateCopyWith<_SummaryState> get copyWith => __$SummaryStateCopyWithImpl<_SummaryState>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _SummaryState&&(identical(other.totalDrunk, totalDrunk) || other.totalDrunk == totalDrunk)&&(identical(other.dailyAverage, dailyAverage) || other.dailyAverage == dailyAverage)&&(identical(other.streak, streak) || other.streak == streak)&&(identical(other.unitSystem, unitSystem) || other.unitSystem == unitSystem)&&(identical(other.chartSelection, chartSelection) || other.chartSelection == chartSelection)&&const DeepCollectionEquality().equals(other.chartData, _chartData));
}


@override
int get hashCode {
    return Object.hash(runtimeType,totalDrunk,dailyAverage,streak,unitSystem,chartSelection,const DeepCollectionEquality().hash(_chartData));
}

@override
String toString() {
    return 'SummaryState(totalDrunk: $totalDrunk, dailyAverage: $dailyAverage, streak: $streak, unitSystem: $unitSystem, chartSelection: $chartSelection, chartData: $chartData)';
}


}

/// @nodoc
abstract mixin class _$SummaryStateCopyWith<$Res> implements $SummaryStateCopyWith<$Res> {
  factory _$SummaryStateCopyWith(_SummaryState value, $Res Function(_SummaryState) _then) = __$SummaryStateCopyWithImpl;
@override @useResult
$Res call({
 Water totalDrunk, Water dailyAverage, int streak, UnitSystem unitSystem, ChartSelection chartSelection, List<Map<String, dynamic>> chartData
});




}
/// @nodoc
class __$SummaryStateCopyWithImpl<$Res>
    implements _$SummaryStateCopyWith<$Res> {
  __$SummaryStateCopyWithImpl(this._self, this._then);

  final _SummaryState _self;
  final $Res Function(_SummaryState) _then;

/// Create a copy of SummaryState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? totalDrunk = null,Object? dailyAverage = null,Object? streak = null,Object? unitSystem = null,Object? chartSelection = null,Object? chartData = null,}) {
  return _then(_SummaryState(
totalDrunk: null == totalDrunk ? _self.totalDrunk : totalDrunk // ignore: cast_nullable_to_non_nullable
as Water,dailyAverage: null == dailyAverage ? _self.dailyAverage : dailyAverage // ignore: cast_nullable_to_non_nullable
as Water,streak: null == streak ? _self.streak : streak // ignore: cast_nullable_to_non_nullable
as int,unitSystem: null == unitSystem ? _self.unitSystem : unitSystem // ignore: cast_nullable_to_non_nullable
as UnitSystem,chartSelection: null == chartSelection ? _self.chartSelection : chartSelection // ignore: cast_nullable_to_non_nullable
as ChartSelection,chartData: null == chartData ? _self._chartData : chartData // ignore: cast_nullable_to_non_nullable
as List<Map<String, dynamic>>,
  ));
}


}

// dart format on
