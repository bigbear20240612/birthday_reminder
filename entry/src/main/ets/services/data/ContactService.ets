/**
 * 联系人数据服务 (生产版本)
 * 不包含测试数据，提供完整的联系人管理功能
 */

import { hilog } from '@kit.PerformanceAnalysisKit';
import { LunarCalendar } from '../../common/utils/LunarCalendar';
import { LunarSolarMappingService } from '../calendar/LunarSolarMappingService';
import {
  Contact,
  CreateContactParams,
  UpdateContactParams,
  ContactSearchParams,
  ContactStatistics,
  BirthdayInfo,
  UpcomingBirthdayStats,
  RelationStats,
  GenderStats,
  AgeDistribution,
  ContactImportData,
  ContactImportResult,
  ImportError
} from '../../common/types/ContactTypes';
import { RelationType, Gender } from '../../common/types/CommonTypes';
import { LogConstants } from '../../common/constants/AppConstants';
import { DatabaseService } from '../database/DatabaseService';
import { ContactEntity } from '../../common/database/DatabaseSchema';

// 实现类定义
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

class AgeDistributionImpl implements AgeDistribution {
  under18: number = 0;
  age18to30: number = 0;
  age31to50: number = 0;
  over50: number = 0;
}

class UpcomingBirthdayStatsImpl implements UpcomingBirthdayStats {
  today: number = 0;
  thisWeek: number = 0;
  thisMonth: number = 0;
  nextMonth: number = 0;
}

class ContactStatisticsImpl implements ContactStatistics {
  total: number = 0;
  byRelation: RelationStats = new RelationStatsImpl();
  byGender: GenderStats = new GenderStatsImpl();
  byAge: AgeDistribution = new AgeDistributionImpl();
  upcomingBirthdays: UpcomingBirthdayStats = new UpcomingBirthdayStatsImpl();
  averageIntimacyLevel: number = 0;
  favoriteCount: number = 0;
}

/**
 * 联系人服务 - 管理所有联系人相关的业务逻辑
 */
export class ContactService {
  private static instance: ContactService;
  private contacts: Contact[] = [];
  private databaseService = DatabaseService.getInstance();
  private mappingService = LunarSolarMappingService.getInstance();

  private constructor() {
    this.initializeMockData();
    // 生产模式：测试数据方法为空实现
    this.addTestContacts();
    // 初始化农历公历映射服务
    this.initializeMappingService();
  }

  static getInstance(): ContactService {
    if (!ContactService.instance) {
      ContactService.instance = new ContactService();
    }
    return ContactService.instance;
  }

  /**
   * 初始化农历公历映射服务
   */
  private async initializeMappingService(): Promise<void> {
    try {
      await this.mappingService.initialize();
      hilog.info(LogConstants.DOMAIN_APP, LogConstants.TAG_APP,
        'LunarSolarMappingService initialized successfully in ContactService');
    } catch (error) {
      hilog.error(LogConstants.DOMAIN_APP, LogConstants.TAG_APP,
        `Failed to initialize mapping service: ${error}`);
    }
  }

  /**
   * 初始化模拟数据 - 清空所有数据，只保留测试用的联系人
   */
  private initializeMockData(): void {
    // 清空所有联系人数据
    this.contacts = [];

    hilog.info(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, `Initialized ContactService with empty contact list for production`);
  }

  /**
   * 添加测试联系人数据 (生产环境为空实现)
   */
  private addTestContacts(): void {
    // 生产环境不加载测试数据
    hilog.info(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, `Test contacts disabled in production mode`);
  }

  /**
   * 启用测试联系人数据（公共方法，生产环境为空实现）
   */
  async enableTestContacts(): Promise<void> {
    // 生产环境不启用测试数据
    hilog.info(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, `Test contacts feature disabled in production mode`);
  }

  /**
   * 获取所有联系人
   */
  async getAllContacts(): Promise<Contact[]> {
    try {
      // 等待数据库初始化完成
      if (!this.databaseService.isDbInitialized()) {
        let waitCount = 0;
        while (!this.databaseService.isDbInitialized() && waitCount < 50) {
          await new Promise<void>((resolve: () => void) => setTimeout(resolve, 100));
          waitCount++;
        }
      }

      // 从数据库获取所有联系人
      const dbContacts = await this.databaseService.getAllContacts();
      const contacts: Contact[] = [];

      for (const dbContact of dbContacts) {
        const contact = await this.convertDbContactToContact(dbContact);
        if (contact) {
          contacts.push(contact);
        }
      }

      // 更新内存缓存
      this.contacts = contacts;

      hilog.info(LogConstants.DOMAIN_APP, LogConstants.TAG_APP,
        `ContactService loaded ${contacts.length} contacts from database`);

      return [...contacts];
    } catch (error) {
      hilog.error(LogConstants.DOMAIN_APP, LogConstants.TAG_APP,
        `Failed to load contacts from database: ${error}`);
      // 如果数据库加载失败，返回内存中的数据
      return [...this.contacts];
    }
  }

