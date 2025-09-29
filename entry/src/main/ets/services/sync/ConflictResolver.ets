/**
 * 数据冲突解决器
 * 处理云端同步时的数据冲突，提供多种冲突解决策略
 */

import { 
  DataConflict, ConflictResolution, ConflictStrategy, ConflictType,
  DataType
} from '../../common/types/SyncTypes';
import { Contact } from '../../common/types/ContactTypes';
import { Greeting } from '../../common/types/GreetingTypes';
import { AppSettings } from '../../common/types/SettingsTypes';
import { ContactService } from '../data/ContactService';
import { GreetingService } from '../greeting/GreetingService';
import { SettingsService } from '../settings/SettingsService';
import { hilog } from '@kit.PerformanceAnalysisKit';
import { LogConstants } from '../../common/constants/AppConstants';

export class ConflictResolver {
  private static instance: ConflictResolver;
  private contactService = ContactService.getInstance();
  private greetingService = GreetingService.getInstance();
  private settingsService = SettingsService.getInstance();

  private constructor() {}

  public static getInstance(): ConflictResolver {
    if (!ConflictResolver.instance) {
      ConflictResolver.instance = new ConflictResolver();
    }
    return ConflictResolver.instance;
  }

  /**
   * 解决单个数据冲突
   */
  async resolveConflict(conflict: DataConflict, strategy?: ConflictStrategy): Promise<ConflictResolution> {
    try {
      hilog.info(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, 
        `Resolving conflict: ${conflict.id}, type: ${conflict.conflictType}, strategy: ${strategy}`);

      const resolveStrategy = strategy || ConflictStrategy.LATEST_WINS;
      
      let resolution: ConflictResolution;

      switch (resolveStrategy) {
        case ConflictStrategy.CLIENT_WINS:
          resolution = await this.resolveClientWins(conflict);
          break;
        
        case ConflictStrategy.SERVER_WINS:
          resolution = await this.resolveServerWins(conflict);
          break;
        
        case ConflictStrategy.LATEST_WINS:
          resolution = await this.resolveLatestWins(conflict);
          break;
        
        case ConflictStrategy.MANUAL:
          resolution = await this.resolveManually(conflict);
          break;
        
        default:
          throw new Error(`不支持的冲突解决策略: ${resolveStrategy}`);
      }

      // 应用解决结果
      await this.applyResolution(conflict, resolution);

      hilog.info(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, 
        `Conflict resolved: ${conflict.id}, selected: ${resolution.selectedData}`);

      return resolution;

    } catch (error) {
      hilog.error(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, `Failed to resolve conflict: ${error}`);
      throw error;
    }
  }

  /**
   * 批量解决冲突
   */
  async resolveConflicts(conflicts: DataConflict[], strategy?: ConflictStrategy): Promise<ConflictResolution[]> {
    const resolutions: ConflictResolution[] = [];

    for (const conflict of conflicts) {
      try {
        const resolution = await this.resolveConflict(conflict, strategy);
        resolutions.push(resolution);
      } catch (error) {
        hilog.error(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, 
          `Failed to resolve conflict ${conflict.id}: ${error}`);
        
        // 创建失败的解决结果
        resolutions.push({
          strategy: strategy || ConflictStrategy.LATEST_WINS,
          selectedData: 'local', // 默认保留本地数据
          resolvedAt: new Date().toISOString(),
          resolvedBy: 'system'
        });
      }
    }

    return resolutions;
  }

  /**
   * 智能合并数据
   */
  async mergeData(conflict: DataConflict): Promise<any> {
    try {
      switch (conflict.dataType) {
        case DataType.CONTACTS:
          return await this.mergeContacts(conflict.localData, conflict.remoteData);
        
        case DataType.GREETINGS:
          return await this.mergeGreetings(conflict.localData, conflict.remoteData);
        
        case DataType.SETTINGS:
          return await this.mergeSettings(conflict.localData, conflict.remoteData);
        
        default:
          // 对于未知类型，使用简单的字段合并
          return this.mergeObjects(conflict.localData, conflict.remoteData);
      }
    } catch (error) {
      hilog.error(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, `Data merge failed: ${error}`);
      throw error;
    }
  }

  // 私有方法 - 冲突解决策略

  private async resolveClientWins(conflict: DataConflict): Promise<ConflictResolution> {
    return {
      strategy: ConflictStrategy.CLIENT_WINS,
      selectedData: 'local',
      resolvedAt: new Date().toISOString(),
      resolvedBy: 'system'
    };
  }

