import { DatabaseManager } from './DatabaseManager';
import { ContactDAO } from './ContactDAO';
import { CommemorationDAO, CommemorationWithContact } from './CommemorationDAO';
import { GreetingHistoryDAO, GreetingHistoryWithContact } from './GreetingHistoryDAO';
import { ContactEntity, CommemorationEntity, GreetingHistoryEntity } from '../../common/database/DatabaseSchema';

/**
 * 数据统计结果接口
 */
interface DatabaseStatisticsResult {
  contactCount: number;
  commemorationCount: number;
  greetingCount: number;
  totalRecords: number;
}

/**
 * 数据库服务统一管理类
 * 提供所有数据库操作的统一接口
 */
export class DatabaseService {
  private static instance: DatabaseService;
  private dbManager: DatabaseManager;
  private contactDAO: ContactDAO;
  private commemorationDAO: CommemorationDAO;
  private greetingHistoryDAO: GreetingHistoryDAO;
  private isInitialized: boolean = false;

  private constructor() {
    this.dbManager = DatabaseManager.getInstance();
    this.contactDAO = new ContactDAO();
    this.commemorationDAO = new CommemorationDAO();
    this.greetingHistoryDAO = new GreetingHistoryDAO();
  }

  /**
   * 获取DatabaseService单例实例
   */
  static getInstance(): DatabaseService {
    if (!DatabaseService.instance) {
      DatabaseService.instance = new DatabaseService();
    }
    return DatabaseService.instance;
  }

  /**
   * 初始化数据库服务
   * @param context 应用上下文
   */
  async initializeDatabase(context: Context): Promise<void> {
    if (this.isInitialized) {
      console.info('[DatabaseService] Database already initialized');
      return;
    }

    try {
      await this.dbManager.initDatabase(context);
      this.isInitialized = true;
      console.info('[DatabaseService] Database service initialized successfully');

      // 生产环境：不自动插入示例数据
      // await this.insertSampleDataIfEmpty();
    } catch (error) {
      const err = error as Error;
      console.error('[DatabaseService] Failed to initialize database service:', err.message);
      throw new Error(`Failed to initialize database service: ${err.message}`);
    }
  }

  /**
   * 检查数据库是否已初始化
   */
  isDbInitialized(): boolean {
    return this.isInitialized;
  }

  // ==================== 联系人相关操作 ====================

  /**
   * 获取联系人DAO
   */
  get contacts(): ContactDAO {
    this.checkInitialization();
    return this.contactDAO;
  }

  /**
   * 添加联系人
   * @param contact 联系人实体
   */
  async addContact(contact: ContactEntity): Promise<number> {
    this.checkInitialization();
    return await this.contactDAO.insertContact(contact);
  }

  /**
   * 获取所有联系人
   */
  async getAllContacts(): Promise<ContactEntity[]> {
    this.checkInitialization();
    return await this.contactDAO.getAllContacts();
  }

  /**
   * 根据ID获取联系人
   * @param id 联系人ID
   */
  async getContactById(id: number): Promise<ContactEntity | null> {
    this.checkInitialization();
    return await this.contactDAO.getContactById(id);
  }

  /**
   * 搜索联系人
   * @param keyword 搜索关键字
   */
  async searchContacts(keyword: string): Promise<ContactEntity[]> {
    this.checkInitialization();
    return await this.contactDAO.searchContacts(keyword);
  }

  /**
   * 更新联系人
   * @param id 联系人ID
   * @param contact 更新数据
   */
  async updateContact(id: number, contact: Partial<ContactEntity>): Promise<number> {
    this.checkInitialization();
    return await this.contactDAO.updateContact(id, contact);
  }

  /**
   * 删除联系人（同时删除相关的纪念日和祝福历史）
   * @param id 联系人ID
   */
  async deleteContact(id: number): Promise<boolean> {
    this.checkInitialization();

    try {
      // 删除关联的纪念日和祝福历史（外键约束会自动处理，但为了安全起见手动删除）
      await this.commemorationDAO.deleteCommemorationsByContactId(id);
      await this.greetingHistoryDAO.deleteGreetingHistoryByContactId(id);

      // 删除联系人
      const result = await this.contactDAO.deleteContact(id);
      return result > 0;
    } catch (error) {
      console.error(`[DatabaseService] Failed to delete contact ${id}:`, error);
      return false;
    }
  }

