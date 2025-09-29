/**
 * 数据库表结构定义
 * 包含联系人表、纪念日表、祝福历史表的SQL创建语句和接口定义
 */

// 联系人表接口
export interface ContactEntity {
  id?: number;                    // 自增主键
  name: string;                   // 姓名，必填
  relation: string;               // 关系，必填
  birthday: string;               // 生日日期
  is_lunar_birthday?: boolean;    // 是否农历生日
  lunar_birthday_month?: number;  // 农历生日月份
  lunar_birthday_day?: number;    // 农历生日日期
  gender: string;                 // 性别
  age?: number;                   // 年龄
  preferences?: string;           // 偏好/爱好
  phone?: string;                 // 电话号码
  email?: string;                 // 邮箱地址
  address?: string;               // 住址
  notes?: string;                 // 备注
  created_at: string;             // 创建时间
  updated_at: string;             // 更新时间
}

// 纪念日表接口
export interface CommemorationEntity {
  id?: number;                    // 自增主键
  contact_id: number;             // 关联的联系人ID，外键
  title: string;                  // 纪念日标题，必填
  commemoration_date: string;     // 纪念日日期，必填
  type: string;                   // 纪念日类型
  is_lunar: boolean;              // 是否农历日期
  reminder_enabled: boolean;      // 是否启用提醒
  reminder_days_advance: number;  // 提前提醒天数
  notes?: string;                 // 备注
  created_at: string;             // 创建时间
  updated_at: string;             // 更新时间
}

// 祝福历史表接口
export interface GreetingHistoryEntity {
  id?: number;                    // 自增主键
  contact_id: number;             // 关联的联系人ID，外键
  greeting_content: string;       // 祝福内容，必填
  occasion: string;               // 场合类型，必填
  sent_at: string;                // 发送时间
  created_at: string;             // 记录创建时间
}

/**
 * 数据库表创建SQL语句类
 */
export class DatabaseSchema {

  // 联系人表创建语句
  static readonly CREATE_CONTACTS_TABLE = `
    CREATE TABLE IF NOT EXISTS contacts (
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      name TEXT NOT NULL,
      relation TEXT NOT NULL,
      birthday TEXT,
      is_lunar_birthday BOOLEAN DEFAULT 0,
      lunar_birthday_month INTEGER,
      lunar_birthday_day INTEGER,
      gender TEXT,
      age INTEGER,
      preferences TEXT,
      phone TEXT,
      email TEXT,
      address TEXT,
      notes TEXT,
      created_at TEXT NOT NULL DEFAULT (datetime('now', 'localtime')),
      updated_at TEXT NOT NULL DEFAULT (datetime('now', 'localtime'))
    )
  `;

  // 纪念日表创建语句
  static readonly CREATE_COMMEMORATIONS_TABLE = `
    CREATE TABLE IF NOT EXISTS commemorations (
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      contact_id INTEGER NOT NULL,
      title TEXT NOT NULL,
      commemoration_date TEXT NOT NULL,
      type TEXT,
      is_lunar BOOLEAN DEFAULT 0,
      reminder_enabled BOOLEAN DEFAULT 1,
      reminder_days_advance INTEGER DEFAULT 3,
      notes TEXT,
      created_at TEXT NOT NULL DEFAULT (datetime('now', 'localtime')),
      updated_at TEXT NOT NULL DEFAULT (datetime('now', 'localtime')),
      FOREIGN KEY (contact_id) REFERENCES contacts(id) ON DELETE CASCADE
    )
  `;

  // 祝福历史表创建语句
  static readonly CREATE_GREETING_HISTORY_TABLE = `
    CREATE TABLE IF NOT EXISTS greeting_history (
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      contact_id INTEGER NOT NULL,
      greeting_content TEXT NOT NULL,
      occasion TEXT NOT NULL,
      sent_at TEXT NOT NULL,
      created_at TEXT NOT NULL DEFAULT (datetime('now', 'localtime')),
      FOREIGN KEY (contact_id) REFERENCES contacts(id) ON DELETE CASCADE
    )
  `;

  // 创建联系人表索引
  static readonly CREATE_CONTACTS_INDEXES = [
    'CREATE INDEX IF NOT EXISTS idx_contacts_name ON contacts(name)',
    'CREATE INDEX IF NOT EXISTS idx_contacts_relation ON contacts(relation)',
    'CREATE INDEX IF NOT EXISTS idx_contacts_birthday ON contacts(birthday)'
  ];

  // 创建纪念日表索引
  static readonly CREATE_COMMEMORATIONS_INDEXES = [
    'CREATE INDEX IF NOT EXISTS idx_commemorations_contact_id ON commemorations(contact_id)',
    'CREATE INDEX IF NOT EXISTS idx_commemorations_date ON commemorations(commemoration_date)',
    'CREATE INDEX IF NOT EXISTS idx_commemorations_type ON commemorations(type)'
  ];

  // 创建祝福历史表索引
  static readonly CREATE_GREETING_HISTORY_INDEXES = [
    'CREATE INDEX IF NOT EXISTS idx_greeting_history_contact_id ON greeting_history(contact_id)',
    'CREATE INDEX IF NOT EXISTS idx_greeting_history_sent_at ON greeting_history(sent_at)',
    'CREATE INDEX IF NOT EXISTS idx_greeting_history_occasion ON greeting_history(occasion)'
  ];

  // 所有表创建语句数组
  static readonly ALL_CREATE_STATEMENTS = [
    DatabaseSchema.CREATE_CONTACTS_TABLE,
    DatabaseSchema.CREATE_COMMEMORATIONS_TABLE,
    DatabaseSchema.CREATE_GREETING_HISTORY_TABLE
  ];

  // 所有索引创建语句数组
  static readonly ALL_INDEX_STATEMENTS = [
    ...DatabaseSchema.CREATE_CONTACTS_INDEXES,
    ...DatabaseSchema.CREATE_COMMEMORATIONS_INDEXES,
    ...DatabaseSchema.CREATE_GREETING_HISTORY_INDEXES
  ];

  // 数据库版本
  static readonly DATABASE_VERSION = 1;

  // 数据库名称
  static readonly DATABASE_NAME = 'birthday_reminder.db';
}