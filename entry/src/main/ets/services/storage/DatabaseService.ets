/**
 * 数据库服务
 * 基于HarmonyOS关系型数据库API实现数据持久化
 */

import { relationalStore } from '@kit.ArkData';
import { common } from '@kit.AbilityKit';
import { BusinessError } from '@kit.BasicServicesKit';
import { hilog } from '@kit.PerformanceAnalysisKit';
import { StorageConstants, LogConstants } from '../../common/constants/AppConstants';

export class DatabaseService {
  private static instance: DatabaseService;
  private store?: relationalStore.RdbStore;
  private initialized: boolean = false;

  private constructor() {}

  /**
   * 获取单例实例
   */
  static getInstance(): DatabaseService {
    if (!DatabaseService.instance) {
      DatabaseService.instance = new DatabaseService();
    }
    return DatabaseService.instance;
  }

  /**
   * 初始化数据库
   * @param context 应用上下文
   */
  async initialize(context: common.UIAbilityContext): Promise<void> {
    try {
      if (this.initialized) {
        return;
      }

      const config: relationalStore.StoreConfig = {
        name: StorageConstants.DATABASE_NAME,
        securityLevel: relationalStore.SecurityLevel.S1,
        encrypt: false
      };

      this.store = await relationalStore.getRdbStore(context, config);
      await this.createTables();
      
      this.initialized = true;
      hilog.info(LogConstants.DOMAIN_DATABASE, LogConstants.TAG_DATABASE, 'DatabaseService initialized successfully');
    } catch (error) {
      const businessError = error as BusinessError;
      hilog.error(LogConstants.DOMAIN_DATABASE, LogConstants.TAG_DATABASE, `DatabaseService initialization failed: ${businessError.message}`);
      throw new Error(businessError.message);
    }
  }

  /**
   * 创建数据表
   */
  private async createTables(): Promise<void> {
    try {
      // 创建联系人表
      const createContactsTableSql = `
        CREATE TABLE IF NOT EXISTS ${StorageConstants.TABLE_CONTACTS} (
          id TEXT PRIMARY KEY,
          name TEXT NOT NULL,
          avatar TEXT,
          phone TEXT,
          email TEXT,
          relation TEXT NOT NULL,
          gender TEXT,
          tags TEXT,
          notes TEXT,
          birthday_date TEXT NOT NULL,
          birthday_is_lunar INTEGER NOT NULL DEFAULT 0,
          birthday_lunar_date TEXT,
          birthday_year INTEGER,
          birthday_month INTEGER,
          birthday_day INTEGER,
          birthday_age INTEGER,
          birthday_next_birthday TEXT,
          birthday_days_until_birthday INTEGER,
          intimacy_level INTEGER DEFAULT 3,
          is_favorite INTEGER DEFAULT 0,
          last_contact_date TEXT,
          interests TEXT,
          dislikes TEXT,
          favorite_foods TEXT,
          taboos TEXT,
          occupation TEXT,
          company TEXT,
          department TEXT,
          position TEXT,
          address TEXT,
          social_media TEXT,
          custom_attributes TEXT,
          created_at TEXT NOT NULL,
          updated_at TEXT NOT NULL
        )
      `;

      // 创建祝福语表
      const createGreetingsTableSql = `
        CREATE TABLE IF NOT EXISTS ${StorageConstants.TABLE_GREETINGS} (
          id TEXT PRIMARY KEY,
          content TEXT NOT NULL,
          style TEXT NOT NULL,
          occasion TEXT NOT NULL,
          language TEXT DEFAULT 'zh_CN',
          tags TEXT,
          is_custom INTEGER DEFAULT 0,
          usage_count INTEGER DEFAULT 0,
          rating REAL DEFAULT 0,
          created_at TEXT NOT NULL,
          updated_at TEXT
        )
      `;

      // 创建祝福语历史表
      const createGreetingHistoryTableSql = `
        CREATE TABLE IF NOT EXISTS ${StorageConstants.TABLE_GREETING_HISTORY} (
          id TEXT PRIMARY KEY,
          contact_id TEXT NOT NULL,
          greeting_id TEXT,
          content TEXT NOT NULL,
          occasion TEXT NOT NULL,
          style TEXT NOT NULL,
          method TEXT NOT NULL,
          status TEXT DEFAULT 'draft',
          sent_at TEXT,
          metadata TEXT,
          created_at TEXT NOT NULL,
          FOREIGN KEY (contact_id) REFERENCES ${StorageConstants.TABLE_CONTACTS} (id) ON DELETE CASCADE
        )
      `;

      // 创建操作日志表
      const createOperationLogsTableSql = `
        CREATE TABLE IF NOT EXISTS ${StorageConstants.TABLE_OPERATION_LOGS} (
          id TEXT PRIMARY KEY,
          type TEXT NOT NULL,
          contact_id TEXT,
          contact_ids TEXT,
          old_data TEXT,
          new_data TEXT,
          timestamp TEXT NOT NULL,
          operator TEXT,
          description TEXT
        )
      `;

      await this.store!.executeSql(createContactsTableSql);
      await this.store!.executeSql(createGreetingsTableSql);
      await this.store!.executeSql(createGreetingHistoryTableSql);
      await this.store!.executeSql(createOperationLogsTableSql);

      // 创建索引
      await this.createIndexes();

      hilog.info(LogConstants.DOMAIN_DATABASE, LogConstants.TAG_DATABASE, 'Database tables created successfully');
    } catch (error) {
      const businessError = error as BusinessError;
      hilog.error(LogConstants.DOMAIN_DATABASE, LogConstants.TAG_DATABASE, `Failed to create tables: ${businessError.message}`);
      throw new Error(businessError.message);
    }
  }

