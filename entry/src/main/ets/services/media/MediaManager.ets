/**
 * 多媒体管理器
 * 提供图片、音频、视频等多媒体资源的管理和处理功能
 */

import { media } from '@kit.MediaKit';
import { image } from '@kit.ImageKit';
import { camera } from '@kit.CameraKit';
import { photoAccessHelper } from '@kit.MediaLibraryKit';
import { fileIo as fs } from '@kit.CoreFileKit';
import { hilog } from '@kit.PerformanceAnalysisKit';
import { Contact } from '../../common/types/ContactTypes';
import { LogConstants } from '../../common/constants/AppConstants';

/**
 * 媒体文件类型枚举
 */
export enum MediaType {
  IMAGE = 'image',
  AUDIO = 'audio',
  VIDEO = 'video'
}

/**
 * 图片处理选项接口
 */
export interface ImageProcessOptions {
  width?: number;
  height?: number;
  quality?: number;     // 0-100
  format?: string;      // 'jpeg', 'png', 'webp'
  crop?: {
    x: number;
    y: number;
    width: number;
    height: number;
  };
  filters?: string[];   // 滤镜效果
}

/**
 * 媒体文件信息接口
 */
export interface MediaFileInfo {
  id: string;
  name: string;
  path: string;
  type: MediaType;
  size: number;
  mimeType: string;
  duration?: number;    // 音频/视频时长(秒)
  width?: number;       // 图片/视频宽度
  height?: number;      // 图片/视频高度
  createdAt: string;
  modifiedAt: string;
}

/**
 * 录音配置接口
 */
export interface AudioRecordConfig {
  format: media.CodecMimeType;
  sampleRate: number;
  channels: number;
  bitRate: number;
  maxDuration: number;  // 最大录制时长(秒)
  outputPath: string;
}

/**
 * 视频录制配置接口
 */
export interface VideoRecordConfig {
  videoFormat: media.CodecMimeType;
  audioFormat: media.CodecMimeType;
  videoWidth: number;
  videoHeight: number;
  videoFrameRate: number;
  videoBitRate: number;
  audioBitRate: number;
  maxDuration: number;
  outputPath: string;
}

export class MediaManager {
  private static instance: MediaManager;
  private photoAccessHelper: photoAccessHelper.PhotoAccessHelper | null = null;
  private cameraManager: camera.CameraManager | null = null;
  private audioRecorder: media.AVRecorder | null = null;
  private videoRecorder: media.AVRecorder | null = null;
  private imagePackerApi: image.ImagePacker | null = null;

  // 默认配置
  private defaultAudioConfig: AudioRecordConfig = {
    format: media.CodecMimeType.AUDIO_AAC,
    sampleRate: 44100,
    channels: 2,
    bitRate: 128000,
    maxDuration: 300, // 5分钟
    outputPath: '/data/storage/el2/base/cache/audio_record.aac'
  };

  private defaultVideoConfig: VideoRecordConfig = {
    videoFormat: media.CodecMimeType.VIDEO_AVC,
    audioFormat: media.CodecMimeType.AUDIO_AAC,
    videoWidth: 1920,
    videoHeight: 1080,
    videoFrameRate: 30,
    videoBitRate: 5000000,
    audioBitRate: 128000,
    maxDuration: 600, // 10分钟
    outputPath: '/data/storage/el2/base/cache/video_record.mp4'
  };

  private constructor() {
    this.initializeMediaManager();
  }

  public static getInstance(): MediaManager {
    if (!MediaManager.instance) {
      MediaManager.instance = new MediaManager();
    }
    return MediaManager.instance;
  }

  /**
   * 初始化多媒体管理器
   */
  private async initializeMediaManager(): Promise<void> {
    try {
      // 初始化相册访问助手
      this.photoAccessHelper = photoAccessHelper.getPhotoAccessHelper(globalThis.context);
      
      // 初始化相机管理器
      this.cameraManager = camera.getCameraManager(globalThis.context);
      
      // 初始化图片打包器
      this.imagePackerApi = image.createImagePacker();
      
      hilog.info(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, 'MediaManager initialized');
    } catch (error) {
      hilog.error(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, `Failed to initialize MediaManager: ${error}`);
    }
  }

