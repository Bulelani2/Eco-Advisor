// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'transaction.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

T _$identity<T>(T value) => value;

final _privateConstructorUsedError = UnsupportedError(
    'It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#adding-getters-and-methods-to-our-models');

Transaction _$TransactionFromJson(Map<String, dynamic> json) {
  return _Transaction.fromJson(json);
}

/// @nodoc
mixin _$Transaction {
  @HiveField(0)
  String get id => throw _privateConstructorUsedError;
  @HiveField(1)
  String get traderId =>
      throw _privateConstructorUsedError; // Note: We link to a product by name/ID for simplicity here
  @HiveField(2)
  String get productName => throw _privateConstructorUsedError;
  @HiveField(3)
  int get quantity => throw _privateConstructorUsedError;
  @HiveField(4)
  TransactionType get type => throw _privateConstructorUsedError;
  @HiveField(5)
  double? get pricePerUnit => throw _privateConstructorUsedError;
  @HiveField(6)
  DateTime get timestamp => throw _privateConstructorUsedError;
  @HiveField(7)
  bool get isSynced => throw _privateConstructorUsedError;
  @HiveField(8)
  String get unit => throw _privateConstructorUsedError;

  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;
  @JsonKey(ignore: true)
  $TransactionCopyWith<Transaction> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $TransactionCopyWith<$Res> {
  factory $TransactionCopyWith(
          Transaction value, $Res Function(Transaction) then) =
      _$TransactionCopyWithImpl<$Res, Transaction>;
  @useResult
  $Res call(
      {@HiveField(0) String id,
      @HiveField(1) String traderId,
      @HiveField(2) String productName,
      @HiveField(3) int quantity,
      @HiveField(4) TransactionType type,
      @HiveField(5) double? pricePerUnit,
      @HiveField(6) DateTime timestamp,
      @HiveField(7) bool isSynced,
      @HiveField(8) String unit});
}

/// @nodoc
class _$TransactionCopyWithImpl<$Res, $Val extends Transaction>
    implements $TransactionCopyWith<$Res> {
  _$TransactionCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? traderId = null,
    Object? productName = null,
    Object? quantity = null,
    Object? type = null,
    Object? pricePerUnit = freezed,
    Object? timestamp = null,
    Object? isSynced = null,
    Object? unit = null,
  }) {
    return _then(_value.copyWith(
      id: null == id
          ? _value.id
          : id // ignore: cast_nullable_to_non_nullable
              as String,
      traderId: null == traderId
          ? _value.traderId
          : traderId // ignore: cast_nullable_to_non_nullable
              as String,
      productName: null == productName
          ? _value.productName
          : productName // ignore: cast_nullable_to_non_nullable
              as String,
      quantity: null == quantity
          ? _value.quantity
          : quantity // ignore: cast_nullable_to_non_nullable
              as int,
      type: null == type
          ? _value.type
          : type // ignore: cast_nullable_to_non_nullable
              as TransactionType,
      pricePerUnit: freezed == pricePerUnit
          ? _value.pricePerUnit
          : pricePerUnit // ignore: cast_nullable_to_non_nullable
              as double?,
      timestamp: null == timestamp
          ? _value.timestamp
          : timestamp // ignore: cast_nullable_to_non_nullable
              as DateTime,
      isSynced: null == isSynced
          ? _value.isSynced
          : isSynced // ignore: cast_nullable_to_non_nullable
              as bool,
      unit: null == unit
          ? _value.unit
          : unit // ignore: cast_nullable_to_non_nullable
              as String,
    ) as $Val);
  }
}

/// @nodoc
abstract class _$$TransactionImplCopyWith<$Res>
    implements $TransactionCopyWith<$Res> {
  factory _$$TransactionImplCopyWith(
          _$TransactionImpl value, $Res Function(_$TransactionImpl) then) =
      __$$TransactionImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call(
      {@HiveField(0) String id,
      @HiveField(1) String traderId,
      @HiveField(2) String productName,
      @HiveField(3) int quantity,
      @HiveField(4) TransactionType type,
      @HiveField(5) double? pricePerUnit,
      @HiveField(6) DateTime timestamp,
      @HiveField(7) bool isSynced,
      @HiveField(8) String unit});
}