  /**
   * 创建索引
   */
  private async createIndexes(): Promise<void> {
    try {
      const indexes = [
        `CREATE INDEX IF NOT EXISTS idx_contacts_name ON ${StorageConstants.TABLE_CONTACTS} (name)`,
        `CREATE INDEX IF NOT EXISTS idx_contacts_relation ON ${StorageConstants.TABLE_CONTACTS} (relation)`,
        `CREATE INDEX IF NOT EXISTS idx_contacts_birthday ON ${StorageConstants.TABLE_CONTACTS} (birthday_date)`,
        `CREATE INDEX IF NOT EXISTS idx_contacts_created_at ON ${StorageConstants.TABLE_CONTACTS} (created_at)`,
        `CREATE INDEX IF NOT EXISTS idx_greetings_style ON ${StorageConstants.TABLE_GREETINGS} (style)`,
        `CREATE INDEX IF NOT EXISTS idx_greetings_occasion ON ${StorageConstants.TABLE_GREETINGS} (occasion)`,
        `CREATE INDEX IF NOT EXISTS idx_greeting_history_contact_id ON ${StorageConstants.TABLE_GREETING_HISTORY} (contact_id)`,
        `CREATE INDEX IF NOT EXISTS idx_greeting_history_created_at ON ${StorageConstants.TABLE_GREETING_HISTORY} (created_at)`,
        `CREATE INDEX IF NOT EXISTS idx_operation_logs_timestamp ON ${StorageConstants.TABLE_OPERATION_LOGS} (timestamp)`
      ];

      for (const indexSql of indexes) {
        await this.store!.executeSql(indexSql);
      }

      hilog.info(LogConstants.DOMAIN_DATABASE, LogConstants.TAG_DATABASE, 'Database indexes created successfully');
    } catch (error) {
      hilog.error(LogConstants.DOMAIN_DATABASE, LogConstants.TAG_DATABASE, `Failed to create indexes: ${error}`);
    }
  }

