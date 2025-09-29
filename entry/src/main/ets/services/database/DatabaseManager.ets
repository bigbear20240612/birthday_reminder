import relationalStore from '@ohos.data.relationalStore';
import { DatabaseSchema, ContactEntity, CommemorationEntity, GreetingHistoryEntity } from '../../common/database/DatabaseSchema';

/**
 * 数据库统计接口
 */
interface DatabaseStats {
  contactCount: number;
  commemorationCount: number;
  greetingCount: number;
}

/**
 * 数据库版本信息
 */
interface DatabaseVersionInfo {
  version: number;
  timestamp: string;
}

/**
 * 数据库管理服务
 * 负责数据库的初始化、表创建和基础CRUD操作
 */
export class DatabaseManager {
  private static instance: DatabaseManager;
  private rdbStore: relationalStore.RdbStore | null = null;

  private constructor() {}

  /**
   * 获取DatabaseManager单例实例
   */
  static getInstance(): DatabaseManager {
    if (!DatabaseManager.instance) {
      DatabaseManager.instance = new DatabaseManager();
    }
    return DatabaseManager.instance;
  }

  /**
   * 初始化数据库
   * @param context 应用上下文
   */
  async initDatabase(context: Context): Promise<void> {
    try {
      const config: relationalStore.StoreConfig = {
        name: DatabaseSchema.DATABASE_NAME,
        securityLevel: relationalStore.SecurityLevel.S1
      };

      this.rdbStore = await relationalStore.getRdbStore(context, config);
      console.info('[DatabaseManager] Database initialized successfully');

      // 检查并执行数据库升级
      await this.checkAndUpgradeDatabase();

      // 创建所有表
      await this.createTables();

      // 创建所有索引
      await this.createIndexes();

      console.info('[DatabaseManager] All tables and indexes created successfully');
    } catch (error) {
      const err = error as Error;
      throw new Error(`Failed to initialize database: ${err.message}`);
    }
  }

  /**
   * 创建所有数据库表
   */
  private async createTables(): Promise<void> {
    if (!this.rdbStore) {
      throw new Error('Database not initialized');
    }

    try {
      // 执行所有表创建语句
      for (const sql of DatabaseSchema.ALL_CREATE_STATEMENTS) {
        await this.rdbStore.executeSql(sql);
        console.info('[DatabaseManager] Table created successfully');
      }
    } catch (error) {
      const err = error as Error;
      throw new Error(`Failed to create tables: ${err.message}`);
    }
  }

  /**
   * 创建所有索引
   */
  private async createIndexes(): Promise<void> {
    if (!this.rdbStore) {
      throw new Error('Database not initialized');
    }

    try {
      // 执行所有索引创建语句
      for (const sql of DatabaseSchema.ALL_INDEX_STATEMENTS) {
        await this.rdbStore.executeSql(sql);
      }
      console.info('[DatabaseManager] All indexes created successfully');
    } catch (error) {
      const err = error as Error;
      throw new Error(`Failed to create indexes: ${err.message}`);
    }
  }

  /**
   * 检查并执行数据库升级
   */
  private async checkAndUpgradeDatabase(): Promise<void> {
    if (!this.rdbStore) {
      throw new Error('Database not initialized');
    }

    try {
      console.info('[DatabaseManager] Starting database upgrade check...');

      // 检查表结构
      await this.checkAndFixTableStructure();

      console.info('[DatabaseManager] Database upgrade completed successfully');
    } catch (error) {
      const err = error as Error;
      console.warn('[DatabaseManager] Database upgrade check failed:', err.message);
      // 不抛出异常，允许继续执行
    }
  }

  /**
   * 检查并修复表结构
   */
  private async checkAndFixTableStructure(): Promise<void> {
    if (!this.rdbStore) {
      return;
    }

    try {
      // 获取contacts表的实际结构
      const result = await this.rdbStore.querySql('PRAGMA table_info(contacts)');
      const existingColumns = new Set<string>();

      if (result.goToFirstRow()) {
        do {
          const columnName = result.getString(result.getColumnIndex('name'));
          existingColumns.add(columnName);
          console.info(`[DatabaseManager] Found column: ${columnName}`);
        } while (result.goToNextRow());
      }
      result.close();

      // 检查并添加缺失的字段
      interface FieldDefinition {
        name: string;
        type: string;
      }
      const requiredFields: FieldDefinition[] = [
        { name: 'is_lunar_birthday', type: 'BOOLEAN DEFAULT 0' },
        { name: 'lunar_birthday_month', type: 'INTEGER' },
        { name: 'lunar_birthday_day', type: 'INTEGER' }
      ];

      for (const field of requiredFields) {
        if (!existingColumns.has(field.name)) {
          console.info(`[DatabaseManager] Adding missing field: ${field.name}`);
          await this.rdbStore.executeSql(`ALTER TABLE contacts ADD COLUMN ${field.name} ${field.type}`);
        }
      }

      console.info('[DatabaseManager] Table structure check completed');
    } catch (error) {
      const err = error as Error;
      console.warn('[DatabaseManager] Failed to check table structure:', err.message);
    }
  }

