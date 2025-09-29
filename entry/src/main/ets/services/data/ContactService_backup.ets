/**
 * 联系人数据服务
 * 提供联系人的CRUD操作和业务逻辑
 */

import { BusinessError } from '@kit.BasicServicesKit';
import { hilog } from '@kit.PerformanceAnalysisKit';
import { relationalStore } from '@kit.ArkData';
import { DatabaseService } from '../storage/DatabaseService';
import { ContactModel } from '../../models/ContactModel';
import { 
  Contact, 
  CreateContactParams, 
  UpdateContactParams, 
  ContactSearchParams, 
  ContactStatistics,
  ContactSortField,
  ContactImportData,
  ContactImportResult,
  ContactOperationType,
  ContactOperationRecord,
  UpcomingBirthdayStats,
  BirthdayInfo,
  AgeDistribution,
  RelationStats,
  GenderStats,
  CustomAttribute
} from '../../common/types/ContactTypes';
import { ValidationResult, ErrorCode, RelationType, Gender } from '../../common/types/CommonTypes';
import { StorageConstants, LogConstants, BusinessConstants } from '../../common/constants/AppConstants';
import { DateUtils } from '../../common/utils/DateUtils';


class AgeDistributionImpl implements AgeDistribution {
  under18: number = 0;
  age18to30: number = 0;
  age31to50: number = 0;
  over50: number = 0;
}

class RelationStatsImpl implements RelationStats {
  family: number = 0;
  friend: number = 0;
  colleague: number = 0;
  other: number = 0;
}

class GenderStatsImpl implements GenderStats {
  male: number = 0;
  female: number = 0;
  unknown: number = 0;
}

class ContactStatisticsImpl implements ContactStatistics {
  total: number = 0;
  byRelation: RelationStats;
  byGender: GenderStats;
  byAge: AgeDistribution = new AgeDistributionImpl();
  upcomingBirthdays: UpcomingBirthdayStats;
  averageIntimacyLevel: number = 0;
  favoriteCount: number = 0;

  constructor() {
    this.byRelation = new RelationStatsImpl();
    this.byGender = new GenderStatsImpl();
    this.upcomingBirthdays = new UpcomingBirthdayStatsImpl();
  }
}

class UpcomingBirthdayStatsImpl implements UpcomingBirthdayStats {
  today: number = 0;
  thisWeek: number = 0;
  thisMonth: number = 0;
  nextMonth: number = 0;
}

interface LogData extends Record<string, relationalStore.ValueType> {
  id: string;
  type: ContactOperationType;
  contact_id: string;
  contact_ids: string;
  old_data: string;
  new_data: string;
  timestamp: string;
  operator: string;
  description: string;
}


export class ContactService {
  private static instance: ContactService;
  private databaseService: DatabaseService;

  private constructor() {
    this.databaseService = DatabaseService.getInstance();
  }

  /**
   * 获取单例实例
   */
  static getInstance(): ContactService {
    if (!ContactService.instance) {
      ContactService.instance = new ContactService();
    }
    return ContactService.instance;
  }

  /**
   * 创建联系人
   * @param params 创建参数
   * @returns 创建的联系人
   */
  async createContact(params: CreateContactParams): Promise<Contact> {
    try {
      // 验证数据
      const validationResult = ContactModel.validate(params);
      if (!validationResult.isValid) {
        throw new Error(`数据验证失败: ${validationResult.errors.join(', ')}`);
      }

      // 检查联系人数量限制
      const totalCount = await this.databaseService.count(StorageConstants.TABLE_CONTACTS);
      if (totalCount >= BusinessConstants.MAX_CONTACTS) {
        throw new Error(`联系人数量已达到上限 ${BusinessConstants.MAX_CONTACTS}`);
      }

      // 创建联系人模型
      const contact = ContactModel.create(params);

      // 转换数据格式用于数据库存储
      const dbData = this.contactToDbData(contact);

      // 插入数据库
      await this.databaseService.insert(StorageConstants.TABLE_CONTACTS, dbData);

      // 记录操作日志
      await this.logOperation({
        type: ContactOperationType.CREATE,
        contactId: contact.id,
        newData: contact,
        description: `创建联系人: ${contact.name}`
      });

      hilog.info(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, `Contact created: ${contact.id}`);
      return contact;
    } catch (error) {
      const businessError = error as BusinessError;
      hilog.error(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, `Failed to create contact: ${businessError.message}`);
      throw new Error(businessError.message);
    }
  }