  /**
   * 根据ID获取联系人
   */
  async getContactById(id: string): Promise<Contact | null> {
    try {
      // 先尝试从数据库获取
      const dbContact = await this.databaseService.getContactById(Number(id));
      if (dbContact) {
        return await this.convertDbContactToContact(dbContact);
      }

      // 如果数据库中没有，从内存缓存查找
      const contact = this.contacts.find(contact => contact.id === id);
      return contact || null;
    } catch (error) {
      hilog.error(LogConstants.DOMAIN_APP, LogConstants.TAG_APP,
        `Failed to get contact by id ${id}: ${error}`);
      // 如果数据库查询失败，尝试从内存获取
      const contact = this.contacts.find(contact => contact.id === id);
      return contact || null;
    }
  }

  /**
   * 创建新联系人
   */
  async createContact(params: CreateContactParams): Promise<Contact> {
    try {
      // 调试：检查接收到的参数
      hilog.info(LogConstants.DOMAIN_APP, LogConstants.TAG_APP,
        `[createContact] 创建联系人: ${params.name}, isLunar=${params.birthday.isLunar}, month=${params.birthday.month}, day=${params.birthday.day}`);

      // 创建数据库实体
      const dbContact: ContactEntity = {
        name: params.name,
        relation: this.mapRelationToString(params.relation),
        birthday: params.birthday.date,
        is_lunar_birthday: params.birthday.isLunar,
        lunar_birthday_month: params.birthday.isLunar ? params.birthday.month : undefined,
        lunar_birthday_day: params.birthday.isLunar ? params.birthday.day : undefined,
        gender: this.mapGenderToString(params.gender || Gender.UNKNOWN),
        age: this.calculateAge(params.birthday.month, params.birthday.day, params.birthday.isLunar),
        preferences: '',
        phone: params.phone || '',
        email: params.email || '',
        address: params.address || '',
        notes: params.notes || '',
        created_at: new Date().toISOString(),
        updated_at: new Date().toISOString()
      };

      // 保存到数据库
      const contactId = await this.databaseService.addContact(dbContact);

      // 计算生日信息
      const daysUntilBirthday = await this.calculateDaysUntilBirthday(params.birthday.month, params.birthday.day, params.birthday.isLunar);

      // 创建Contact对象
      const newContact: Contact = {
        id: String(contactId),
        name: params.name,
        relation: params.relation,
        gender: params.gender || Gender.UNKNOWN,
        birthday: {
          date: params.birthday.date,
          isLunar: params.birthday.isLunar,
          month: params.birthday.month,
          day: params.birthday.day,
          year: params.birthday.year,
          age: this.calculateAge(params.birthday.month, params.birthday.day, params.birthday.isLunar),
          daysUntilBirthday: daysUntilBirthday
        },
        phone: params.phone || '',
        email: params.email || '',
        address: params.address || '',
        intimacyLevel: params.intimacyLevel || 3,
        isFavorite: false,
        tags: params.tags || [],
        notes: params.notes || '',
        createdAt: new Date().toISOString(),
        updatedAt: new Date().toISOString()
      };

      // 更新内存缓存
      this.contacts.push(newContact);

      hilog.info(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, `Contact created: ${newContact.name}`);
      return newContact;
    } catch (error) {
      hilog.error(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, `Failed to create contact: ${error}`);
      throw new Error(`Failed to create contact: ${error}`);
    }
  }

