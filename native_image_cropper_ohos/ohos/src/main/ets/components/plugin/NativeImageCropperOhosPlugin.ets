import {
  FlutterPlugin,
  FlutterPluginBinding,
  MethodCall,
  MethodCallHandler,
  MethodChannel,
  MethodResult,
} from '@ohos/flutter_ohos';
import { image } from '@kit.ImageKit';
import { LengthMetricsUnit } from '@kit.ArkUI';

/** NativeImageCropperOhosPlugin **/
export default class NativeImageCropperOhosPlugin implements FlutterPlugin, MethodCallHandler {
  private channel: MethodChannel | null = null;

  constructor() {
  }

  getUniqueClassName(): string {
    return "NativeImageCropperOhosPlugin"
  }

  onAttachedToEngine(binding: FlutterPluginBinding): void {
    this.channel = new MethodChannel(binding.getBinaryMessenger(), "biz.cosee/native_image_cropper_ohos");
    this.channel.setMethodCallHandler(this)
  }

  onDetachedFromEngine(_binding: FlutterPluginBinding): void {
    if (this.channel != null) {
      this.channel.setMethodCallHandler(null)
    }
  }

  onMethodCall(call: MethodCall, result: MethodResult): void {
    switch (call.method) {
      case "cropRect":
        this.handleCropRect(call, result);
        break;
      case "cropOval":
        this.handleCropOval(call, result);
        break;
      default:
        result.notImplemented();
        break;
    }
  }

  async handleCropRect(call: MethodCall, result: MethodResult): Promise<void> {
    const bytes: Uint8Array = call.argument("bytes");
    const buff: ArrayBuffer = bytes.buffer as ArrayBuffer;
    const x: number = call.argument("x");
    const y: number = call.argument("y");
    const width: number = call.argument("width");
    const height: number = call.argument("height");
    const imageFormat: ImageFormat = this.getImageFormat(call.argument("imageFormat") as string);

    const imageSrc: image.ImageSource = image.createImageSource(buff);
    const decodingOpts: image.DecodingOptions = {
      editable: true,
      desiredPixelFormat: image.PixelMapFormat.RGBA_8888
    }
    const imagePixelMap: image.PixelMap = await imageSrc.createPixelMap(decodingOpts);
    const offCanvas: OffscreenCanvas = new OffscreenCanvas(width, height, LengthMetricsUnit.PX);
    const ctx = offCanvas.getContext("2d", new RenderingContextSettings(true));
    ctx.drawImage(imagePixelMap, x, y, width, height, 0, 0, width, height);
    const pixelMap = ctx.getPixelMap(0, 0, width, height);

    const packer = image.createImagePacker();
    const packOpts: image.PackingOption = {
      format: imageFormat == ImageFormat.JPG ? "image/jpeg" : "image/png",
      quality: 100
    }
    const resultBuff = await packer.packing(pixelMap, packOpts);
    const resultBytes = new Uint8Array(resultBuff);
    pixelMap.release();
    imageSrc.release();
    packer.release();
    result.success(resultBytes);
  }

  async handleCropOval(call: MethodCall, result: MethodResult): Promise<void> {
    const bytes: Uint8Array = call.argument("bytes");
    const buff: ArrayBuffer = bytes.buffer as ArrayBuffer;
    const x: number = call.argument("x");
    const y: number = call.argument("y");
    const width: number = call.argument("width");
    const height: number = call.argument("height");
    const imageFormat: ImageFormat = this.getImageFormat(call.argument("imageFormat") as string);

    const imageSrc: image.ImageSource = image.createImageSource(buff);
    const decodingOpts: image.DecodingOptions = {
      editable: true,
      desiredPixelFormat: image.PixelMapFormat.RGBA_8888
    }
    const imagePixelMap: image.PixelMap = await imageSrc.createPixelMap(decodingOpts);
    const offCanvas: OffscreenCanvas = new OffscreenCanvas(width, height, LengthMetricsUnit.PX);
    const ctx = offCanvas.getContext("2d", new RenderingContextSettings(true));
    ctx.save();
    ctx.beginPath();
    ctx.ellipse(width / 2, height / 2, width / 2, height / 2, 0, 0, 2 * Math.PI);
    ctx.clip();
    ctx.drawImage(imagePixelMap, x, y, width, height, 0, 0, width, height);
    ctx.restore();
    const pixelMap = ctx.getPixelMap(0, 0, width, height);
    const packer = image.createImagePacker();
    const packOpts: image.PackingOption = {
      format: imageFormat == ImageFormat.JPG ? "image/jpeg" : "image/png",
      quality: 100
    }
    const resultBuff = await packer.packing(pixelMap, packOpts);
    const resultBytes = new Uint8Array(resultBuff);
    pixelMap.release();
    imageSrc.release();
    packer.release();
    result.success(resultBytes);
  }

  getImageFormat(format: string): ImageFormat {
    switch (format.toUpperCase()) {
      case "JPG":
        return ImageFormat.JPG;
      case "PNG":
        return ImageFormat.PNG;
      default:
        return ImageFormat.PNG;
    }
  }
}

enum ImageFormat {
  JPG = "JPG",
  PNG = "PNG"
}