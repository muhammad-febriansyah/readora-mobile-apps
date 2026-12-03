/// The signed-in reader (`GET /me`).
class AppUser {
  const AppUser({
    required this.id,
    required this.name,
    required this.email,
    this.avatarUrl,
    this.isEmailVerified = false,
    this.hasAcceptedCommunityRules = false,
    this.membershipName,
    this.membershipEndsAt,

    this.phone,
    this.address,
  });

  /// Throws a [FormatException] when the answer is not a user.
  factory AppUser.fromJson(Map<String, dynamic> json) {
    final id = json['id'];
    final name = json['name'];
    final email = json['email'];
    final avatarUrl = json['avatar_url'];
    final phone = json['phone'];
    final address = json['address'];
    final membership = json['membership'];
    final plan = membership is Map ? membership['plan'] : null;
    final planName = plan is Map ? plan['name'] : null;

    if (id is! int || name is! String || email is! String) {
      throw const FormatException('The user data is incomplete.');
    }

    return AppUser(
      id: id,
      name: name,
      email: email,
      avatarUrl: avatarUrl is String ? avatarUrl : null,
      isEmailVerified: json['is_email_verified'] == true,
      hasAcceptedCommunityRules: json['has_accepted_community_rules'] == true,
      membershipName: planName is String ? planName : null,
      membershipEndsAt: membership is Map ? DateTime.tryParse('${membership['ends_at']}')?.toLocal() : null,
      phone: phone is String ? phone : null,
      address: address is String ? address : null,
    );
  }

  final int id;
  final String name;
  final String email;
  final String? avatarUrl;
  final bool isEmailVerified;

  /// Asked once, before the first photo.
  final bool hasAcceptedCommunityRules;

  /// Null when the reader has no active membership.
  final String? membershipName;

  /// Null for a membership that never ends, or none.
  final DateTime? membershipEndsAt;

  final String? phone;
  final String? address;
}
