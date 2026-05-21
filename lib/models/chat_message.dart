import 'package:cloud_firestore/cloud_firestore.dart';

class ChatMessage {
  ChatMessage({
    required this.senderId,
    required this.senderEmail,
    required this.text,
    required this.timestamp,
    this.reference,
  });

  final String senderId;
  final String senderEmail;
  final String text;
  final DateTime timestamp;
  final DocumentReference? reference;

  factory ChatMessage.fromJson(Map<dynamic, dynamic> json) {
    return ChatMessage(
      senderId: (json['senderId'] ?? '') as String,
      senderEmail: (json['senderEmail'] ?? '') as String,
      text: (json['text'] ?? '') as String,
      timestamp: (json['timestamp'] as Timestamp).toDate(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'senderId': senderId,
      'senderEmail': senderEmail,
      'text': text,
      'timestamp': Timestamp.fromDate(timestamp),
    };
  }

  factory ChatMessage.fromSnapshot(DocumentSnapshot snapshot) {
    return ChatMessage.fromJson(snapshot.data() as Map<dynamic, dynamic>)
        .copyWith(reference: snapshot.reference);
  }

  ChatMessage copyWith({DocumentReference? reference}) {
    return ChatMessage(
      senderId: senderId,
      senderEmail: senderEmail,
      text: text,
      timestamp: timestamp,
      reference: reference ?? this.reference,
    );
  }
}

