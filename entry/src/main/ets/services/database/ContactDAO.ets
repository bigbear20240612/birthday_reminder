import relationalStore from '@ohos.data.relationalStore';
import { DatabaseManager } from './DatabaseManager';
import { ContactEntity } from '../../common/database/DatabaseSchema';

/**
 * 联系人数据访问对象
 * 负责联系人表的所有CRUD操作
 */
export class ContactDAO {
  private dbManager: DatabaseManager;

  constructor() {
    this.dbManager = DatabaseManager.getInstance();
  }

  /**
   * 插入新联系人
   * @param contact 联系人实体
   * @returns 插入的记录ID
   */
  async insertContact(contact: ContactEntity): Promise<number> {
    const rdbStore = this.dbManager.getRdbStore();
    if (!rdbStore) {
      throw new Error('Database not initialized');
    }

    try {
      const currentTime = new Date().toISOString();
      const valueBucket: relationalStore.ValuesBucket = {
        name: contact.name,
        relation: contact.relation,
        birthday: contact.birthday,  // 修复字段名：从birthday_date改为birthday
        is_lunar_birthday: contact.is_lunar_birthday || false,
        lunar_birthday_month: contact.lunar_birthday_month || null,
        lunar_birthday_day: contact.lunar_birthday_day || null,
        gender: contact.gender || '',
        phone: contact.phone || '',
        email: contact.email || '',
        address: contact.address || '',
        notes: contact.notes || '',
        created_at: currentTime,
        updated_at: currentTime
      };

      // 调试农历数据插入
      if (contact.is_lunar_birthday) {
        console.info(`[ContactDAO] 插入农历联系人: ${contact.name}, 农历${contact.lunar_birthday_month}月${contact.lunar_birthday_day}日`);
      }

      const rowId = await rdbStore.insert('contacts', valueBucket);
      console.info(`[ContactDAO] Contact inserted with ID: ${rowId}`);
      return rowId;
    } catch (error) {
      const err = error as Error;
      throw new Error(`Failed to insert contact: ${err.message}`);
    }
  }

  /**
   * 根据ID查询联系人
   * @param id 联系人ID
   * @returns 联系人实体或null
   */
  async getContactById(id: number): Promise<ContactEntity | null> {
    const rdbStore = this.dbManager.getRdbStore();
    if (!rdbStore) {
      throw new Error('Database not initialized');
    }

    try {
      const predicates = new relationalStore.RdbPredicates('contacts');
      predicates.equalTo('id', id);

      const resultSet = await rdbStore.query(predicates);

      if (resultSet.goToFirstRow()) {
        const contact = this.mapResultSetToContact(resultSet);
        resultSet.close();
        return contact;
      }

      resultSet.close();
      return null;
    } catch (error) {
      const err = error as Error;
      throw new Error(`Failed to get contact by ID: ${err.message}`);
    }
  }

  /**
   * 获取所有联系人
   * @returns 联系人数组
   */
  async getAllContacts(): Promise<ContactEntity[]> {
    const rdbStore = this.dbManager.getRdbStore();
    if (!rdbStore) {
      throw new Error('Database not initialized');
    }

    try {
      const predicates = new relationalStore.RdbPredicates('contacts');
      predicates.orderByAsc('name'); // 按姓名排序

      const resultSet = await rdbStore.query(predicates);
      const contacts: ContactEntity[] = [];

      if (resultSet.goToFirstRow()) {
        do {
          contacts.push(this.mapResultSetToContact(resultSet));
        } while (resultSet.goToNextRow());
      }

      resultSet.close();
      return contacts;
    } catch (error) {
      const err = error as Error;
      throw new Error(`Failed to get all contacts: ${err.message}`);
    }
  }

  /**
   * 根据关系筛选联系人
   * @param relation 关系类型
   * @returns 联系人数组
   */
  async getContactsByRelation(relation: string): Promise<ContactEntity[]> {
    const rdbStore = this.dbManager.getRdbStore();
    if (!rdbStore) {
      throw new Error('Database not initialized');
    }

    try {
      const predicates = new relationalStore.RdbPredicates('contacts');
      predicates.equalTo('relation', relation);
      predicates.orderByAsc('name');

      const resultSet = await rdbStore.query(predicates);
      const contacts: ContactEntity[] = [];

      if (resultSet.goToFirstRow()) {
        do {
          contacts.push(this.mapResultSetToContact(resultSet));
        } while (resultSet.goToNextRow());
      }

      resultSet.close();
      return contacts;
    } catch (error) {
      const err = error as Error;
      throw new Error(`Failed to get contacts by relation: ${err.message}`);
    }
  }

