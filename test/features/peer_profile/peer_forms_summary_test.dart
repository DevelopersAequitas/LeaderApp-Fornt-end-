import 'package:flutter_test/flutter_test.dart';
import 'package:leaderapp/features/peer_profile/model/peer_profile_model.dart';
import 'package:leaderapp/features/peer_profile/presenter/peer_profile_presenter.dart';
import 'package:leaderapp/features/peers/model/peer_model.dart';

void main() {
  group('PeerFormSummaryModel.listFromJson', () {
    test('parses the forms-summary payload', () {
      final forms = PeerFormSummaryModel.listFromJson({
        'member_id': 'x',
        'total_submissions': 3,
        'forms': [
          {
            'key': 'visitor_registrations',
            'label': 'Register a Visitor',
            'total': 3,
            'pending': '1',
            'approved': 2,
            'rejected': 0,
            'other': 0,
            'scoring': '1 life on submit; 1,000 coins on approval',
          },
          {'key': '', 'label': 'Ignored'},
          'not a map',
        ],
      });

      expect(forms, hasLength(1));
      expect(forms.first.label, 'Register a Visitor');
      expect(forms.first.pending, 1);
      expect(forms.first.approved, 2);
      expect(forms.first.scoring, contains('coins on approval'));
    });

    test('returns empty for unexpected payloads', () {
      expect(PeerFormSummaryModel.listFromJson(null), isEmpty);
      expect(PeerFormSummaryModel.listFromJson({'forms': 'nope'}), isEmpty);
    });
  });

  test('Forms & Applications section shows only when the backend returned forms', () {
    const peer = PeerModel(
      id: 'p1',
      initials: 'PP',
      name: 'Test Peer',
      company: '',
      circle: '',
      location: '',
      tags: '',
      impactCount: 0,
      dealsFormatted: '₹0',
      coins: 0,
      attendance: '',
      status: 'Active',
    );

    const withoutForms = PeerProfileDetailModel();
    expect(
      PeerProfilePresenter.resolveVisibleSections(peer, withoutForms),
      isNot(contains(PeerProfileSection.forms)),
    );

    final withForms = withoutForms.copyWith(formsSummary: const [
      PeerFormSummaryModel(key: 'peer_recommendations', label: 'Recommend a Peer'),
    ]);
    expect(
      PeerProfilePresenter.resolveVisibleSections(peer, withForms),
      contains(PeerProfileSection.forms),
    );
  });
}