  /**
   * 检查是否已初始化
   */
  private checkInitialized(): void {
    if (!this.initialized || !this.store) {
      throw new Error('DatabaseService not initialized. Call initialize() first.');
    }
  }

  /**
   * 插入数据
   * @param tableName 表名
   * @param data 数据对象
   * @returns 插入的行ID
   */
  async insert(tableName: string, data: Record<string, relationalStore.ValueType>): Promise<number> {
    try {
      this.checkInitialized();
      
      const valueBucket: relationalStore.ValuesBucket = {};
      const dataEntries: [string, relationalStore.ValueType][] = Object.entries(data);
      for (let i = 0; i < dataEntries.length; i++) {
        const key = dataEntries[i][0];
        const value: relationalStore.ValueType = dataEntries[i][1];
        if (value !== undefined && value !== null) {
          if (typeof value === 'object' && !Array.isArray(value) && !(value instanceof Date)) {
            valueBucket[key] = JSON.stringify(value);
          } else if (Array.isArray(value)) {
            valueBucket[key] = JSON.stringify(value);
          } else {
            valueBucket[key] = value;
          }
        }
      }
      
      const rowId = await this.store!.insert(tableName, valueBucket);
      hilog.debug(LogConstants.DOMAIN_DATABASE, LogConstants.TAG_DATABASE, `Inserted row with ID: ${rowId} into ${tableName}`);
      return rowId;
    } catch (error) {
      const businessError = error as BusinessError;
      hilog.error(LogConstants.DOMAIN_DATABASE, LogConstants.TAG_DATABASE, `Failed to insert data: ${businessError.message}`);
      throw new Error(businessError.message);
    }
  }

  /**
   * 更新数据
   * @param tableName 表名
   * @param data 更新的数据对象
   * @param whereClause 条件子句
   * @param whereArgs 条件参数
   * @returns 受影响的行数
   */
  async update(tableName: string, data: Record<string, relationalStore.ValueType>, whereClause?: string, whereArgs?: Array<string>): Promise<number> {
    try {
      this.checkInitialized();
      
      const valueBucket: relationalStore.ValuesBucket = {};
      const dataEntries: [string, relationalStore.ValueType][] = Object.entries(data);
      for (let i = 0; i < dataEntries.length; i++) {
        const key = dataEntries[i][0];
        const value: relationalStore.ValueType = dataEntries[i][1];
        if (value !== undefined && value !== null) {
          if (typeof value === 'object' && !Array.isArray(value) && !(value instanceof Date)) {
            valueBucket[key] = JSON.stringify(value);
          } else if (Array.isArray(value)) {
            valueBucket[key] = JSON.stringify(value);
          } else {
            valueBucket[key] = value;
          }
        }
      }
      
      const predicates = new relationalStore.RdbPredicates(tableName);
      if (whereClause && whereArgs) {
        // Parse simple where clauses - this is a simplified implementation
        if (whereClause.includes('=') && whereArgs.length > 0) {
          const parts = whereClause.split('=');
          if (parts.length === 2) {
            const column = parts[0].trim();
            predicates.equalTo(column, whereArgs[0]);
          }
        }
      }
      
      const rowsAffected = await this.store!.update(valueBucket, predicates);
      hilog.debug(LogConstants.DOMAIN_DATABASE, LogConstants.TAG_DATABASE, `Updated ${rowsAffected} rows in ${tableName}`);
      return rowsAffected;
    } catch (error) {
      const businessError = error as BusinessError;
      hilog.error(LogConstants.DOMAIN_DATABASE, LogConstants.TAG_DATABASE, `Failed to update data: ${businessError.message}`);
      throw new Error(businessError.message);
    }
  }