  /**
   * 更新联系人
   * @param params 更新参数
   * @returns 更新后的联系人
   */
  async updateContact(params: UpdateContactParams): Promise<Contact> {
    try {
      // 验证数据
      const validationResult = ContactModel.validate(params);
      if (!validationResult.isValid) {
        throw new Error(`数据验证失败: ${validationResult.errors.join(', ')}`);
      }

      // 获取原有联系人数据
      const existingContact = await this.getContactById(params.id);
      if (!existingContact) {
        throw new Error('联系人不存在');
      }

      // 创建联系人模型并更新
      const contactModel = new ContactModel(existingContact);
      const updatedContact = contactModel.update(params);

      // 转换数据格式用于数据库存储
      const dbData = this.contactToDbData(updatedContact);

      // 更新数据库
      const rowsAffected = await this.databaseService.update(
        StorageConstants.TABLE_CONTACTS,
        dbData,
        'id = ?',
        [params.id]
      );

      if (rowsAffected === 0) {
        throw new Error('联系人更新失败');
      }

      // 记录操作日志
      await this.logOperation({
        type: ContactOperationType.UPDATE,
        contactId: params.id,
        oldData: existingContact,
        newData: updatedContact,
        description: `更新联系人: ${updatedContact.name}`
      });

      hilog.info(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, `Contact updated: ${params.id}`);
      return updatedContact;
    } catch (error) {
      const businessError = error as BusinessError;
      hilog.error(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, `Failed to update contact: ${businessError.message}`);
      throw new Error(businessError.message);
    }
  }

  /**
   * 删除联系人
   * @param contactId 联系人ID
   * @returns 是否成功
   */
  async deleteContact(contactId: string): Promise<boolean> {
    try {
      // 获取联系人数据用于日志记录
      const existingContact = await this.getContactById(contactId);
      if (!existingContact) {
        throw new Error('联系人不存在');
      }

      await this.databaseService.executeTransaction(async () => {
        // 删除相关的祝福历史记录
        await this.databaseService.delete(
          StorageConstants.TABLE_GREETING_HISTORY,
          'contact_id = ?',
          [contactId]
        );

        // 删除联系人
        const rowsAffected = await this.databaseService.delete(
          StorageConstants.TABLE_CONTACTS,
          'id = ?',
          [contactId]
        );

        if (rowsAffected === 0) {
          throw new Error('联系人删除失败');
        }
      });

      // 记录操作日志
      await this.logOperation({
        type: ContactOperationType.DELETE,
        contactId: contactId,
        oldData: existingContact,
        description: `删除联系人: ${existingContact.name}`
      });

      hilog.info(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, `Contact deleted: ${contactId}`);
      return true;
    } catch (error) {
      const businessError = error as BusinessError;
      hilog.error(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, `Failed to delete contact: ${businessError.message}`);
      throw new Error(businessError.message);
    }
  }

  /**
   * 批量删除联系人
   * @param contactIds 联系人ID数组
   * @returns 删除成功的数量
   */
  async batchDeleteContacts(contactIds: string[]): Promise<number> {
    try {
      if (contactIds.length === 0) {
        return 0;
      }

      let deletedCount = 0;

      await this.databaseService.executeTransaction(async () => {
        for (const contactId of contactIds) {
          const success = await this.deleteContact(contactId);
          if (success) {
            deletedCount++;
          }
        }
      });

      // 记录批量操作日志
      await this.logOperation({
        type: ContactOperationType.BATCH_DELETE,
        contactIds: contactIds,
        description: `批量删除联系人: ${deletedCount}/${contactIds.length}`
      });

      hilog.info(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, `Batch deleted ${deletedCount} contacts`);
      return deletedCount;
    } catch (error) {
      const businessError = error as BusinessError;
      hilog.error(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, `Failed to batch delete contacts: ${businessError.message}`);
      throw new Error(businessError.message);
    }
  }

  /**
   * 根据ID获取联系人
   * @param contactId 联系人ID
   * @returns 联系人信息
   */
  async getContactById(contactId: string): Promise<Contact | null> {
    try {
      const dbData = await this.databaseService.queryFirst(
        StorageConstants.TABLE_CONTACTS,
        'id = ?',
        [contactId]
      );

      if (!dbData) {
        return null;
      }

      return this.dbDataToContact(dbData);
    } catch (error) {
      hilog.error(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, `Failed to get contact by ID: ${error}`);
      return null;
    }
  }