  // ==================== 纪念日相关操作 ====================

  /**
   * 获取纪念日DAO
   */
  get commemorations(): CommemorationDAO {
    this.checkInitialization();
    return this.commemorationDAO;
  }

  /**
   * 添加纪念日
   * @param commemoration 纪念日实体
   */
  async addCommemoration(commemoration: CommemorationEntity): Promise<number> {
    this.checkInitialization();
    return await this.commemorationDAO.insertCommemoration(commemoration);
  }

  /**
   * 获取联系人的所有纪念日
   * @param contactId 联系人ID
   */
  async getCommemorationsByContact(contactId: number): Promise<CommemorationEntity[]> {
    this.checkInitialization();
    return await this.commemorationDAO.getCommemorationsByContactId(contactId);
  }

  /**
   * 获取需要提醒的纪念日
   */
  async getCommemorationsForReminder(): Promise<CommemorationWithContact[]> {
    this.checkInitialization();
    return await this.commemorationDAO.getCommemorationsForReminder();
  }

  /**
   * 获取本月的纪念日
   * @param month 月份
   * @param year 年份（可选）
   */
  async getCommemorationsInMonth(month: number, year?: number): Promise<CommemorationEntity[]> {
    this.checkInitialization();
    return await this.commemorationDAO.getCommemorationsInMonth(month, year);
  }

  // ==================== 祝福历史相关操作 ====================

  /**
   * 获取祝福历史DAO
   */
  get greetingHistory(): GreetingHistoryDAO {
    this.checkInitialization();
    return this.greetingHistoryDAO;
  }

  /**
   * 添加祝福记录
   * @param greetingHistory 祝福历史实体
   */
  async addGreetingHistory(greetingHistory: GreetingHistoryEntity): Promise<number> {
    this.checkInitialization();
    return await this.greetingHistoryDAO.insertGreetingHistory(greetingHistory);
  }

  /**
   * 获取联系人的祝福历史
   * @param contactId 联系人ID
   */
  async getGreetingHistoryByContact(contactId: number): Promise<GreetingHistoryEntity[]> {
    this.checkInitialization();
    return await this.greetingHistoryDAO.getGreetingHistoryByContactId(contactId);
  }

  /**
   * 获取最近的祝福记录
   * @param limit 数量限制
   */
  async getRecentGreetingHistory(limit: number = 10): Promise<GreetingHistoryWithContact[]> {
    this.checkInitialization();
    return await this.greetingHistoryDAO.getGreetingHistoryWithContactInfo(limit);
  }

  /**
   * 记录发送的祝福语
   * @param contactId 联系人ID
   * @param greetingContent 祝福内容
   * @param occasion 场合
   */
  async recordSentGreeting(contactId: number, greetingContent: string, occasion: string): Promise<number> {
    this.checkInitialization();

    const greetingHistory: GreetingHistoryEntity = {
      contact_id: contactId,
      greeting_content: greetingContent,
      occasion: occasion,
      sent_at: new Date().toISOString(),
      created_at: new Date().toISOString()
    };

    return await this.greetingHistoryDAO.insertGreetingHistory(greetingHistory);
  }

  // ==================== 数据统计相关操作 ====================

  /**
   * 获取数据库统计信息
   */
  async getDatabaseStatistics(): Promise<DatabaseStatisticsResult> {
    this.checkInitialization();

    try {
      const stats = await this.dbManager.getDatabaseStats();
      const result: DatabaseStatisticsResult = {
        contactCount: stats.contactCount,
        commemorationCount: stats.commemorationCount,
        greetingCount: stats.greetingCount,
        totalRecords: stats.contactCount + stats.commemorationCount + stats.greetingCount
      };
      return result;
    } catch (error) {
      const err = error as Error;
      console.error('[DatabaseService] Failed to get statistics:', err.message);
      const defaultResult: DatabaseStatisticsResult = { contactCount: 0, commemorationCount: 0, greetingCount: 0, totalRecords: 0 };
      return defaultResult;
    }
  }

