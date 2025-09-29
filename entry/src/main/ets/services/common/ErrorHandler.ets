/**
 * 统一错误处理服务
 * 提供错误分类、日志记录和用户友好的错误提示
 */

import { hilog } from '@kit.PerformanceAnalysisKit';
import { promptAction } from '@kit.ArkUI';
import { LogConstants } from '../../common/constants/AppConstants';

export enum ErrorType {
  NETWORK = 'network',
  VALIDATION = 'validation',
  AI_SERVICE = 'ai_service',
  DATA_ACCESS = 'data_access',
  PERMISSION = 'permission',
  SYSTEM = 'system',
  USER_INPUT = 'user_input'
}

export interface ErrorContext {
  operation?: string;
  contact?: string;
  field?: string;
  value?: string;
  rule?: string;
}

export interface ErrorInfo {
  type: ErrorType;
  code?: string;
  message: string;
  originalError?: Error;
  context?: ErrorContext;
  userMessage?: string;
  suggestions?: string[];
}

export class ErrorHandler {
  private static instance: ErrorHandler;

  private constructor() {}

  static getInstance(): ErrorHandler {
    if (!ErrorHandler.instance) {
      ErrorHandler.instance = new ErrorHandler();
    }
    return ErrorHandler.instance;
  }

  /**
   * 处理错误并显示用户友好的提示
   */
  async handleError(errorInfo: ErrorInfo): Promise<void> {
    // 记录详细错误日志
    this.logError(errorInfo);

    // 显示用户友好的错误提示
    await this.showUserFriendlyError(errorInfo);
  }

  /**
   * 快速创建并处理错误
   */
  async handleQuickError(
    type: ErrorType,
    message: string,
    originalError?: Error,
    userMessage?: string
  ): Promise<void> {
    const errorInfo: ErrorInfo = {
      type,
      message,
      originalError,
      userMessage: userMessage || this.getDefaultUserMessage(type)
    };

    await this.handleError(errorInfo);
  }

  /**
   * 记录错误日志
   */
  private logError(errorInfo: ErrorInfo): void {
    const logMessage = `[${errorInfo.type.toUpperCase()}] ${errorInfo.message}`;

    if (errorInfo.originalError) {
      hilog.error(
        LogConstants.DOMAIN_APP,
        LogConstants.TAG_APP,
        `${logMessage} | Original: ${errorInfo.originalError.message}`
      );
    } else {
      hilog.error(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, logMessage);
    }

    // 如果有上下文信息，也记录下来
    if (errorInfo.context) {
      hilog.debug(
        LogConstants.DOMAIN_APP,
        LogConstants.TAG_APP,
        `Error context: ${JSON.stringify(errorInfo.context)}`
      );
    }
  }

  /**
   * 显示用户友好的错误提示
   */
  private async showUserFriendlyError(errorInfo: ErrorInfo): Promise<void> {
    const userMessage = errorInfo.userMessage || this.getDefaultUserMessage(errorInfo.type);
    const suggestions = errorInfo.suggestions || this.getDefaultSuggestions(errorInfo.type);

    // 对于严重错误，显示对话框
    if (this.isSevereError(errorInfo.type)) {
      await this.showErrorDialog(userMessage, suggestions);
    } else {
      // 对于一般错误，显示Toast提示
      await this.showErrorToast(userMessage);
    }
  }

  /**
   * 显示错误对话框
   */
  private async showErrorDialog(message: string, suggestions: string[]): Promise<void> {
    const suggestionText = suggestions.length > 0
      ? `\n\n建议解决方案：\n${suggestions.map((s, i) => `${i + 1}. ${s}`).join('\n')}`
      : '';

    promptAction.showDialog({
      title: '操作失败',
      message: message + suggestionText,
      buttons: [
        {
          text: '确定',
          color: '#4ECDC4'
        }
      ]
    });
  }

  /**
   * 显示错误Toast
   */
  private async showErrorToast(message: string): Promise<void> {
    promptAction.showToast({
      message,
      duration: 2500
    });
  }

  /**
   * 判断是否为严重错误
   */
  private isSevereError(type: ErrorType): boolean {
    return [
      ErrorType.SYSTEM,
      ErrorType.PERMISSION,
      ErrorType.DATA_ACCESS
    ].includes(type);
  }

