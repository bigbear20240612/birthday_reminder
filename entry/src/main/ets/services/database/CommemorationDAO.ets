import relationalStore from '@ohos.data.relationalStore';
import { DatabaseManager } from './DatabaseManager';
import { CommemorationEntity } from '../../common/database/DatabaseSchema';

/**
 * 带联系人信息的纪念日类
 */
export class CommemorationWithContact {
  id?: number;
  contact_id: number = 0;
  title: string = '';
  commemoration_date: string = '';
  type?: string;
  is_lunar?: boolean;
  reminder_enabled?: boolean;
  reminder_days_advance?: number;
  notes?: string;
  created_at?: string;
  updated_at?: string;
  contact_name: string = '';

  constructor(commemoration: CommemorationEntity, contactName: string) {
    this.id = commemoration.id;
    this.contact_id = commemoration.contact_id;
    this.title = commemoration.title;
    this.commemoration_date = commemoration.commemoration_date;
    this.type = commemoration.type;
    this.is_lunar = commemoration.is_lunar;
    this.reminder_enabled = commemoration.reminder_enabled;
    this.reminder_days_advance = commemoration.reminder_days_advance;
    this.notes = commemoration.notes;
    this.created_at = commemoration.created_at;
    this.updated_at = commemoration.updated_at;
    this.contact_name = contactName;
  }
}

/**
 * 纪念日数据访问对象
 * 负责纪念日表的所有CRUD操作
 */
export class CommemorationDAO {
  private dbManager: DatabaseManager;

  constructor() {
    this.dbManager = DatabaseManager.getInstance();
  }

  /**
   * 插入新纪念日
   * @param commemoration 纪念日实体
   * @returns 插入的记录ID
   */
  async insertCommemoration(commemoration: CommemorationEntity): Promise<number> {
    const rdbStore = this.dbManager.getRdbStore();
    if (!rdbStore) {
      throw new Error('Database not initialized');
    }

    try {
      const currentTime = new Date().toISOString();
      const valueBucket: relationalStore.ValuesBucket = {
        contact_id: commemoration.contact_id,
        title: commemoration.title,
        commemoration_date: commemoration.commemoration_date,
        type: commemoration.type || '',
        is_lunar: commemoration.is_lunar ? 1 : 0,
        reminder_enabled: commemoration.reminder_enabled ? 1 : 0,
        reminder_days_advance: commemoration.reminder_days_advance,
        notes: commemoration.notes || '',
        created_at: currentTime,
        updated_at: currentTime
      };

      const rowId = await rdbStore.insert('commemorations', valueBucket);
      console.info(`[CommemorationDAO] Commemoration inserted with ID: ${rowId}`);
      return rowId;
    } catch (error) {
      const err = error as Error;
      throw new Error(`Failed to insert commemoration: ${err.message}`);
    }
  }

  /**
   * 根据ID查询纪念日
   * @param id 纪念日ID
   * @returns 纪念日实体或null
   */
  async getCommemorationById(id: number): Promise<CommemorationEntity | null> {
    const rdbStore = this.dbManager.getRdbStore();
    if (!rdbStore) {
      throw new Error('Database not initialized');
    }

    try {
      const predicates = new relationalStore.RdbPredicates('commemorations');
      predicates.equalTo('id', id);

      const resultSet = await rdbStore.query(predicates);

      if (resultSet.goToFirstRow()) {
        const commemoration = this.mapResultSetToCommemoration(resultSet);
        resultSet.close();
        return commemoration;
      }

      resultSet.close();
      return null;
    } catch (error) {
      const err = error as Error;
      throw new Error(`Failed to get commemoration by ID: ${err.message}`);
    }
  }

  /**
   * 获取所有纪念日
   * @returns 纪念日数组
   */
  async getAllCommemorations(): Promise<CommemorationEntity[]> {
    const rdbStore = this.dbManager.getRdbStore();
    if (!rdbStore) {
      throw new Error('Database not initialized');
    }

    try {
      const predicates = new relationalStore.RdbPredicates('commemorations');
      predicates.orderByAsc('commemoration_date');

      const resultSet = await rdbStore.query(predicates);
      const commemorations: CommemorationEntity[] = [];

      if (resultSet.goToFirstRow()) {
        do {
          commemorations.push(this.mapResultSetToCommemoration(resultSet));
        } while (resultSet.goToNextRow());
      }

      resultSet.close();
      return commemorations;
    } catch (error) {
      const err = error as Error;
      throw new Error(`Failed to get all commemorations: ${err.message}`);
    }
  }

  /**
   * 根据联系人ID获取纪念日
   * @param contactId 联系人ID
   * @returns 纪念日数组
   */
  async getCommemorationsByContactId(contactId: number): Promise<CommemorationEntity[]> {
    const rdbStore = this.dbManager.getRdbStore();
    if (!rdbStore) {
      throw new Error('Database not initialized');
    }

    try {
      const predicates = new relationalStore.RdbPredicates('commemorations');
      predicates.equalTo('contact_id', contactId);
      predicates.orderByAsc('commemoration_date');

      const resultSet = await rdbStore.query(predicates);
      const commemorations: CommemorationEntity[] = [];

      if (resultSet.goToFirstRow()) {
        do {
          commemorations.push(this.mapResultSetToCommemoration(resultSet));
        } while (resultSet.goToNextRow());
      }

      resultSet.close();
      return commemorations;
    } catch (error) {
      const err = error as Error;
      throw new Error(`Failed to get commemorations by contact ID: ${err.message}`);
    }
  }

