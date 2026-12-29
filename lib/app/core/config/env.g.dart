// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'env.dart';

// **************************************************************************
// EnviedGenerator
// **************************************************************************

// coverage:ignore-file
// ignore_for_file: type=lint
// generated_from: .env
final class _Env {
  static const List<int> _enviedkeybaseUrl = <int>[
    48217580,
    2105825205,
    2346605461,
    598593733,
    342139854,
    1264403205,
    1336679485,
    2718651926,
    29001547,
    3292182848,
    1232802311,
    2531278528,
    4125057920,
    3475658255,
    56647471,
    2285126748,
    1118170240,
    159373594,
    4236935575,
    3536597887,
    1896606618,
    2030075935,
    1297470365,
    973417224,
  ];

  static const List<int> _envieddatabaseUrl = <int>[
    48217476,
    2105825217,
    2346605537,
    598593717,
    342139892,
    1264403242,
    1336679442,
    2718651943,
    29001586,
    3292182898,
    1232802345,
    2531278577,
    4125057974,
    3475658295,
    56647425,
    2285126765,
    1118170286,
    159373611,
    4236935586,
    3536597829,
    1896606626,
    2030075951,
    1297470381,
    973417272,
  ];

  static final String baseUrl = String.fromCharCodes(
    List<int>.generate(
      _envieddatabaseUrl.length,
      (int i) => i,
      growable: false,
    ).map((int i) => _envieddatabaseUrl[i] ^ _enviedkeybaseUrl[i]),
  );

  static const List<int> _enviedkeycertPinSha256 = <int>[];

  static const List<int> _envieddatacertPinSha256 = <int>[];

  static final String certPinSha256 = String.fromCharCodes(
    List<int>.generate(
      _envieddatacertPinSha256.length,
      (int i) => i,
      growable: false,
    ).map((int i) => _envieddatacertPinSha256[i] ^ _enviedkeycertPinSha256[i]),
  );

  static final bool _enviedkeyallowInsecureBaseUrl = true;

  static final bool allowInsecureBaseUrl =
      _enviedkeyallowInsecureBaseUrl ^ false;
}
