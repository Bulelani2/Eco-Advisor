// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'transaction.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class TransactionAdapter extends TypeAdapter<Transaction> {
  @override
  final int typeId = 10;

  @override
  Transaction read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return Transaction(
      id: fields[0] as String,
      traderId: fields[1] as String,
      productName: fields[2] as String,
      quantity: fields[3] as int,
      type: fields[4] as TransactionType,
      pricePerUnit: fields[5] as double?,
      timestamp: fields[6] as DateTime,
      isSynced: fields[7] as bool,
      unit: fields[8] as String,
    );
  }

  @override
  void write(BinaryWriter writer, Transaction obj) {
    writer
      ..writeByte(9)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.traderId)
      ..writeByte(2)
      ..write(obj.productName)
      ..writeByte(3)
      ..write(obj.quantity)
      ..writeByte(4)
      ..write(obj.type)
      ..writeByte(5)
      ..write(obj.pricePerUnit)
      ..writeByte(6)
      ..write(obj.timestamp)
      ..writeByte(7)
      ..write(obj.isSynced)
      ..writeByte(8)
      ..write(obj.unit);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is TransactionAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}

class TransactionTypeAdapter extends TypeAdapter<TransactionType> {
  @override
  final int typeId = 3;

  @override
  TransactionType read(BinaryReader reader) {
    switch (reader.readByte()) {
      case 0:
        return TransactionType.stockIn;
      case 1:
        return TransactionType.sale;
      case 2:
        return TransactionType.spoilage;
      default:
        return TransactionType.stockIn;
    }
  }

  @override
  void write(BinaryWriter writer, TransactionType obj) {
    switch (obj) {
      case TransactionType.stockIn:
        writer.writeByte(0);
        break;
      case TransactionType.sale:
        writer.writeByte(1);
        break;
      case TransactionType.spoilage:
        writer.writeByte(2);
        break;
    }
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is TransactionTypeAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_$TransactionImpl _$$TransactionImplFromJson(Map<String, dynamic> json) =>
    _$TransactionImpl(
      id: json['id'] as String,
      traderId: json['traderId'] as String,
      productName: json['productName'] as String,
      quantity: (json['quantity'] as num).toInt(),
      type: $enumDecode(_$TransactionTypeEnumMap, json['type']),
      pricePerUnit: (json['pricePerUnit'] as num?)?.toDouble(),
      timestamp: DateTime.parse(json['timestamp'] as String),
      isSynced: json['isSynced'] as bool? ?? false,
      unit: json['unit'] as String? ?? '',
    );

Map<String, dynamic> _$$TransactionImplToJson(_$TransactionImpl instance) =>
    <String, dynamic>{
      'id': instance.id,
      'traderId': instance.traderId,
      'productName': instance.productName,
      'quantity': instance.quantity,
      'type': _$TransactionTypeEnumMap[instance.type]!,
      'pricePerUnit': instance.pricePerUnit,
      'timestamp': instance.timestamp.toIso8601String(),
      'isSynced': instance.isSynced,
      'unit': instance.unit,
    };

const _$TransactionTypeEnumMap = {
  TransactionType.stockIn: 'STOCK_IN',
  TransactionType.sale: 'SALE',
  TransactionType.spoilage: 'SPOILAGE',
};
