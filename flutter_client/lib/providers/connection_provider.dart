import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:ats_integration_demo/models/ats_provider.dart';

class AtsConnectionState {
  final String? connectionId;
  final AtsProviderModel? provider;
  final bool connected;

  const AtsConnectionState({
    required this.connectionId,
    required this.provider,
    required this.connected,
  });

  AtsConnectionState copyWith({
    String? connectionId,
    AtsProviderModel? provider,
    bool? connected,
  }) {
    return AtsConnectionState(
      connectionId: connectionId ?? this.connectionId,
      provider: provider ?? this.provider,
      connected: connected ?? this.connected,
    );
  }

  static const empty =
      AtsConnectionState(connectionId: null, provider: null, connected: false);
}

final connectionProvider =
    StateProvider<AtsConnectionState>((ref) => AtsConnectionState.empty);
