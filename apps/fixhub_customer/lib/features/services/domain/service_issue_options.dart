/// Maps a service or category to relevant, service-specific common issue tags.
class ServiceIssueOptions {
  ServiceIssueOptions._();

  static const List<String> _defaultIssues = [
    'Not working properly',
    'Unusual noise or vibration',
    'Leakage or physical damage',
    'Power / connection issue',
    'Installation or replacement',
    'General inspection / servicing',
  ];

  static const List<_IssueRule> _serviceRules = [
    _IssueRule(
      keywords: ['fan'],
      issues: [
        'Fan not spinning',
        'Slow speed / capacitor issue',
        'Wobbling or vibrating',
        'Humming / grinding noise',
        'Regulator not working',
        'New fan installation',
      ],
    ),
    _IssueRule(
      keywords: ['switch', 'socket', 'plug'],
      issues: [
        'Switch not working',
        'Loose or sparking socket',
        'Burnt switchboard',
        'No power in socket',
        'New switchboard / socket installation',
        'Earthing / shock issue',
      ],
    ),
    _IssueRule(
      keywords: ['wiring', 'wire', 'rewiring'],
      issues: [
        'Short circuit / tripping',
        'Exposed or damaged wire',
        'Burning smell from wiring',
        'No power in room / circuit',
        'New wiring / extension',
        'Concealed wiring fault',
      ],
    ),
    _IssueRule(
      keywords: ['mcb', 'fuse', 'breaker'],
      issues: [
        'MCB tripping repeatedly',
        'Fuse blown / no power',
        'Main switch / DB issue',
        'Overload or short circuit',
        'MCB / RCCB replacement',
        'Sparking in distribution box',
      ],
    ),
    _IssueRule(
      keywords: ['light', 'lamp', 'led', 'tube', 'bulb', 'chandelier'],
      issues: [
        'Light not turning on',
        'Flickering or dim light',
        'Tube light / choke issue',
        'New LED / fixture installation',
        'Loose holder or connection',
        'Chandelier / fancy light fitting',
      ],
    ),
    _IssueRule(
      keywords: ['inverter', 'stabilizer', 'ups', 'battery'],
      issues: [
        'Inverter not charging',
        'No backup on power cut',
        'Continuous beeping / overload',
        'Stabilizer voltage fluctuation',
        'Battery water / terminal issue',
        'New inverter installation',
      ],
    ),
  ];

  static const List<_IssueRule> _categoryRules = [
    _IssueRule(
      keywords: ['ac', 'air conditioner', 'hvac'],
      issues: [
        'Low cooling',
        'Water dripping from indoor unit',
        'AC not turning on',
        'Unusual noise or vibration',
        'Gas refill / servicing',
        'Remote / PCB issue',
      ],
    ),
    _IssueRule(
      keywords: ['plumb', 'pipe', 'tap', 'drain', 'toilet', 'sink'],
      issues: [
        'Tap or pipe leakage',
        'Low water pressure',
        'Blocked drain / sink',
        'Flush tank not working',
        'Motor / pump issue',
        'New fixture installation',
      ],
    ),
    _IssueRule(
      keywords: ['clean'],
      issues: [
        'Deep home cleaning',
        'Bathroom / kitchen stain removal',
        'Sofa / carpet cleaning',
        'Post-renovation cleanup',
        'Balcony / window cleaning',
        'Water tank cleaning',
      ],
    ),
    _IssueRule(
      keywords: ['paint'],
      issues: [
        'Wall dampness / peeling',
        'Full room repainting',
        'Touch-up & crack filling',
        'Waterproofing',
        'Exterior wall painting',
        'Wood / metal polish',
      ],
    ),
    _IssueRule(
      keywords: ['carpent', 'wood', 'furniture', 'door'],
      issues: [
        'Door lock / hinge repair',
        'Loose cabinet / drawer',
        'Furniture assembly',
        'Wood swelling / alignment',
        'Shelf / curtain rod mounting',
        'Custom woodwork',
      ],
    ),
    _IssueRule(
      keywords: ['appliance', 'washing', 'fridge', 'refrigerator', 'microwave', 'geyser'],
      issues: [
        'Appliance not turning on',
        'Not cooling / heating properly',
        'Water leakage',
        'Loud noise or vibration',
        'Error code on display',
        'Door / seal issue',
      ],
    ),
    _IssueRule(
      keywords: ['electric'],
      issues: [
        'No power / tripping',
        'Sparking or burning smell',
        'Wiring / switch fault',
        'Appliance point issue',
        'Earthing / voltage issue',
        'New installation',
      ],
    ),
  ];

  /// Returns issue options tailored to the given service [slug], [serviceName],
  /// and optional [categoryName].
  static List<String> forService({
    String? slug,
    String? serviceName,
    String? categoryName,
  }) {
    final serviceHaystack = '${slug ?? ''} ${serviceName ?? ''}'.toLowerCase();
    for (final rule in _serviceRules) {
      if (rule.matches(serviceHaystack)) {
        return rule.issues;
      }
    }

    final fullHaystack = '$serviceHaystack ${categoryName ?? ''}'.toLowerCase();
    for (final rule in _categoryRules) {
      if (rule.matches(fullHaystack)) {
        return rule.issues;
      }
    }

    return _defaultIssues;
  }
}

class _IssueRule {
  const _IssueRule({required this.keywords, required this.issues});

  final List<String> keywords;
  final List<String> issues;

  bool matches(String haystack) => keywords.any(haystack.contains);
}
