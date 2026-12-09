import 'package:equatable/equatable.dart';

class BookingNotification extends Equatable {
  const BookingNotification({
    required this.eventId,
    required this.bookingId,
    required this.userId,
    required this.kind,
    this.settlementId,
    this.admissionId,
    this.ticketId,
    this.title,
    this.body,
  });
  final String eventId, bookingId, userId, kind;
  final String? settlementId, admissionId, ticketId;
  bool get cashCollection => kind == 'staff_cash_collected';
  bool get callWallet => walletKinds.contains(kind);
  static const walletKinds = ['call_wallet_low', 'call_wallet_empty'];

  /// An admin replied to, or changed the status of, the user's support request.
  bool get support => supportKinds.contains(kind);
  static const supportKinds = ['support_reply', 'support_status'];

  /// A subscription's monthly fee is due today.
  bool get subscriptionFee => kind == 'subscription_fee_due';
  String get route => support
      ? '/profile/support/$ticketId'
      : cashCollection
      ? '/payments'
      : subscriptionFee
      ? '/admissions/$admissionId'
      : callWallet
      ? '/profile/agent-calls/wallet'
      : '/booking/$bookingId';
  final String? title, body;
  static final _uuid = RegExp(
    r'^[a-fA-F0-9]{8}-[a-fA-F0-9]{4}-[a-fA-F0-9]{4}-[a-fA-F0-9]{4}-[a-fA-F0-9]{12}$',
  );
  static BookingNotification? fromData(
    Map<String, dynamic> data, {
    String? title,
    String? body,
  }) {
    final event = data['event_id'],
        booking = data['booking_id'],
        user = data['recipient_user_id'],
        kind = data['event_type'];
    final settlement = data['settlement_id'],
        admission = data['admission_id'],
        ticket = data['ticket_id'];
    final cash = kind == 'staff_cash_collected',
        fee = kind == 'subscription_fee_due',
        wallet = walletKinds.contains(kind),
        help = supportKinds.contains(kind);
    if (event is! String ||
        !_uuid.hasMatch(event) ||
        (help
            ? ticket is! String || !_uuid.hasMatch(ticket)
            : cash
            ? settlement is! String || !_uuid.hasMatch(settlement)
            : fee
            ? admission is! String || !_uuid.hasMatch(admission)
            : !wallet && (booking is! String || !_uuid.hasMatch(booking))) ||
        user is! String ||
        user.isEmpty ||
        !const [
          'created',
          'cancelled',
          'rescheduled',
          'staff_cash_collected',
          'subscription_fee_due',
          ...walletKinds,
          ...supportKinds,
        ].contains(kind)) {
      return null;
    }
    return BookingNotification(
      eventId: event,
      bookingId: cash || fee || wallet || help ? '' : booking as String,
      settlementId: cash ? settlement as String : null,
      admissionId: fee ? admission as String : null,
      ticketId: help ? ticket as String : null,
      userId: user,
      kind: kind as String,
      title: title,
      body: body,
    );
  }

  Map<String, String> toData() => {
    'event_id': eventId,
    if (cashCollection) 'settlement_id': settlementId!,
    if (subscriptionFee) 'admission_id': admissionId!,
    if (support) 'ticket_id': ticketId!,
    if (!cashCollection && !subscriptionFee && !callWallet && !support)
      'booking_id': bookingId,
    'recipient_user_id': userId,
    'event_type': kind,
  };
  @override
  List<Object?> get props => [
    eventId,
    bookingId,
    userId,
    kind,
    settlementId,
    admissionId,
    ticketId,
    title,
    body,
  ];
}