  /**
   * 获取默认用户消息
   */
  private getDefaultUserMessage(type: ErrorType): string {
    const messageMap: Record<ErrorType, string> = {
      [ErrorType.NETWORK]: '网络连接失败，请检查网络设置',
      [ErrorType.VALIDATION]: '输入信息有误，请检查后重试',
      [ErrorType.AI_SERVICE]: 'AI服务暂时不可用，请稍后重试',
      [ErrorType.DATA_ACCESS]: '数据访问失败，请重启应用',
      [ErrorType.PERMISSION]: '缺少必要权限，请到设置中开启',
      [ErrorType.SYSTEM]: '系统错误，请联系技术支持',
      [ErrorType.USER_INPUT]: '输入格式不正确，请重新输入'
    };

    return messageMap[type] || '操作失败，请重试';
  }

  /**
   * 获取默认建议
   */
  private getDefaultSuggestions(type: ErrorType): string[] {
    const suggestionMap: Record<ErrorType, string[]> = {
      [ErrorType.NETWORK]: [
        '检查WiFi或移动数据连接',
        '尝试切换网络环境',
        '稍后重试'
      ],
      [ErrorType.VALIDATION]: [
        '检查必填字段是否完整',
        '确认日期格式是否正确',
        '验证联系方式格式'
      ],
      [ErrorType.AI_SERVICE]: [
        '检查API密钥配置',
        '确认网络连接正常',
        '尝试更换AI模型'
      ],
      [ErrorType.DATA_ACCESS]: [
        '重启应用',
        '清除应用缓存',
        '检查存储空间'
      ],
      [ErrorType.PERMISSION]: [
        '到系统设置中开启应用权限',
        '重新安装应用',
        '联系技术支持'
      ],
      [ErrorType.SYSTEM]: [
        '重启应用',
        '更新到最新版本',
        '联系技术支持'
      ],
      [ErrorType.USER_INPUT]: [
        '参考示例格式输入',
        '检查特殊字符',
        '确认数据类型正确'
      ]
    };

    return suggestionMap[type] || ['重试操作', '联系技术支持'];
  }

  /**
   * 创建网络错误
   */
  static createNetworkError(originalError: Error, context?: ErrorContext): ErrorInfo {
    const errorInfo: ErrorInfo = {
      type: ErrorType.NETWORK,
      message: 'Network request failed',
      originalError,
      context,
      userMessage: '网络请求失败，请检查网络连接',
      suggestions: [
        '检查WiFi或移动数据连接',
        '尝试刷新页面',
        '稍后重试'
      ]
    };
    return errorInfo;
  }

  /**
   * 创建AI服务错误
   */
  static createAIServiceError(originalError: Error, operation: string): ErrorInfo {
    const contextData: ErrorContext = { operation: operation };
    const errorInfo: ErrorInfo = {
      type: ErrorType.AI_SERVICE,
      message: `AI service operation failed: ${operation}`,
      originalError,
      context: contextData,
      userMessage: 'AI功能暂时不可用，请稍后重试',
      suggestions: [
        '检查API密钥配置是否正确',
        '确认网络连接正常',
        '尝试重新配置AI模型'
      ]
    };
    return errorInfo;
  }

  /**
   * 创建验证错误
   */
  static createValidationError(field: string, value: string | number | boolean, rule: string): ErrorInfo {
    const contextData: ErrorContext = { field: field, value: value.toString(), rule: rule };
    const errorInfo: ErrorInfo = {
      type: ErrorType.VALIDATION,
      message: `Validation failed for field ${field}: ${rule}`,
      context: contextData,
      userMessage: `${field}验证失败，请检查输入格式`,
      suggestions: [
        '检查必填字段是否完整',
        '确认格式是否正确',
        '参考示例输入'
      ]
    };
    return errorInfo;
  }

  /**
   * 创建数据访问错误
   */
  static createDataAccessError(operation: string, originalError: Error): ErrorInfo {
    const contextData: ErrorContext = { operation: operation };
    const errorInfo: ErrorInfo = {
      type: ErrorType.DATA_ACCESS,
      message: `Data access failed: ${operation}`,
      originalError,
      context: contextData,
      userMessage: '数据操作失败，请重试',
      suggestions: [
        '重启应用',
        '检查存储空间',
        '清除应用缓存'
      ]
    };
    return errorInfo;
  }
}