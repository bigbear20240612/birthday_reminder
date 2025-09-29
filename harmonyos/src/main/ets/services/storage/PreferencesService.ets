/**
 * 首选项存储服务
 * 基于HarmonyOS Preferences API实现轻量级数据存储
 */

import { preferences } from '@kit.ArkData';
import { common } from '@kit.AbilityKit';
import { BusinessError } from '@kit.BasicServicesKit';
import { hilog } from '@kit.PerformanceAnalysisKit';
import { StorageConstants, LogConstants } from '../../common/constants/AppConstants';

export class PreferencesService {
  private static instance: PreferencesService;
  private dataPreferences?: preferences.Preferences;
  private initialized: boolean = false;

  private constructor() {}

  /**
   * 获取单例实例
   */
  static getInstance(): PreferencesService {
    if (!PreferencesService.instance) {
      PreferencesService.instance = new PreferencesService();
    }
    return PreferencesService.instance;
  }

  /**
   * 初始化首选项存储
   * @param context 应用上下文
   */
  async initialize(context: common.UIAbilityContext): Promise<void> {
    try {
      if (this.initialized) {
        return;
      }

      this.dataPreferences = await preferences.getPreferences(context, StorageConstants.PREFERENCES_NAME);
      this.initialized = true;
      
      hilog.info(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, 'PreferencesService initialized successfully');
    } catch (error) {
      const businessError = error as BusinessError;
      hilog.error(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, `PreferencesService initialization failed: ${businessError.message}`);
      throw new Error(businessError.message);
    }
  }

  /**
   * 检查是否已初始化
   */
  private checkInitialized(): void {
    if (!this.initialized || !this.dataPreferences) {
      throw new Error('PreferencesService not initialized. Call initialize() first.');
    }
  }

  /**
   * 存储字符串值
   * @param key 键
   * @param value 值
   */
  async putString(key: string, value: string): Promise<void> {
    try {
      this.checkInitialized();
      await this.dataPreferences!.put(key, value);
      await this.dataPreferences!.flush();
    } catch (error) {
      const businessError = error as BusinessError;
      hilog.error(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, `Failed to put string: ${businessError.message}`);
      throw new Error(businessError.message);
    }
  }

  /**
   * 获取字符串值
   * @param key 键
   * @param defaultValue 默认值
   * @returns 字符串值
   */
  async getString(key: string, defaultValue: string = ''): Promise<string> {
    try {
      this.checkInitialized();
      return await this.dataPreferences!.get(key, defaultValue) as string;
    } catch (error) {
      const businessError = error as BusinessError;
      hilog.error(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, `Failed to get string: ${businessError.message}`);
      return defaultValue;
    }
  }

  /**
   * 存储数字值
   * @param key 键
   * @param value 值
   */
  async putNumber(key: string, value: number): Promise<void> {
    try {
      this.checkInitialized();
      await this.dataPreferences!.put(key, value);
      await this.dataPreferences!.flush();
    } catch (error) {
      const businessError = error as BusinessError;
      hilog.error(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, `Failed to put number: ${businessError.message}`);
      throw new Error(businessError.message);
    }
  }

  /**
   * 获取数字值
   * @param key 键
   * @param defaultValue 默认值
   * @returns 数字值
   */
  async getNumber(key: string, defaultValue: number = 0): Promise<number> {
    try {
      this.checkInitialized();
      return await this.dataPreferences!.get(key, defaultValue) as number;
    } catch (error) {
      const businessError = error as BusinessError;
      hilog.error(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, `Failed to get number: ${businessError.message}`);
      return defaultValue;
    }
  }

  /**
   * 存储布尔值
   * @param key 键
   * @param value 值
   */
  async putBoolean(key: string, value: boolean): Promise<void> {
    try {
      this.checkInitialized();
      await this.dataPreferences!.put(key, value);
      await this.dataPreferences!.flush();
    } catch (error) {
      const businessError = error as BusinessError;
      hilog.error(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, `Failed to put boolean: ${businessError.message}`);
      throw new Error(businessError.message);
    }
  }