  /**
   * 从相册选择图片
   */
  async selectImageFromGallery(): Promise<string> {
    if (!this.photoAccessHelper) {
      throw new Error('相册访问助手未初始化');
    }

    try {
      const selectOptions: photoAccessHelper.PhotoSelectOptions = {
        MIMEType: photoAccessHelper.PhotoViewMIMETypes.IMAGE_TYPE,
        maxSelectNumber: 1
      };

      const photoSelectResult = await this.photoAccessHelper.showPhotoPicker(selectOptions);
      
      if (photoSelectResult.photoUris && photoSelectResult.photoUris.length > 0) {
        const imageUri = photoSelectResult.photoUris[0];
        
        // 复制到应用缓存目录
        const cachedPath = await this.cacheMediaFile(imageUri, MediaType.IMAGE);
        
        hilog.info(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, `Image selected: ${cachedPath}`);
        return cachedPath;
      } else {
        throw new Error('未选择图片');
      }
    } catch (error) {
      hilog.error(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, `Failed to select image: ${error}`);
      throw error;
    }
  }

  /**
   * 拍照
   */
  async capturePhoto(): Promise<string> {
    if (!this.cameraManager) {
      throw new Error('相机管理器未初始化');
    }

    try {
      // 获取相机列表
      const cameras = this.cameraManager.getSupportedCameras();
      if (cameras.length === 0) {
        throw new Error('没有可用的相机');
      }

      // 使用第一个相机
      const camera = cameras[0];
      const cameraInput = this.cameraManager.createCameraInput(camera);

      // 创建预览输出
      const previewOutput = this.cameraManager.createPreviewOutput(
        camera.cameraOutputCapability.previewProfiles[0], 
        'preview_surface_id'
      );

      // 创建拍照输出
      const photoOutput = this.cameraManager.createPhotoOutput(
        camera.cameraOutputCapability.photoProfiles[0]
      );

      // 创建会话
      const captureSession = this.cameraManager.createCaptureSession();
      
      // 开始配置
      await captureSession.beginConfig();
      await captureSession.addInput(cameraInput);
      await captureSession.addOutput(previewOutput);
      await captureSession.addOutput(photoOutput);
      await captureSession.commitConfig();

      // 开始预览
      await captureSession.start();

      // 拍照
      const photoCaptureSetting: camera.PhotoCaptureSetting = {
        quality: camera.QualityLevel.QUALITY_LEVEL_HIGH,
        rotation: camera.ImageRotation.ROTATION_0
      };

      const photoPath = `/data/storage/el2/base/cache/photo_${Date.now()}.jpg`;
      await photoOutput.capture(photoCaptureSetting);

      // 停止会话
      await captureSession.stop();
      await captureSession.release();

      hilog.info(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, `Photo captured: ${photoPath}`);
      return photoPath;
    } catch (error) {
      hilog.error(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, `Failed to capture photo: ${error}`);
      throw error;
    }
  }

  /**
   * 处理图片
   */
  async processImage(imagePath: string, options: ImageProcessOptions): Promise<string> {
    if (!this.imagePackerApi) {
      throw new Error('图片处理器未初始化');
    }

    try {
      // 读取原图
      const imageSource = image.createImageSource(imagePath);
      const imageInfo = await imageSource.getImageInfo();

      // 创建像素图
      const decodingOptions: image.DecodingOptions = {
        sampleSize: 1,
        editable: true,
        desiredSize: {
          width: options.width || imageInfo.size.width,
          height: options.height || imageInfo.size.height
        },
        rotate: 0,
        desiredPixelFormat: image.PixelMapFormat.RGBA_8888,
        desiredRegion: options.crop ? {
          x: options.crop.x,
          y: options.crop.y,
          size: {
            width: options.crop.width,
            height: options.crop.height
          }
        } : undefined
      };

      const pixelMap = await imageSource.createPixelMap(decodingOptions);

      // 应用滤镜
      if (options.filters && options.filters.length > 0) {
        await this.applyFilters(pixelMap, options.filters);
      }

      // 打包保存
      const packOptions: image.PackingOption = {
        format: this.getImageFormat(options.format || 'jpeg'),
        quality: options.quality || 90
      };

      const outputPath = `/data/storage/el2/base/cache/processed_${Date.now()}.${options.format || 'jpg'}`;
      const packedData = await this.imagePackerApi.packing(pixelMap, packOptions);
      
      // 写入文件
      const file = fs.openSync(outputPath, fs.OpenMode.READ_WRITE | fs.OpenMode.CREATE);
      fs.writeSync(file.fd, packedData);
      fs.closeSync(file);

      // 释放资源
      pixelMap.release();
      imageSource.release();

      hilog.info(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, `Image processed: ${outputPath}`);
      return outputPath;
    } catch (error) {
      hilog.error(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, `Failed to process image: ${error}`);
      throw error;
    }
  }