  /**
   * 更新联系人
   */
  async updateContact(id: string, params: UpdateContactParams): Promise<Contact | null> {
    const contactIndex = this.contacts.findIndex(contact => contact.id === id);
    if (contactIndex === -1) {
      return null;
    }

    const existingContact = this.contacts[contactIndex];
    const updatedContact: Contact = {
      id: existingContact.id,
      name: params.name || existingContact.name,
      relation: params.relation || existingContact.relation,
      gender: params.gender || existingContact.gender,
      birthday: params.birthday || existingContact.birthday,
      phone: params.phone || existingContact.phone,
      email: params.email || existingContact.email,
      avatar: params.avatar || existingContact.avatar,
      intimacyLevel: params.intimacyLevel || existingContact.intimacyLevel,
      isFavorite: params.isFavorite !== undefined ? params.isFavorite : existingContact.isFavorite,
      tags: params.tags || existingContact.tags,
      notes: params.notes || existingContact.notes,
      createdAt: existingContact.createdAt,
      updatedAt: new Date().toISOString()
    };

    // 重新计算生日相关信息
    if (params.birthday) {
      const daysUntilBirthday = await this.calculateDaysUntilBirthday(params.birthday.month, params.birthday.day, params.birthday.isLunar);
      updatedContact.birthday = {
        date: params.birthday.date,
        isLunar: params.birthday.isLunar,
        month: params.birthday.month,
        day: params.birthday.day,
        year: params.birthday.year,
        age: this.calculateAge(params.birthday.month, params.birthday.day, params.birthday.isLunar),
        daysUntilBirthday: daysUntilBirthday
      };
    }

    this.contacts[contactIndex] = updatedContact;
    hilog.info(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, `Contact updated: ${updatedContact.name}`);
    return updatedContact;
  }

  /**
   * 删除联系人
   */
  async deleteContact(id: string): Promise<boolean> {
    const initialLength = this.contacts.length;
    this.contacts = this.contacts.filter(contact => contact.id !== id);
    const deleted = this.contacts.length < initialLength;

    if (deleted) {
      hilog.info(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, `Contact deleted: ${id}`);
    }

    return deleted;
  }

  /**
   * 搜索联系人
   */
  async searchContacts(params: ContactSearchParams): Promise<Contact[]> {
    let results = [...this.contacts];

    // 按关键词搜索
    if (params.keyword) {
      const keyword = params.keyword.toLowerCase();
      results = results.filter(contact =>
        contact.name.toLowerCase().includes(keyword) ||
        contact.phone?.toLowerCase().includes(keyword) ||
        contact.email?.toLowerCase().includes(keyword) ||
        contact.notes?.toLowerCase().includes(keyword) ||
        contact.tags.some(tag => tag.toLowerCase().includes(keyword))
      );
    }

    // 按关系筛选
    if (params.relation) {
      results = results.filter(contact => contact.relation === params.relation);
    }

    // 按标签筛选
    if (params.tags && params.tags.length > 0) {
      results = results.filter(contact =>
        params.tags!.some(tag => contact.tags.includes(tag))
      );
    }

    return results;
  }

  /**
   * 获取联系人统计信息
   */
  async getContactStatistics(): Promise<ContactStatistics> {
    const stats = new ContactStatisticsImpl();
    stats.total = this.contacts.length;

    // 计算即将到来的生日统计
    const today = new Date();
    const currentMonth = today.getMonth() + 1;
    const nextMonth = currentMonth === 12 ? 1 : currentMonth + 1;

    for (const contact of this.contacts) {
      const daysUntil = contact.birthday.daysUntilBirthday || 0;

      // 今日生日
      if (daysUntil === 0) {
        stats.upcomingBirthdays.today++;
      }

      // 本周生日 (7天内)
      if (daysUntil >= 0 && daysUntil <= 7) {
        stats.upcomingBirthdays.thisWeek++;
      }

      // 本月生日 - 需要区分公历和农历
      if (contact.birthday.isLunar) {
        // 农历生日：检查生日是否在当前公历月份内
        if (daysUntil >= 0 && daysUntil <= 31) {
          // 计算农历生日对应的公历日期
          const birthdayThisYear = await this.calculateLunarBirthdayDate(contact.birthday.month, contact.birthday.day);
          if (birthdayThisYear && birthdayThisYear.getMonth() + 1 === currentMonth) {
            stats.upcomingBirthdays.thisMonth++;
          }
        }
      } else {
        // 公历生日：直接比较月份
        if (contact.birthday.month === currentMonth) {
          stats.upcomingBirthdays.thisMonth++;
        }
      }

      // 下月生日 - 需要区分公历和农历
      if (contact.birthday.isLunar) {
        // 农历生日：检查生日是否在下个公历月份内
        if (daysUntil >= 0 && daysUntil <= 62) {
          const birthdayThisYear = await this.calculateLunarBirthdayDate(contact.birthday.month, contact.birthday.day);
          if (birthdayThisYear && birthdayThisYear.getMonth() + 1 === nextMonth) {
            stats.upcomingBirthdays.nextMonth++;
          }
        }
      } else {
        // 公历生日：直接比较月份
        if (contact.birthday.month === nextMonth) {
          stats.upcomingBirthdays.nextMonth++;
        }
      }

      // 关系统计
      switch (contact.relation) {
        case RelationType.FAMILY:
          stats.byRelation.family++;
          break;
        case RelationType.FRIEND:
          stats.byRelation.friend++;
          break;
        case RelationType.COLLEAGUE:
          stats.byRelation.colleague++;
          break;
        default:
          stats.byRelation.other++;
      }

      // 性别统计
      switch (contact.gender) {
        case Gender.MALE:
          stats.byGender.male++;
          break;
        case Gender.FEMALE:
          stats.byGender.female++;
          break;
        default:
          stats.byGender.unknown++;
      }

      // 年龄分布
      const age = contact.birthday.age || 0;
      if (age < 18) {
        stats.byAge.under18++;
      } else if (age <= 30) {
        stats.byAge.age18to30++;
      } else if (age <= 50) {
        stats.byAge.age31to50++;
      } else {
        stats.byAge.over50++;
      }

      // 计算收藏统计
      if (contact.isFavorite) {
        stats.favoriteCount++;
      }
    }

    // 计算平均亲密度
    if (this.contacts.length > 0) {
      const totalIntimacy = this.contacts.reduce((sum, contact) => sum + contact.intimacyLevel, 0);
      stats.averageIntimacyLevel = Math.round(totalIntimacy / this.contacts.length * 100) / 100;
    }

    return stats;
  }