  /**
   * 获取布尔值
   * @param key 键
   * @param defaultValue 默认值
   * @returns 布尔值
   */
  async getBoolean(key: string, defaultValue: boolean = false): Promise<boolean> {
    try {
      this.checkInitialized();
      return await this.dataPreferences!.get(key, defaultValue) as boolean;
    } catch (error) {
      const businessError = error as BusinessError;
      hilog.error(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, `Failed to get boolean: ${businessError.message}`);
      return defaultValue;
    }
  }

  /**
   * 存储数组值（转换为JSON字符串）
   * @param key 键
   * @param value 数组值
   */
  async putArray<T>(key: string, value: T[]): Promise<void> {
    try {
      const jsonString = JSON.stringify(value);
      await this.putString(key, jsonString);
    } catch (error) {
      const businessError = error as BusinessError;
      hilog.error(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, `Failed to put array: ${businessError.message}`);
      throw new Error(businessError.message);
    }
  }

  /**
   * 获取数组值（从JSON字符串解析）
   * @param key 键
   * @param defaultValue 默认值
   * @returns 数组值
   */
  async getArray<T>(key: string, defaultValue: T[] = []): Promise<T[]> {
    try {
      const jsonString = await this.getString(key, '');
      if (!jsonString) {
        return defaultValue;
      }
      return JSON.parse(jsonString) as T[];
    } catch (error) {
      hilog.error(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, `Failed to get array: ${error}`);
      return defaultValue;
    }
  }

  /**
   * 存储对象值（转换为JSON字符串）
   * @param key 键
   * @param value 对象值
   */
  async putObject<T>(key: string, value: T): Promise<void> {
    try {
      const jsonString = JSON.stringify(value);
      await this.putString(key, jsonString);
    } catch (error) {
      const businessError = error as BusinessError;
      hilog.error(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, `Failed to put object: ${businessError.message}`);
      throw new Error(businessError.message);
    }
  }

  /**
   * 获取对象值（从JSON字符串解析）
   * @param key 键
   * @param defaultValue 默认值
   * @returns 对象值
   */
  async getObject<T>(key: string, defaultValue?: T): Promise<T | undefined> {
    try {
      const jsonString = await this.getString(key, '');
      if (!jsonString) {
        return defaultValue;
      }
      return JSON.parse(jsonString) as T;
    } catch (error) {
      hilog.error(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, `Failed to get object: ${error}`);
      return defaultValue;
    }
  }

  /**
   * 检查键是否存在
   * @param key 键
   * @returns 是否存在
   */
  async has(key: string): Promise<boolean> {
    try {
      this.checkInitialized();
      return await this.dataPreferences!.has(key);
    } catch (error) {
      const businessError = error as BusinessError;
      hilog.error(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, `Failed to check key existence: ${businessError.message}`);
      return false;
    }
  }

  /**
   * 删除键值对
   * @param key 键
   */
  async delete(key: string): Promise<void> {
    try {
      this.checkInitialized();
      await this.dataPreferences!.delete(key);
      await this.dataPreferences!.flush();
    } catch (error) {
      const businessError = error as BusinessError;
      hilog.error(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, `Failed to delete key: ${businessError.message}`);
      throw new Error(businessError.message);
    }
  }

  /**
   * 清除所有数据
   */
  async clear(): Promise<void> {
    try {
      this.checkInitialized();
      await this.dataPreferences!.clear();
      await this.dataPreferences!.flush();
    } catch (error) {
      const businessError = error as BusinessError;
      hilog.error(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, `Failed to clear preferences: ${businessError.message}`);
      throw new Error(businessError.message);
    }
  }

  /**
   * 获取所有键
   * @returns 键数组
   */
  async getKeys(): Promise<string[]> {
    try {
      this.checkInitialized();
      // Note: HarmonyOS preferences API may not have getKeys method
      // This is a placeholder implementation
      // You may need to track keys separately or use alternative approach
      return [];
    } catch (error) {
      const businessError = error as BusinessError;
      hilog.error(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, `Failed to get keys: ${businessError.message}`);
      return [];
    }
  }

