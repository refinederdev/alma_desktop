/// Content-free inbox events signal that cached deal data needs reauthorization.
class InboxVisibilityChange {
  const InboxVisibilityChange(this.dealId);
  final int? dealId;

  static InboxVisibilityChange? parse(Map<String, dynamic> data) {
    if (data['deal'] != null) return null;
    if (data['action_type'] == 'visibility_changed') {
      return const InboxVisibilityChange(null);
    }
    final id = data['deal_id'];
    if (data['action_type'] == 'transferred' && id is int) {
      return InboxVisibilityChange(id);
    }
    return null;
  }
}