  /**
   * 搜索联系人
   * @param params 搜索参数
   * @returns 搜索结果
   */
  async searchContacts(params: ContactSearchParams = {}): Promise<Contact[]> {
    try {
      let whereClause = '1=1';
      const whereArgs: string[] = [];

      // 关键词搜索
      if (params.keyword && params.keyword.trim() !== '') {
        whereClause += ' AND (name LIKE ? OR phone LIKE ? OR email LIKE ? OR notes LIKE ?)';
        const keyword = `%${params.keyword.trim()}%`;
        whereArgs.push(keyword, keyword, keyword, keyword);
      }

      // 关系类型筛选
      if (params.relation) {
        whereClause += ' AND relation = ?';
        whereArgs.push(params.relation);
      }

      // 性别筛选
      if (params.gender) {
        whereClause += ' AND gender = ?';
        whereArgs.push(params.gender);
      }

      // 农历生日筛选
      if (params.isLunar !== undefined) {
        whereClause += ' AND birthday_is_lunar = ?';
        whereArgs.push(params.isLunar ? '1' : '0');
      }

      // 即将生日筛选
      if (params.hasUpcomingBirthday) {
        whereClause += ' AND birthday_days_until_birthday <= 7 AND birthday_days_until_birthday >= 0';
      }

      // 亲密度筛选
      if (params.intimacyLevel) {
        whereClause += ' AND intimacy_level = ?';
        whereArgs.push(params.intimacyLevel.toString());
      }

      // 收藏筛选
      if (params.isFavorite !== undefined) {
        whereClause += ' AND is_favorite = ?';
        whereArgs.push(params.isFavorite ? '1' : '0');
      }

      // 标签筛选
      if (params.tags && params.tags.length > 0) {
        const tagConditions = params.tags.map(() => 'tags LIKE ?').join(' OR ');
        whereClause += ` AND (${tagConditions})`;
        params.tags.forEach(tag => {
          whereArgs.push(`%"${tag}"%`);
        });
      }

      // 排序
      let orderBy = 'created_at DESC';
      if (params.sortBy) {
        const direction = params.sortOrder === 'asc' ? 'ASC' : 'DESC';
        switch (params.sortBy) {
          case ContactSortField.NAME:
            orderBy = `name ${direction}`;
            break;
          case ContactSortField.BIRTHDAY:
            orderBy = `birthday_date ${direction}`;
            break;
          case ContactSortField.CREATED_AT:
            orderBy = `created_at ${direction}`;
            break;
          case ContactSortField.UPDATED_AT:
            orderBy = `updated_at ${direction}`;
            break;
          case ContactSortField.INTIMACY_LEVEL:
            orderBy = `intimacy_level ${direction}`;
            break;
          case ContactSortField.DAYS_UNTIL_BIRTHDAY:
            orderBy = `birthday_days_until_birthday ASC`;
            break;
          default:
            orderBy = `created_at ${direction}`;
        }
      }

      // 分页
      const limit: number = params.pageSize || BusinessConstants.DEFAULT_PAGE_SIZE;
      const offset: number = params.page ? (params.page - 1) * limit : 0;

      const dbResults = await this.databaseService.query(
        StorageConstants.TABLE_CONTACTS,
        undefined,
        whereClause,
        whereArgs,
        orderBy,
        limit,
        offset
      );

      return dbResults.map(dbData => this.dbDataToContact(dbData));
    } catch (error) {
      hilog.error(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, `Failed to search contacts: ${error}`);
      return [];
    }
  }

  /**
   * 获取联系人统计信息
   * @returns 统计信息
   */
  async getContactStatistics(): Promise<ContactStatistics> {
    try {
      // 总数
      const total = await this.databaseService.count(StorageConstants.TABLE_CONTACTS);

      // 按关系分组统计
      const relationStats = await this.databaseService.query(
        StorageConstants.TABLE_CONTACTS,
        ['relation', 'COUNT(*) as count'],
        undefined,
        undefined,
        'relation'
      );

      // 按性别分组统计
      const genderStats = await this.databaseService.query(
        StorageConstants.TABLE_CONTACTS,
        ['gender', 'COUNT(*) as count'],
        undefined,
        undefined,
        'gender'
      );

      // 年龄分组统计
      const ageStats: AgeDistribution = {
        under18: await this.databaseService.count(StorageConstants.TABLE_CONTACTS, 'birthday_age < ?', ['18']),
        age18to30: await this.databaseService.count(StorageConstants.TABLE_CONTACTS, 'birthday_age >= ? AND birthday_age <= ?', ['18', '30']),
        age31to50: await this.databaseService.count(StorageConstants.TABLE_CONTACTS, 'birthday_age >= ? AND birthday_age <= ?', ['31', '50']),
        over50: await this.databaseService.count(StorageConstants.TABLE_CONTACTS, 'birthday_age > ?', ['50'])
      };

      // 即将到来的生日统计
      const today = await this.databaseService.count(StorageConstants.TABLE_CONTACTS, 'birthday_days_until_birthday = ?', ['0']);
      const thisWeek = await this.databaseService.count(StorageConstants.TABLE_CONTACTS, 'birthday_days_until_birthday > ? AND birthday_days_until_birthday <= ?', ['0', '7']);
      const thisMonth = await this.databaseService.count(StorageConstants.TABLE_CONTACTS, 'birthday_days_until_birthday > ? AND birthday_days_until_birthday <= ?', ['7', '30']);
      const nextMonth = await this.databaseService.count(StorageConstants.TABLE_CONTACTS, 'birthday_days_until_birthday > ? AND birthday_days_until_birthday <= ?', ['30', '60']);

      // 平均亲密度
      const intimacyResult = await this.databaseService.query(
        StorageConstants.TABLE_CONTACTS,
        ['AVG(intimacy_level) as avg_intimacy']
      );
      const averageIntimacyLevel = intimacyResult.length > 0 ? (intimacyResult[0].avg_intimacy as number) || 0 : 0;

      // 收藏数量
      const favoriteCount = await this.databaseService.count(StorageConstants.TABLE_CONTACTS, 'is_favorite = ?', ['1']);

      const upcomingBirthdaysStats: UpcomingBirthdayStats = {
        today: today,
        thisWeek: thisWeek,
        thisMonth: thisMonth,
        nextMonth: nextMonth
      };

      const result = this.createContactStatistics(
        total,
        this.arrayToRelationStats(relationStats),
        this.arrayToGenderStats(genderStats),
        ageStats,
        upcomingBirthdaysStats,
        Math.round(averageIntimacyLevel * 10) / 10,
        favoriteCount
      );
      
      return result;
    } catch (error) {
      hilog.error(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, `Failed to get contact statistics: ${error}`);
      
      // 返回默认统计信息
      const defaultStats = this.createDefaultContactStatistics();
      return defaultStats;
    }
  }

