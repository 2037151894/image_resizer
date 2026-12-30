/// 预设常用尺寸模型
class PresetSize {
  final String name;
  final int width;
  final int height;

  const PresetSize({
    required this.name,
    required this.width,
    required this.height,
  });

  @override
  String toString() => '$name (${width}x$height)';
}

/// 预设尺寸集合
const List<PresetSize> kPresetSizes = [
  // 通用社交
  PresetSize(name: '朋友圈方图', width: 1080, height: 1080),
  PresetSize(name: '朋友圈横幅', width: 1080, height: 608),
  PresetSize(name: '微博配图', width: 1080, height: 1080),
  PresetSize(name: '小红书封面', width: 1080, height: 1440),
  PresetSize(name: '抖音封面', width: 1080, height: 1920),

  // 证件照
  PresetSize(name: '一寸证件照', width: 295, height: 413),
  PresetSize(name: '二寸证件照', width: 413, height: 579),
  PresetSize(name: '小一寸', width: 260, height: 390),

  // 电商
  PresetSize(name: '淘宝主图', width: 800, height: 800),
  PresetSize(name: '京东主图', width: 800, height: 800),
  PresetSize(name: '商品详情图', width: 750, height: 1000),

  // 屏幕
  PresetSize(name: '手机壁纸', width: 1080, height: 2340),
  PresetSize(name: '桌面壁纸', width: 1920, height: 1080),
  PresetSize(name: '4K壁纸', width: 3840, height: 2160),
];
