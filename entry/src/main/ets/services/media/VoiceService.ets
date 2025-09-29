/**
 * 语音服务
 * 提供语音识别、语音合成、录音等功能
 */

import { media } from '@kit.MediaKit';
import { audio } from '@kit.AudioKit';
import { speechRecognizer } from '@kit.SpeechKit';
import { textToSpeech } from '@kit.SpeechKit';
import { hilog } from '@kit.PerformanceAnalysisKit';
import { Contact } from '../../common/types/ContactTypes';
import { Greeting } from '../../common/types/GreetingTypes';
import { LogConstants } from '../../common/constants/AppConstants';

/**
 * 语音识别结果接口
 */
export interface RecognitionResult {
  text: string;
  confidence: number;
  timestamp: string;
  duration: number;
}

/**
 * 语音合成配置接口
 */
export interface TTSConfig {
  voice: string;           // 语音类型
  rate: number;           // 语速 (0.5-2.0)
  pitch: number;          // 音调 (0.5-2.0)
  volume: number;         // 音量 (0-1)
  language: string;       // 语言
}

/**
 * 录音配置接口
 */
export interface RecordConfig {
  format: audio.AudioSampleFormat;
  sampleRate: number;
  channels: number;
  duration: number;       // 最大录音时长(秒)
  outputPath: string;
}

/**
 * 语音命令接口
 */
export interface VoiceCommand {
  command: string;
  action: string;
  params?: any;
  confidence: number;
}

export class VoiceService {
  private static instance: VoiceService;
  private audioRenderer: audio.AudioRenderer | null = null;
  private audioCapture: audio.AudioCapturer | null = null;
  private ttsEngine: textToSpeech.TextToSpeechEngine | null = null;
  private recognizer: speechRecognizer.SpeechRecognizer | null = null;
  private isRecording: boolean = false;
  private isSpeaking: boolean = false;

  // 默认配置
  private defaultTTSConfig: TTSConfig = {
    voice: 'zh-CN-XiaoxiaoNeural',
    rate: 1.0,
    pitch: 1.0,
    volume: 1.0,
    language: 'zh-CN'
  };

  private defaultRecordConfig: RecordConfig = {
    format: audio.AudioSampleFormat.SAMPLE_FORMAT_S16LE,
    sampleRate: 16000,
    channels: 1,
    duration: 60,
    outputPath: '/data/storage/el2/base/cache/voice_record.wav'
  };

  private constructor() {
    this.initializeVoiceService();
  }

  public static getInstance(): VoiceService {
    if (!VoiceService.instance) {
      VoiceService.instance = new VoiceService();
    }
    return VoiceService.instance;
  }

  /**
   * 初始化语音服务
   */
  private async initializeVoiceService(): Promise<void> {
    try {
      // 初始化TTS引擎
      await this.initializeTTS();
      
      // 初始化语音识别
      await this.initializeSpeechRecognition();
      
      hilog.info(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, 'VoiceService initialized');
    } catch (error) {
      hilog.error(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, `Failed to initialize VoiceService: ${error}`);
    }
  }

  /**
   * 初始化TTS引擎
   */
  private async initializeTTS(): Promise<void> {
    try {
      this.ttsEngine = await textToSpeech.createEngine({
        language: this.defaultTTSConfig.language,
        voice: this.defaultTTSConfig.voice
      });

      // 设置TTS事件监听
      this.ttsEngine.on('start', () => {
        this.isSpeaking = true;
        hilog.info(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, 'TTS started');
      });

      this.ttsEngine.on('done', () => {
        this.isSpeaking = false;
        hilog.info(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, 'TTS completed');
      });

      this.ttsEngine.on('error', (error) => {
        this.isSpeaking = false;
        hilog.error(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, `TTS error: ${error}`);
      });

      hilog.info(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, 'TTS engine initialized');
    } catch (error) {
      hilog.error(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, `Failed to initialize TTS: ${error}`);
    }
  }

  /**
   * 初始化语音识别
   */
  private async initializeSpeechRecognition(): Promise<void> {
    try {
      this.recognizer = await speechRecognizer.createRecognizer({
        language: 'zh-CN',
        continuous: false,
        interimResults: true
      });

      // 设置识别事件监听
      this.recognizer.on('result', (result) => {
        hilog.info(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, `Recognition result: ${result.text}`);
      });

      this.recognizer.on('error', (error) => {
        hilog.error(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, `Recognition error: ${error}`);
      });

      hilog.info(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, 'Speech recognition initialized');
    } catch (error) {
      hilog.error(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, `Failed to initialize speech recognition: ${error}`);
    }
  }

