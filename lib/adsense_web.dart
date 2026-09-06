import 'dart:html' as html;
import 'dart:ui_web' as ui_web;

import 'package:flutter/widgets.dart';

const _viewType = 'penny-petal-adsense-slot';
bool _registered = false;

class AdSenseSlot extends StatelessWidget {
  const AdSenseSlot({super.key});

  @override
  Widget build(BuildContext context) {
    if (!_registered) {
      ui_web.platformViewRegistry.registerViewFactory(_viewType, (viewId) {
        final ad = html.Element.tag('ins')
          ..className = 'adsbygoogle'
          ..setAttribute('style', 'display:block; min-height:50px; width:100%;')
          ..setAttribute('data-ad-client', 'ca-pub-9916432026134653')
          ..setAttribute('data-ad-slot', '1834219932')
          ..setAttribute('data-ad-format', 'auto')
          ..setAttribute('data-full-width-responsive', 'true');
        final container = html.DivElement()
          ..style.width = '100%'
          ..style.minHeight = '50px'
          ..children.add(ad);
        _requestAd(container);
        return container;
      });
      _registered = true;
    }
    return const HtmlElementView(viewType: _viewType);
  }

  void _requestAd(html.Element container) {
    final queue = html.ScriptElement()
      ..text = '(adsbygoogle = window.adsbygoogle || []).push({});';
    container.children.add(queue);
  }
}