  /**
   * 删除数据
   * @param tableName 表名
   * @param whereClause 条件子句
   * @param whereArgs 条件参数
   * @returns 受影响的行数
   */
  async delete(tableName: string, whereClause?: string, whereArgs?: Array<string>): Promise<number> {
    try {
      this.checkInitialized();
      
      const predicates = new relationalStore.RdbPredicates(tableName);
      if (whereClause && whereArgs) {
        // Parse simple where clauses - this is a simplified implementation
        if (whereClause.includes('=') && whereArgs.length > 0) {
          const parts = whereClause.split('=');
          if (parts.length === 2) {
            const column = parts[0].trim();
            predicates.equalTo(column, whereArgs[0]);
          }
        }
      }
      
      const rowsAffected = await this.store!.delete(predicates);
      hilog.debug(LogConstants.DOMAIN_DATABASE, LogConstants.TAG_DATABASE, `Deleted ${rowsAffected} rows from ${tableName}`);
      return rowsAffected;
    } catch (error) {
      const businessError = error as BusinessError;
      hilog.error(LogConstants.DOMAIN_DATABASE, LogConstants.TAG_DATABASE, `Failed to delete data: ${businessError.message}`);
      throw new Error(businessError.message);
    }
  }

  /**
   * 查询数据
   * @param tableName 表名
   * @param columns 查询列
   * @param whereClause 条件子句
   * @param whereArgs 条件参数
   * @param orderBy 排序
   * @param limit 限制条数
   * @param offset 偏移量
   * @returns 查询结果
   */
  async query(
    tableName: string,
    columns?: Array<string>,
    whereClause?: string,
    whereArgs?: Array<string>,
    orderBy?: string,
    limit?: number,
    offset?: number
  ): Promise<Record<string, relationalStore.ValueType>[]> {
    try {
      this.checkInitialized();
      
      const predicates = new relationalStore.RdbPredicates(tableName);
      
      if (whereClause && whereArgs) {
        // Parse simple where clauses - this is a simplified implementation
        if (whereClause.includes('=') && whereArgs.length > 0) {
          const parts = whereClause.split('=');
          if (parts.length === 2) {
            const column = parts[0].trim();
            predicates.equalTo(column, whereArgs[0]);
          }
        }
      }
      
      if (orderBy) {
        const orderParts = orderBy.split(' ');
        const column = orderParts[0];
        const direction = orderParts[1];
        if (direction && direction.toUpperCase() === 'DESC') {
          predicates.orderByDesc(column);
        } else {
          predicates.orderByAsc(column);
        }
      }
      
      if (limit !== undefined) {
        predicates.limitAs(limit);
      }
      
      if (offset !== undefined) {
        predicates.offsetAs(offset);
      }
      
      const resultSet = await this.store!.query(predicates, columns);
      const results: Record<string, relationalStore.ValueType>[] = [];
      
      while (!resultSet.isAtLastRow) {
        resultSet.goToNextRow();
        const row: Record<string, relationalStore.ValueType> = {};
        
        for (let i = 0; i < resultSet.columnCount; i++) {
          const columnName = resultSet.getColumnName(i);
          
          // Try different value types, starting with the most common ones
          try {
            const stringValue = resultSet.getString(i);
            if (stringValue !== null) {
              // Check if it's a JSON string
              if (stringValue && (stringValue.startsWith('{') || stringValue.startsWith('['))) {
                try {
                  row[columnName] = JSON.parse(stringValue);
                } catch {
                  row[columnName] = stringValue;
                }
              } else {
                row[columnName] = stringValue;
              }
              continue;
            }
          } catch {}
          
          try {
            const longValue = resultSet.getLong(i);
            if (longValue !== null) {
              row[columnName] = longValue;
              continue;
            }
          } catch {}
          
          try {
            const doubleValue = resultSet.getDouble(i);
            if (doubleValue !== null) {
              row[columnName] = doubleValue;
              continue;
            }
          } catch {}
          
          // Default to null if all attempts fail
          row[columnName] = null;
        }
        
        results.push(row);
      }
      
      resultSet.close();
      hilog.debug(LogConstants.DOMAIN_DATABASE, LogConstants.TAG_DATABASE, `Queried ${results.length} rows from ${tableName}`);
      return results;
    } catch (error) {
      const businessError = error as BusinessError;
      hilog.error(LogConstants.DOMAIN_DATABASE, LogConstants.TAG_DATABASE, `Failed to query data: ${businessError.message}`);
      throw new Error(businessError.message);
    }
  }