  /**
   * 获取今日生日联系人
   * @returns 今日生日联系人列表
   */
  async getTodayBirthdayContacts(): Promise<Contact[]> {
    return this.searchContacts({
      sortBy: ContactSortField.NAME,
      sortOrder: 'asc'
    }).then(contacts => 
      contacts.filter(contact => contact.birthday.daysUntilBirthday === 0)
    );
  }

  /**
   * 获取即将到来的生日联系人
   * @param days 提前天数
   * @returns 即将生日联系人列表
   */
  async getUpcomingBirthdayContacts(days: number = 7): Promise<Contact[]> {
    return this.searchContacts({
      sortBy: ContactSortField.DAYS_UNTIL_BIRTHDAY,
      sortOrder: 'asc'
    }).then(contacts => 
      contacts.filter(contact => {
        const daysUntil = contact.birthday.daysUntilBirthday || 365;
        return daysUntil > 0 && daysUntil <= days;
      })
    );
  }

  /**
   * 获取本月生日联系人
   * @returns 本月生日的联系人列表
   */
  async getMonthBirthdayContacts(): Promise<Contact[]> {
    const now = new Date();
    const currentMonth = now.getMonth() + 1; // 1-12
    const currentYear = now.getFullYear();
    
    return this.searchContacts({
      sortBy: ContactSortField.BIRTHDAY,
      sortOrder: 'asc'
    }).then(contacts => 
      contacts.filter(contact => {
        if (!contact.birthday.month) return false;
        
        const birthMonth: number = contact.birthday.month;
        const birthYear: number = contact.birthday.year || currentYear;
        
        // 如果生日月份等于当前月份
        if (birthMonth === currentMonth) {
          // 如果是今年生日，检查是否已经过了
          if (birthYear === currentYear) {
            const birthDay: number = contact.birthday.day || 1;
            const today: number = now.getDate();
            return birthDay >= today;
          }
          // 如果是明年生日，直接显示
          return true;
        }
        
        return false;
      })
    );
  }

  /**
   * 刷新所有联系人的生日信息
   * @returns 更新的联系人数量
   */
  async refreshAllBirthdayInfo(): Promise<number> {
    try {
      const allContacts = await this.searchContacts({ pageSize: BusinessConstants.MAX_CONTACTS });
      let updatedCount = 0;

      await this.databaseService.executeTransaction(async () => {
        for (const contact of allContacts) {
          const contactModel = new ContactModel(contact);
          const refreshedContact = contactModel.refreshBirthdayInfo();
          
          const dbData = this.contactToDbData(refreshedContact);
          await this.databaseService.update(
            StorageConstants.TABLE_CONTACTS,
            dbData,
            'id = ?',
            [contact.id]
          );
          
          updatedCount++;
        }
      });

      hilog.info(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, `Refreshed birthday info for ${updatedCount} contacts`);
      return updatedCount;
    } catch (error) {
      hilog.error(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, `Failed to refresh birthday info: ${error}`);
      return 0;
    }
  }