  /**
   * 生成联系人头像
   */
  async generateContactAvatar(contact: Contact, options?: ImageProcessOptions): Promise<string> {
    try {
      // 如果联系人已有头像，则处理现有头像
      if (contact.avatar) {
        return await this.processImage(contact.avatar, {
          width: 120,
          height: 120,
          quality: 85,
          format: 'jpeg',
          ...options
        });
      }

      // 否则生成默认头像
      return await this.createDefaultAvatar(contact.name, options);
    } catch (error) {
      hilog.error(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, `Failed to generate contact avatar: ${error}`);
      throw error;
    }
  }

  /**
   * 创建默认头像
   */
  async createDefaultAvatar(name: string, options?: ImageProcessOptions): Promise<string> {
    try {
      const size = options?.width || 120;
      
      // 创建空白像素图
      const color: ArrayBuffer = new ArrayBuffer(4);
      const colorArray = new Uint8Array(color);
      
      // 根据姓名生成颜色
      const colors = this.generateAvatarColor(name);
      colorArray[0] = colors.r; // R
      colorArray[1] = colors.g; // G  
      colorArray[2] = colors.b; // B
      colorArray[3] = 255;      // A

      const opts: image.InitializationOptions = {
        size: { width: size, height: size },
        pixelFormat: image.PixelMapFormat.RGBA_8888,
        editable: true,
        alphaType: image.AlphaType.PREMUL
      };

      const pixelMap = await image.createPixelMap(color, opts);

      // TODO: 在像素图上绘制文字（姓名首字母）
      // 这里需要使用Canvas API或其他绘图方法

      // 保存头像
      const avatarPath = `/data/storage/el2/base/cache/avatar_${Date.now()}.jpg`;
      const packOptions: image.PackingOption = {
        format: 'image/jpeg',
        quality: 90
      };

      if (this.imagePackerApi) {
        const packedData = await this.imagePackerApi.packing(pixelMap, packOptions);
        
        const file = fs.openSync(avatarPath, fs.OpenMode.READ_WRITE | fs.OpenMode.CREATE);
        fs.writeSync(file.fd, packedData);
        fs.closeSync(file);
      }

      pixelMap.release();

      hilog.info(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, `Default avatar created: ${avatarPath}`);
      return avatarPath;
    } catch (error) {
      hilog.error(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, `Failed to create default avatar: ${error}`);
      throw error;
    }
  }

  /**
   * 开始录音
   */
  async startAudioRecording(config?: Partial<AudioRecordConfig>): Promise<void> {
    try {
      const recordConfig = { ...this.defaultAudioConfig, ...config };

      // 创建录音器
      this.audioRecorder = await media.createAVRecorder();

      // 配置录音参数
      const audioRecorderConfig: media.AVRecorderConfig = {
        audioSourceType: media.AudioSourceType.AUDIO_SOURCE_TYPE_MIC,
        profile: {
          audioBitrate: recordConfig.bitRate,
          audioChannels: recordConfig.channels,
          audioCodec: recordConfig.format,
          audioSampleRate: recordConfig.sampleRate,
          fileFormat: media.ContainerFormatType.CFT_MPEG_4A
        },
        url: `file://${recordConfig.outputPath}`,
        rotation: 0
      };

      // 准备录音
      await this.audioRecorder.prepare(audioRecorderConfig);
      
      // 开始录音
      await this.audioRecorder.start();

      // 设置最大录制时长
      setTimeout(async () => {
        if (this.audioRecorder) {
          await this.stopAudioRecording();
        }
      }, recordConfig.maxDuration * 1000);

      hilog.info(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, 'Audio recording started');
    } catch (error) {
      hilog.error(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, `Failed to start audio recording: ${error}`);
      throw error;
    }
  }

  /**
   * 停止录音
   */
  async stopAudioRecording(): Promise<string> {
    if (!this.audioRecorder) {
      throw new Error('录音器未初始化');
    }

    try {
      await this.audioRecorder.stop();
      const outputPath = this.defaultAudioConfig.outputPath;
      
      await this.audioRecorder.release();
      this.audioRecorder = null;

      hilog.info(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, `Audio recording stopped: ${outputPath}`);
      return outputPath;
    } catch (error) {
      hilog.error(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, `Failed to stop audio recording: ${error}`);
      throw error;
    }
  }

