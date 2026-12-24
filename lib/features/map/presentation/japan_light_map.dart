import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import '../../../core/theme/app_palette.dart';

class JapanLightMap extends StatefulWidget {
  const JapanLightMap({
    super.key,
    required this.markers,
    this.overlayMarkers = const [],
    this.onMapTap,
  });

  final List<Marker> markers;

  /// 吹き出しなど、灯りより手前に出すもの
  final List<Marker> overlayMarkers;

  /// 地図の何もない場所をタップしたとき
  final VoidCallback? onMapTap;

  @override
  State<JapanLightMap> createState() => _JapanLightMapState();
}

class _JapanLightMapState extends State<JapanLightMap> {
  late final _options = MapOptions(
    initialCenter: const LatLng(36.2048, 138.2529),
    initialZoom: 5.2,
    minZoom: 3.5,
    maxZoom: 12,
    onTap: (_, _) => widget.onMapTap?.call(), // 最新の callback を呼ぶ
  );

  static final _cartoKey = dotenv.env['CARTO_API_KEY'] ?? '';

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    final p = AppPalette.of(context);
    return ColoredBox(
      color: p.background,
      child: FlutterMap(
        options: _options,
        children: [
          // ライト/ダークを切り替えると再読み込みでカクつくため、両方を
          // 常駐させて不透明度だけをクロスフェードさせ、テーマ切替と
          // 足並みを揃える。CARTOのPositron/Dark Matterで統一しつつ、
          // タイル自体はニュートラルな色味なので、アプリの背景色で
          // 色かぶせしてトーンを合わせている
          AnimatedOpacity(
            opacity: dark ? 0 : 1,
            duration: const Duration(milliseconds: 350),
            curve: Curves.easeInOut,
            child: ColorFiltered(
              colorFilter: ColorFilter.mode(p.background, BlendMode.color),
              child: TileLayer(
                urlTemplate:
                    'https://{s}.basemaps.cartocdn.com/light_all/{z}/{x}/{y}{r}.png?key=$_cartoKey',
                subdomains: const ['a', 'b', 'c', 'd'],
                userAgentPackageName: 'com.yorunohikari.app',
              ),
            ),
          ),
          AnimatedOpacity(
            opacity: dark ? 1 : 0,
            duration: const Duration(milliseconds: 350),
            curve: Curves.easeInOut,
            child: ColorFiltered(
              colorFilter: ColorFilter.mode(p.background, BlendMode.color),
              child: TileLayer(
                urlTemplate:
                    'https://{s}.basemaps.cartocdn.com/dark_all/{z}/{x}/{y}{r}.png?key=$_cartoKey',
                subdomains: const ['a', 'b', 'c', 'd'],
                userAgentPackageName: 'com.yorunohikari.app',
              ),
            ),
          ),
          MarkerLayer(markers: widget.markers),
          MarkerLayer(markers: widget.overlayMarkers), // 吹き出しは最前面
        ],
      ),
    );
  }
}
