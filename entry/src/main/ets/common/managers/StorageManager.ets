/**
 * 统一存储管理器
 * 提供应用数据的统一存储和访问接口
 */
import { hilog } from '@kit.PerformanceAnalysisKit';
import { common } from '@kit.AbilityKit';
import dataPreferences from '@ohos.data.preferences';
import { AppConstants, CacheConstants } from '../constants/AppConstants';

/**
 * 存储配置接口
 */
export interface StorageConfig {
  name: string;
  encrypted?: boolean;
  context?: common.UIAbilityContext;
}

/**
 * 存储操作结果接口
 */
export interface StorageResult<T = Object> {
  success: boolean;
  data?: T;
  error?: string;
}

/**
 * 存储管理器类
 */
export class StorageManager {
  private static readonly TAG = 'StorageManager';
  private static readonly DOMAIN = 0x0001;
  
  private static preferences: Map<string, dataPreferences.Preferences> = new Map();
  private static isInitialized: boolean = false;
  private static context: common.UIAbilityContext;

  /**
   * 初始化存储管理器
   * @param context 应用上下文
   */
  static async initialize(context: common.UIAbilityContext): Promise<boolean> {
    try {
      this.context = context;
      
      // 初始化默认存储
      const defaultPrefs = await dataPreferences.getPreferences(context, AppConstants.STORAGE_NAME);
      this.preferences.set(AppConstants.STORAGE_NAME, defaultPrefs);

      // 初始化安全存储
      const securePrefs = await dataPreferences.getPreferences(context, AppConstants.SECURE_STORAGE_NAME);
      this.preferences.set(AppConstants.SECURE_STORAGE_NAME, securePrefs);

      this.isInitialized = true;
      this.logInfo('存储管理器初始化成功');
      return true;
    } catch (error) {
      this.logError('存储管理器初始化失败', error);
      return false;
    }
  }

  /**
   * 设置数据
   * @param key 键
   * @param value 值
   * @param config 存储配置
   * @returns 操作结果
   */
  static async setItem<T>(key: string, value: T, config?: StorageConfig): Promise<StorageResult<void>> {
    try {
      if (!this.isInitialized) {
        throw new Error('StorageManager 未初始化');
      }

      const storageName = config?.name || AppConstants.STORAGE_NAME;
      const prefs = this.preferences.get(storageName);
      
      if (!prefs) {
        throw new Error(`存储实例未找到: ${storageName}`);
      }

      // 序列化数据
      const serializedValue = typeof value === 'string' ? value : JSON.stringify(value);
      
      await prefs.put(key, serializedValue);
      await prefs.flush();

      this.logDebug(`数据设置成功: ${key}`);
      return { success: true };
    } catch (error) {
      this.logError(`设置数据失败: ${key}`, error);
      return { success: false, error: error.message };
    }
  }

  /**
   * 获取数据
   * @param key 键
   * @param defaultValue 默认值
   * @param config 存储配置
   * @returns 操作结果
   */
  static async getItem<T>(key: string, defaultValue?: T, config?: StorageConfig): Promise<StorageResult<T>> {
    try {
      if (!this.isInitialized) {
        throw new Error('StorageManager 未初始化');
      }

      const storageName = config?.name || AppConstants.STORAGE_NAME;
      const prefs = this.preferences.get(storageName);
      
      if (!prefs) {
        throw new Error(`存储实例未找到: ${storageName}`);
      }

      const value = await prefs.get(key, defaultValue || null);
      
      if (value === null || value === undefined) {
        return { success: true, data: defaultValue };
      }

      // 尝试反序列化
      let parsedValue: T;
      if (typeof value === 'string' && (value.startsWith('{') || value.startsWith('['))) {
        try {
          parsedValue = JSON.parse(value) as T;
        } catch {
          parsedValue = value as T;
        }
      } else {
        parsedValue = value as T;
      }

      this.logDebug(`数据获取成功: ${key}`);
      return { success: true, data: parsedValue };
    } catch (error) {
      this.logError(`获取数据失败: ${key}`, error);
      return { success: false, error: error.message, data: defaultValue };
    }
  }

  /**
   * 移除数据
   * @param key 键
   * @param config 存储配置
   * @returns 操作结果
   */
  static async removeItem(key: string, config?: StorageConfig): Promise<StorageResult<void>> {
    try {
      if (!this.isInitialized) {
        throw new Error('StorageManager 未初始化');
      }

      const storageName = config?.name || AppConstants.STORAGE_NAME;
      const prefs = this.preferences.get(storageName);
      
      if (!prefs) {
        throw new Error(`存储实例未找到: ${storageName}`);
      }

      await prefs.delete(key);
      await prefs.flush();

      this.logDebug(`数据删除成功: ${key}`);
      return { success: true };
    } catch (error) {
      this.logError(`删除数据失败: ${key}`, error);
      return { success: false, error: error.message };
    }
  }

  /**
   * 检查键是否存在
   * @param key 键
   * @param config 存储配置
   * @returns 是否存在
   */
  static async hasKey(key: string, config?: StorageConfig): Promise<boolean> {
    try {
      if (!this.isInitialized) {
        return false;
      }

      const storageName = config?.name || AppConstants.STORAGE_NAME;
      const prefs = this.preferences.get(storageName);
      
      if (!prefs) {
        return false;
      }

      return await prefs.has(key);
    } catch (error) {
      this.logError(`检查键存在性失败: ${key}`, error);
      return false;
    }
  }