  /**
   * 开始录像
   */
  async startVideoRecording(config?: Partial<VideoRecordConfig>): Promise<void> {
    try {
      const recordConfig = { ...this.defaultVideoConfig, ...config };

      // 创建录像器
      this.videoRecorder = await media.createAVRecorder();

      // 配置录像参数
      const videoRecorderConfig: media.AVRecorderConfig = {
        audioSourceType: media.AudioSourceType.AUDIO_SOURCE_TYPE_MIC,
        videoSourceType: media.VideoSourceType.VIDEO_SOURCE_TYPE_SURFACE_YUV,
        profile: {
          audioBitrate: recordConfig.audioBitRate,
          audioChannels: 2,
          audioCodec: recordConfig.audioFormat,
          audioSampleRate: 44100,
          videoBitrate: recordConfig.videoBitRate,
          videoCodec: recordConfig.videoFormat,
          videoFrameWidth: recordConfig.videoWidth,
          videoFrameHeight: recordConfig.videoHeight,
          videoFrameRate: recordConfig.videoFrameRate,
          fileFormat: media.ContainerFormatType.CFT_MPEG_4
        },
        url: `file://${recordConfig.outputPath}`,
        rotation: 0
      };

      // 准备录像
      await this.videoRecorder.prepare(videoRecorderConfig);
      
      // 开始录像
      await this.videoRecorder.start();

      // 设置最大录制时长
      setTimeout(async () => {
        if (this.videoRecorder) {
          await this.stopVideoRecording();
        }
      }, recordConfig.maxDuration * 1000);

      hilog.info(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, 'Video recording started');
    } catch (error) {
      hilog.error(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, `Failed to start video recording: ${error}`);
      throw error;
    }
  }

  /**
   * 停止录像
   */
  async stopVideoRecording(): Promise<string> {
    if (!this.videoRecorder) {
      throw new Error('录像器未初始化');
    }

    try {
      await this.videoRecorder.stop();
      const outputPath = this.defaultVideoConfig.outputPath;
      
      await this.videoRecorder.release();
      this.videoRecorder = null;

      hilog.info(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, `Video recording stopped: ${outputPath}`);
      return outputPath;
    } catch (error) {
      hilog.error(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, `Failed to stop video recording: ${error}`);
      throw error;
    }
  }

  /**
   * 获取媒体文件信息
   */
  async getMediaFileInfo(filePath: string): Promise<MediaFileInfo> {
    try {
      const stat = fs.statSync(filePath);
      const fileExtension = filePath.split('.').pop()?.toLowerCase() || '';
      const mediaType = this.getMediaTypeByExtension(fileExtension);

      let width: number | undefined;
      let height: number | undefined;
      let duration: number | undefined;

      // 获取图片尺寸
      if (mediaType === MediaType.IMAGE) {
        try {
          const imageSource = image.createImageSource(filePath);
          const imageInfo = await imageSource.getImageInfo();
          width = imageInfo.size.width;
          height = imageInfo.size.height;
          imageSource.release();
        } catch (error) {
          hilog.warn(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, `Failed to get image info: ${error}`);
        }
      }

      // 获取音视频时长
      if (mediaType === MediaType.AUDIO || mediaType === MediaType.VIDEO) {
        try {
          const avMetadataExtractor = await media.createAVMetadataExtractor();
          await avMetadataExtractor.setDataSource(filePath);
          const metadata = await avMetadataExtractor.getTimeByFrameIndex(0);
          duration = metadata / 1000; // 转换为秒
          await avMetadataExtractor.release();
        } catch (error) {
          hilog.warn(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, `Failed to get media duration: ${error}`);
        }
      }

      const mediaInfo: MediaFileInfo = {
        id: this.generateFileId(filePath),
        name: filePath.split('/').pop() || '',
        path: filePath,
        type: mediaType,
        size: stat.size,
        mimeType: this.getMimeType(fileExtension),
        duration,
        width,
        height,
        createdAt: new Date(stat.ctime).toISOString(),
        modifiedAt: new Date(stat.mtime).toISOString()
      };

      return mediaInfo;
    } catch (error) {
      hilog.error(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, `Failed to get media file info: ${error}`);
      throw error;
    }
  }

  /**
   * 压缩图片
   */
  async compressImage(imagePath: string, quality: number = 80): Promise<string> {
    return await this.processImage(imagePath, {
      quality,
      format: 'jpeg'
    });
  }

  /**
   * 生成缩略图
   */
  async generateThumbnail(mediaPath: string, size: number = 120): Promise<string> {
    const mediaInfo = await this.getMediaFileInfo(mediaPath);

    if (mediaInfo.type === MediaType.IMAGE) {
      return await this.processImage(mediaPath, {
        width: size,
        height: size,
        quality: 80,
        format: 'jpeg'
      });
    } else if (mediaInfo.type === MediaType.VIDEO) {
      // TODO: 实现视频缩略图生成
      return '';
    }

    throw new Error(`不支持的媒体类型: ${mediaInfo.type}`);
  }

