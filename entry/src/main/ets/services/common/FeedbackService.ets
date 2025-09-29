/**
 * 用户反馈服务
 * 提供统一的用户反馈机制，包括成功提示、加载状态、进度显示等
 */

import { hilog } from '@kit.PerformanceAnalysisKit';
import { promptAction } from '@kit.ArkUI';
import { LogConstants } from '../../common/constants/AppConstants';

export enum FeedbackType {
  SUCCESS = 'success',
  INFO = 'info',
  WARNING = 'warning',
  LOADING = 'loading',
  PROGRESS = 'progress'
}

interface FeedbackAction {
  text: string;
  callback: () => void;
}

export interface FeedbackOptions {
  message: string;
  duration?: number;
  showIcon?: boolean;
  action?: FeedbackAction;
}

export interface LoadingOptions {
  message: string;
  cancelable?: boolean;
  onCancel?: () => void;
}

export interface ProgressOptions {
  title: string;
  message: string;
  progress: number; // 0-100
  showPercentage?: boolean;
}

export class FeedbackService {
  private static instance: FeedbackService;
  private currentLoadingId: string | null = null;

  private constructor() {}

  static getInstance(): FeedbackService {
    if (!FeedbackService.instance) {
      FeedbackService.instance = new FeedbackService();
    }
    return FeedbackService.instance;
  }

  /**
   * 显示成功提示
   */
  async showSuccess(message: string, duration: number = 2000): Promise<void> {
    hilog.info(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, `Success: ${message}`);

    await promptAction.showToast({
      message: `✅ ${message}`,
      duration
    });
  }

  /**
   * 显示信息提示
   */
  async showInfo(message: string, duration: number = 1500): Promise<void> {
    hilog.info(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, `Info: ${message}`);

    await promptAction.showToast({
      message: `ℹ️ ${message}`,
      duration
    });
  }

  /**
   * 显示警告提示
   */
  async showWarning(message: string, duration: number = 2500): Promise<void> {
    hilog.warn(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, `Warning: ${message}`);

    await promptAction.showToast({
      message: `⚠️ ${message}`,
      duration
    });
  }

  /**
   * 显示加载提示
   */
  async showLoading(options: LoadingOptions): Promise<string> {
    const loadingId = this.generateId();
    this.currentLoadingId = loadingId;

    hilog.info(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, `Loading started: ${options.message}`);

    // 显示加载Toast
    await promptAction.showToast({
      message: `⏳ ${options.message}`,
      duration: 10000 // 长时间显示，需要手动关闭
    });

    return loadingId;
  }

  /**
   * 隐藏加载提示
   */
  async hideLoading(loadingId?: string): Promise<void> {
    if (loadingId && loadingId !== this.currentLoadingId) {
      return; // 不是当前的加载ID，忽略
    }

    this.currentLoadingId = null;
    hilog.info(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, 'Loading hidden');

    // Toast会自动消失，这里不需要特殊处理
  }

  /**
   * 显示进度提示
   */
  async showProgress(options: ProgressOptions): Promise<void> {
    const percentage = options.showPercentage !== false ? ` (${Math.round(options.progress)}%)` : '';
    const message = `${options.message}${percentage}`;

    hilog.debug(LogConstants.DOMAIN_APP, LogConstants.TAG_APP,
      `Progress: ${options.title} - ${options.progress}%`);

    await promptAction.showToast({
      message: `📊 ${message}`,
      duration: 1000
    });
  }

  /**
   * 显示确认对话框
   */
  async showConfirmDialog(
    title: string,
    message: string,
    confirmText: string = '确定',
    cancelText: string = '取消'
  ): Promise<boolean> {
    return new Promise<boolean>((resolve) => {
      promptAction.showDialog({
        title,
        message,
        buttons: [
          {
            text: cancelText,
            color: '#666666'
          },
          {
            text: confirmText,
            color: '#4ECDC4'
          }
        ]
      });
    });
  }