  private async resolveServerWins(conflict: DataConflict): Promise<ConflictResolution> {
    return {
      strategy: ConflictStrategy.SERVER_WINS,
      selectedData: 'remote',
      resolvedAt: new Date().toISOString(),
      resolvedBy: 'system'
    };
  }

  private async resolveLatestWins(conflict: DataConflict): Promise<ConflictResolution> {
    const localTime = new Date(conflict.localModified).getTime();
    const remoteTime = new Date(conflict.remoteModified).getTime();
    
    const selectedData = localTime >= remoteTime ? 'local' : 'remote';
    
    return {
      strategy: ConflictStrategy.LATEST_WINS,
      selectedData,
      resolvedAt: new Date().toISOString(),
      resolvedBy: 'system'
    };
  }

  private async resolveManually(conflict: DataConflict): Promise<ConflictResolution> {
    // 在手动模式下，尝试智能合并数据
    try {
      const mergedData = await this.mergeData(conflict);
      
      return {
        strategy: ConflictStrategy.MANUAL,
        selectedData: 'merged',
        mergedData,
        resolvedAt: new Date().toISOString(),
        resolvedBy: 'system_auto_merge'
      };
    } catch (error) {
      // 如果合并失败，则选择最新的数据
      return await this.resolveLatestWins(conflict);
    }
  }

  // 私有方法 - 数据合并

  private async mergeContacts(localContact: Contact, remoteContact: Contact): Promise<Contact> {
    const mergedContact: Contact = { ...localContact };

    // 基本信息合并
    if (remoteContact.name && remoteContact.name.trim()) {
      mergedContact.name = remoteContact.name;
    }

    if (remoteContact.phone && remoteContact.phone.trim()) {
      mergedContact.phone = remoteContact.phone;
    }

    if (remoteContact.email && remoteContact.email.trim()) {
      mergedContact.email = remoteContact.email;
    }

    if (remoteContact.avatar && remoteContact.avatar.trim()) {
      mergedContact.avatar = remoteContact.avatar;
    }

    // 生日信息合并（选择最完整的）
    if (this.isBirthdayMoreComplete(remoteContact.birthday, localContact.birthday)) {
      mergedContact.birthday = remoteContact.birthday;
    }

    // 关系信息合并
    if (remoteContact.relation) {
      mergedContact.relation = remoteContact.relation;
    }

    if (remoteContact.intimacyLevel !== undefined && remoteContact.intimacyLevel > 0) {
      mergedContact.intimacyLevel = remoteContact.intimacyLevel;
    }

    // 标签合并（取并集）
    if (remoteContact.tags && remoteContact.tags.length > 0) {
      const allTags = [...localContact.tags, ...remoteContact.tags];
      mergedContact.tags = Array.from(new Set(allTags)); // 去重
    }

    // 备注合并（优先选择更长的）
    if (remoteContact.notes && remoteContact.notes.length > (localContact.notes?.length || 0)) {
      mergedContact.notes = remoteContact.notes;
    }

    // 时间戳使用最新的
    const localTime = new Date(localContact.updatedAt || localContact.createdAt).getTime();
    const remoteTime = new Date(remoteContact.updatedAt || remoteContact.createdAt).getTime();
    
    if (remoteTime > localTime) {
      mergedContact.updatedAt = remoteContact.updatedAt;
    }

    return mergedContact;
  }

  private async mergeGreetings(localGreeting: Greeting, remoteGreeting: Greeting): Promise<Greeting> {
    const mergedGreeting: Greeting = { ...localGreeting };

    // 内容合并（选择更长的）
    if (remoteGreeting.content.length > localGreeting.content.length) {
      mergedGreeting.content = remoteGreeting.content;
    }

    // 样式和场合信息
    if (remoteGreeting.style) {
      mergedGreeting.style = remoteGreeting.style;
    }

    if (remoteGreeting.occasion) {
      mergedGreeting.occasion = remoteGreeting.occasion;
    }

    // 标签合并（取并集）
    if (remoteGreeting.tags && remoteGreeting.tags.length > 0) {
      const allTags = [...localGreeting.tags, ...remoteGreeting.tags];
      mergedGreeting.tags = Array.from(new Set(allTags));
    }

    // 使用统计合并（取最大值）
    mergedGreeting.usageCount = Math.max(localGreeting.usageCount, remoteGreeting.usageCount);
    
    if (remoteGreeting.rating > localGreeting.rating) {
      mergedGreeting.rating = remoteGreeting.rating;
    }

    // 时间戳使用最新的
    const localTime = new Date(localGreeting.updatedAt || localGreeting.createdAt).getTime();
    const remoteTime = new Date(remoteGreeting.updatedAt || remoteGreeting.createdAt).getTime();
    
    if (remoteTime > localTime) {
      mergedGreeting.updatedAt = remoteGreeting.updatedAt;
    }

    return mergedGreeting;
  }