/// @nodoc
class __$$TransactionImplCopyWithImpl<$Res>
    extends _$TransactionCopyWithImpl<$Res, _$TransactionImpl>
    implements _$$TransactionImplCopyWith<$Res> {
  __$$TransactionImplCopyWithImpl(
      _$TransactionImpl _value, $Res Function(_$TransactionImpl) _then)
      : super(_value, _then);

  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? traderId = null,
    Object? productName = null,
    Object? quantity = null,
    Object? type = null,
    Object? pricePerUnit = freezed,
    Object? timestamp = null,
    Object? isSynced = null,
    Object? unit = null,
  }) {
    return _then(_$TransactionImpl(
      id: null == id
          ? _value.id
          : id // ignore: cast_nullable_to_non_nullable
              as String,
      traderId: null == traderId
          ? _value.traderId
          : traderId // ignore: cast_nullable_to_non_nullable
              as String,
      productName: null == productName
          ? _value.productName
          : productName // ignore: cast_nullable_to_non_nullable
              as String,
      quantity: null == quantity
          ? _value.quantity
          : quantity // ignore: cast_nullable_to_non_nullable
              as int,
      type: null == type
          ? _value.type
          : type // ignore: cast_nullable_to_non_nullable
              as TransactionType,
      pricePerUnit: freezed == pricePerUnit
          ? _value.pricePerUnit
          : pricePerUnit // ignore: cast_nullable_to_non_nullable
              as double?,
      timestamp: null == timestamp
          ? _value.timestamp
          : timestamp // ignore: cast_nullable_to_non_nullable
              as DateTime,
      isSynced: null == isSynced
          ? _value.isSynced
          : isSynced // ignore: cast_nullable_to_non_nullable
              as bool,
      unit: null == unit
          ? _value.unit
          : unit // ignore: cast_nullable_to_non_nullable
              as String,
    ));
  }
}

/// @nodoc
@JsonSerializable()
class _$TransactionImpl implements _Transaction {
  const _$TransactionImpl(
      {@HiveField(0) required this.id,
      @HiveField(1) required this.traderId,
      @HiveField(2) required this.productName,
      @HiveField(3) required this.quantity,
      @HiveField(4) required this.type,
      @HiveField(5) this.pricePerUnit,
      @HiveField(6) required this.timestamp,
      @HiveField(7) this.isSynced = false,
      @HiveField(8) this.unit = ''});

  factory _$TransactionImpl.fromJson(Map<String, dynamic> json) =>
      _$$TransactionImplFromJson(json);

  @override
  @HiveField(0)
  final String id;
  @override
  @HiveField(1)
  final String traderId;
// Note: We link to a product by name/ID for simplicity here
  @override
  @HiveField(2)
  final String productName;
  @override
  @HiveField(3)
  final int quantity;
  @override
  @HiveField(4)
  final TransactionType type;
  @override
  @HiveField(5)
  final double? pricePerUnit;
  @override
  @HiveField(6)
  final DateTime timestamp;
  @override
  @JsonKey()
  @HiveField(7)
  final bool isSynced;
  @override
  @JsonKey()
  @HiveField(8)
  final String unit;

  @override
  String toString() {
    return 'Transaction(id: $id, traderId: $traderId, productName: $productName, quantity: $quantity, type: $type, pricePerUnit: $pricePerUnit, timestamp: $timestamp, isSynced: $isSynced, unit: $unit)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$TransactionImpl &&
            (identical(other.id, id) || other.id == id) &&
            (identical(other.traderId, traderId) ||
                other.traderId == traderId) &&
            (identical(other.productName, productName) ||
                other.productName == productName) &&
            (identical(other.quantity, quantity) ||
                other.quantity == quantity) &&
            (identical(other.type, type) || other.type == type) &&
            (identical(other.pricePerUnit, pricePerUnit) ||
                other.pricePerUnit == pricePerUnit) &&
            (identical(other.timestamp, timestamp) ||
                other.timestamp == timestamp) &&
            (identical(other.isSynced, isSynced) ||
                other.isSynced == isSynced) &&
            (identical(other.unit, unit) || other.unit == unit));
  }

  @JsonKey(ignore: true)
  @override
  int get hashCode => Object.hash(runtimeType, id, traderId, productName,
      quantity, type, pricePerUnit, timestamp, isSynced, unit);

  @JsonKey(ignore: true)
  @override
  @pragma('vm:prefer-inline')
  _$$TransactionImplCopyWith<_$TransactionImpl> get copyWith =>
      __$$TransactionImplCopyWithImpl<_$TransactionImpl>(this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$$TransactionImplToJson(
      this,
    );
  }
}

abstract class _Transaction implements Transaction {
  const factory _Transaction(
      {@HiveField(0) required final String id,
      @HiveField(1) required final String traderId,
      @HiveField(2) required final String productName,
      @HiveField(3) required final int quantity,
      @HiveField(4) required final TransactionType type,
      @HiveField(5) final double? pricePerUnit,
      @HiveField(6) required final DateTime timestamp,
      @HiveField(7) final bool isSynced,
      @HiveField(8) final String unit}) = _$TransactionImpl;

  factory _Transaction.fromJson(Map<String, dynamic> json) =
      _$TransactionImpl.fromJson;

  @override
  @HiveField(0)
  String get id;
  @override
  @HiveField(1)
  String get traderId;
  @override // Note: We link to a product by name/ID for simplicity here
  @HiveField(2)
  String get productName;
  @override
  @HiveField(3)
  int get quantity;
  @override
  @HiveField(4)
  TransactionType get type;
  @override
  @HiveField(5)
  double? get pricePerUnit;
  @override
  @HiveField(6)
  DateTime get timestamp;
  @override
  @HiveField(7)
  bool get isSynced;
  @override
  @HiveField(8)
  String get unit;
  @override
  @JsonKey(ignore: true)
  _$$TransactionImplCopyWith<_$TransactionImpl> get copyWith =>
      throw _privateConstructorUsedError;
}