  /**
   * 获取今日生日的联系人
   */
  async getTodayBirthdayContacts(): Promise<Contact[]> {
    return this.contacts.filter(contact => contact.birthday.daysUntilBirthday === 0);
  }

  /**
   * 获取即将到来的生日 (指定天数内)
   */
  async getUpcomingBirthdayContacts(days: number = 7): Promise<Contact[]> {
    return this.contacts.filter(contact => {
      const daysUntil = contact.birthday.daysUntilBirthday || 0;
      return daysUntil >= 0 && daysUntil <= days;
    }).sort((a, b) => (a.birthday.daysUntilBirthday || 0) - (b.birthday.daysUntilBirthday || 0));
  }

  /**
   * 获取今日生日的联系人 (兼容新接口)
   */
  async getTodayBirthdays(): Promise<Contact[]> {
    return this.getTodayBirthdayContacts();
  }

  /**
   * 获取即将到来的生日 (兼容新接口)
   */
  async getUpcomingBirthdays(days: number = 7): Promise<Contact[]> {
    return this.getUpcomingBirthdayContacts(days);
  }

  /**
   * 获取指定月份的生日联系人
   */
  async getBirthdaysByMonth(month: number): Promise<Contact[]> {
    return this.contacts.filter(contact => contact.birthday.month === month);
  }

  /**
   * 批量导入联系人
   */
  async importContacts(importData: ContactImportData[]): Promise<ContactImportResult> {
    const result: ContactImportResult = {
      total: importData.length,
      successful: 0,
      failed: 0,
      errors: [],
      warnings: []
    };

    for (let i = 0; i < importData.length; i++) {
      const data = importData[i];
      try {
        // 解析生日数据
        let birthdayMonth = 1;
        let birthdayDay = 1;
        let birthdayYear: number | undefined = undefined;
        let birthdayDate = '01-01';

        // 优先使用分开的字段
        if (data.birthdayMonth && data.birthdayDay) {
          birthdayMonth = Number(data.birthdayMonth);
          birthdayDay = Number(data.birthdayDay);
          if (data.birthdayYear) {
            birthdayYear = Number(data.birthdayYear);
            birthdayDate = `${birthdayYear}-${String(birthdayMonth).padStart(2, '0')}-${String(birthdayDay).padStart(2, '0')}`;
          } else {
            birthdayDate = `${String(birthdayMonth).padStart(2, '0')}-${String(birthdayDay).padStart(2, '0')}`;
          }
        } else if (data.birthday) {
          // 解析完整的生日字符串
          birthdayDate = data.birthday;
          const parts = data.birthday.split('-');
          if (parts.length === 3) {
            birthdayYear = Number(parts[0]);
            birthdayMonth = Number(parts[1]);
            birthdayDay = Number(parts[2]);
          } else if (parts.length === 2) {
            birthdayMonth = Number(parts[0]);
            birthdayDay = Number(parts[1]);
          }
        }

        // 转换导入数据为创建参数
        const createParams: CreateContactParams = {
          name: data.name,
          relation: this.parseRelationType(data.relation || 'friend'),
          birthday: {
            date: birthdayDate,
            isLunar: typeof data.isLunar === 'boolean' ? data.isLunar : data.isLunar === 'true',
            month: birthdayMonth,
            day: birthdayDay,
            year: birthdayYear
          },
          gender: this.parseGender(data.gender || 'unknown'),
          phone: data.phone,
          email: data.email,
          tags: Array.isArray(data.tags) ? data.tags : (typeof data.tags === 'string' ? data.tags.split(',') : []),
          notes: data.notes,
          intimacyLevel: Number(data.intimacyLevel) || 3
        };

        await this.createContact(createParams);
        result.successful++;
      } catch (error) {
        result.failed++;
        const importError: ImportError = {
          row: i + 1,
          data: data,
          error: String(error)
        };
        result.errors.push(importError);
      }
    }

    hilog.info(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, `Import completed: ${result.successful}/${result.total} successful`);

    await this.getAllContacts();

    return result;
  }

