import 'dart:convert';
import 'dart:math';
import 'dart:typed_data';
import 'package:crypto/crypto.dart';

class DeviceToken {
final String rawToken;
final String tokenHash;
final DateTime createdAt;

const DeviceToken({
required this.rawToken,
required this.tokenHash,
required this.createdAt,
});

factory DeviceToken.generate({DateTime? createdAt}) {
final random = Random.secure();
final bytes = Uint8List.fromList(
  List<int>.generate(32, (_) => random.nextInt(256)),
);
final raw = base64UrlEncode(bytes);
final hash = sha256.convert(utf8.encode(raw)).toString();
return DeviceToken(
  rawToken: raw,
  tokenHash: hash,
  createdAt: createdAt ?? DateTime.now().toUtc(),
);
}

Map<String, dynamic> toJson() => {
    'rawToken': rawToken,
    'tokenHash': tokenHash,
    'createdAt': createdAt.toIso8601String(),
  };

factory DeviceToken.fromJson(Map<String, dynamic> json) => DeviceToken(
    rawToken: json['rawToken'] as String,
    tokenHash: json['tokenHash'] as String,
    createdAt: DateTime.parse(json['createdAt'] as String),
  );
}