  /**
   * 根据生日月份获取联系人
   * @param month 月份（1-12）
   * @returns 联系人数组
   */
  async getContactsByBirthMonth(month: number): Promise<ContactEntity[]> {
    const rdbStore = this.dbManager.getRdbStore();
    if (!rdbStore) {
      throw new Error('Database not initialized');
    }

    try {
      // 由于birthday字段不存在，使用农历字段查询
      const predicates = new relationalStore.RdbPredicates('contacts');
      predicates.equalTo('lunar_birthday_month', month);
      predicates.orderByAsc('lunar_birthday_day');

      const resultSet = await rdbStore.query(predicates);
      const contacts: ContactEntity[] = [];

      if (resultSet.goToFirstRow()) {
        do {
          contacts.push(this.mapResultSetToContact(resultSet));
        } while (resultSet.goToNextRow());
      }

      resultSet.close();
      return contacts;
    } catch (error) {
      const err = error as Error;
      throw new Error(`Failed to get contacts by birth month: ${err.message}`);
    }
  }

  /**
   * 搜索联系人（按姓名、备注）
   * @param keyword 搜索关键字
   * @returns 联系人数组
   */
  async searchContacts(keyword: string): Promise<ContactEntity[]> {
    const rdbStore = this.dbManager.getRdbStore();
    if (!rdbStore) {
      throw new Error('Database not initialized');
    }

    try {
      const predicates = new relationalStore.RdbPredicates('contacts');
      predicates.like('name', `%${keyword}%`);
      predicates.or();
      predicates.like('notes', `%${keyword}%`);
      predicates.orderByAsc('name');

      const resultSet = await rdbStore.query(predicates);
      const contacts: ContactEntity[] = [];

      if (resultSet.goToFirstRow()) {
        do {
          contacts.push(this.mapResultSetToContact(resultSet));
        } while (resultSet.goToNextRow());
      }

      resultSet.close();
      return contacts;
    } catch (error) {
      const err = error as Error;
      throw new Error(`Failed to search contacts: ${err.message}`);
    }
  }

  /**
   * 更新联系人
   * @param id 联系人ID
   * @param contact 更新的联系人数据
   * @returns 影响的行数
   */
  async updateContact(id: number, contact: Partial<ContactEntity>): Promise<number> {
    const rdbStore = this.dbManager.getRdbStore();
    if (!rdbStore) {
      throw new Error('Database not initialized');
    }

    try {
      const valueBucket: relationalStore.ValuesBucket = {};

      if (contact.name) valueBucket.name = contact.name;
      if (contact.relation) valueBucket.relation = contact.relation;
      if (contact.birthday) valueBucket.birthday = contact.birthday;
      if (contact.is_lunar_birthday !== undefined) valueBucket.is_lunar_birthday = contact.is_lunar_birthday;
      if (contact.lunar_birthday_month !== undefined) valueBucket.lunar_birthday_month = contact.lunar_birthday_month;
      if (contact.lunar_birthday_day !== undefined) valueBucket.lunar_birthday_day = contact.lunar_birthday_day;
      if (contact.gender) valueBucket.gender = contact.gender;
      if (contact.phone) valueBucket.phone = contact.phone;
      if (contact.email) valueBucket.email = contact.email;
      if (contact.address) valueBucket.address = contact.address;
      if (contact.notes) valueBucket.notes = contact.notes;

      valueBucket.updated_at = new Date().toISOString();

      const predicates = new relationalStore.RdbPredicates('contacts');
      predicates.equalTo('id', id);

      const rowsChanged = await rdbStore.update(valueBucket, predicates);
      console.info(`[ContactDAO] Contact updated, rows changed: ${rowsChanged}`);
      return rowsChanged;
    } catch (error) {
      const err = error as Error;
      throw new Error(`Failed to update contact: ${err.message}`);
    }
  }

  /**
   * 删除联系人
   * @param id 联系人ID
   * @returns 影响的行数
   */
  async deleteContact(id: number): Promise<number> {
    const rdbStore = this.dbManager.getRdbStore();
    if (!rdbStore) {
      throw new Error('Database not initialized');
    }

    try {
      const predicates = new relationalStore.RdbPredicates('contacts');
      predicates.equalTo('id', id);

      const rowsDeleted = await rdbStore.delete(predicates);
      console.info(`[ContactDAO] Contact deleted, rows affected: ${rowsDeleted}`);
      return rowsDeleted;
    } catch (error) {
      const err = error as Error;
      throw new Error(`Failed to delete contact: ${err.message}`);
    }
  }

