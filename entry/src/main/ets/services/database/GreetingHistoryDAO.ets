import relationalStore from '@ohos.data.relationalStore';
import { DatabaseManager } from './DatabaseManager';
import { GreetingHistoryEntity } from '../../common/database/DatabaseSchema';

/**
 * 统计接口类
 */
class OccasionStats {
  private stats: Map<string, number> = new Map();

  set(key: string, value: number): void {
    this.stats.set(key, value);
  }

  get(key: string): number | undefined {
    return this.stats.get(key);
  }

  entries(): IterableIterator<[string, number]> {
    return this.stats.entries();
  }
}

/**
 * 带联系人信息的祝福历史类
 */
export class GreetingHistoryWithContact {
  id?: number;
  contact_id: number = 0;
  greeting_content: string = '';
  occasion: string = '';
  sent_at: string = '';
  created_at?: string;
  contact_name: string = '';

  constructor(greetingHistory: GreetingHistoryEntity, contactName: string) {
    this.id = greetingHistory.id;
    this.contact_id = greetingHistory.contact_id;
    this.greeting_content = greetingHistory.greeting_content;
    this.occasion = greetingHistory.occasion;
    this.sent_at = greetingHistory.sent_at;
    this.created_at = greetingHistory.created_at;
    this.contact_name = contactName;
  }
}

/**
 * 祝福历史数据访问对象
 * 负责祝福历史表的所有CRUD操作
 */
export class GreetingHistoryDAO {
  private dbManager: DatabaseManager;

  constructor() {
    this.dbManager = DatabaseManager.getInstance();
  }

  /**
   * 插入新祝福记录
   * @param greetingHistory 祝福历史实体
   * @returns 插入的记录ID
   */
  async insertGreetingHistory(greetingHistory: GreetingHistoryEntity): Promise<number> {
    const rdbStore = this.dbManager.getRdbStore();
    if (!rdbStore) {
      throw new Error('Database not initialized');
    }

    try {
      const currentTime = new Date().toISOString();
      const valueBucket: relationalStore.ValuesBucket = {
        contact_id: greetingHistory.contact_id,
        greeting_content: greetingHistory.greeting_content,
        occasion: greetingHistory.occasion,
        sent_at: greetingHistory.sent_at,
        created_at: currentTime
      };

      const rowId = await rdbStore.insert('greeting_history', valueBucket);
      console.info(`[GreetingHistoryDAO] Greeting history inserted with ID: ${rowId}`);
      return rowId;
    } catch (error) {
      const err = error as Error;
      throw new Error(`Failed to insert greeting history: ${err.message}`);
    }
  }

  /**
   * 根据ID查询祝福记录
   * @param id 祝福记录ID
   * @returns 祝福历史实体或null
   */
  async getGreetingHistoryById(id: number): Promise<GreetingHistoryEntity | null> {
    const rdbStore = this.dbManager.getRdbStore();
    if (!rdbStore) {
      throw new Error('Database not initialized');
    }

    try {
      const predicates = new relationalStore.RdbPredicates('greeting_history');
      predicates.equalTo('id', id);

      const resultSet = await rdbStore.query(predicates);

      if (resultSet.goToFirstRow()) {
        const greetingHistory = this.mapResultSetToGreetingHistory(resultSet);
        resultSet.close();
        return greetingHistory;
      }

      resultSet.close();
      return null;
    } catch (error) {
      const err = error as Error;
      throw new Error(`Failed to get greeting history by ID: ${err.message}`);
    }
  }

  /**
   * 获取所有祝福记录
   * @returns 祝福历史数组
   */
  async getAllGreetingHistory(): Promise<GreetingHistoryEntity[]> {
    const rdbStore = this.dbManager.getRdbStore();
    if (!rdbStore) {
      throw new Error('Database not initialized');
    }

    try {
      const predicates = new relationalStore.RdbPredicates('greeting_history');
      predicates.orderByDesc('sent_at'); // 按发送时间倒序排列

      const resultSet = await rdbStore.query(predicates);
      const greetingHistories: GreetingHistoryEntity[] = [];

      if (resultSet.goToFirstRow()) {
        do {
          greetingHistories.push(this.mapResultSetToGreetingHistory(resultSet));
        } while (resultSet.goToNextRow());
      }

      resultSet.close();
      return greetingHistories;
    } catch (error) {
      const err = error as Error;
      throw new Error(`Failed to get all greeting history: ${err.message}`);
    }
  }

