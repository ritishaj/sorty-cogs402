import 'dart:ui_web' as ui_web;
import 'dart:html' as html;

void registerWebViews() {
  const mapEmbedUrl = 'https://www.google.com/maps/d/u/0/embed?ll=49.26109323073162%2C-123.13315022156513&z=13&mid=1WXXfq41FiZDKdUmWJeq09lVuv_wBK-Q';
  ui_web.platformViewRegistry.registerViewFactory(
    'map-iframe-$mapEmbedUrl',
    (int viewId) {
      final iframe = html.IFrameElement()
        ..src = mapEmbedUrl
        ..style.border = 'none'
        ..style.width = '100%'
        ..style.height = '100%'
        ..allowFullscreen = true;
      return iframe;
    },
  );
}