  /**
   * 获取联系人总数
   * @returns 联系人总数
   */
  async getContactCount(): Promise<number> {
    const rdbStore = this.dbManager.getRdbStore();
    if (!rdbStore) {
      throw new Error('Database not initialized');
    }

    try {
      const resultSet = await rdbStore.querySql('SELECT COUNT(*) as count FROM contacts');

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
      throw new Error(`Failed to get contact count: ${err.message}`);
    }
  }

  /**
   * 批量插入联系人
   * @param contacts 联系人数组
   * @returns 成功插入的数量
   */
  async batchInsertContacts(contacts: ContactEntity[]): Promise<number> {
    const rdbStore = this.dbManager.getRdbStore();
    if (!rdbStore) {
      throw new Error('Database not initialized');
    }

    let successCount = 0;
    const currentTime = new Date().toISOString();

    try {
      await rdbStore.beginTransaction();

      for (const contact of contacts) {
        try {
          const valueBucket: relationalStore.ValuesBucket = {
            name: contact.name,
            relation: contact.relation,
            birthday: contact.birthday,
            is_lunar_birthday: contact.is_lunar_birthday || false,
            lunar_birthday_month: contact.lunar_birthday_month || null,
            lunar_birthday_day: contact.lunar_birthday_day || null,
            gender: contact.gender || '',
            phone: contact.phone || '',
            email: contact.email || '',
            address: contact.address || '',
            notes: contact.notes || '',
            created_at: currentTime,
            updated_at: currentTime
          };

          await rdbStore.insert('contacts', valueBucket);
          successCount++;
        } catch (insertError) {
          const insertErr = insertError as Error;
          console.warn(`[ContactDAO] Failed to insert contact ${contact.name}: ${insertErr.message}`);
        }
      }

      await rdbStore.commit();
      console.info(`[ContactDAO] Batch insert completed, ${successCount} contacts inserted`);
      return successCount;
    } catch (error) {
      await rdbStore.rollBack();
      const err = error as Error;
      throw new Error(`Failed to batch insert contacts: ${err.message}`);
    }
  }

  /**
   * 将ResultSet映射为ContactEntity
   * @param resultSet 查询结果集
   * @returns ContactEntity对象
   */
  private mapResultSetToContact(resultSet: relationalStore.ResultSet): ContactEntity {
    // 安全获取农历字段，如果字段不存在则使用默认值
    let isLunarBirthday = false;
    let lunarBirthdayMonth: number | undefined = undefined;
    let lunarBirthdayDay: number | undefined = undefined;

    try {
      const lunarIndex = resultSet.getColumnIndex('is_lunar_birthday');
      if (lunarIndex >= 0) {
        isLunarBirthday = resultSet.getLong(lunarIndex) === 1;
      }
    } catch (e) {
      // 字段不存在，使用默认值
    }

    try {
      const monthIndex = resultSet.getColumnIndex('lunar_birthday_month');
      if (monthIndex >= 0) {
        const monthValue = resultSet.getLong(monthIndex);
        lunarBirthdayMonth = monthValue > 0 ? monthValue : undefined;
      }
    } catch (e) {
      // 字段不存在，使用默认值
    }

    try {
      const dayIndex = resultSet.getColumnIndex('lunar_birthday_day');
      if (dayIndex >= 0) {
        const dayValue = resultSet.getLong(dayIndex);
        lunarBirthdayDay = dayValue > 0 ? dayValue : undefined;
      }
    } catch (e) {
      // 字段不存在，使用默认值
    }

    return {
      id: resultSet.getLong(resultSet.getColumnIndex('id')),
      name: resultSet.getString(resultSet.getColumnIndex('name')),
      relation: resultSet.getString(resultSet.getColumnIndex('relation')),
      birthday: resultSet.getString(resultSet.getColumnIndex('birthday')),
      is_lunar_birthday: isLunarBirthday,
      lunar_birthday_month: lunarBirthdayMonth,
      lunar_birthday_day: lunarBirthdayDay,
      gender: resultSet.getString(resultSet.getColumnIndex('gender')),
      preferences: '', // 实际数据库中没有这个字段，使用空字符串
      phone: resultSet.getString(resultSet.getColumnIndex('phone')),
      email: resultSet.getString(resultSet.getColumnIndex('email')),
      address: resultSet.getString(resultSet.getColumnIndex('address')),
      notes: resultSet.getString(resultSet.getColumnIndex('notes')),
      created_at: resultSet.getString(resultSet.getColumnIndex('created_at')),
      updated_at: resultSet.getString(resultSet.getColumnIndex('updated_at'))
    };
  }
}