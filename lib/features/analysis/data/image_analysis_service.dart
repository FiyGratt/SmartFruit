import 'dart:math';
import 'dart:typed_data';

import 'package:image/image.dart' as img;

import '../domain/tomato_analysis.dart';
import 'prediction_service.dart';

class ImageAnalysisService {
  TomatoAnalysis analyze(Uint8List bytes) {
    final decoded = img.decodeImage(bytes);
    if (decoded == null) {
      throw const ImageRejectedException('Unsupported image format. Try a JPG or PNG image.');
    }

    final source = decoded.width > 900 || decoded.height > 900
        ? img.copyResize(
            decoded,
            width: decoded.width >= decoded.height ? 900 : null,
            height: decoded.height > decoded.width ? 900 : null,
          )
        : decoded;

    var darkPixels = 0;
    var tomatoPixels = 0;
    var redSum = 0.0;
    var greenSum = 0.0;
    var blueSum = 0.0;
    var brightnessSum = 0.0;
    var brightnessSquared = 0.0;
    var darkTomatoPixels = 0;
    final total = source.width * source.height;

    for (var y = 0; y < source.height; y++) {
      for (var x = 0; x < source.width; x++) {
        final pixel = source.getPixel(x, y);
        final r = pixel.r.toDouble();
        final g = pixel.g.toDouble();
        final b = pixel.b.toDouble();
        final maxChannel = max(r, max(g, b));
        final minChannel = min(r, min(g, b));
        final brightness = (r + g + b) / 3;
        brightnessSum += brightness;
        brightnessSquared += brightness * brightness;
        if (brightness < 45) darkPixels++;

        final chroma = maxChannel - minChannel;
        final tomatoCandidate = brightness > 50 &&
            chroma > 22 &&
            (r > 80 || g > 85) &&
            r > b * 1.15 &&
            g > b * 0.75;

        if (tomatoCandidate) {
          tomatoPixels++;
          redSum += r;
          greenSum += g;
          blueSum += b;
          if (brightness < 80) darkTomatoPixels++;
        }
      }
    }

    final meanBrightness = brightnessSum / total;
    final variance = (brightnessSquared / total) - meanBrightness * meanBrightness;
    final contrast = sqrt(max(variance, 0));
    final darkRatio = darkPixels / total;
    final tomatoRatio = tomatoPixels / total;

    if (meanBrightness < 35) {
      throw const ImageRejectedException('Image is too dark. Add even lighting and try again.');
    }
    if (meanBrightness > 225) {
      throw const ImageRejectedException('Image is overexposed. Reduce glare and try again.');
    }
    if (contrast < 18) {
      throw const ImageRejectedException('Image has low contrast. Use a clear dark background.');
    }
    if (darkRatio < 0.08) {
      throw const ImageRejectedException('Dark background is not detected. Place the tomato on a dark background.');
    }
    if (tomatoPixels < 500 || tomatoRatio < 0.025) {
      throw const ImageRejectedException('Tomato area could not be isolated. Center one tomato in the frame.');
    }

    final meanRed = redSum / tomatoPixels;
    final meanGreen = greenSum / tomatoPixels;
    final meanBlue = blueSum / tomatoPixels;
    final darkTomatoRatio = darkTomatoPixels / tomatoPixels;
    final warning = darkTomatoRatio > 0.18
        ? 'Possible defect, shadow, or black spot detected. Retake the image if this is not part of the sample.'
        : null;

    return PredictionService().predict(
      meanRed: meanRed,
      meanGreen: meanGreen,
      meanBlue: meanBlue,
      tomatoPixelRatio: tomatoRatio,
      warning: warning,
    );
  }
}

class ImageRejectedException implements Exception {
  const ImageRejectedException(this.message);

  final String message;
}
