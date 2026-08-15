import 'dart:io';
import 'package:html/parser.dart' show parse;

void main() {
  final htmlString = File('financials.html').readAsStringSync();
  final document = parse(htmlString);

  // Example: Extract performance
  final titles = document.querySelectorAll('.titleText-m3lhS4g3');
  for (var title in titles) {
    print('Section: \${title.text}');
  }
}