  /**
   * 导出所有联系人数据
   */
  async exportContacts(): Promise<Contact[]> {
    return [...this.contacts];
  }

  /**
   * 批量删除联系人
   */
  async batchDeleteContacts(ids: string[]): Promise<void> {
    this.contacts = this.contacts.filter(contact => !ids.includes(contact.id));
    hilog.info(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, `Batch deleted ${ids.length} contacts`);
  }

  /**
   * 清空所有联系人数据
   */
  async clearAllContacts(): Promise<void> {
    this.contacts = [];
    hilog.info(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, 'All contacts cleared');
  }

  /**
   * 生成唯一ID
   */
  private generateId(): string {
    return `contact_${Date.now()}_${Math.random().toString(36).substring(2, 11)}`;
  }

  /**
   * 将数据库联系人实体转换为Contact类型
   */
  private async convertDbContactToContact(dbContact: ContactEntity): Promise<Contact | null> {
    try {
      const isLunar = dbContact.is_lunar_birthday || false;
      let birthdayMonth = 1;
      let birthdayDay = 1;

      if (isLunar) {
        birthdayMonth = dbContact.lunar_birthday_month || 1;
        birthdayDay = dbContact.lunar_birthday_day || 1;
      } else {
        const birthdayParts = (dbContact.birthday || '2025-01-01').split('-');
        birthdayMonth = parseInt(birthdayParts[1]) || 1;
        birthdayDay = parseInt(birthdayParts[2]) || 1;
      }

      const calculatedDays = await this.calculateDaysUntilBirthday(birthdayMonth, birthdayDay, isLunar);

      // 特别调试农历8月5日和8月15日
      if (isLunar && ((birthdayMonth === 8 && birthdayDay === 5) || (birthdayMonth === 8 && birthdayDay === 15))) {
        hilog.info(LogConstants.DOMAIN_APP, LogConstants.TAG_APP,
          `[Contact创建] ${dbContact.name} 农历${birthdayMonth}月${birthdayDay}日 计算结果=${calculatedDays}天`);
      }

      const birthday: BirthdayInfo = {
        date: dbContact.birthday || '2025-01-01',
        isLunar: isLunar,
        month: birthdayMonth,
        day: birthdayDay,
        year: isLunar ? undefined : (dbContact.birthday ? parseInt(dbContact.birthday.split('-')[0]) : undefined),
        age: this.calculateAge(birthdayMonth, birthdayDay, isLunar),
        daysUntilBirthday: calculatedDays
      };

      const contact: Contact = {
        id: String(dbContact.id || 0),
        name: dbContact.name,
        phone: dbContact.phone || '',
        email: dbContact.email || '',
        relation: this.parseRelationType(dbContact.relation),
        gender: this.parseGender(dbContact.gender || ''),
        birthday: birthday,
        address: dbContact.address || '',
        notes: dbContact.notes || '',
        intimacyLevel: 50, // 默认亲密度
        tags: [], // 默认空标签
        avatar: '', // 默认空头像
        isFavorite: false, // 默认非收藏
        createdAt: dbContact.created_at || new Date().toISOString(),
        updatedAt: dbContact.updated_at || new Date().toISOString()
      };

      return contact;
    } catch (error) {
      hilog.error(LogConstants.DOMAIN_APP, LogConstants.TAG_APP,
        `Failed to convert db contact to contact: ${error}`);
      return null;
    }
  }