  /**
   * 根据联系人ID获取祝福记录
   * @param contactId 联系人ID
   * @returns 祝福历史数组
   */
  async getGreetingHistoryByContactId(contactId: number): Promise<GreetingHistoryEntity[]> {
    const rdbStore = this.dbManager.getRdbStore();
    if (!rdbStore) {
      throw new Error('Database not initialized');
    }

    try {
      const predicates = new relationalStore.RdbPredicates('greeting_history');
      predicates.equalTo('contact_id', contactId);
      predicates.orderByDesc('sent_at');

      const resultSet = await rdbStore.query(predicates);
      const greetingHistories: GreetingHistoryEntity[] = [];

      if (resultSet.goToFirstRow()) {
        do {
          greetingHistories.push(this.mapResultSetToGreetingHistory(resultSet));
        } while (resultSet.goToNextRow());
      }

      resultSet.close();
      return greetingHistories;
    } catch (error) {
      const err = error as Error;
      throw new Error(`Failed to get greeting history by contact ID: ${err.message}`);
    }
  }

  /**
   * 根据场合获取祝福记录
   * @param occasion 场合类型
   * @returns 祝福历史数组
   */
  async getGreetingHistoryByOccasion(occasion: string): Promise<GreetingHistoryEntity[]> {
    const rdbStore = this.dbManager.getRdbStore();
    if (!rdbStore) {
      throw new Error('Database not initialized');
    }

    try {
      const predicates = new relationalStore.RdbPredicates('greeting_history');
      predicates.equalTo('occasion', occasion);
      predicates.orderByDesc('sent_at');

      const resultSet = await rdbStore.query(predicates);
      const greetingHistories: GreetingHistoryEntity[] = [];

      if (resultSet.goToFirstRow()) {
        do {
          greetingHistories.push(this.mapResultSetToGreetingHistory(resultSet));
        } while (resultSet.goToNextRow());
      }

      resultSet.close();
      return greetingHistories;
    } catch (error) {
      const err = error as Error;
      throw new Error(`Failed to get greeting history by occasion: ${err.message}`);
    }
  }

  /**
   * 获取指定时间范围内的祝福记录
   * @param startDate 开始日期
   * @param endDate 结束日期
   * @returns 祝福历史数组
   */
  async getGreetingHistoryByDateRange(startDate: string, endDate: string): Promise<GreetingHistoryEntity[]> {
    const rdbStore = this.dbManager.getRdbStore();
    if (!rdbStore) {
      throw new Error('Database not initialized');
    }

    try {
      const predicates = new relationalStore.RdbPredicates('greeting_history');
      predicates.between('sent_at', startDate, endDate);
      predicates.orderByDesc('sent_at');

      const resultSet = await rdbStore.query(predicates);
      const greetingHistories: GreetingHistoryEntity[] = [];

      if (resultSet.goToFirstRow()) {
        do {
          greetingHistories.push(this.mapResultSetToGreetingHistory(resultSet));
        } while (resultSet.goToNextRow());
      }

      resultSet.close();
      return greetingHistories;
    } catch (error) {
      const err = error as Error;
      throw new Error(`Failed to get greeting history by date range: ${err.message}`);
    }
  }

