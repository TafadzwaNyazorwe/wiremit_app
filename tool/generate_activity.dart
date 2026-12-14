import 'dart:convert';
import 'dart:io';
import 'dart:math';

void main() {
  final random = Random(4417);
  const firstNames = [
    'Tariro',
    'Tendai',
    'Chipo',
    'Farai',
    'Nyasha',
    'Tatenda',
    'Rutendo',
    'Kudzai',
    'Thandiwe',
    'Sibusiso',
    'Nokuthula',
    'Blessing',
    'Tapiwa',
    'Rufaro',
    'Simba',
    'Anesu',
  ];
  const lastInitials = ['M', 'C', 'N', 'S', 'D', 'G', 'K', 'Z'];
  const merchants = [
    'ZESA Tokens',
    'TelOne Broadband',
    'OK Zimbabwe',
    'TM Pick n Pay',
    'Econet Airtime',
    'City of Harare',
    'Greenwood Pharmacy',
    'Edgars Harare',
  ];
  const statuses = [
    'paid',
    'paid',
    'paid',
    'paid',
    'paid',
    'paid',
    'paid',
    'pending',
    'failed',
    'cancelled',
  ];
  final items = <Map<String, Object>>[
    {
      'id': 'act_0001',
      'name': 'Tariro M.',
      'amount_minor': 10000,
      'currency': 'USD',
      'direction': 'out',
      'status': 'pending',
      'minutes_ago': 89,
    },
  ];
  var minutes = 89;
  while (items.length < 1000) {
    minutes += 20 + random.nextInt(620);
    final merchant = random.nextInt(3) == 0;
    final incoming = !merchant && random.nextInt(5) == 0;
    items.add({
      'id': 'act_${(items.length + 1).toString().padLeft(4, '0')}',
      'name': merchant
          ? merchants[random.nextInt(merchants.length)]
          : '${firstNames[random.nextInt(firstNames.length)]} '
                '${lastInitials[random.nextInt(lastInitials.length)]}.',
      'amount_minor': merchant
          ? 200 + random.nextInt(14000)
          : (1 + random.nextInt(60)) * 500,
      'currency': 'USD',
      'direction': incoming ? 'in' : 'out',
      'status': minutes > 10080 && random.nextInt(8) > 0
          ? 'paid'
          : statuses[random.nextInt(statuses.length)],
      'minutes_ago': minutes,
    });
  }
  File('assets/data/activity.json').writeAsStringSync(
    '${const JsonEncoder.withIndent(' ').convert({'items': items})}\n',
  );
}