  /**
   * 解析关系类型
   */
  private parseRelationType(relation: string): RelationType {
    switch (relation?.toLowerCase()) {
      case 'family':
      case '家人':
      case '亲人':
        return RelationType.FAMILY;
      case 'friend':
      case '朋友':
        return RelationType.FRIEND;
      case 'colleague':
      case '同事':
      case '同学':
        return RelationType.COLLEAGUE;
      default:
        return RelationType.OTHER;
    }
  }

  /**
   * 将关系类型映射为字符串
   */
  private mapRelationToString(relation: RelationType): string {
    switch (relation) {
      case RelationType.FAMILY:
        return '家人';
      case RelationType.FRIEND:
        return '朋友';
      case RelationType.COLLEAGUE:
        return '同事';
      case RelationType.OTHER:
        return '其他';
      default:
        return '朋友';
    }
  }

  /**
   * 将性别类型映射为字符串
   */
  private mapGenderToString(gender: Gender): string {
    switch (gender) {
      case Gender.MALE:
        return '男';
      case Gender.FEMALE:
        return '女';
      default:
        return '';
    }
  }

  /**
   * 解析性别
   */
  private parseGender(gender: string): Gender {
    switch (gender?.toLowerCase()) {
      case 'male':
      case '男':
      case 'm':
        return Gender.MALE;
      case 'female':
      case '女':
      case 'f':
        return Gender.FEMALE;
      default:
        return Gender.UNKNOWN;
    }
  }

  /**
   * 计算年龄
   */
  private calculateAge(month: number, day: number, isLunar: boolean = false): number {
    const today = new Date();
    const currentYear = today.getFullYear();
    const currentMonth = today.getMonth() + 1;
    const currentDay = today.getDate();

    if (!isLunar) {
      // 公历生日
      let age = currentYear - 1990; // 假设生日年份为1990，实际应该存储
      if (currentMonth < month || (currentMonth === month && currentDay < day)) {
        age--;
      }
      return Math.max(0, age);
    } else {
      // 农历生日 - 简化计算
      return Math.max(0, currentYear - 1990);
    }
  }

  /**
   * 计算农历生日对应的公历日期
   */
  private async calculateLunarBirthdayDate(month: number, day: number): Promise<Date | null> {
    const today = new Date();
    const currentYear = today.getFullYear();

    try {
      // 使用映射服务进行农历到公历的转换
      const solarDate = await this.mappingService.getLunarToSolar(currentYear, month, day);
      if (solarDate) {
        return new Date(solarDate.year, solarDate.month - 1, solarDate.day);
      }

      return null;
    } catch (error) {
      hilog.error(LogConstants.DOMAIN_APP, LogConstants.TAG_APP,
        `Failed to calculate lunar birthday date: ${error}`);
      return null;
    }
  }

  /**
   * 计算距离生日还有多少天
   */
  private async calculateDaysUntilBirthday(month: number, day: number, isLunar: boolean = false): Promise<number> {
    const today = new Date();
    const currentYear = today.getFullYear();

    // 特别检查农历8月5日的情况
    if (isLunar && month === 8 && day === 5) {
      hilog.info(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, `[农历8月5日] 今天是农历八月初五，计算农历8月5日生日应该返回0天`);
    }

    if (!isLunar) {
      // 公历生日
      let birthdayThisYear = new Date(currentYear, month - 1, day);

      // 设置为同一天的开始时间进行比较
      const todayStart = new Date(today.getFullYear(), today.getMonth(), today.getDate());
      const birthdayStart = new Date(birthdayThisYear.getFullYear(), birthdayThisYear.getMonth(), birthdayThisYear.getDate());

      if (birthdayStart.getTime() === todayStart.getTime()) {
        // 今天就是生日！
        return 0;
      } else if (birthdayStart < todayStart) {
        birthdayThisYear = new Date(currentYear + 1, month - 1, day);
      }

      const timeDiff = birthdayThisYear.getTime() - today.getTime();
      return Math.ceil(timeDiff / (1000 * 3600 * 24));
    } else {
      // 农历生日 - 使用映射服务计算
      try {
        // 使用映射服务计算农历生日距离天数
        return await this.mappingService.calculateLunarBirthdayDays(month, day);
      } catch (error) {
        hilog.error(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, `Failed to calculate lunar birthday: ${error}`);
        return 365; // 默认返回一年
      }
    }
  }
}