  /**
   * 根据类型获取纪念日
   * @param type 纪念日类型
   * @returns 纪念日数组
   */
  async getCommemorationsByType(type: string): Promise<CommemorationEntity[]> {
    const rdbStore = this.dbManager.getRdbStore();
    if (!rdbStore) {
      throw new Error('Database not initialized');
    }

    try {
      const predicates = new relationalStore.RdbPredicates('commemorations');
      predicates.equalTo('type', type);
      predicates.orderByAsc('commemoration_date');

      const resultSet = await rdbStore.query(predicates);
      const commemorations: CommemorationEntity[] = [];

      if (resultSet.goToFirstRow()) {
        do {
          commemorations.push(this.mapResultSetToCommemoration(resultSet));
        } while (resultSet.goToNextRow());
      }

      resultSet.close();
      return commemorations;
    } catch (error) {
      const err = error as Error;
      throw new Error(`Failed to get commemorations by type: ${err.message}`);
    }
  }

  /**
   * 获取指定日期范围内的纪念日
   * @param startDate 开始日期
   * @param endDate 结束日期
   * @returns 纪念日数组
   */
  async getCommemorationsByDateRange(startDate: string, endDate: string): Promise<CommemorationEntity[]> {
    const rdbStore = this.dbManager.getRdbStore();
    if (!rdbStore) {
      throw new Error('Database not initialized');
    }

    try {
      const predicates = new relationalStore.RdbPredicates('commemorations');
      predicates.between('commemoration_date', startDate, endDate);
      predicates.orderByAsc('commemoration_date');

      const resultSet = await rdbStore.query(predicates);
      const commemorations: CommemorationEntity[] = [];

      if (resultSet.goToFirstRow()) {
        do {
          commemorations.push(this.mapResultSetToCommemoration(resultSet));
        } while (resultSet.goToNextRow());
      }

      resultSet.close();
      return commemorations;
    } catch (error) {
      const err = error as Error;
      throw new Error(`Failed to get commemorations by date range: ${err.message}`);
    }
  }

  /**
   * 获取需要提醒的纪念日
   * @returns 纪念日数组（包含联系人信息）
   */
  async getCommemorationsForReminder(): Promise<CommemorationWithContact[]> {
    const rdbStore = this.dbManager.getRdbStore();
    if (!rdbStore) {
      throw new Error('Database not initialized');
    }

    try {
      const sql = `
        SELECT c.*, contacts.name as contact_name
        FROM commemorations c
        INNER JOIN contacts ON c.contact_id = contacts.id
        WHERE c.reminder_enabled = 1
        ORDER BY c.commemoration_date
      `;

      const resultSet = await rdbStore.querySql(sql);
      const commemorations: CommemorationWithContact[] = [];

      if (resultSet.goToFirstRow()) {
        do {
          const commemoration = this.mapResultSetToCommemoration(resultSet);
          const contactName = resultSet.getString(resultSet.getColumnIndex('contact_name'));
          const commemorationWithContact = new CommemorationWithContact(commemoration, contactName);
          commemorations.push(commemorationWithContact);
        } while (resultSet.goToNextRow());
      }

      resultSet.close();
      return commemorations;
    } catch (error) {
      const err = error as Error;
      throw new Error(`Failed to get commemorations for reminder: ${err.message}`);
    }
  }

  /**
   * 获取本月的纪念日
   * @param month 月份（1-12）
   * @param year 年份
   * @returns 纪念日数组
   */
  async getCommemorationsInMonth(month: number, year?: number): Promise<CommemorationEntity[]> {
    const rdbStore = this.dbManager.getRdbStore();
    if (!rdbStore) {
      throw new Error('Database not initialized');
    }

    try {
      const monthStr = month.toString().padStart(2, '0');
      let sql = `
        SELECT * FROM commemorations
        WHERE substr(commemoration_date, 6, 2) = ?
        ORDER BY substr(commemoration_date, 9, 2)
      `;

      const bindArgs = [monthStr];

      if (year) {
        sql = `
          SELECT * FROM commemorations
          WHERE substr(commemoration_date, 1, 4) = ? AND substr(commemoration_date, 6, 2) = ?
          ORDER BY substr(commemoration_date, 9, 2)
        `;
        bindArgs.unshift(year.toString());
      }

      const resultSet = await rdbStore.querySql(sql, bindArgs);
      const commemorations: CommemorationEntity[] = [];

      if (resultSet.goToFirstRow()) {
        do {
          commemorations.push(this.mapResultSetToCommemoration(resultSet));
        } while (resultSet.goToNextRow());
      }

      resultSet.close();
      return commemorations;
    } catch (error) {
      const err = error as Error;
      throw new Error(`Failed to get commemorations in month: ${err.message}`);
    }
  }

