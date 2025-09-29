/**
 * 联系人数据服务
 * 提供联系人的CRUD操作和业务逻辑
 */

import { BusinessError } from '@kit.BasicServicesKit';
import { hilog } from '@kit.PerformanceAnalysisKit';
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
  ContactOperationRecord
} from '../../common/types/ContactTypes';
import { ValidationResult, ErrorCode } from '../../common/types/CommonTypes';
import { StorageConstants, LogConstants, BusinessConstants } from '../../common/constants/AppConstants';
import { DateUtils } from '../../common/utils/DateUtils';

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
      throw businessError;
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
      throw businessError;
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
      throw businessError;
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
      throw businessError;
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
      const limit = params.pageSize || BusinessConstants.DEFAULT_PAGE_SIZE;
      const offset = params.page ? (params.page - 1) * limit : 0;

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
      const ageStats = {
        under18: await this.databaseService.count(StorageConstants.TABLE_CONTACTS, 'birthday_age < ?', ['18']),
        '18-30': await this.databaseService.count(StorageConstants.TABLE_CONTACTS, 'birthday_age >= ? AND birthday_age <= ?', ['18', '30']),
        '31-50': await this.databaseService.count(StorageConstants.TABLE_CONTACTS, 'birthday_age >= ? AND birthday_age <= ?', ['31', '50']),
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

      return {
        total,
        byRelation: this.arrayToRecord(relationStats),
        byGender: this.arrayToRecord(genderStats),
        byAge: ageStats,
        upcomingBirthdays: {
          today,
          thisWeek,
          thisMonth,
          nextMonth
        },
        averageIntimacyLevel: Math.round(averageIntimacyLevel * 10) / 10,
        favoriteCount
      };
    } catch (error) {
      hilog.error(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, `Failed to get contact statistics: ${error}`);
      
      // 返回默认统计信息
      return {
        total: 0,
        byRelation: {} as any,
        byGender: {} as any,
        byAge: { under18: 0, '18-30': 0, '31-50': 0, over50: 0 },
        upcomingBirthdays: { today: 0, thisWeek: 0, thisMonth: 0, nextMonth: 0 },
        averageIntimacyLevel: 0,
        favoriteCount: 0
      };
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
            const createParams: CreateContactParams = {
              name: data.name?.trim() || '',
              relation: this.parseRelation(data.relation),
              birthday: {
                date: data.birthday || '',
                isLunar: this.parseBoolean(data.isLunar)
              },
              gender: this.parseGender(data.gender),
              phone: data.phone?.trim(),
              email: data.email?.trim(),
              tags: this.parseTags(data.tags),
              notes: data.notes?.trim(),
              intimacyLevel: this.parseNumber(data.intimacyLevel, BusinessConstants.DEFAULT_INTIMACY_LEVEL)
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
      throw error;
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
      throw error;
    }
  }

  /**
   * 记录操作日志
   * @param operation 操作信息
   */
  private async logOperation(operation: Partial<ContactOperationRecord>): Promise<void> {
    try {
      const logData = {
        id: `log_${Date.now()}_${Math.random().toString(36).substr(2, 9)}`,
        type: operation.type!,
        contact_id: operation.contactId,
        contact_ids: operation.contactIds ? JSON.stringify(operation.contactIds) : undefined,
        old_data: operation.oldData ? JSON.stringify(operation.oldData) : undefined,
        new_data: operation.newData ? JSON.stringify(operation.newData) : undefined,
        timestamp: new Date().toISOString(),
        operator: 'system', // 可以根据需要设置操作者
        description: operation.description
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
  private contactToDbData(contact: Contact): Record<string, any> {
    return {
      id: contact.id,
      name: contact.name,
      avatar: contact.avatar,
      phone: contact.phone,
      email: contact.email,
      relation: contact.relation,
      gender: contact.gender,
      tags: JSON.stringify(contact.tags),
      notes: contact.notes,
      birthday_date: contact.birthday.date,
      birthday_is_lunar: contact.birthday.isLunar ? 1 : 0,
      birthday_lunar_date: contact.birthday.lunarDate,
      birthday_age: contact.birthday.age,
      birthday_next_birthday: contact.birthday.nextBirthday,
      birthday_days_until_birthday: contact.birthday.daysUntilBirthday,
      intimacy_level: contact.intimacyLevel,
      is_favorite: contact.isFavorite ? 1 : 0,
      last_contact_date: contact.lastContactDate,
      created_at: contact.createdAt,
      updated_at: contact.updatedAt
    };
  }

  /**
   * 将数据库数据格式转换为联系人对象
   * @param dbData 数据库数据
   * @returns 联系人对象
   */
  private dbDataToContact(dbData: Record<string, any>): Contact {
    return {
      id: dbData.id,
      name: dbData.name,
      avatar: dbData.avatar,
      phone: dbData.phone,
      email: dbData.email,
      relation: dbData.relation,
      gender: dbData.gender,
      tags: dbData.tags ? JSON.parse(dbData.tags) : [],
      notes: dbData.notes,
      birthday: {
        date: dbData.birthday_date,
        isLunar: dbData.birthday_is_lunar === 1,
        lunarDate: dbData.birthday_lunar_date,
        age: dbData.birthday_age,
        nextBirthday: dbData.birthday_next_birthday,
        daysUntilBirthday: dbData.birthday_days_until_birthday
      },
      intimacyLevel: dbData.intimacy_level,
      isFavorite: dbData.is_favorite === 1,
      lastContactDate: dbData.last_contact_date,
      createdAt: dbData.created_at,
      updatedAt: dbData.updated_at
    };
  }

  /**
   * 将统计结果数组转换为记录对象
   * @param stats 统计结果数组
   * @returns 记录对象
   */
  private arrayToRecord(stats: Array<{ [key: string]: any }>): Record<string, number> {
    const result: Record<string, number> = {};
    stats.forEach(item => {
      const key = Object.keys(item).find(k => k !== 'count');
      if (key && item[key]) {
        result[item[key]] = item.count;
      }
    });
    return result;
  }

  // 数据解析辅助方法
  private parseRelation(relation: any): any {
    if (typeof relation === 'string') {
      const relationMap: Record<string, any> = {
        '家人': 'family',
        '朋友': 'friend',
        '同事': 'colleague',
        '其他': 'other'
      };
      return relationMap[relation] || relation;
    }
    return relation || 'other';
  }

  private parseGender(gender: any): any {
    if (typeof gender === 'string') {
      const genderMap: Record<string, any> = {
        '男': 'male',
        '女': 'female',
        '未知': 'unknown'
      };
      return genderMap[gender] || gender;
    }
    return gender || 'unknown';
  }

  private parseBoolean(value: any): boolean {
    if (typeof value === 'boolean') return value;
    if (typeof value === 'string') {
      return value.toLowerCase() === 'true' || value === '1' || value === '是';
    }
    if (typeof value === 'number') {
      return value !== 0;
    }
    return false;
  }

  private parseNumber(value: any, defaultValue: number): number {
    const num = parseInt(String(value), 10);
    return isNaN(num) ? defaultValue : num;
  }

  private parseTags(tags: any): string[] {
    if (Array.isArray(tags)) return tags;
    if (typeof tags === 'string') {
      try {
        const parsed = JSON.parse(tags);
        if (Array.isArray(parsed)) return parsed;
      } catch {
        return tags.split(',').map(tag => tag.trim()).filter(tag => tag);
      }
    }
    return [];
  }
}