  /**
   * 检查特定字段是否存在
   */
  private async checkFieldExists(tableName: string, fieldName: string): Promise<boolean> {
    if (!this.rdbStore) {
      return false;
    }

    try {
      const result = await this.rdbStore.querySql(`PRAGMA table_info(${tableName})`);
      let exists = false;

      if (result.goToFirstRow()) {
        do {
          const columnName = result.getString(result.getColumnIndex('name'));
          if (columnName === fieldName) {
            exists = true;
            break;
          }
        } while (result.goToNextRow());
      }
      result.close();

      return exists;
    } catch (error) {
      return false;
    }
  }

  /**
   * 获取数据库存储实例
   */
  getRdbStore(): relationalStore.RdbStore | null {
    return this.rdbStore;
  }

  /**
   * 关闭数据库连接
   */
  async closeDatabase(): Promise<void> {
    if (this.rdbStore) {
      try {
        await this.rdbStore.close();
        this.rdbStore = null;
        console.info('[DatabaseManager] Database closed successfully');
      } catch (error) {
        const err = error as Error;
        throw new Error(`Failed to close database: ${err.message}`);
      }
    }
  }

  /**
   * 清空所有表数据（保留表结构）
   */
  async clearAllData(): Promise<void> {
    if (!this.rdbStore) {
      throw new Error('Database not initialized');
    }

    try {
      // 清空所有表数据（注意外键约束，先清空子表）
      await this.rdbStore.executeSql('DELETE FROM greeting_history');
      await this.rdbStore.executeSql('DELETE FROM commemorations');
      await this.rdbStore.executeSql('DELETE FROM contacts');

      // 重置自增ID计数器
      await this.rdbStore.executeSql('DELETE FROM sqlite_sequence WHERE name IN ("contacts", "commemorations", "greeting_history")');

      console.info('[DatabaseManager] All data cleared successfully');
    } catch (error) {
      const err = error as Error;
      throw new Error(`Failed to clear data: ${err.message}`);
    }
  }

  /**
   * 强制重建数据库（删除并重新创建）
   */
  async rebuildDatabase(): Promise<void> {
    if (!this.rdbStore) {
      throw new Error('Database not initialized');
    }

    try {
      console.info('[DatabaseManager] Rebuilding database...');

      // 删除所有表
      await this.rdbStore.executeSql('DROP TABLE IF EXISTS greeting_history');
      await this.rdbStore.executeSql('DROP TABLE IF EXISTS commemorations');
      await this.rdbStore.executeSql('DROP TABLE IF EXISTS contacts');

      // 重新创建表
      await this.createTables();
      await this.createIndexes();

      console.info('[DatabaseManager] Database rebuilt successfully');
    } catch (error) {
      const err = error as Error;
      throw new Error(`Failed to rebuild database: ${err.message}`);
    }
  }

  /**
   * 获取数据库统计信息
   */
  async getDatabaseStats(): Promise<DatabaseStats> {
    if (!this.rdbStore) {
      throw new Error('Database not initialized');
    }

    try {
      const contactResult = await this.rdbStore.querySql('SELECT COUNT(*) as count FROM contacts');
      const commemorationResult = await this.rdbStore.querySql('SELECT COUNT(*) as count FROM commemorations');
      const greetingResult = await this.rdbStore.querySql('SELECT COUNT(*) as count FROM greeting_history');

      let contactCount: number = 0;
      let commemorationCount: number = 0;
      let greetingCount: number = 0;

      if (contactResult.goToFirstRow()) {
        contactCount = contactResult.getLong(contactResult.getColumnIndex('count'));
      }
      if (commemorationResult.goToFirstRow()) {
        commemorationCount = commemorationResult.getLong(commemorationResult.getColumnIndex('count'));
      }
      if (greetingResult.goToFirstRow()) {
        greetingCount = greetingResult.getLong(greetingResult.getColumnIndex('count'));
      }

      contactResult.close();
      commemorationResult.close();
      greetingResult.close();

      const stats: DatabaseStats = {
        contactCount: contactCount,
        commemorationCount: commemorationCount,
        greetingCount: greetingCount
      };
      return stats;
    } catch (error) {
      const err = error as Error;
      throw new Error(`Failed to get database stats: ${err.message}`);
    }
  }

  /**
   * 执行自定义SQL查询
   * @param sql SQL语句
   * @param bindArgs 绑定参数
   */
  async executeSql(sql: string, bindArgs?: Array<relationalStore.ValueType>): Promise<void> {
    if (!this.rdbStore) {
      throw new Error('Database not initialized');
    }

    try {
      await this.rdbStore.executeSql(sql, bindArgs);
    } catch (error) {
      const err = error as Error;
      throw new Error(`Failed to execute SQL: ${err.message}`);
    }
  }

  /**
   * 执行查询SQL
   * @param sql SQL语句
   * @param bindArgs 绑定参数
   */
  async querySql(sql: string, bindArgs?: Array<relationalStore.ValueType>): Promise<relationalStore.ResultSet> {
    if (!this.rdbStore) {
      throw new Error('Database not initialized');
    }

    try {
      return await this.rdbStore.querySql(sql, bindArgs);
    } catch (error) {
      const err = error as Error;
      throw new Error(`Failed to query SQL: ${err.message}`);
    }
  }
}