  /**
   * 语音合成播放文本
   */
  async speakText(text: string, config?: Partial<TTSConfig>): Promise<void> {
    if (!this.ttsEngine) {
      throw new Error('TTS引擎未初始化');
    }

    try {
      if (this.isSpeaking) {
        await this.stopSpeaking();
      }

      const ttsConfig = { ...this.defaultTTSConfig, ...config };

      // 设置TTS参数
      await this.ttsEngine.setRate(ttsConfig.rate);
      await this.ttsEngine.setPitch(ttsConfig.pitch);
      await this.ttsEngine.setVolume(ttsConfig.volume);

      // 开始合成和播放
      await this.ttsEngine.speak(text);

      hilog.info(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, `Speaking text: ${text}`);
    } catch (error) {
      hilog.error(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, `Failed to speak text: ${error}`);
      throw error;
    }
  }

  /**
   * 停止语音合成
   */
  async stopSpeaking(): Promise<void> {
    if (this.ttsEngine && this.isSpeaking) {
      try {
        await this.ttsEngine.stop();
        this.isSpeaking = false;
        hilog.info(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, 'TTS stopped');
      } catch (error) {
        hilog.error(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, `Failed to stop TTS: ${error}`);
      }
    }
  }

  /**
   * 朗读生日祝福语
   */
  async speakGreeting(greeting: Greeting, contact: Contact): Promise<void> {
    try {
      const greetingText = `为${contact.name}朗读生日祝福：${greeting.content}`;
      await this.speakText(greetingText, {
        rate: 0.8,  // 稍慢的语速
        pitch: 1.1  // 稍高的音调，更欢快
      });

      hilog.info(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, 
        `Speaking greeting for ${contact.name}`);
    } catch (error) {
      hilog.error(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, 
        `Failed to speak greeting: ${error}`);
      throw error;
    }
  }

  /**
   * 朗读生日提醒
   */
  async speakBirthdayReminder(contact: Contact): Promise<void> {
    try {
      const daysUntil = this.calculateDaysUntil(contact.birthday.date);
      let reminderText = '';

      if (daysUntil === 0) {
        reminderText = `今天是${contact.name}的生日，记得送上祝福哦！`;
      } else if (daysUntil === 1) {
        reminderText = `明天是${contact.name}的生日，记得准备礼物和祝福！`;
      } else {
        reminderText = `${contact.name}的生日还有${daysUntil}天，提前准备一下吧！`;
      }

      await this.speakText(reminderText, {
        rate: 0.9,
        pitch: 1.0
      });

      hilog.info(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, 
        `Speaking birthday reminder for ${contact.name}`);
    } catch (error) {
      hilog.error(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, 
        `Failed to speak birthday reminder: ${error}`);
      throw error;
    }
  }

  /**
   * 开始录音
   */
  async startRecording(config?: Partial<RecordConfig>): Promise<void> {
    if (this.isRecording) {
      throw new Error('正在录音中');
    }

    try {
      const recordConfig = { ...this.defaultRecordConfig, ...config };

      // 创建录音器
      this.audioCapture = await audio.createAudioCapturer({
        streamInfo: {
          samplingRate: recordConfig.sampleRate,
          channels: audio.AudioChannel.CHANNEL_1,
          sampleFormat: recordConfig.format,
          encodingType: audio.AudioEncodingType.ENCODING_TYPE_RAW
        },
        capturerInfo: {
          source: audio.SourceType.SOURCE_TYPE_MIC,
          capturerFlags: 0
        }
      });

      // 启动录音
      await this.audioCapture.start();
      this.isRecording = true;

      // 设置录音时长限制
      setTimeout(async () => {
        if (this.isRecording) {
          await this.stopRecording();
        }
      }, recordConfig.duration * 1000);

      hilog.info(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, 'Recording started');
    } catch (error) {
      hilog.error(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, `Failed to start recording: ${error}`);
      throw error;
    }
  }