  /**
   * 显示操作结果对话框
   */
  async showResultDialog(
    title: string,
    message: string,
    isSuccess: boolean,
    actions?: Array<FeedbackAction>
  ): Promise<void> {
    const icon = isSuccess ? '✅' : '❌';
    const defaultActions: FeedbackAction[] = [{
      text: '确定',
      callback: () => {}
    }];

    const dialogActions = actions || defaultActions;

    promptAction.showDialog({
      title: `${icon} ${title}`,
      message,
      buttons: [{
        text: dialogActions[0].text,
        color: isSuccess ? '#4CAF50' : '#F44336'
      }]
    });
  }

  /**
   * 显示AI生成进度反馈
   */
  async showAIGenerationFeedback(
    operation: string,
    stage: 'start' | 'processing' | 'success' | 'error',
    details?: string
  ): Promise<void> {
    let message: string;
    let duration: number;

    switch (stage) {
      case 'start':
        message = `🤖 开始${operation}...`;
        duration = 1000;
        break;
      case 'processing':
        message = `🔄 正在${operation}...`;
        duration = 2000;
        break;
      case 'success':
        message = `✨ ${operation}完成！`;
        duration = 2000;
        break;
      case 'error':
        message = `❌ ${operation}失败`;
        duration = 3000;
        break;
      default:
        message = `${operation}`;
        duration = 1500;
    }

    if (details && stage !== 'start') {
      message += `\n${details}`;
    }

    await promptAction.showToast({
      message,
      duration
    });

    hilog.info(LogConstants.DOMAIN_APP, LogConstants.TAG_APP,
      `AI Generation ${stage}: ${operation}${details ? ` - ${details}` : ''}`);
  }

  /**
   * 显示数据操作反馈
   */
  async showDataOperationFeedback(
    operation: string,
    result: 'success' | 'error',
    count?: number,
    errorDetails?: string
  ): Promise<void> {
    if (result === 'success') {
      const countText = count !== undefined ? ` (${count}条)` : '';
      await this.showSuccess(`${operation}成功${countText}`);
    } else {
      const details = errorDetails ? `\n${errorDetails}` : '';
      await promptAction.showToast({
        message: `❌ ${operation}失败${details}`,
        duration: 3000
      });
    }
  }

  /**
   * 显示功能使用提示
   */
  async showFeatureTip(
    feature: string,
    tip: string,
    duration: number = 3000
  ): Promise<void> {
    await promptAction.showToast({
      message: `💡 ${feature}: ${tip}`,
      duration
    });
  }

  /**
   * 显示网络状态反馈
   */
  async showNetworkStatus(
    isConnected: boolean,
    quality?: 'excellent' | 'good' | 'poor'
  ): Promise<void> {
    if (isConnected) {
      let emoji = '🌐';
      let qualityText = '';

      if (quality) {
        switch (quality) {
          case 'excellent':
            emoji = '🟢';
            qualityText = ' (优秀)';
            break;
          case 'good':
            emoji = '🟡';
            qualityText = ' (良好)';
            break;
          case 'poor':
            emoji = '🔴';
            qualityText = ' (较差)';
            break;
        }
      }

      await this.showInfo(`网络已连接${qualityText}`, 1500);
    } else {
      await this.showWarning('网络连接失败，请检查网络设置', 2500);
    }
  }

  /**
   * 显示批量操作反馈
   */
  async showBatchOperationFeedback(
    operation: string,
    total: number,
    success: number,
    failed: number
  ): Promise<void> {
    const successRate = Math.round((success / total) * 100);

    if (failed === 0) {
      await this.showSuccess(`${operation}完成！成功处理${success}条数据`);
    } else {
      await promptAction.showDialog({
        title: `${operation}结果`,
        message: `总计: ${total}条\n成功: ${success}条\n失败: ${failed}条\n成功率: ${successRate}%`,
        buttons: [{
          text: '确定',
          color: failed > success ? '#F44336' : '#4CAF50'
        }]
      });
    }
  }

  /**
   * 生成唯一ID
   */
  private generateId(): string {
    return `feedback_${Date.now()}_${Math.random().toString(36).substring(2, 9)}`;
  }
}