  /**
   * 获取祝福统计（按场合分组）
   */
  async getGreetingStatistics(): Promise<Map<string, number>> {
    this.checkInitialization();
    return await this.greetingHistoryDAO.getGreetingStatsByOccasion();
  }

  // ==================== 数据管理相关操作 ====================

  /**
   * 清空所有数据
   */
  async clearAllData(): Promise<void> {
    this.checkInitialization();
    await this.dbManager.clearAllData();
    console.info('[DatabaseService] All data cleared');
  }

  /**
   * 重建数据库（生产环境不插入示例数据）
   */
  async rebuildDatabase(): Promise<void> {
    this.checkInitialization();
    await this.dbManager.rebuildDatabase();
    // 生产环境：不重新插入示例数据
    // await this.insertSampleDataIfEmpty();
    console.info('[DatabaseService] Database rebuilt (production mode - no sample data)');
  }

  /**
   * 关闭数据库连接
   */
  async closeDatabase(): Promise<void> {
    if (this.isInitialized) {
      await this.dbManager.closeDatabase();
      this.isInitialized = false;
      console.info('[DatabaseService] Database service closed');
    }
  }

  // ==================== 私有方法 ====================

  /**
   * 检查数据库是否已初始化
   */
  private checkInitialization(): void {
    if (!this.isInitialized) {
      throw new Error('Database service not initialized. Call initializeDatabase() first.');
    }
  }