  /**
   * 导入联系人数据
   * @param importData 导入数据数组
   * @returns 导入结果
   */
  async importContacts(importData: ContactImportData[]): Promise<ContactImportResult> {
    const result: ContactImportResult = {
      total: importData.length,
      successful: 0,
      failed: 0,
      errors: [],
      warnings: []
    };

    try {
      await this.databaseService.executeTransaction(async () => {
        for (let i = 0; i < importData.length; i++) {
          try {
            const data = importData[i];
            
            // 数据清理和转换
            const birthdayInfo = this.createBirthdayInfoFromImport(data);

            const createParams: CreateContactParams = {
              name: data.name?.trim() || '',
              relation: this.parseRelation(data.relation),
              birthday: birthdayInfo,
              gender: this.parseGender(data.gender),
              phone: data.phone?.trim(),
              email: data.email?.trim(),
              tags: this.parseTags(data.tags),
              notes: data.notes?.trim(),
              intimacyLevel: this.parseNumber(data.intimacyLevel, BusinessConstants.DEFAULT_INTIMACY_LEVEL),
              
              // 扩展属性
              interests: this.parseTags(data.interests),
              dislikes: this.parseTags(data.dislikes),
              favoriteFoods: this.parseTags(data.favoriteFoods),
              taboos: this.parseTags(data.taboos),
              occupation: data.occupation?.trim(),
              company: data.company?.trim(),
              department: data.department?.trim(),
              position: data.position?.trim(),
              address: data.address?.trim(),
              socialMedia: this.parseSocialMedia(data.socialMedia),
              customAttributes: this.parseCustomAttributes(data.customAttributes)
            };

            // 验证数据
            const validationResult = ContactModel.validate(createParams);
            if (!validationResult.isValid) {
              result.errors.push({
                row: i + 1,
                data,
                error: validationResult.errors.join(', ')
              });
              result.failed++;
              continue;
            }

            // 创建联系人
            await this.createContact(createParams);
            result.successful++;

          } catch (error) {
            result.errors.push({
              row: i + 1,
              data: importData[i],
              error: error instanceof Error ? error.message : String(error)
            });
            result.failed++;
          }
        }
      });

      // 记录导入操作
      await this.logOperation({
        type: ContactOperationType.IMPORT,
        description: `批量导入联系人: 成功 ${result.successful}，失败 ${result.failed}`
      });

      hilog.info(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, `Import completed: ${result.successful}/${result.total} successful`);
    } catch (error) {
      hilog.error(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, `Import failed: ${error}`);
      throw new Error(error instanceof Error ? error.message : String(error));
    }

    return result;
  }

  /**
   * 导出联系人数据
   * @param contactIds 要导出的联系人ID数组（可选，不提供则导出全部）
   * @returns 导出的联系人数据
   */
  async exportContacts(contactIds?: string[]): Promise<Contact[]> {
    try {
      let contacts: Contact[];

      if (contactIds && contactIds.length > 0) {
        // 导出指定联系人
        contacts = [];
        for (const id of contactIds) {
          const contact = await this.getContactById(id);
          if (contact) {
            contacts.push(contact);
          }
        }
      } else {
        // 导出所有联系人
        contacts = await this.searchContacts({
          pageSize: BusinessConstants.MAX_EXPORT_RECORDS,
          sortBy: ContactSortField.NAME,
          sortOrder: 'asc'
        });
      }

      // 记录导出操作
      await this.logOperation({
        type: ContactOperationType.EXPORT,
        contactIds,
        description: `导出联系人数据: ${contacts.length} 条记录`
      });

      hilog.info(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, `Exported ${contacts.length} contacts`);
      return contacts;
    } catch (error) {
      hilog.error(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, `Failed to export contacts: ${error}`);
      throw new Error(error instanceof Error ? error.message : String(error));
    }
  }

  /**
   * 记录操作日志
   * @param operation 操作信息
   */
  private async logOperation(operation: Partial<ContactOperationRecord>): Promise<void> {
    try {
      const logData: LogData = {
        id: `log_${Date.now()}_${Math.random().toString(36).substr(2, 9)}`,
        type: operation.type!,
        contact_id: operation.contactId || '',
        contact_ids: operation.contactIds ? JSON.stringify(operation.contactIds) : '',
        old_data: operation.oldData ? JSON.stringify(operation.oldData) : '',
        new_data: operation.newData ? JSON.stringify(operation.newData) : '',
        timestamp: new Date().toISOString(),
        operator: 'system', // 可以根据需要设置操作者
        description: operation.description || ''
      };

      await this.databaseService.insert(StorageConstants.TABLE_OPERATION_LOGS, logData);
    } catch (error) {
      // 日志记录失败不影响主要功能
      hilog.warn(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, `Failed to log operation: ${error}`);
    }
  }

