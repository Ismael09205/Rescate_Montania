import 'package:dio/dio.dart';

import 'network_config.dart';

/// Cliente HTTP para la API de clima, con los timeouts de [NetworkConfig].
Dio createDio() => Dio(
  BaseOptions(
    connectTimeout: NetworkConfig.httpConnectTimeout,
    receiveTimeout: NetworkConfig.httpReceiveTimeout,
    sendTimeout: NetworkConfig.httpSendTimeout,
  ),
);