  /**
   * 如果数据库为空，插入一些示例数据
   */
  private async insertSampleDataIfEmpty(): Promise<void> {
    try {
      const contactCount = await this.contactDAO.getContactCount();

      if (contactCount === 0) {
        console.info('[DatabaseService] Inserting sample data...');

        // 插入示例联系人（包含公历和农历生日）
        const sampleContacts: ContactEntity[] = [
          {
            name: '张小红',
            relation: '家人',
            birthday: '1995-03-15',
            is_lunar_birthday: false,
            lunar_birthday_month: 3,
            lunar_birthday_day: 15,
            gender: '女',
            preferences: '喜欢看电影和阅读',
            phone: '13800138001',
            email: 'xiaohong@example.com',
            address: '北京市朝阳区',
            notes: '妹妹，性格开朗，公历3月15日生日',
            created_at: new Date().toISOString(),
            updated_at: new Date().toISOString()
          },
          {
            name: '李大明',
            relation: '朋友',
            birthday: '1992-07-22',
            is_lunar_birthday: false,
            lunar_birthday_month: 7,
            lunar_birthday_day: 22,
            gender: '男',
            preferences: '热爱运动和旅行',
            phone: '13800138002',
            email: 'daming@example.com',
            address: '上海市浦东新区',
            notes: '大学同学，现在上海工作，公历7月22日生日',
            created_at: new Date().toISOString(),
            updated_at: new Date().toISOString()
          },
          {
            name: '王美丽',
            relation: '同事',
            birthday: '1988-11-08',
            is_lunar_birthday: false,
            lunar_birthday_month: 11,
            lunar_birthday_day: 8,
            gender: '女',
            preferences: '音乐和绘画',
            phone: '13800138003',
            email: 'meili@example.com',
            address: '广州市天河区',
            notes: '部门经理，艺术爱好者，公历11月8日生日',
            created_at: new Date().toISOString(),
            updated_at: new Date().toISOString()
          },
          {
            name: '陈小华',
            relation: '家人',
            birthday: '1990-12-25',
            is_lunar_birthday: false,
            lunar_birthday_month: 12,
            lunar_birthday_day: 25,
            gender: '男',
            preferences: '烹饪和科技',
            phone: '13800138004',
            email: 'xiaohua@example.com',
            address: '深圳市南山区',
            notes: '表哥，程序员，公历12月25日生日',
            created_at: new Date().toISOString(),
            updated_at: new Date().toISOString()
          },
          {
            name: '刘晓芳',
            relation: '朋友',
            birthday: '1996-06-18',
            is_lunar_birthday: false,
            lunar_birthday_month: 6,
            lunar_birthday_day: 18,
            gender: '女',
            preferences: '瑜伽和摄影',
            phone: '13800138005',
            email: 'xiaofang@example.com',
            address: '成都市锦江区',
            notes: '闺蜜，瑜伽教练，公历6月18日生日',
            created_at: new Date().toISOString(),
            updated_at: new Date().toISOString()
          },
          {
            name: '赵志强',
            relation: '朋友',
            birthday: '1985-09-30',
            is_lunar_birthday: false,
            lunar_birthday_month: 9,
            lunar_birthday_day: 30,
            gender: '男',
            preferences: '读书和投资',
            phone: '13800138006',
            email: 'zhiqiang@example.com',
            address: '杭州市西湖区',
            notes: '创业朋友，投资顾问，公历9月30日生日',
            created_at: new Date().toISOString(),
            updated_at: new Date().toISOString()
          },
          // 以下是农历生日的联系人
          {
            name: '吴奶奶',
            relation: '家人',
            birthday: '1950-01-01',
            is_lunar_birthday: true,
            lunar_birthday_month: 8,
            lunar_birthday_day: 15,
            gender: '女',
            preferences: '太极和广场舞',
            phone: '13800138007',
            email: '',
            address: '天津市和平区',
            notes: '奶奶，农历八月十五中秋节生日',
            created_at: new Date().toISOString(),
            updated_at: new Date().toISOString()
          },
          {
            name: '刘老爷',
            relation: '其他',
            birthday: '1948-01-01',
            is_lunar_birthday: true,
            lunar_birthday_month: 1,
            lunar_birthday_day: 1,
            gender: '男',
            preferences: '书法和太极',
            phone: '13800138008',
            email: '',
            address: '西安市雁塔区',
            notes: '邻居爷爷，农历正月初一春节生日',
            created_at: new Date().toISOString(),
            updated_at: new Date().toISOString()
          },
          {
            name: '陈小玲',
            relation: '朋友',
            birthday: '1993-01-01',
            is_lunar_birthday: true,
            lunar_birthday_month: 3,
            lunar_birthday_day: 3,
            gender: '女',
            preferences: '中医和养生',
            phone: '13800138009',
            email: 'xiaoling@example.com',
            address: '南京市鼓楼区',
            notes: '中医理疗师，农历三月初三生日',
            created_at: new Date().toISOString(),
            updated_at: new Date().toISOString()
          },
          {
            name: '张大山',
            relation: '同事',
            birthday: '1987-01-01',
            is_lunar_birthday: true,
            lunar_birthday_month: 5,
            lunar_birthday_day: 5,
            gender: '男',
            preferences: '登山和摄影',
            phone: '13800138010',
            email: 'dashan@example.com',
            address: '重庆市渝中区',
            notes: '摄影师，农历五月初五端午节生日',
            created_at: new Date().toISOString(),
            updated_at: new Date().toISOString()
          }
        ];

        // 批量插入联系人
        const insertedCount = await this.contactDAO.batchInsertContacts(sampleContacts);
        console.info(`[DatabaseService] ${insertedCount} contacts inserted successfully`);

        // 为联系人添加纪念日
        await this.insertSampleCommemorations();

        // 暂时跳过祝福历史记录插入，因为表结构不匹配
        // await this.insertSampleGreetingHistory();

        console.info('[DatabaseService] All sample data inserted successfully');
      }
    } catch (error) {
      const err = error as Error;
      console.warn('[DatabaseService] Failed to insert sample data:', err.message);
    }
  }