  /**
   * 更新纪念日
   * @param id 纪念日ID
   * @param commemoration 更新的纪念日数据
   * @returns 影响的行数
   */
  async updateCommemoration(id: number, commemoration: Partial<CommemorationEntity>): Promise<number> {
    const rdbStore = this.dbManager.getRdbStore();
    if (!rdbStore) {
      throw new Error('Database not initialized');
    }

    try {
      const valueBucket: relationalStore.ValuesBucket = {};

      if (commemoration.contact_id !== undefined) valueBucket.contact_id = commemoration.contact_id;
      if (commemoration.title) valueBucket.title = commemoration.title;
      if (commemoration.commemoration_date) valueBucket.commemoration_date = commemoration.commemoration_date;
      if (commemoration.type) valueBucket.type = commemoration.type;
      if (commemoration.reminder_days_advance !== undefined) valueBucket.reminder_days_advance = commemoration.reminder_days_advance;
      if (commemoration.notes) valueBucket.notes = commemoration.notes;

      // 处理布尔值转换
      if (commemoration.is_lunar !== undefined) {
        valueBucket.is_lunar = commemoration.is_lunar ? 1 : 0;
      }
      if (commemoration.reminder_enabled !== undefined) {
        valueBucket.reminder_enabled = commemoration.reminder_enabled ? 1 : 0;
      }

      valueBucket.updated_at = new Date().toISOString();

      const predicates = new relationalStore.RdbPredicates('commemorations');
      predicates.equalTo('id', id);

      const rowsChanged = await rdbStore.update(valueBucket, predicates);
      console.info(`[CommemorationDAO] Commemoration updated, rows changed: ${rowsChanged}`);
      return rowsChanged;
    } catch (error) {
      const err = error as Error;
      throw new Error(`Failed to update commemoration: ${err.message}`);
    }
  }

  /**
   * 删除纪念日
   * @param id 纪念日ID
   * @returns 影响的行数
   */
  async deleteCommemoration(id: number): Promise<number> {
    const rdbStore = this.dbManager.getRdbStore();
    if (!rdbStore) {
      throw new Error('Database not initialized');
    }

    try {
      const predicates = new relationalStore.RdbPredicates('commemorations');
      predicates.equalTo('id', id);

      const rowsDeleted = await rdbStore.delete(predicates);
      console.info(`[CommemorationDAO] Commemoration deleted, rows affected: ${rowsDeleted}`);
      return rowsDeleted;
    } catch (error) {
      const err = error as Error;
      throw new Error(`Failed to delete commemoration: ${err.message}`);
    }
  }

  /**
   * 根据联系人ID删除所有纪念日
   * @param contactId 联系人ID
   * @returns 影响的行数
   */
  async deleteCommemorationsByContactId(contactId: number): Promise<number> {
    const rdbStore = this.dbManager.getRdbStore();
    if (!rdbStore) {
      throw new Error('Database not initialized');
    }

    try {
      const predicates = new relationalStore.RdbPredicates('commemorations');
      predicates.equalTo('contact_id', contactId);

      const rowsDeleted = await rdbStore.delete(predicates);
      console.info(`[CommemorationDAO] Commemorations deleted by contact ID, rows affected: ${rowsDeleted}`);
      return rowsDeleted;
    } catch (error) {
      const err = error as Error;
      throw new Error(`Failed to delete commemorations by contact ID: ${err.message}`);
    }
  }

  /**
   * 获取纪念日总数
   * @returns 纪念日总数
   */
  async getCommemorationCount(): Promise<number> {
    const rdbStore = this.dbManager.getRdbStore();
    if (!rdbStore) {
      throw new Error('Database not initialized');
    }

    try {
      const resultSet = await rdbStore.querySql('SELECT COUNT(*) as count FROM commemorations');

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
      throw new Error(`Failed to get commemoration count: ${err.message}`);
    }
  }

  /**
   * 将ResultSet映射为CommemorationEntity
   * @param resultSet 查询结果集
   * @returns CommemorationEntity对象
   */
  private mapResultSetToCommemoration(resultSet: relationalStore.ResultSet): CommemorationEntity {
    return {
      id: resultSet.getLong(resultSet.getColumnIndex('id')),
      contact_id: resultSet.getLong(resultSet.getColumnIndex('contact_id')),
      title: resultSet.getString(resultSet.getColumnIndex('title')),
      commemoration_date: resultSet.getString(resultSet.getColumnIndex('commemoration_date')),
      type: resultSet.getString(resultSet.getColumnIndex('type')),
      is_lunar: resultSet.getLong(resultSet.getColumnIndex('is_lunar')) === 1,
      reminder_enabled: resultSet.getLong(resultSet.getColumnIndex('reminder_enabled')) === 1,
      reminder_days_advance: resultSet.getLong(resultSet.getColumnIndex('reminder_days_advance')),
      notes: resultSet.getString(resultSet.getColumnIndex('notes')),
      created_at: resultSet.getString(resultSet.getColumnIndex('created_at')),
      updated_at: resultSet.getString(resultSet.getColumnIndex('updated_at'))
    };
  }
}