  private async mergeSettings(localSettings: AppSettings, remoteSettings: AppSettings): Promise<AppSettings> {
    const mergedSettings: AppSettings = { ...localSettings };

    // 主题设置合并
    if (remoteSettings.theme) {
      mergedSettings.theme = {
        ...mergedSettings.theme,
        ...remoteSettings.theme
      };
    }

    // 通知设置合并
    if (remoteSettings.notification) {
      mergedSettings.notification = {
        ...mergedSettings.notification,
        ...remoteSettings.notification
      };
    }

    // 数据设置合并
    if (remoteSettings.data) {
      mergedSettings.data = {
        ...mergedSettings.data,
        ...remoteSettings.data
      };
    }

    // AI设置合并
    if (remoteSettings.ai) {
      mergedSettings.ai = {
        ...mergedSettings.ai,
        ...remoteSettings.ai
      };
    }

    // 安全设置合并
    if (remoteSettings.security) {
      mergedSettings.security = {
        ...mergedSettings.security,
        ...remoteSettings.security
      };
    }

    // 使用最新的版本号和时间戳
    const localTime = new Date(localSettings.updatedAt).getTime();
    const remoteTime = new Date(remoteSettings.updatedAt).getTime();
    
    if (remoteTime > localTime) {
      mergedSettings.version = remoteSettings.version;
      mergedSettings.updatedAt = remoteSettings.updatedAt;
    }

    return mergedSettings;
  }

  private mergeObjects(localObj: any, remoteObj: any): any {
    const merged = { ...localObj };

    for (const key in remoteObj) {
      if (remoteObj.hasOwnProperty(key)) {
        const remoteValue = remoteObj[key];
        const localValue = localObj[key];

        if (remoteValue === null || remoteValue === undefined) {
          continue; // 跳过空值
        }

        if (localValue === null || localValue === undefined) {
          merged[key] = remoteValue;
        } else if (typeof remoteValue === 'object' && typeof localValue === 'object') {
          // 递归合并对象
          merged[key] = this.mergeObjects(localValue, remoteValue);
        } else if (Array.isArray(remoteValue) && Array.isArray(localValue)) {
          // 合并数组（取并集）
          merged[key] = Array.from(new Set([...localValue, ...remoteValue]));
        } else if (typeof remoteValue === 'string' && remoteValue.length > 0) {
          // 字符串：选择更长的
          if (typeof localValue === 'string') {
            merged[key] = remoteValue.length > localValue.length ? remoteValue : localValue;
          } else {
            merged[key] = remoteValue;
          }
        } else if (typeof remoteValue === 'number') {
          // 数字：通常选择更大的值
          if (typeof localValue === 'number') {
            merged[key] = Math.max(localValue, remoteValue);
          } else {
            merged[key] = remoteValue;
          }
        } else {
          // 其他类型：使用远程值
          merged[key] = remoteValue;
        }
      }
    }

    return merged;
  }

  // 私有方法 - 辅助函数

  private isBirthdayMoreComplete(birthday1: any, birthday2: any): boolean {
    if (!birthday1) return false;
    if (!birthday2) return true;

    let score1 = 0;
    let score2 = 0;

    // 检查完整性得分
    if (birthday1.date) score1++;
    if (birthday1.lunarDate) score1++;
    if (birthday1.age !== undefined) score1++;
    if (birthday1.daysUntilBirthday !== undefined) score1++;

    if (birthday2.date) score2++;
    if (birthday2.lunarDate) score2++;
    if (birthday2.age !== undefined) score2++;
    if (birthday2.daysUntilBirthday !== undefined) score2++;

    return score1 > score2;
  }

