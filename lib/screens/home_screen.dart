import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:image/image.dart' as img;
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import 'package:gal/gal.dart';
import '../models/preset_size.dart';
import '../widgets/resize_controls.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final ImagePicker _picker = ImagePicker();
  XFile? _pickedImage;
  img.Image? _decodedImage;

  int _targetWidth = 0;
  int _targetHeight = 0;
  int _quality = 90;
  bool _keepAspectRatio = true;
  bool _isProcessing = false;
  String? _outputInfo;

  /// 最近一次导出的图片文件路径，用于保存到相册 / 分享
  String? _lastOutputPath;

  /// 选择图片（相册或相机）
  Future<void> _pickImage(ImageSource source) async {
    try {
      final XFile? image = await _picker.pickImage(source: source);
      if (image == null) return;

      final bytes = await image.readAsBytes();
      final decoded = img.decodeImage(bytes);
      if (decoded == null) {
        _showError('无法解析该图片文件');
        return;
      }

      setState(() {
        _pickedImage = image;
        _decodedImage = decoded;
        _targetWidth = decoded.width;
        _targetHeight = decoded.height;
        _outputInfo = null;
        _lastOutputPath = null;
      });
    } catch (e) {
      _showError('选择图片失败：$e');
    }
  }

  /// 应用预设尺寸
  void _applyPreset(PresetSize preset) {
    setState(() {
      _targetWidth = preset.width;
      _targetHeight = preset.height;
    });
  }

  /// 更新宽高（根据是否保持比例）
  void _updateWidth(int w) {
    setState(() {
      _targetWidth = w;
      if (_keepAspectRatio && _decodedImage != null && _decodedImage!.width > 0) {
        final ratio = _decodedImage!.height / _decodedImage!.width;
        _targetHeight = (w * ratio).round();
      }
    });
  }

  void _updateHeight(int h) {
    setState(() {
      _targetHeight = h;
      if (_keepAspectRatio && _decodedImage != null && _decodedImage!.height > 0) {
        final ratio = _decodedImage!.width / _decodedImage!.height;
        _targetWidth = (h * ratio).round();
      }
    });
  }

  /// 执行图片缩放并导出
  Future<void> _resizeAndExport() async {
    if (_decodedImage == null || _pickedImage == null) {
      _showError('请先选择图片');
      return;
    }
    if (_targetWidth <= 0 || _targetHeight <= 0) {
      _showError('宽高必须大于 0');
      return;
    }

    setState(() => _isProcessing = true);
    try {
      final resized = img.copyResize(
        _decodedImage!,
        width: _targetWidth,
        height: _targetHeight,
        interpolation: img.Interpolation.average,
      );

      final jpgBytes = img.encodeJpg(resized, quality: _quality);

      // 保存到临时目录
      final tempDir = await getTemporaryDirectory();
      final ts = DateTime.now().millisecondsSinceEpoch;
      final outputPath = '${tempDir.path}/resized_${_targetWidth}x$_targetHeight\_$ts.jpg';
      final file = File(outputPath);
      await file.writeAsBytes(jpgBytes, flush: true);

      final kb = (jpgBytes.length / 1024).toStringAsFixed(1);
      setState(() {
        _outputInfo = '输出：${resized.width}x${resized.height}  画质$_quality%  大小${kb}KB';
        _lastOutputPath = outputPath;
        _isProcessing = false;
      });

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('处理完成，可保存到相册或分享')),
        );
      }
    } catch (e) {
      setState(() => _isProcessing = false);
      _showError('处理失败：$e');
    }
  }

  /// 保存导出的图片到系统相册
  Future<void> _saveToGallery() async {
    final path = _lastOutputPath;
    if (path == null) {
      _showError('请先点击"调整并导出"处理图片');
      return;
    }
    try {
      // 检查并请求相册写入权限
      final hasAccess = await Gal.hasAccess(toAlbum: true);
      if (!hasAccess) {
        final granted = await Gal.requestAccess(toAlbum: true);
        if (!granted) {
          _showError('相册权限被拒绝，无法保存');
          return;
        }
      }
      await Gal.putImage(path, album: '图片分辨率调整');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('已保存到系统相册（相册名：图片分辨率调整）')),
        );
      }
    } on GalException catch (e) {
      _showError('保存失败：${e.type.message}');
    } catch (e) {
      _showError('保存失败：$e');
    }
  }

  /// 分享导出的图片
  Future<void> _shareOutput() async {
    final path = _lastOutputPath;
    if (path == null) {
      _showError('请先点击"调整并导出"处理图片');
      return;
    }
    try {
      await Share.shareXFiles(
        [XFile(path)],
        text: '图片已调整为 ${_targetWidth}x$_targetHeight',
      );
    } catch (e) {
      _showError('分享失败：$e');
    }
  }

  void _showError(String msg) {
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('图片分辨率调整'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _buildImagePreview(),
            const SizedBox(height: 16),
            if (_decodedImage != null) ...[
              ResizeControls(
                originalWidth: _decodedImage!.width,
                originalHeight: _decodedImage!.height,
                targetWidth: _targetWidth,
                targetHeight: _targetHeight,
                quality: _quality,
                keepAspectRatio: _keepAspectRatio,
                onWidthChanged: _updateWidth,
                onHeightChanged: _updateHeight,
                onQualityChanged: (q) => setState(() => _quality = q),
                onAspectRatioChanged: (v) => setState(() {
                  _keepAspectRatio = v;
                  if (v) {
                    _targetWidth = _decodedImage!.width;
                    _targetHeight = _decodedImage!.height;
                  }
                }),
                onApplyPreset: _applyPreset,
              ),
              const SizedBox(height: 16),
              _buildActionButtons(),
            ] else
              _buildPickButtons(),
          ],
        ),
      ),
    );
  }

  Widget _buildImagePreview() {
    return Container(
      height: 280,
      decoration: BoxDecoration(
        color: Colors.grey.shade100,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.shade300),
      ),
      child: _pickedImage != null
          ? ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: Image.file(
                File(_pickedImage!.path),
                fit: BoxFit.contain,
              ),
            )
          : const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.image, size: 64, color: Colors.grey),
                  SizedBox(height: 8),
                  Text('请选择一张图片开始', style: TextStyle(color: Colors.grey)),
                ],
              ),
            ),
    );
  }

  Widget _buildPickButtons() {
    return Column(
      children: [
        ElevatedButton.icon(
          onPressed: () => _pickImage(ImageSource.gallery),
          icon: const Icon(Icons.photo_library),
          label: const Text('从相册选择'),
          style: ElevatedButton.styleFrom(minimumSize: const Size.fromHeight(48)),
        ),
        const SizedBox(height: 12),
        OutlinedButton.icon(
          onPressed: () => _pickImage(ImageSource.camera),
          icon: const Icon(Icons.camera_alt),
          label: const Text('拍照'),
          style: OutlinedButton.styleFrom(minimumSize: const Size.fromHeight(48)),
        ),
      ],
    );
  }

  Widget _buildActionButtons() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (_outputInfo != null)
          Container(
            padding: const EdgeInsets.all(12),
            margin: const EdgeInsets.only(bottom: 12),
            decoration: BoxDecoration(
              color: Colors.green.shade50,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(_outputInfo!, style: TextStyle(color: Colors.green.shade800)),
          ),
        Row(
          children: [
            Expanded(
              child: ElevatedButton.icon(
                onPressed: _isProcessing ? null : _resizeAndExport,
                icon: _isProcessing
                    ? const SizedBox(
                        width: 20, height: 20,
                        child: CircularProgressIndicator(strokeWidth: 2))
                    : const Icon(Icons.transform),
                label: Text(_isProcessing ? '处理中...' : '调整并导出'),
                style: ElevatedButton.styleFrom(minimumSize: const Size.fromHeight(48)),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: OutlinedButton.icon(
                onPressed: () => _pickImage(ImageSource.gallery),
                icon: const Icon(Icons.refresh),
                label: const Text('重新选图'),
                style: OutlinedButton.styleFrom(minimumSize: const Size.fromHeight(48)),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        ElevatedButton.icon(
          onPressed: _saveToGallery,
          icon: const Icon(Icons.save_alt),
          label: const Text('保存到相册'),
          style: ElevatedButton.styleFrom(
            minimumSize: const Size.fromHeight(48),
            backgroundColor: Colors.green,
            foregroundColor: Colors.white,
          ),
        ),
        const SizedBox(height: 12),
        OutlinedButton.icon(
          onPressed: _shareOutput,
          icon: const Icon(Icons.share),
          label: const Text('分享导出结果'),
          style: OutlinedButton.styleFrom(minimumSize: const Size.fromHeight(48)),
        ),
      ],
    );
  }
}