  /**
   * 查询单条数据
   * @param tableName 表名
   * @param whereClause 条件子句
   * @param whereArgs 条件参数
   * @param columns 查询列
   * @returns 查询结果
   */
  async queryFirst(
    tableName: string,
    whereClause?: string,
    whereArgs?: Array<string>,
    columns?: Array<string>
  ): Promise<Record<string, relationalStore.ValueType> | null> {
    const results = await this.query(tableName, columns, whereClause, whereArgs, undefined, 1);
    return results.length > 0 ? results[0] : null;
  }

  /**
   * 计算记录数
   * @param tableName 表名
   * @param whereClause 条件子句
   * @param whereArgs 条件参数
   * @returns 记录数
   */
  async count(tableName: string, whereClause?: string, whereArgs?: Array<string>): Promise<number> {
    try {
      const result = await this.query(tableName, ['COUNT(*) as count'], whereClause, whereArgs);
      return result.length > 0 ? result[0].count as number : 0;
    } catch (error) {
      hilog.error(LogConstants.DOMAIN_DATABASE, LogConstants.TAG_DATABASE, `Failed to count records: ${error}`);
      return 0;
    }
  }

  /**
   * 执行原始SQL
   * @param sql SQL语句
   * @param args 参数
   * @returns 执行结果
   */
  async executeSql(sql: string, args?: Array<relationalStore.ValueType>): Promise<void> {
    try {
      this.checkInitialized();
      await this.store!.executeSql(sql, args);
      hilog.debug(LogConstants.DOMAIN_DATABASE, LogConstants.TAG_DATABASE, `Executed SQL: ${sql}`);
    } catch (error) {
      const businessError = error as BusinessError;
      hilog.error(LogConstants.DOMAIN_DATABASE, LogConstants.TAG_DATABASE, `Failed to execute SQL: ${businessError.message}`);
      throw new Error(businessError.message);
    }
  }

  /**
   * 开始事务
   */
  async beginTransaction(): Promise<void> {
    try {
      this.checkInitialized();
      await this.store!.beginTransaction();
      hilog.debug(LogConstants.DOMAIN_DATABASE, LogConstants.TAG_DATABASE, 'Transaction started');
    } catch (error) {
      const businessError = error as BusinessError;
      hilog.error(LogConstants.DOMAIN_DATABASE, LogConstants.TAG_DATABASE, `Failed to begin transaction: ${businessError.message}`);
      throw new Error(businessError.message);
    }
  }

  /**
   * 提交事务
   */
  async commit(): Promise<void> {
    try {
      this.checkInitialized();
      await this.store!.commit();
      hilog.debug(LogConstants.DOMAIN_DATABASE, LogConstants.TAG_DATABASE, 'Transaction committed');
    } catch (error) {
      const businessError = error as BusinessError;
      hilog.error(LogConstants.DOMAIN_DATABASE, LogConstants.TAG_DATABASE, `Failed to commit transaction: ${businessError.message}`);
      throw new Error(businessError.message);
    }
  }

  /**
   * 回滚事务
   */
  async rollback(): Promise<void> {
    try {
      this.checkInitialized();
      await this.store!.rollBack();
      hilog.debug(LogConstants.DOMAIN_DATABASE, LogConstants.TAG_DATABASE, 'Transaction rolled back');
    } catch (error) {
      const businessError = error as BusinessError;
      hilog.error(LogConstants.DOMAIN_DATABASE, LogConstants.TAG_DATABASE, `Failed to rollback transaction: ${businessError.message}`);
      throw new Error(businessError.message);
    }
  }