  private async applyResolution(conflict: DataConflict, resolution: ConflictResolution): Promise<void> {
    try {
      let dataToApply: any;

      switch (resolution.selectedData) {
        case 'local':
          dataToApply = conflict.localData;
          break;
        
        case 'remote':
          dataToApply = conflict.remoteData;
          break;
        
        case 'merged':
          dataToApply = resolution.mergedData;
          break;
        
        default:
          throw new Error(`无效的解决选择: ${resolution.selectedData}`);
      }

      // 根据数据类型应用解决结果
      await this.applyDataByType(conflict.dataType, dataToApply);

    } catch (error) {
      hilog.error(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, `Failed to apply resolution: ${error}`);
      throw error;
    }
  }

  private async applyDataByType(dataType: DataType, data: any): Promise<void> {
    switch (dataType) {
      case DataType.CONTACTS:
        await this.contactService.updateContact(data.id, data);
        break;
      
      case DataType.GREETINGS:
        await this.greetingService.updateGreeting(data.id, data);
        break;
      
      case DataType.SETTINGS:
        await this.settingsService.updateSettings(data);
        break;
      
      default:
        hilog.warn(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, `Unknown data type for apply: ${dataType}`);
    }
  }

  /**
   * 检测数据冲突
   */
  async detectConflicts(localData: any[], remoteData: any[], dataType: DataType): Promise<DataConflict[]> {
    const conflicts: DataConflict[] = [];
    const remoteDataMap = new Map(remoteData.map(item => [item.id, item]));

    for (const localItem of localData) {
      const remoteItem = remoteDataMap.get(localItem.id);
      
      if (remoteItem) {
        const conflict = await this.checkDataConflict(localItem, remoteItem, dataType);
        if (conflict) {
          conflicts.push(conflict);
        }
      }
    }

    return conflicts;
  }

  private async checkDataConflict(localData: any, remoteData: any, dataType: DataType): Promise<DataConflict | null> {
    const localModified = new Date(localData.updatedAt || localData.createdAt).getTime();
    const remoteModified = new Date(remoteData.updatedAt || remoteData.createdAt).getTime();

    // 检查是否存在实质性差异
    const hasConflict = await this.hasSubstantialDifference(localData, remoteData, dataType);
    
    if (!hasConflict) {
      return null; // 没有冲突
    }

    // 确定冲突类型
    let conflictType: ConflictType;
    
    if (Math.abs(localModified - remoteModified) < 1000) { // 1秒内的修改视为同时修改
      conflictType = ConflictType.MODIFIED_BOTH;
    } else if (localData.deleted && !remoteData.deleted) {
      conflictType = ConflictType.DELETED_LOCAL;
    } else if (!localData.deleted && remoteData.deleted) {
      conflictType = ConflictType.DELETED_REMOTE;
    } else {
      conflictType = ConflictType.MODIFIED_BOTH;
    }

    return {
      id: `conflict_${localData.id}_${Date.now()}`,
      dataType,
      localData,
      remoteData,
      conflictType,
      localModified: localData.updatedAt || localData.createdAt,
      remoteModified: remoteData.updatedAt || remoteData.createdAt,
      resolved: false
    };
  }

  private async hasSubstantialDifference(localData: any, remoteData: any, dataType: DataType): Promise<boolean> {
    switch (dataType) {
      case DataType.CONTACTS:
        return this.hasContactDifference(localData, remoteData);
      
      case DataType.GREETINGS:
        return this.hasGreetingDifference(localData, remoteData);
      
      case DataType.SETTINGS:
        return this.hasSettingsDifference(localData, remoteData);
      
      default:
        return JSON.stringify(localData) !== JSON.stringify(remoteData);
    }
  }

  private hasContactDifference(local: Contact, remote: Contact): boolean {
    return (
      local.name !== remote.name ||
      local.phone !== remote.phone ||
      local.email !== remote.email ||
      local.birthday.date !== remote.birthday.date ||
      local.relation !== remote.relation ||
      JSON.stringify(local.tags.sort()) !== JSON.stringify(remote.tags.sort())
    );
  }

  private hasGreetingDifference(local: Greeting, remote: Greeting): boolean {
    return (
      local.content !== remote.content ||
      local.style !== remote.style ||
      local.occasion !== remote.occasion ||
      JSON.stringify(local.tags.sort()) !== JSON.stringify(remote.tags.sort())
    );
  }

  private hasSettingsDifference(local: AppSettings, remote: AppSettings): boolean {
    // 比较重要的设置项
    return (
      local.theme.mode !== remote.theme.mode ||
      local.notification.enabled !== remote.notification.enabled ||
      local.ai.enabled !== remote.ai.enabled ||
      local.security.appLock !== remote.security.appLock
    );
  }
}