  // 私有辅助方法

  private async cacheMediaFile(sourceUri: string, type: MediaType): Promise<string> {
    const timestamp = Date.now();
    const extension = this.getExtensionByType(type);
    const cachedPath = `/data/storage/el2/base/cache/${type}_${timestamp}.${extension}`;
    
    // TODO: 实现文件复制逻辑
    // 这里需要将sourceUri的文件复制到cachedPath
    
    return cachedPath;
  }

  private getImageFormat(format: string): string {
    const formatMap: Record<string, string> = {
      'jpeg': 'image/jpeg',
      'jpg': 'image/jpeg',
      'png': 'image/png',
      'webp': 'image/webp'
    };
    return formatMap[format.toLowerCase()] || 'image/jpeg';
  }

  private async applyFilters(pixelMap: image.PixelMap, filters: string[]): Promise<void> {
    // TODO: 实现图片滤镜功能
    // 这里可以实现各种滤镜效果：亮度、对比度、饱和度等
    hilog.info(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, `Applying filters: ${filters.join(', ')}`);
  }

  private generateAvatarColor(name: string): { r: number, g: number, b: number } {
    // 根据姓名生成固定的颜色
    let hash = 0;
    for (let i = 0; i < name.length; i++) {
      hash = name.charCodeAt(i) + ((hash << 5) - hash);
    }

    const colors = [
      { r: 244, g: 67, b: 54 },   // Red
      { r: 233, g: 30, b: 99 },   // Pink
      { r: 156, g: 39, b: 176 },  // Purple
      { r: 103, g: 58, b: 183 },  // Deep Purple
      { r: 63, g: 81, b: 181 },   // Indigo
      { r: 33, g: 150, b: 243 },  // Blue
      { r: 3, g: 169, b: 244 },   // Light Blue
      { r: 0, g: 188, b: 212 },   // Cyan
      { r: 0, g: 150, b: 136 },   // Teal
      { r: 76, g: 175, b: 80 },   // Green
    ];

    return colors[Math.abs(hash) % colors.length];
  }

  private getMediaTypeByExtension(extension: string): MediaType {
    const imageExts = ['jpg', 'jpeg', 'png', 'gif', 'bmp', 'webp'];
    const audioExts = ['mp3', 'aac', 'wav', 'm4a', 'flac'];
    const videoExts = ['mp4', 'avi', 'mov', 'wmv', 'flv'];

    if (imageExts.includes(extension)) return MediaType.IMAGE;
    if (audioExts.includes(extension)) return MediaType.AUDIO;
    if (videoExts.includes(extension)) return MediaType.VIDEO;

    return MediaType.IMAGE; // 默认
  }

  private getExtensionByType(type: MediaType): string {
    const extensions = {
      [MediaType.IMAGE]: 'jpg',
      [MediaType.AUDIO]: 'aac', 
      [MediaType.VIDEO]: 'mp4'
    };
    return extensions[type];
  }

  private getMimeType(extension: string): string {
    const mimeTypes: Record<string, string> = {
      'jpg': 'image/jpeg',
      'jpeg': 'image/jpeg',
      'png': 'image/png',
      'gif': 'image/gif',
      'webp': 'image/webp',
      'mp3': 'audio/mpeg',
      'aac': 'audio/aac',
      'wav': 'audio/wav',
      'mp4': 'video/mp4',
      'avi': 'video/avi'
    };
    return mimeTypes[extension] || 'application/octet-stream';
  }

  private generateFileId(filePath: string): string {
    return `file_${Date.now()}_${Math.random().toString(36).substr(2, 9)}`;
  }

  /**
   * 清理资源
   */
  async cleanup(): Promise<void> {
    try {
      // 停止录音
      if (this.audioRecorder) {
        await this.audioRecorder.release();
        this.audioRecorder = null;
      }

      // 停止录像
      if (this.videoRecorder) {
        await this.videoRecorder.release();
        this.videoRecorder = null;
      }

      // 释放图片处理器
      if (this.imagePackerApi) {
        await this.imagePackerApi.release();
        this.imagePackerApi = null;
      }

      hilog.info(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, 'MediaManager cleanup completed');
    } catch (error) {
      hilog.error(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, `Failed to cleanup MediaManager: ${error}`);
    }
  }
}