  /**
   * 将联系人对象转换为数据库数据格式
   * @param contact 联系人对象
   * @returns 数据库数据格式
   */
  private contactToDbData(contact: Contact): Record<string, relationalStore.ValueType> {
    const result: Record<string, relationalStore.ValueType> = {};
    result.id = contact.id;
    result.name = contact.name;
    result.avatar = contact.avatar || null;
    result.phone = contact.phone || null;
    result.email = contact.email || null;
    result.relation = contact.relation;
    result.gender = contact.gender;
    result.tags = JSON.stringify(contact.tags);
    result.notes = contact.notes || null;
    result.birthday_date = contact.birthday.date;
    result.birthday_is_lunar = contact.birthday.isLunar ? 1 : 0;
    result.birthday_lunar_date = contact.birthday.lunarDate || null;
    result.birthday_year = contact.birthday.year || null;
    result.birthday_month = contact.birthday.month || null;
    result.birthday_day = contact.birthday.day || null;
    result.birthday_age = contact.birthday.age || null;
    result.birthday_next_birthday = contact.birthday.nextBirthday || null;
    result.birthday_days_until_birthday = contact.birthday.daysUntilBirthday || null;
    result.intimacy_level = contact.intimacyLevel;
    result.is_favorite = contact.isFavorite ? 1 : 0;
    result.last_contact_date = contact.lastContactDate || null;
    // 扩展属性
    result.interests = contact.interests ? JSON.stringify(contact.interests) : null;
    result.dislikes = contact.dislikes ? JSON.stringify(contact.dislikes) : null;
    result.favorite_foods = contact.favoriteFoods ? JSON.stringify(contact.favoriteFoods) : null;
    result.taboos = contact.taboos ? JSON.stringify(contact.taboos) : null;
    result.occupation = contact.occupation || null;
    result.company = contact.company || null;
    result.department = contact.department || null;
    result.position = contact.position || null;
    result.address = contact.address || null;
    result.social_media = contact.socialMedia ? JSON.stringify(contact.socialMedia) : null;
    result.custom_attributes = contact.customAttributes ? JSON.stringify(contact.customAttributes) : null;
    result.created_at = contact.createdAt;
    result.updated_at = contact.updatedAt;
    
    return result;
  }

  /**
   * 将数据库数据格式转换为联系人对象
   * @param dbData 数据库数据
   * @returns 联系人对象
   */
  private dbDataToContact(dbData: Record<string, relationalStore.ValueType>): Contact {
    const birthdayInfo: BirthdayInfo = {
      date: dbData.birthday_date as string,
      isLunar: dbData.birthday_is_lunar === 1,
      lunarDate: dbData.birthday_lunar_date as string,
      year: dbData.birthday_year as number,
      month: dbData.birthday_month as number,
      day: dbData.birthday_day as number,
      age: dbData.birthday_age as number,
      nextBirthday: dbData.birthday_next_birthday as string,
      daysUntilBirthday: dbData.birthday_days_until_birthday as number
    };

    const contact: Contact = {
      id: dbData.id as string,
      name: dbData.name as string,
      avatar: dbData.avatar as string,
      phone: dbData.phone as string,
      email: dbData.email as string,
      relation: dbData.relation as RelationType,
      gender: dbData.gender as Gender,
      tags: dbData.tags ? JSON.parse(dbData.tags as string) : [],
      notes: dbData.notes as string,
      birthday: birthdayInfo,
      intimacyLevel: dbData.intimacy_level as number,
      isFavorite: dbData.is_favorite === 1,
      lastContactDate: dbData.last_contact_date as string,
      createdAt: dbData.created_at as string,
      updatedAt: dbData.updated_at as string,
      // 扩展属性
      interests: dbData.interests ? JSON.parse(dbData.interests as string) : undefined,
      dislikes: dbData.dislikes ? JSON.parse(dbData.dislikes as string) : undefined,
      favoriteFoods: dbData.favorite_foods ? JSON.parse(dbData.favorite_foods as string) : undefined,
      taboos: dbData.taboos ? JSON.parse(dbData.taboos as string) : undefined,
      occupation: dbData.occupation as string,
      company: dbData.company as string,
      department: dbData.department as string,
      position: dbData.position as string,
      address: dbData.address as string,
      socialMedia: dbData.social_media ? JSON.parse(dbData.social_media as string) : undefined,
      customAttributes: dbData.custom_attributes ? JSON.parse(dbData.custom_attributes as string) : undefined
    };

    return contact;
  }