  /**
   * 停止录音
   */
  async stopRecording(): Promise<string> {
    if (!this.isRecording || !this.audioCapture) {
      throw new Error('未在录音状态');
    }

    try {
      await this.audioCapture.stop();
      await this.audioCapture.release();
      
      this.isRecording = false;
      this.audioCapture = null;

      // 返回录音文件路径
      const recordingPath = this.defaultRecordConfig.outputPath;
      
      hilog.info(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, 
        `Recording stopped, file: ${recordingPath}`);
      
      return recordingPath;
    } catch (error) {
      hilog.error(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, `Failed to stop recording: ${error}`);
      throw error;
    }
  }

  /**
   * 语音识别
   */
  async recognizeSpeech(audioPath?: string): Promise<RecognitionResult> {
    if (!this.recognizer) {
      throw new Error('语音识别引擎未初始化');
    }

    try {
      const startTime = Date.now();

      // 如果没有提供音频文件，则使用实时识别
      let result: any;
      if (audioPath) {
        result = await this.recognizer.recognizeFile(audioPath);
      } else {
        result = await this.recognizer.recognizeRealtime();
      }

      const endTime = Date.now();
      const duration = (endTime - startTime) / 1000;

      const recognitionResult: RecognitionResult = {
        text: result.text || '',
        confidence: result.confidence || 0,
        timestamp: new Date().toISOString(),
        duration: duration
      };

      hilog.info(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, 
        `Speech recognition result: ${recognitionResult.text}`);

      return recognitionResult;
    } catch (error) {
      hilog.error(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, 
        `Failed to recognize speech: ${error}`);
      throw error;
    }
  }

  /**
   * 解析语音命令
   */
  parseVoiceCommand(recognizedText: string): VoiceCommand[] {
    const commands: VoiceCommand[] = [];
    const text = recognizedText.toLowerCase();

    // 添加联系人命令
    if (text.includes('添加联系人') || text.includes('新增联系人')) {
      // 提取姓名
      const nameMatch = text.match(/添加联系人\s*(.+)|新增联系人\s*(.+)/);
      const name = nameMatch ? (nameMatch[1] || nameMatch[2]).trim() : '';
      
      commands.push({
        command: '添加联系人',
        action: 'addContact',
        params: { name },
        confidence: 0.9
      });
    }

    // 查看生日命令
    if (text.includes('查看') && (text.includes('生日') || text.includes('寿星'))) {
      if (text.includes('今天') || text.includes('今日')) {
        commands.push({
          command: '查看今天生日',
          action: 'viewTodayBirthdays',
          confidence: 0.9
        });
      } else if (text.includes('本周') || text.includes('这周')) {
        commands.push({
          command: '查看本周生日',
          action: 'viewWeekBirthdays',
          confidence: 0.8
        });
      }
    }

    // 发送祝福命令
    if (text.includes('发送祝福') || text.includes('送祝福') || text.includes('祝福')) {
      const nameMatch = text.match(/(?:给|为)\s*(.+?)\s*(?:发送祝福|送祝福|祝福)/);
      const name = nameMatch ? nameMatch[1].trim() : '';
      
      commands.push({
        command: '发送祝福',
        action: 'sendGreeting',
        params: { name },
        confidence: 0.8
      });
    }

    // 打开日历命令
    if (text.includes('打开日历') || text.includes('查看日历')) {
      commands.push({
        command: '打开日历',
        action: 'openCalendar',
        confidence: 0.9
      });
    }

    return commands;
  }

  /**
   * 执行语音命令
   */
  async executeVoiceCommand(command: VoiceCommand): Promise<any> {
    try {
      hilog.info(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, 
        `Executing voice command: ${command.action}`);

      switch (command.action) {
        case 'addContact':
          return await this.handleAddContactCommand(command.params);
        case 'viewTodayBirthdays':
          return await this.handleViewTodayBirthdaysCommand();
        case 'viewWeekBirthdays':
          return await this.handleViewWeekBirthdaysCommand();
        case 'sendGreeting':
          return await this.handleSendGreetingCommand(command.params);
        case 'openCalendar':
          return await this.handleOpenCalendarCommand();
        default:
          throw new Error(`未知的语音命令: ${command.action}`);
      }
    } catch (error) {
      hilog.error(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, 
        `Failed to execute voice command: ${error}`);
      throw error;
    }
  }