  /**
   * 插入示例纪念日数据
   */
  private async insertSampleCommemorations(): Promise<void> {
    try {
      const sampleCommemorations: CommemorationEntity[] = [
        {
          contact_id: 1, // 张小红
          title: '生日',
          commemoration_date: '1995-03-15',
          type: '生日',
          is_lunar: false,
          reminder_enabled: true,
          reminder_days_advance: 3,
          notes: '妹妹的生日',
          created_at: new Date().toISOString(),
          updated_at: new Date().toISOString()
        },
        {
          contact_id: 2, // 李大明
          title: '生日',
          commemoration_date: '1992-07-22',
          type: '生日',
          is_lunar: false,
          reminder_enabled: true,
          reminder_days_advance: 1,
          notes: '大学同学的生日',
          created_at: new Date().toISOString(),
          updated_at: new Date().toISOString()
        },
        {
          contact_id: 3, // 王美丽
          title: '生日',
          commemoration_date: '1988-11-08',
          type: '生日',
          is_lunar: false,
          reminder_enabled: true,
          reminder_days_advance: 7,
          notes: '同事的生日',
          created_at: new Date().toISOString(),
          updated_at: new Date().toISOString()
        },
        {
          contact_id: 4, // 陈小华
          title: '生日',
          commemoration_date: '1990-12-25',
          type: '生日',
          is_lunar: false,
          reminder_enabled: true,
          reminder_days_advance: 3,
          notes: '哥哥的生日，圣诞节',
          created_at: new Date().toISOString(),
          updated_at: new Date().toISOString()
        },
        {
          contact_id: 1, // 张小红
          title: '毕业纪念日',
          commemoration_date: '2017-06-15',
          type: '纪念日',
          is_lunar: false,
          reminder_enabled: true,
          reminder_days_advance: 1,
          notes: '大学毕业纪念日',
          created_at: new Date().toISOString(),
          updated_at: new Date().toISOString()
        },
        {
          contact_id: 5, // 刘晓芳
          title: '生日',
          commemoration_date: '1996-06-18',
          type: '生日',
          is_lunar: false,
          reminder_enabled: true,
          reminder_days_advance: 3,
          notes: '高中同学的生日',
          created_at: new Date().toISOString(),
          updated_at: new Date().toISOString()
        }
      ];

      for (const commemoration of sampleCommemorations) {
        await this.commemorationDAO.insertCommemoration(commemoration);
      }
      console.info('[DatabaseService] Sample commemorations inserted successfully');
    } catch (error) {
      const err = error as Error;
      console.warn('[DatabaseService] Failed to insert sample commemorations:', err.message);
    }
  }

  /**
   * 插入示例祝福历史数据
   */
  private async insertSampleGreetingHistory(): Promise<void> {
    try {
      const sampleGreetings: GreetingHistoryEntity[] = [
        {
          contact_id: 1,
          greeting_content: '亲爱的妹妹，生日快乐！愿你永远年轻美丽，工作顺利，身体健康！',
          occasion: '生日祝福',
          sent_at: '2024-03-15T09:00:00.000Z',
          created_at: '2024-03-15T09:00:00.000Z'
        },
        {
          contact_id: 2,
          greeting_content: '大明，生日快乐！希望你在新的一岁里事业蝤蝤日上，身体健康！',
          occasion: '生日祝福',
          sent_at: '2024-07-22T10:30:00.000Z',
          created_at: '2024-07-22T10:30:00.000Z'
        },
        {
          contact_id: 3,
          greeting_content: '美丽，生日快乐！谢谢你在工作中的帮助和支持，愿你天天开心！',
          occasion: '生日祝福',
          sent_at: '2024-11-08T14:20:00.000Z',
          created_at: '2024-11-08T14:20:00.000Z'
        },
        {
          contact_id: 1,
          greeting_content: '新年快乐！愿妹妹在新的一年里工作顺利，生活幸福！',
          occasion: '新年祝福',
          sent_at: '2024-02-10T08:00:00.000Z',
          created_at: '2024-02-10T08:00:00.000Z'
        },
        {
          contact_id: 5,
          greeting_content: '晓芳，生日快乐！希望你在杭州一切都好，有时间回来聚聚！',
          occasion: '生日祝福',
          sent_at: '2024-06-18T11:15:00.000Z',
          created_at: '2024-06-18T11:15:00.000Z'
        }
      ];

      for (const greeting of sampleGreetings) {
        await this.greetingHistoryDAO.insertGreetingHistory(greeting);
      }
      console.info('[DatabaseService] Sample greeting history inserted successfully');
    } catch (error) {
      const err = error as Error;
      console.warn('[DatabaseService] Failed to insert sample greeting history:', err.message);
    }
  }
}