  /**
   * 将关系统计结果转换为关系统计对象
   * @param stats 统计结果数组
   * @returns 关系统计对象
   */
  private arrayToRelationStats(stats: Array<Record<string, relationalStore.ValueType>>): RelationStats {
    const result = new RelationStatsImpl();
    stats.forEach((item: Record<string, relationalStore.ValueType>) => {
      const key = Object.keys(item).find(k => k !== 'count');
      if (key && item[key]) {
        const relationType = item[key] as string;
        const count = item.count as number;
        if (relationType === RelationType.FAMILY) {
          result.family = count;
        } else if (relationType === RelationType.FRIEND) {
          result.friend = count;
        } else if (relationType === RelationType.COLLEAGUE) {
          result.colleague = count;
        } else if (relationType === RelationType.OTHER) {
          result.other = count;
        }
      }
    });
    return result;
  }

  /**
   * 将性别统计结果转换为性别统计对象
   * @param stats 统计结果数组
   * @returns 性别统计对象
   */
  private arrayToGenderStats(stats: Array<Record<string, relationalStore.ValueType>>): GenderStats {
    const result = new GenderStatsImpl();
    stats.forEach((item: Record<string, relationalStore.ValueType>) => {
      const key = Object.keys(item).find(k => k !== 'count');
      if (key && item[key]) {
        const genderType = item[key] as string;
        const count = item.count as number;
        if (genderType === Gender.MALE) {
          result.male = count;
        } else if (genderType === Gender.FEMALE) {
          result.female = count;
        } else if (genderType === Gender.UNKNOWN) {
          result.unknown = count;
        }
      }
    });
    return result;
  }

  /**
   * 创建默认的联系人统计信息
   * @returns 默认统计信息
   */
  private createDefaultContactStatistics(): ContactStatistics {
    return new ContactStatisticsImpl();
  }

  /**
   * 创建联系人统计信息
   * @param total 总数
   * @param byRelation 按关系分组
   * @param byGender 按性别分组
   * @param byAge 按年龄分组
   * @param upcomingBirthdays 即将到来的生日
   * @param averageIntimacyLevel 平均亲密度
   * @param favoriteCount 收藏数量
   * @returns 联系人统计信息
   */
  private createContactStatistics(
    total: number,
    byRelation: RelationStats,
    byGender: GenderStats,
    byAge: AgeDistribution,
    upcomingBirthdays: UpcomingBirthdayStats,
    averageIntimacyLevel: number,
    favoriteCount: number
  ): ContactStatistics {
    const result = new ContactStatisticsImpl();
    result.total = total;
    result.byRelation = byRelation;
    result.byGender = byGender;
    result.byAge = byAge;
    result.upcomingBirthdays = upcomingBirthdays;
    result.averageIntimacyLevel = averageIntimacyLevel;
    result.favoriteCount = favoriteCount;
    return result;
  }
  private parseRelation(relation: string | number | boolean | null | undefined): RelationType {
    if (typeof relation === 'string') {
      if (relation === '家人') return RelationType.FAMILY;
      if (relation === '朋友') return RelationType.FRIEND;
      if (relation === '同事') return RelationType.COLLEAGUE;
      if (relation === '其他') return RelationType.OTHER;
      return relation as RelationType;
    }
    return RelationType.OTHER;
  }

  private parseGender(gender: string | number | boolean | null | undefined): Gender {
    if (typeof gender === 'string') {
      if (gender === '男') return Gender.MALE;
      if (gender === '女') return Gender.FEMALE;
      if (gender === '未知') return Gender.UNKNOWN;
      return gender as Gender;
    }
    return Gender.UNKNOWN;
  }

  private parseBoolean(value: string | number | boolean | null | undefined): boolean {
    if (typeof value === 'boolean') return value;
    if (typeof value === 'string') {
      return value.toLowerCase() === 'true' || value === '1' || value === '是';
    }
    if (typeof value === 'number') {
      return value !== 0;
    }
    return false;
  }

  private parseNumber(value: string | number | boolean | null | undefined, defaultValue: number): number {
    const num = parseInt(String(value), 10);
    return isNaN(num) ? defaultValue : num;
  }

  private parseTags(tags: string | string[] | number | boolean | null | undefined): string[] {
    if (Array.isArray(tags)) return tags;
    if (typeof tags === 'string') {
      try {
        const parsed = JSON.parse(tags) as string[];
        if (Array.isArray(parsed)) return parsed;
      } catch {
        return tags.split(',').map(tag => tag.trim()).filter(tag => tag);
      }
    }
    return [];
  }