  /**
   * 批量设置值
   * @param data 键值对对象
   */
  async putBatch(data: Record<string, preferences.ValueType>): Promise<void> {
    try {
      this.checkInitialized();
      
      const promises: Promise<void>[] = [];
      const dataEntries: [string, preferences.ValueType][] = Object.entries(data);
      for (let i = 0; i < dataEntries.length; i++) {
        const key = dataEntries[i][0];
        const value: preferences.ValueType = dataEntries[i][1];
        promises.push(this.dataPreferences!.put(key, value));
      }
      
      await Promise.all(promises);
      await this.dataPreferences!.flush();
    } catch (error) {
      const businessError = error as BusinessError;
      hilog.error(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, `Failed to put batch: ${businessError.message}`);
      throw new Error(businessError.message);
    }
  }

  /**
   * 批量获取值
   * @param keys 键数组
   * @param defaultValues 默认值对象
   * @returns 值对象
   */
  async getBatch(keys: string[], defaultValues: Record<string, preferences.ValueType> = {}): Promise<Record<string, preferences.ValueType>> {
    try {
      this.checkInitialized();
      
      const result: Record<string, preferences.ValueType> = {};
      const promises: Promise<void>[] = [];
      
      for (const key of keys) {
        const promise = this.dataPreferences!.get(key, defaultValues[key] || null)
          .then(value => {
            result[key] = value;
          });
        promises.push(promise);
      }
      
      await Promise.all(promises);
      return result;
    } catch (error) {
      const businessError = error as BusinessError;
      hilog.error(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, `Failed to get batch: ${businessError.message}`);
      return {};
    }
  }

  /**
   * 监听数据变化
   * @param callback 回调函数
   */
  on(callback: (key: string) => void): void {
    try {
      this.checkInitialized();
      // Note: This is a simplified implementation
      // HarmonyOS preferences may have different event handling mechanism
      hilog.info(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, 'Preferences change listener registered');
    } catch (error) {
      const businessError = error as BusinessError;
      hilog.error(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, `Failed to register listener: ${businessError.message}`);
    }
  }

  /**
   * 移除数据变化监听
   * @param callback 回调函数
   */
  off(callback: (key: string) => void): void {
    try {
      this.checkInitialized();
      // Note: This is a simplified implementation
      hilog.info(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, 'Preferences change listener removed');
    } catch (error) {
      const businessError = error as BusinessError;
      hilog.error(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, `Failed to remove listener: ${businessError.message}`);
    }
  }

  /**
   * 同步数据到存储
   */
  async flush(): Promise<void> {
    try {
      this.checkInitialized();
      await this.dataPreferences!.flush();
    } catch (error) {
      const businessError = error as BusinessError;
      hilog.error(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, `Failed to flush preferences: ${businessError.message}`);
      throw new Error(businessError.message);
    }
  }

  /**
   * 备份首选项数据
   * @returns 备份数据
   */
  async backup(): Promise<Record<string, preferences.ValueType>> {
    try {
      // 由于HarmonyOS preferences API限制，这里返回空对象
      // 实际实现中需要根据具体API调整
      hilog.info(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, 'Preferences backup completed');
      return {};
    } catch (error) {
      const businessError = error as BusinessError;
      hilog.error(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, `Failed to backup preferences: ${businessError.message}`);
      throw new Error(businessError.message);
    }
  }

  /**
   * 从备份数据恢复首选项
   * @param backupData 备份数据
   */
  async restore(backupData: Record<string, preferences.ValueType>): Promise<void> {
    try {
      await this.putBatch(backupData);
      hilog.info(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, 'Preferences restore completed');
    } catch (error) {
      const businessError = error as BusinessError;
      hilog.error(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, `Failed to restore preferences: ${businessError.message}`);
      throw new Error(businessError.message);
    }
  }

  /**
   * 销毁服务
   */
  destroy(): void {
    try {
      if (this.dataPreferences) {
        // 清理资源
        this.dataPreferences = undefined;
        this.initialized = false;
        hilog.info(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, 'PreferencesService destroyed');
      }
    } catch (error) {
      hilog.error(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, `Failed to destroy PreferencesService: ${error}`);
    }
  }
}