  /**
   * 获取祝福记录（带联系人信息）
   * @param limit 限制数量
   * @param offset 偏移量
   * @returns 祝福历史数组（包含联系人姓名）
   */
  async getGreetingHistoryWithContactInfo(limit?: number, offset?: number): Promise<GreetingHistoryWithContact[]> {
    const rdbStore = this.dbManager.getRdbStore();
    if (!rdbStore) {
      throw new Error('Database not initialized');
    }

    try {
      let sql = `
        SELECT gh.*, c.name as contact_name
        FROM greeting_history gh
        INNER JOIN contacts c ON gh.contact_id = c.id
        ORDER BY gh.sent_at DESC
      `;

      const bindArgs: Array<relationalStore.ValueType> = [];

      if (limit) {
        sql += ' LIMIT ?';
        bindArgs.push(limit);

        if (offset) {
          sql += ' OFFSET ?';
          bindArgs.push(offset);
        }
      }

      const resultSet = await rdbStore.querySql(sql, bindArgs);
      const greetingHistories: GreetingHistoryWithContact[] = [];

      if (resultSet.goToFirstRow()) {
        do {
          const greetingHistory = this.mapResultSetToGreetingHistory(resultSet);
          const contactName = resultSet.getString(resultSet.getColumnIndex('contact_name'));
          const greetingHistoryWithContact = new GreetingHistoryWithContact(greetingHistory, contactName);
          greetingHistories.push(greetingHistoryWithContact);
        } while (resultSet.goToNextRow());
      }

      resultSet.close();
      return greetingHistories;
    } catch (error) {
      const err = error as Error;
      throw new Error(`Failed to get greeting history with contact info: ${err.message}`);
    }
  }

  /**
   * 获取最近的祝福记录
   * @param limit 限制数量，默认10条
   * @returns 祝福历史数组
   */
  async getRecentGreetingHistory(limit: number = 10): Promise<GreetingHistoryEntity[]> {
    const rdbStore = this.dbManager.getRdbStore();
    if (!rdbStore) {
      throw new Error('Database not initialized');
    }

    try {
      const predicates = new relationalStore.RdbPredicates('greeting_history');
      predicates.orderByDesc('sent_at');
      predicates.limitAs(limit);

      const resultSet = await rdbStore.query(predicates);
      const greetingHistories: GreetingHistoryEntity[] = [];

      if (resultSet.goToFirstRow()) {
        do {
          greetingHistories.push(this.mapResultSetToGreetingHistory(resultSet));
        } while (resultSet.goToNextRow());
      }

      resultSet.close();
      return greetingHistories;
    } catch (error) {
      const err = error as Error;
      throw new Error(`Failed to get recent greeting history: ${err.message}`);
    }
  }

  /**
   * 搜索祝福记录（按内容搜索）
   * @param keyword 搜索关键字
   * @returns 祝福历史数组
   */
  async searchGreetingHistory(keyword: string): Promise<GreetingHistoryEntity[]> {
    const rdbStore = this.dbManager.getRdbStore();
    if (!rdbStore) {
      throw new Error('Database not initialized');
    }

    try {
      const predicates = new relationalStore.RdbPredicates('greeting_history');
      predicates.like('greeting_content', `%${keyword}%`);
      predicates.orderByDesc('sent_at');

      const resultSet = await rdbStore.query(predicates);
      const greetingHistories: GreetingHistoryEntity[] = [];

      if (resultSet.goToFirstRow()) {
        do {
          greetingHistories.push(this.mapResultSetToGreetingHistory(resultSet));
        } while (resultSet.goToNextRow());
      }

      resultSet.close();
      return greetingHistories;
    } catch (error) {
      const err = error as Error;
      throw new Error(`Failed to search greeting history: ${err.message}`);
    }
  }

  /**
   * 统计场合类型的祝福数量
   * @returns 场合统计对象
   */
  async getGreetingStatsByOccasion(): Promise<Map<string, number>> {
    const rdbStore = this.dbManager.getRdbStore();
    if (!rdbStore) {
      throw new Error('Database not initialized');
    }

    try {
      const sql = `
        SELECT occasion, COUNT(*) as count
        FROM greeting_history
        GROUP BY occasion
        ORDER BY count DESC
      `;

      const resultSet = await rdbStore.querySql(sql);
      const stats = new Map<string, number>();

      if (resultSet.goToFirstRow()) {
        do {
          const occasion = resultSet.getString(resultSet.getColumnIndex('occasion'));
          const count = resultSet.getLong(resultSet.getColumnIndex('count'));
          stats.set(occasion, count);
        } while (resultSet.goToNextRow());
      }

      resultSet.close();
      return stats;
    } catch (error) {
      const err = error as Error;
      throw new Error(`Failed to get greeting stats by occasion: ${err.message}`);
    }
  }