  /**
   * 从导入数据创建生日信息
   */
  private createBirthdayInfoFromImport(data: ContactImportData): BirthdayInfo {
    const isLunar = this.parseBoolean(data.isLunar);
    let birthdayInfo: BirthdayInfo = {
      date: '',
      isLunar: isLunar,
      month: 1,
      day: 1
    };

    // 如果有完整的生日字符串
    if (data.birthday && data.birthday.trim()) {
      birthdayInfo.date = data.birthday.trim();
      
      // 尝试从生日字符串解析年月日
      const dateMatch = data.birthday.match(/(\d{4})-(\d{1,2})-(\d{1,2})/);
      if (dateMatch) {
        birthdayInfo.year = parseInt(dateMatch[1], 10);
        birthdayInfo.month = parseInt(dateMatch[2], 10);
        birthdayInfo.day = parseInt(dateMatch[3], 10);
      } else {
        // 尝试MM-DD格式
        const shortDateMatch = data.birthday.match(/(\d{1,2})-(\d{1,2})/);
        if (shortDateMatch) {
          birthdayInfo.month = parseInt(shortDateMatch[1], 10);
          birthdayInfo.day = parseInt(shortDateMatch[2], 10);
        }
      }
    }

    // 如果有分别的年月日字段，使用这些字段
    if (data.birthdayYear !== undefined && data.birthdayYear !== null) {
      const year = this.parseNumber(data.birthdayYear, 0);
      if (year > 1900 && year <= new Date().getFullYear()) {
        birthdayInfo.year = year;
      }
    }

    if (data.birthdayMonth !== undefined && data.birthdayMonth !== null) {
      const month = this.parseNumber(data.birthdayMonth, 1);
      if (month >= 1 && month <= 12) {
        birthdayInfo.month = month;
      }
    }

    if (data.birthdayDay !== undefined && data.birthdayDay !== null) {
      const day = this.parseNumber(data.birthdayDay, 1);
      if (day >= 1 && day <= 31) {
        birthdayInfo.day = day;
      }
    }

    // 构建完整日期字符串
    if (birthdayInfo.year) {
      birthdayInfo.date = `${birthdayInfo.year}-${birthdayInfo.month.toString().padStart(2, '0')}-${birthdayInfo.day.toString().padStart(2, '0')}`;
    } else {
      birthdayInfo.date = `${birthdayInfo.month.toString().padStart(2, '0')}-${birthdayInfo.day.toString().padStart(2, '0')}`;
    }

    // 如果提供了年龄
    if (data.age !== undefined && data.age !== null) {
      const age = this.parseNumber(data.age, 0);
      if (age > 0 && age <= 150) {
        birthdayInfo.age = age;
      }
    }

    return birthdayInfo;
  }

  /**
   * 解析社交媒体数据
   */
  private parseSocialMedia(socialMedia: string | Record<string, string> | number | boolean | null | undefined): Map<string, string> | undefined {
    if (!socialMedia) return undefined;

    if (typeof socialMedia === 'object' && !Array.isArray(socialMedia)) {
      const result: Map<string, string> = new Map();
      const entries = Object.entries(socialMedia);
      for (let i = 0; i < entries.length; i++) {
        const key = entries[i][0];
        const value = entries[i][1];
        if (value && String(value).trim()) {
          result.set(key, String(value).trim());
        }
      }
      return result.size > 0 ? result : undefined;
    }

    if (typeof socialMedia === 'string') {
      try {
        const parsed: Record<string, string | number | boolean> = JSON.parse(socialMedia) as Record<string, string | number | boolean>;
        if (typeof parsed === 'object' && !Array.isArray(parsed)) {
          const result: Map<string, string> = new Map();
          const keys = Object.keys(parsed);
          for (let i = 0; i < keys.length; i++) {
            const key = keys[i];
            const value: string | number | boolean = parsed[key];
            if (value && String(value).trim()) {
              result.set(key, String(value).trim());
            }
          }
          return result.size > 0 ? result : undefined;
        }
      } catch {
        // 如果不是JSON格式，忽略
      }
    }

    return undefined;
  }

  /**
   * 解析自定义属性数据
   */
  private parseCustomAttributes(customAttributes: string | CustomAttribute[] | number | boolean | null | undefined): CustomAttribute[] | undefined {
    if (!customAttributes) return undefined;

    if (Array.isArray(customAttributes)) {
      return customAttributes.filter(attr => 
        attr && typeof attr === 'object' && (attr as CustomAttribute).name && (attr as CustomAttribute).value
      ) as CustomAttribute[];
    }

    if (typeof customAttributes === 'string') {
      try {
        const parsed: CustomAttribute[] = JSON.parse(customAttributes) as CustomAttribute[];
        if (Array.isArray(parsed)) {
          return parsed.filter((attr: CustomAttribute) => {
            return attr && typeof attr === 'object' && attr.name && attr.value;
          });
        }
      } catch {
        // 如果不是JSON格式，忽略
      }
    }

    return undefined;
  }
}