import 'dart:html' as html;

void downloadRelease(String path) {
  final anchor = html.AnchorElement(href: path)
    ..download = path.split('/').last
    ..style.display = 'none';
  html.document.body?.children.add(anchor);
  anchor.click();
  anchor.remove();
}