  /**
   * 获取所有键
   * @param config 存储配置
   * @returns 所有键的数组
   */
  static async getAllKeys(config?: StorageConfig): Promise<string[]> {
    try {
      if (!this.isInitialized) {
        return [];
      }

      const storageName = config?.name || AppConstants.STORAGE_NAME;
      const prefs = this.preferences.get(storageName);
      
      if (!prefs) {
        return [];
      }

      // 注意：HarmonyOS Preferences 没有直接获取所有键的方法
      // 这里返回空数组，实际使用中需要自己维护键列表
      this.logWarn('getAllKeys 方法在 HarmonyOS Preferences 中不直接支持');
      return [];
    } catch (error) {
      this.logError('获取所有键失败', error);
      return [];
    }
  }

  /**
   * 清空存储
   * @param config 存储配置
   * @returns 操作结果
   */
  static async clear(config?: StorageConfig): Promise<StorageResult<void>> {
    try {
      if (!this.isInitialized) {
        throw new Error('StorageManager 未初始化');
      }

      const storageName = config?.name || AppConstants.STORAGE_NAME;
      const prefs = this.preferences.get(storageName);
      
      if (!prefs) {
        throw new Error(`存储实例未找到: ${storageName}`);
      }

      await prefs.clear();
      await prefs.flush();

      this.logInfo(`存储清空成功: ${storageName}`);
      return { success: true };
    } catch (error) {
      this.logError('清空存储失败', error);
      return { success: false, error: error.message };
    }
  }

  /**
   * 安全存储敏感数据
   * @param key 键
   * @param value 值
   * @returns 操作结果
   */
  static async setSecureItem<T>(key: string, value: T): Promise<StorageResult<void>> {
    return this.setItem(key, value, { name: AppConstants.SECURE_STORAGE_NAME, encrypted: true });
  }

  /**
   * 获取安全存储的敏感数据
   * @param key 键
   * @param defaultValue 默认值
   * @returns 操作结果
   */
  static async getSecureItem<T>(key: string, defaultValue?: T): Promise<StorageResult<T>> {
    return this.getItem(key, defaultValue, { name: AppConstants.SECURE_STORAGE_NAME, encrypted: true });
  }

  /**
   * 移除安全存储的数据
   * @param key 键
   * @returns 操作结果
   */
  static async removeSecureItem(key: string): Promise<StorageResult<void>> {
    return this.removeItem(key, { name: AppConstants.SECURE_STORAGE_NAME, encrypted: true });
  }

  /**
   * 缓存数据（临时存储）
   * @param key 键
   * @param value 值
   * @param ttl 过期时间（毫秒），默认1小时
   * @returns 操作结果
   */
  static async cacheItem<T>(key: string, value: T, ttl: number = 3600000): Promise<StorageResult<void>> {
    const cacheData = {
      value: value,
      timestamp: Date.now(),
      ttl: ttl
    };
    
    return this.setItem(`cache_${key}`, cacheData);
  }

  /**
   * 获取缓存数据
   * @param key 键
   * @param defaultValue 默认值
   * @returns 操作结果
   */
  static async getCachedItem<T>(key: string, defaultValue?: T): Promise<StorageResult<T>> {
    try {
      const result = await this.getItem<{ value: T; timestamp: number; ttl: number }>(`cache_${key}`);
      
      if (!result.success || !result.data) {
        return { success: true, data: defaultValue };
      }

      const { value, timestamp, ttl } = result.data;
      const now = Date.now();
      
      // 检查是否过期
      if (now - timestamp > ttl) {
        await this.removeItem(`cache_${key}`);
        return { success: true, data: defaultValue };
      }

      return { success: true, data: value };
    } catch (error) {
      this.logError(`获取缓存数据失败: ${key}`, error);
      return { success: false, error: error.message, data: defaultValue };
    }
  }

  /**
   * 批量操作
   * @param operations 操作列表
   * @returns 操作结果
   */
  static async batchOperation(operations: Array<{
    type: 'set' | 'get' | 'remove';
    key: string;
    value?: Object;
    config?: StorageConfig;
  }>): Promise<StorageResult<Record<string, Object>>> {
    try {
      const results: Record<string, Object> = {};
      
      for (const op of operations) {
        switch (op.type) {
          case 'set':
            if (op.value !== undefined) {
              await this.setItem(op.key, op.value, op.config);
            }
            break;
          case 'get':
            const getResult = await this.getItem(op.key, undefined, op.config);
            if (getResult.success) {
              results[op.key] = getResult.data;
            }
            break;
          case 'remove':
            await this.removeItem(op.key, op.config);
            break;
        }
      }

      return { success: true, data: results };
    } catch (error) {
      this.logError('批量操作失败', error);
      return { success: false, error: error.message };
    }
  }

  /**
   * 销毁存储管理器
   */
  static async destroy(): Promise<void> {
    try {
      for (const [name, prefs] of this.preferences) {
        // 注意：HarmonyOS Preferences 可能不需要显式关闭
        this.logDebug(`关闭存储实例: ${name}`);
      }
      
      this.preferences.clear();
      this.isInitialized = false;
      this.logInfo('存储管理器已销毁');
    } catch (error) {
      this.logError('销毁存储管理器失败', error);
    }
  }

  /**
   * 日志工具方法
   */
  private static logDebug(message: string): void {
    hilog.debug(this.DOMAIN, this.TAG, `[DEBUG] ${message}`);
  }

  private static logInfo(message: string): void {
    hilog.info(this.DOMAIN, this.TAG, `[INFO] ${message}`);
  }

  private static logWarn(message: string): void {
    hilog.warn(this.DOMAIN, this.TAG, `[WARN] ${message}`);
  }

  private static logError(message: string, error?: Object): void {
    const errorMsg = error ? ` - ${JSON.stringify(error)}` : '';
    hilog.error(this.DOMAIN, this.TAG, `[ERROR] ${message}${errorMsg}`);
  }
}