  /**
   * 删除祝福记录
   * @param id 祝福记录ID
   * @returns 影响的行数
   */
  async deleteGreetingHistory(id: number): Promise<number> {
    const rdbStore = this.dbManager.getRdbStore();
    if (!rdbStore) {
      throw new Error('Database not initialized');
    }

    try {
      const predicates = new relationalStore.RdbPredicates('greeting_history');
      predicates.equalTo('id', id);

      const rowsDeleted = await rdbStore.delete(predicates);
      console.info(`[GreetingHistoryDAO] Greeting history deleted, rows affected: ${rowsDeleted}`);
      return rowsDeleted;
    } catch (error) {
      const err = error as Error;
      throw new Error(`Failed to delete greeting history: ${err.message}`);
    }
  }

  /**
   * 根据联系人ID删除所有祝福记录
   * @param contactId 联系人ID
   * @returns 影响的行数
   */
  async deleteGreetingHistoryByContactId(contactId: number): Promise<number> {
    const rdbStore = this.dbManager.getRdbStore();
    if (!rdbStore) {
      throw new Error('Database not initialized');
    }

    try {
      const predicates = new relationalStore.RdbPredicates('greeting_history');
      predicates.equalTo('contact_id', contactId);

      const rowsDeleted = await rdbStore.delete(predicates);
      console.info(`[GreetingHistoryDAO] Greeting history deleted by contact ID, rows affected: ${rowsDeleted}`);
      return rowsDeleted;
    } catch (error) {
      const err = error as Error;
      throw new Error(`Failed to delete greeting history by contact ID: ${err.message}`);
    }
  }

  /**
   * 删除指定时间之前的祝福记录
   * @param beforeDate 时间界限
   * @returns 影响的行数
   */
  async deleteGreetingHistoryBefore(beforeDate: string): Promise<number> {
    const rdbStore = this.dbManager.getRdbStore();
    if (!rdbStore) {
      throw new Error('Database not initialized');
    }

    try {
      const predicates = new relationalStore.RdbPredicates('greeting_history');
      predicates.lessThan('sent_at', beforeDate);

      const rowsDeleted = await rdbStore.delete(predicates);
      console.info(`[GreetingHistoryDAO] Old greeting history deleted, rows affected: ${rowsDeleted}`);
      return rowsDeleted;
    } catch (error) {
      const err = error as Error;
      throw new Error(`Failed to delete old greeting history: ${err.message}`);
    }
  }

  /**
   * 获取祝福记录总数
   * @returns 祝福记录总数
   */
  async getGreetingHistoryCount(): Promise<number> {
    const rdbStore = this.dbManager.getRdbStore();
    if (!rdbStore) {
      throw new Error('Database not initialized');
    }

    try {
      const resultSet = await rdbStore.querySql('SELECT COUNT(*) as count FROM greeting_history');

      if (resultSet.goToFirstRow()) {
        let count: number = 0;
        if (resultSet.goToFirstRow()) {
          count = resultSet.getLong(resultSet.getColumnIndex('count'));
        }
        resultSet.close();
        return count;
      }

      resultSet.close();
      return 0;
    } catch (error) {
      const err = error as Error;
      throw new Error(`Failed to get greeting history count: ${err.message}`);
    }
  }

  /**
   * 将ResultSet映射为GreetingHistoryEntity
   * @param resultSet 查询结果集
   * @returns GreetingHistoryEntity对象
   */
  private mapResultSetToGreetingHistory(resultSet: relationalStore.ResultSet): GreetingHistoryEntity {
    return {
      id: resultSet.getLong(resultSet.getColumnIndex('id')),
      contact_id: resultSet.getLong(resultSet.getColumnIndex('contact_id')),
      greeting_content: resultSet.getString(resultSet.getColumnIndex('greeting_content')),
      occasion: resultSet.getString(resultSet.getColumnIndex('occasion')),
      sent_at: resultSet.getString(resultSet.getColumnIndex('sent_at')),
      created_at: resultSet.getString(resultSet.getColumnIndex('created_at'))
    };
  }
}