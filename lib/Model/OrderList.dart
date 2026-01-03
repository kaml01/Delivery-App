import 'package:crm_flutter/Model/ItemList.dart';

class OrderList {

  String? error;
  int? userId;
  int? id;
  int? orderId;
  String? custName;
  String? custMobile;
  String? zoneName;
  String? areaName;
  String? address;
  String? itemName;
  int? zoneId;
  int? areaId;
  int? stateId;
  int? totalPrice;
  int? totalQty;
  int? callerId;
  int? deliveryAssignId;
  String? insertedDate;
  String? callerName;
  String? itemTotalAmount;
  int? itemQty;

  List<ItemList>? itemList=[];

  OrderList({ this.error,
        this.userId,
        this.id,
        this.orderId,
        this.custName,
        this.custMobile,
        this.address,
        this.zoneName,
        this.zoneId,
        this.areaName,
        this.itemName,
        this.areaId,
        this.stateId,
        this.totalPrice,
        this.totalQty,
        this.callerId,
        this.deliveryAssignId,
        this.insertedDate,
        this.itemList,
        this.itemTotalAmount,
        this.callerName,
        this.itemQty});

  OrderList.fromJson(Map<String, dynamic> json) {
    error = json['error'];
    userId = json['userId'];
    id = json['id'];
    orderId = json['orderId'];
    custName = json['custName'];
    address = json['address'];
    custMobile = json['custMobile'];
    zoneName = json['zoneName'];
    areaName = json['areaName'];
    itemName = json['itemName'];
    zoneId = json['zoneId'];
    areaId = json['areaId'];
    stateId = json['stateId'];
    totalPrice = json['totalPrice'];
    totalQty = json['totalQty'];
    callerId = json['callerId'];
    deliveryAssignId = json['deliveryAssignId'];
    insertedDate = json['insertedDate'];
    itemTotalAmount = json['itemTotalAmount'];
    callerName = json['Caller_Name'];
    itemQty = json['itemQty'];

    if (json['ItemList'] != null) {
      itemList = <ItemList>[];
      json['ItemList'].forEach((v) {
        itemList!.add(new ItemList.fromJson(v));
      });
    }

  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['error'] = this.error;
    data['userId'] = this.userId;
    data['id'] = this.id;
    data['orderId'] = this.orderId;
    data['custName'] = this.custName;
    data['address'] = this.address;
    data['custMobile'] = this.custMobile;
    data['zoneId'] = this.zoneId;
    data['itemName'] = this.itemName;
    data['areaId'] = this.areaId;
    data['stateId'] = this.stateId;
    data['totalPrice'] = this.totalPrice;
    data['totalQty'] = this.totalQty;
    data['callerId'] = this.callerId;
    data['deliveryAssignId'] = this.deliveryAssignId;
    data['insertedDate'] = this.insertedDate;
    data['itemTotalAmount'] = this.itemTotalAmount;
    data['callerName'] = this.callerName;
    data['itemQty'] = this.itemQty;

    if (this.itemList != null) {
      data['ItemList'] = this.itemList!.map((v) => v.toJson()).toList();
    }

    return data;
  }
}