  /**
   * 语音交互会话
   */
  async startVoiceSession(): Promise<void> {
    try {
      // 播放欢迎语
      await this.speakText('你好，我是生日提醒助手，请告诉我您需要什么帮助？');
      
      // 开始录音识别
      await this.startRecording({ duration: 10 });
      
      hilog.info(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, 'Voice session started');
    } catch (error) {
      hilog.error(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, `Failed to start voice session: ${error}`);
      throw error;
    }
  }

  /**
   * 获取可用语音列表
   */
  async getAvailableVoices(): Promise<string[]> {
    try {
      if (!this.ttsEngine) {
        return [];
      }
      
      // TODO: 实际实现中需要调用TTS引擎的API获取可用语音
      const voices = [
        'zh-CN-XiaoxiaoNeural',  // 小晓
        'zh-CN-YunxiNeural',     // 云希
        'zh-CN-YunjianNeural',   // 云健
        'zh-CN-YunyangNeural'    // 云阳
      ];
      
      return voices;
    } catch (error) {
      hilog.error(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, `Failed to get available voices: ${error}`);
      return [];
    }
  }

  /**
   * 设置语音参数
   */
  async setVoiceConfig(config: Partial<TTSConfig>): Promise<void> {
    try {
      this.defaultTTSConfig = { ...this.defaultTTSConfig, ...config };
      
      if (this.ttsEngine) {
        if (config.rate !== undefined) {
          await this.ttsEngine.setRate(config.rate);
        }
        if (config.pitch !== undefined) {
          await this.ttsEngine.setPitch(config.pitch);
        }
        if (config.volume !== undefined) {
          await this.ttsEngine.setVolume(config.volume);
        }
      }
      
      hilog.info(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, 'Voice config updated');
    } catch (error) {
      hilog.error(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, `Failed to set voice config: ${error}`);
      throw error;
    }
  }

  // 私有辅助方法

  private calculateDaysUntil(dateStr: string): number {
    const birthday = new Date(dateStr);
    const today = new Date();
    const thisYear = today.getFullYear();
    const thisYearBirthday = new Date(thisYear, birthday.getMonth(), birthday.getDate());
    
    let targetDate = thisYearBirthday;
    if (thisYearBirthday < today) {
      targetDate = new Date(thisYear + 1, birthday.getMonth(), birthday.getDate());
    }

    const diffTime = targetDate.getTime() - today.getTime();
    return Math.ceil(diffTime / (1000 * 60 * 60 * 24));
  }

  // 语音命令处理方法

  private async handleAddContactCommand(params: any): Promise<any> {
    const response = params.name 
      ? `好的，为您创建联系人${params.name}` 
      : '请告诉我联系人的姓名';
    
    await this.speakText(response);
    return { action: 'addContact', name: params.name };
  }

  private async handleViewTodayBirthdaysCommand(): Promise<any> {
    await this.speakText('正在为您查看今天的生日');
    return { action: 'viewTodayBirthdays' };
  }

  private async handleViewWeekBirthdaysCommand(): Promise<any> {
    await this.speakText('正在为您查看本周的生日');
    return { action: 'viewWeekBirthdays' };
  }

  private async handleSendGreetingCommand(params: any): Promise<any> {
    const response = params.name 
      ? `正在为${params.name}准备生日祝福` 
      : '请告诉我要为谁发送祝福';
    
    await this.speakText(response);
    return { action: 'sendGreeting', name: params.name };
  }

  private async handleOpenCalendarCommand(): Promise<any> {
    await this.speakText('正在打开生日日历');
    return { action: 'openCalendar' };
  }

  /**
   * 清理资源
   */
  async cleanup(): Promise<void> {
    try {
      // 停止所有正在进行的操作
      if (this.isSpeaking) {
        await this.stopSpeaking();
      }
      
      if (this.isRecording) {
        await this.stopRecording();
      }

      // 释放资源
      if (this.ttsEngine) {
        await this.ttsEngine.destroy();
        this.ttsEngine = null;
      }

      if (this.recognizer) {
        await this.recognizer.destroy();
        this.recognizer = null;
      }

      if (this.audioCapture) {
        await this.audioCapture.release();
        this.audioCapture = null;
      }

      if (this.audioRenderer) {
        await this.audioRenderer.release();
        this.audioRenderer = null;
      }

      hilog.info(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, 'VoiceService cleanup completed');
    } catch (error) {
      hilog.error(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, `Failed to cleanup VoiceService: ${error}`);
    }
  }
}