  /**
   * 执行事务
   * @param operation 事务操作
   * @returns 操作结果
   */
  async executeTransaction<T>(operation: () => Promise<T>): Promise<T> {
    await this.beginTransaction();
    try {
      const result = await operation();
      await this.commit();
      return result;
    } catch (error) {
      await this.rollback();
      throw new Error(String(error));
    }
  }

  /**
   * 备份数据库
   * @returns 备份数据
   */
  async backup(): Promise<Record<string, Record<string, relationalStore.ValueType>[]>> {
    try {
      this.checkInitialized();
      
      const backup: Record<string, Record<string, relationalStore.ValueType>[]> = {};
      const tables: string[] = [
        StorageConstants.TABLE_CONTACTS,
        StorageConstants.TABLE_GREETINGS,
        StorageConstants.TABLE_GREETING_HISTORY,
        StorageConstants.TABLE_OPERATION_LOGS
      ];
      
      for (const table of tables) {
        backup[table] = await this.query(table);
      }
      
      hilog.info(LogConstants.DOMAIN_DATABASE, LogConstants.TAG_DATABASE, 'Database backup completed');
      return backup;
    } catch (error) {
      const businessError = error as BusinessError;
      hilog.error(LogConstants.DOMAIN_DATABASE, LogConstants.TAG_DATABASE, `Failed to backup database: ${businessError.message}`);
      throw new Error(businessError.message);
    }
  }

  /**
   * 从备份恢复数据库
   * @param backupData 备份数据
   */
  async restore(backupData: Record<string, Record<string, relationalStore.ValueType>[]>): Promise<void> {
    try {
      await this.executeTransaction(async () => {
        // 清空现有数据
        const tables = Object.keys(backupData);
        for (const table of tables) {
          await this.delete(table);
        }
        
        // 恢复数据
        const backupEntries: [string, Record<string, relationalStore.ValueType>[]][] = Object.entries(backupData);
        for (let i = 0; i < backupEntries.length; i++) {
          const table = backupEntries[i][0];
          const records: Record<string, relationalStore.ValueType>[] = backupEntries[i][1];
          for (const record of records) {
            await this.insert(table, record);
          }
        }
      });
      
      hilog.info(LogConstants.DOMAIN_DATABASE, LogConstants.TAG_DATABASE, 'Database restore completed');
    } catch (error) {
      const businessError = error as BusinessError;
      hilog.error(LogConstants.DOMAIN_DATABASE, LogConstants.TAG_DATABASE, `Failed to restore database: ${businessError.message}`);
      throw new Error(businessError.message);
    }
  }

  /**
   * 关闭数据库
   */
  async close(): Promise<void> {
    try {
      if (this.store) {
        // Note: HarmonyOS RDB store might not have explicit close method
        // This is a placeholder for cleanup operations
        this.store = undefined;
        this.initialized = false;
        hilog.info(LogConstants.DOMAIN_DATABASE, LogConstants.TAG_DATABASE, 'Database closed');
      }
    } catch (error) {
      hilog.error(LogConstants.DOMAIN_DATABASE, LogConstants.TAG_DATABASE, `Failed to close database: ${error}`);
    }
  }

  /**
   * 获取数据库版本
   * @returns 数据库版本
   */
  getVersion(): number {
    return StorageConstants.DATABASE_VERSION;
  }

  /**
   * 检查表是否存在
   * @param tableName 表名
   * @returns 是否存在
   */
  async tableExists(tableName: string): Promise<boolean> {
    try {
      const result = await this.query(
        'sqlite_master',
        ['name'],
        'type = ? AND name = ?',
        ['table', tableName]
      );
      return result.length > 0;
    } catch (error) {
      hilog.error(LogConstants.DOMAIN_DATABASE, LogConstants.TAG_DATABASE, `Failed to check table existence: ${error}`);
      return false;
    }
  }
}