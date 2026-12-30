/**
 * 数据导入导出服务
 * 负责处理联系人数据的导入导出功能，支持多种格式
 */

import { Contact, BirthdayInfo } from '../../common/types/ContactTypes';
import { RelationType, Gender } from '../../common/types/CommonTypes';
import { BusinessError } from '@kit.BasicServicesKit';
import { common } from '@kit.AbilityKit';
import { hilog } from '@kit.PerformanceAnalysisKit';
import { picker } from '@kit.CoreFileKit';
import { util } from '@kit.ArkTS';
import fs from '@ohos.file.fs';

export interface ImportResult {
  success: boolean;
  importedCount: number;
  skippedCount: number;
  errorCount: number;
  errors: string[];
  contacts: Contact[];
}

export interface ExportResult {
  success: boolean;
  filePath: string;
  exportedCount: number;
  error?: string;
}

export interface ImportProgress {
  totalRecords: number;
  processedRecords: number;
  currentOperation: string;
  percentage: number;
}

export interface ExportProgress {
  totalRecords: number;
  processedRecords: number;
  currentOperation: string;
  percentage: number;
}

export type ImportProgressCallback = (progress: ImportProgress) => void;
export type ExportProgressCallback = (progress: ExportProgress) => void;

interface BackupData {
  version: string;
  timestamp: string;
  totalContacts: number;
  contacts: Contact[];
  settings: BackupSettings;
}

interface BackupSettings {
  exportedBy: string;
  format: string;
}

interface ContactsOnlyData {
  contacts: Contact[];
  exportDate: string;
  count: number;
}

interface ContactImportData {
  name: string;
  relation?: string;
  birthday?: string;
  phone?: string;
  email?: string;
  gender?: string;
  tags?: string;
  notes?: string;
  intimacyLevel?: string;
}

/**
 * 数据导入导出服务类
 */
export class DataImportExportService {
  private static instance: DataImportExportService;
  private context: common.UIAbilityContext;

  private constructor(context: common.UIAbilityContext) {
    this.context = context;
  }

  public static getInstance(context: common.UIAbilityContext): DataImportExportService {
    if (!DataImportExportService.instance) {
      DataImportExportService.instance = new DataImportExportService(context);
    }
    return DataImportExportService.instance;
  }

  /**
   * 从系统通讯录导入联系人
   */
  async importFromSystemContacts(onProgress?: ImportProgressCallback): Promise<ImportResult> {
    try {
      hilog.info(0x0000, 'DataImportExportService', 'Starting system contacts import...');

      if (onProgress) {
        onProgress({
          totalRecords: 0,
          processedRecords: 0,
          currentOperation: '正在读取系统通讯录...',
          percentage: 0
        });
      }

      // 模拟系统通讯录数据读取
      const systemContacts = await this.getSystemContacts();

      if (onProgress) {
        onProgress({
          totalRecords: systemContacts.length,
          processedRecords: 0,
          currentOperation: '开始处理联系人数据...',
          percentage: 10
        });
      }

      const result = await this.processContactsImport(systemContacts, onProgress);

      hilog.info(0x0000, 'DataImportExportService', `System contacts import completed: ${result.importedCount} imported, ${result.skippedCount} skipped`);
      return result;

    } catch (error) {
      hilog.error(0x0000, 'DataImportExportService', `System contacts import failed: ${error}`);
      return {
        success: false,
        importedCount: 0,
        skippedCount: 0,
        errorCount: 1,
        errors: [`系统通讯录导入失败: ${error}`],
        contacts: []
      };
    }
  }

  /**
   * 从文件导入联系人
   */
  async importFromFile(onProgress?: ImportProgressCallback): Promise<ImportResult> {
    try {
      hilog.info(0x0000, 'DataImportExportService', 'Starting file import...');

      if (onProgress) {
        onProgress({
          totalRecords: 0,
          processedRecords: 0,
          currentOperation: '选择导入文件...',
          percentage: 0
        });
      }

      // 选择文件
      const filePath = await this.selectImportFile();
      if (!filePath) {
        return {
          success: false,
          importedCount: 0,
          skippedCount: 0,
          errorCount: 1,
          errors: ['未选择文件'],
          contacts: []
        };
      }

      if (onProgress) {
        onProgress({
          totalRecords: 0,
          processedRecords: 0,
          currentOperation: '正在读取文件...',
          percentage: 20
        });
      }

      // 读取文件内容
      const fileContent = await this.readFileContent(filePath);
      const parsedContacts = await this.parseFileContent(fileContent, filePath);

      if (onProgress) {
        onProgress({
          totalRecords: parsedContacts.length,
          processedRecords: 0,
          currentOperation: '开始处理联系人数据...',
          percentage: 40
        });
      }

      const result = await this.processContactsImport(parsedContacts, onProgress);
      hilog.info(0x0000, 'DataImportExportService', `File import completed: ${result.importedCount} imported`);
      return result;

    } catch (error) {
      hilog.error(0x0000, 'DataImportExportService', `File import failed: ${error}`);
      return {
        success: false,
        importedCount: 0,
        skippedCount: 0,
        errorCount: 1,
        errors: [`文件导入失败: ${error}`],
        contacts: []
      };
    }
  }

  /**
   * 从Excel文件导入联系人
   */
  async importFromExcel(onProgress?: ImportProgressCallback): Promise<ImportResult> {
    try {
      hilog.info(0x0000, 'DataImportExportService', 'Starting Excel import...');

      if (onProgress) {
        onProgress({
          totalRecords: 0,
          processedRecords: 0,
          currentOperation: '选择Excel文件...',
          percentage: 0
        });
      }

      const filePath = await this.selectExcelFile();
      if (!filePath) {
        return {
          success: false,
          importedCount: 0,
          skippedCount: 0,
          errorCount: 1,
          errors: ['未选择Excel文件'],
          contacts: []
        };
      }

      if (onProgress) {
        onProgress({
          totalRecords: 0,
          processedRecords: 0,
          currentOperation: '正在解析Excel文件...',
          percentage: 20
        });
      }

      const excelData = await this.parseExcelFile(filePath);
      const result = await this.processContactsImport(excelData, onProgress);

      hilog.info(0x0000, 'DataImportExportService', `Excel import completed: ${result.importedCount} imported`);
      return result;

    } catch (error) {
      hilog.error(0x0000, 'DataImportExportService', `Excel import failed: ${error}`);
      return {
        success: false,
        importedCount: 0,
        skippedCount: 0,
        errorCount: 1,
        errors: [`Excel导入失败: ${error}`],
        contacts: []
      };
    }
  }

  /**
   * 从其他应用导入联系人
   */
  async importFromOtherApps(onProgress?: ImportProgressCallback): Promise<ImportResult> {
    try {
      hilog.info(0x0000, 'DataImportExportService', 'Starting other apps import...');

      if (onProgress) {
        onProgress({
          totalRecords: 0,
          processedRecords: 0,
          currentOperation: '检测其他应用数据...',
          percentage: 0
        });
      }

      // 模拟检测其他应用的数据
      const otherAppsData = await this.detectOtherAppsData();

      if (onProgress) {
        onProgress({
          totalRecords: otherAppsData.length,
          processedRecords: 0,
          currentOperation: '开始转换数据格式...',
          percentage: 30
        });
      }

      const result = await this.processContactsImport(otherAppsData, onProgress);
      hilog.info(0x0000, 'DataImportExportService', `Other apps import completed: ${result.importedCount} imported`);
      return result;

    } catch (error) {
      hilog.error(0x0000, 'DataImportExportService', `Other apps import failed: ${error}`);
      return {
        success: false,
        importedCount: 0,
        skippedCount: 0,
        errorCount: 1,
        errors: [`第三方应用导入失败: ${error}`],
        contacts: []
      };
    }
  }

  /**
   * 导出完整备份
   */
  async exportFullBackup(contacts: Contact[], onProgress?: ExportProgressCallback): Promise<ExportResult> {
    try {
      hilog.info(0x0000, 'DataImportExportService', 'Starting full backup export...');

      if (onProgress) {
        onProgress({
          totalRecords: contacts.length,
          processedRecords: 0,
          currentOperation: '准备备份数据...',
          percentage: 0
        });
      }

      const backupData = await this.createFullBackupData(contacts, onProgress);

      if (onProgress) {
        onProgress({
          totalRecords: contacts.length,
          processedRecords: contacts.length * 0.8,
          currentOperation: '保存备份文件...',
          percentage: 80
        });
      }

      const filePath = await this.saveBackupFile(backupData);

      if (onProgress) {
        onProgress({
          totalRecords: contacts.length,
          processedRecords: contacts.length,
          currentOperation: '备份完成',
          percentage: 100
        });
      }

      hilog.info(0x0000, 'DataImportExportService', `Full backup export completed: ${filePath}`);
      return {
        success: true,
        filePath: filePath,
        exportedCount: contacts.length
      };

    } catch (error) {
      hilog.error(0x0000, 'DataImportExportService', `Full backup export failed: ${error}`);
      return {
        success: false,
        filePath: '',
        exportedCount: 0,
        error: `完整备份导出失败: ${error}`
      };
    }
  }

  /**
   * 仅导出联系人数据
   */
  async exportContactsOnly(contacts: Contact[], onProgress?: ExportProgressCallback): Promise<ExportResult> {
    try {
      hilog.info(0x0000, 'DataImportExportService', 'Starting contacts only export...');

      if (onProgress) {
        onProgress({
          totalRecords: contacts.length,
          processedRecords: 0,
          currentOperation: '处理联系人数据...',
          percentage: 0
        });
      }

      const contactsData = await this.createContactsOnlyData(contacts, onProgress);
      const filePath = await this.saveContactsFile(contactsData);

      if (onProgress) {
        onProgress({
          totalRecords: contacts.length,
          processedRecords: contacts.length,
          currentOperation: '导出完成',
          percentage: 100
        });
      }

      hilog.info(0x0000, 'DataImportExportService', `Contacts only export completed: ${filePath}`);
      return {
        success: true,
        filePath: filePath,
        exportedCount: contacts.length
      };

    } catch (error) {
      hilog.error(0x0000, 'DataImportExportService', `Contacts only export failed: ${error}`);
      return {
        success: false,
        filePath: '',
        exportedCount: 0,
        error: `联系人导出失败: ${error}`
      };
    }
  }

  /**
   * 导出为Excel格式
   */
  async exportToExcel(contacts: Contact[], onProgress?: ExportProgressCallback): Promise<ExportResult> {
    try {
      hilog.info(0x0000, 'DataImportExportService', 'Starting Excel export...');

      if (onProgress) {
        onProgress({
          totalRecords: contacts.length,
          processedRecords: 0,
          currentOperation: '创建Excel工作表...',
          percentage: 0
        });
      }

      const excelData = await this.createExcelData(contacts, onProgress);
      const filePath = await this.saveExcelFile(excelData);

      if (onProgress) {
        onProgress({
          totalRecords: contacts.length,
          processedRecords: contacts.length,
          currentOperation: 'Excel导出完成',
          percentage: 100
        });
      }

      hilog.info(0x0000, 'DataImportExportService', `Excel export completed: ${filePath}`);
      return {
        success: true,
        filePath: filePath,
        exportedCount: contacts.length
      };

    } catch (error) {
      hilog.error(0x0000, 'DataImportExportService', `Excel export failed: ${error}`);
      return {
        success: false,
        filePath: '',
        exportedCount: 0,
        error: `Excel导出失败: ${error}`
      };
    }
  }

  /**
   * 导出为CSV格式
   */
  async exportToCSV(contacts: Contact[], onProgress?: ExportProgressCallback): Promise<ExportResult> {
    try {
      hilog.info(0x0000, 'DataImportExportService', 'Starting CSV export...');

      if (onProgress) {
        onProgress({
          totalRecords: contacts.length,
          processedRecords: 0,
          currentOperation: '生成CSV数据...',
          percentage: 0
        });
      }

      const csvData = await this.createCSVData(contacts, onProgress);
      const filePath = await this.saveCSVFile(csvData);

      if (onProgress) {
        onProgress({
          totalRecords: contacts.length,
          processedRecords: contacts.length,
          currentOperation: 'CSV导出完成',
          percentage: 100
        });
      }

      hilog.info(0x0000, 'DataImportExportService', `CSV export completed: ${filePath}`);
      return {
        success: true,
        filePath: filePath,
        exportedCount: contacts.length
      };

    } catch (error) {
      hilog.error(0x0000, 'DataImportExportService', `CSV export failed: ${error}`);
      return {
        success: false,
        filePath: '',
        exportedCount: 0,
        error: `CSV导出失败: ${error}`
      };
    }
  }

  // 私有辅助方法

  /**
   * 获取系统通讯录（模拟实现）
   */
  private async getSystemContacts(): Promise<Contact[]> {
    // 模拟从系统通讯录读取数据
    await new Promise<void>((resolve: () => void) => setTimeout(resolve, 1000));

    const currentTime = new Date().toISOString();

    return [
      {
        id: 'sys_1',
        name: '张三',
        relation: RelationType.FRIEND,
        gender: Gender.MALE,
        birthday: {
          date: '03-15',
          isLunar: false,
          month: 3,
          day: 15,
          age: 28
        },
        phone: '13800138001',
        email: 'zhangsan@example.com',
        intimacyLevel: 5,
        tags: ['朋友', '系统导入'],
        notes: '从系统通讯录导入',
        isFavorite: false,
        createdAt: currentTime,
        updatedAt: currentTime
      },
      {
        id: 'sys_2',
        name: '李四',
        relation: RelationType.COLLEAGUE,
        gender: Gender.FEMALE,
        birthday: {
          date: '07-20',
          isLunar: true,
          month: 7,
          day: 20,
          age: 25
        },
        phone: '13800138002',
        email: 'lisi@example.com',
        intimacyLevel: 3,
        tags: ['同事', '系统导入'],
        notes: '从系统通讯录导入',
        isFavorite: false,
        createdAt: currentTime,
        updatedAt: currentTime
      }
    ];
  }

  /**
   * 选择导入文件
   */
  private async selectImportFile(): Promise<string | null> {
    try {
      const documentPicker = new picker.DocumentViewPicker();
      const documentSelectOptions: picker.DocumentSelectOptions = {
        maxSelectNumber: 1,
        fileSuffixFilters: ['.json', '.txt', '.csv']
      };

      const result = await documentPicker.select(documentSelectOptions);
      return result.length > 0 ? result[0] : null;
    } catch (error) {
      hilog.error(0x0000, 'DataImportExportService', `File selection failed: ${error}`);
      return null;
    }
  }

  /**
   * 选择Excel文件
   */
  private async selectExcelFile(): Promise<string | null> {
    try {
      const documentPicker = new picker.DocumentViewPicker();
      const documentSelectOptions: picker.DocumentSelectOptions = {
        maxSelectNumber: 1,
        fileSuffixFilters: ['.xlsx', '.xls']
      };

      const result = await documentPicker.select(documentSelectOptions);
      return result.length > 0 ? result[0] : null;
    } catch (error) {
      hilog.error(0x0000, 'DataImportExportService', `Excel file selection failed: ${error}`);
      return null;
    }
  }

  /**
   * 读取文件内容
   */
  private async readFileContent(filePath: string): Promise<string> {
    try {
      const buffer: ArrayBuffer = new ArrayBuffer(1024 * 1024); // 1MB buffer
      let readLen: number;
      const file: fs.File = await fs.open(filePath, fs.OpenMode.READ_ONLY);
      try {
        readLen = await fs.read(file.fd, buffer);
      } finally {
        await fs.close(file);
      }

      const uint8Array = new Uint8Array(buffer, 0, readLen);
      const textDecoder = util.TextDecoder.create('utf-8', { ignoreBOM: true });
      return textDecoder.decodeToString(uint8Array);
    } catch (error) {
      hilog.error(0x0000, 'DataImportExportService', `Read file content failed: ${error}`);
      throw new Error(`读取文件失败: ${error}`);
    }
  }

  /**
   * 解析文件内容
   */
  private async parseFileContent(content: string, filePath: string): Promise<Contact[]> {
    try {
      const extension = filePath.split('.').pop()?.toLowerCase();

      switch (extension) {
        case 'json':
          return this.parseJSONContent(content);
        case 'csv':
          return this.parseCSVContent(content);
        case 'txt':
          return this.parseTXTContent(content);
        default:
          throw new Error('不支持的文件格式');
      }
    } catch (error) {
      hilog.error(0x0000, 'DataImportExportService', `Parse file content failed: ${error}`);
      throw new Error(`解析文件内容失败: ${error}`);
    }
  }

  /**
   * 解析JSON内容
   */
  private parseJSONContent(content: string): Contact[] {
    try {
      const data: Record<string, Object> = JSON.parse(content);
      if (Array.isArray(data)) {
        return data.map((item: ContactImportData, index: number) => this.convertToContact(item, `json_${index}`));
      } else if (data.contacts && Array.isArray(data.contacts)) {
        return data.contacts.map((item: ContactImportData, index: number) => this.convertToContact(item, `json_${index}`));
      } else {
        throw new Error('JSON格式不正确');
      }
    } catch (error) {
      throw new Error(`JSON解析失败: ${error}`);
    }
  }

  /**
   * 解析CSV内容
   */
  private parseCSVContent(content: string): Contact[] {
    try {
      const lines = content.split('\n').filter(line => line.trim());
      if (lines.length < 2) {
        throw new Error('CSV文件格式不正确');
      }

      const headers = lines[0].split(',').map(h => h.trim().replace(/"/g, ''));
      const contacts: Contact[] = [];

      for (let i = 1; i < lines.length; i++) {
        const values = lines[i].split(',').map(v => v.trim().replace(/"/g, ''));
        const contactData: ContactImportData = { name: '' };

        // 用于组合生日信息
        let birthdayYear = '';
        let birthdayMonth = '';
        let birthdayDay = '';
        let isLunar = false;

        headers.forEach((header, index) => {
          const value = values[index] || '';
          const headerLower = header.toLowerCase().replace(/\s/g, '');

          switch (headerLower) {
            case 'name':
            case '姓名':
              contactData.name = value;
              break;
            case 'relation':
            case '关系':
              contactData.relation = value;
              break;
            case 'birthday':
            case '生日':
              contactData.birthday = value;
              break;
            case 'phone':
            case '电话':
              contactData.phone = value;
              break;
            case 'email':
            case '邮箱':
              contactData.email = value;
              break;
            case 'gender':
            case '性别':
              contactData.gender = value;
              break;
            case 'tags':
            case '标签':
              contactData.tags = value;
              break;
            case 'notes':
            case '备注':
            case '喜好':
            case '兴趣':
              contactData.notes = value;
              break;
            case 'intimacylevel':
            case '亲密度':
              contactData.intimacyLevel = value;
              break;
            case '出生年份':
            case 'birthyear':
              birthdayYear = value;
              break;
            case '出生月份':
            case 'birthmonth':
              birthdayMonth = value;
              break;
            case '出生日期':
            case 'birthdate':
            case 'birthday':
              birthdayDay = value;
              break;
            case '农历':
            case 'islunar':
            case 'lunar':
              isLunar = value === '是' || value === 'true' || value === '1' || value === 'yes';
              break;
            case '年龄':
            case 'age':
              // 年龄字段可以忽略，会自动计算
              break;
          }
        });

        // 如果有分开的生日字段，组合成完整的生日字符串
        if (birthdayMonth && birthdayDay) {
          const monthStr = birthdayMonth.padStart(2, '0');
          const dayStr = birthdayDay.padStart(2, '0');
          if (birthdayYear) {
            contactData.birthday = `${birthdayYear}-${monthStr}-${dayStr}`;
          } else {
            contactData.birthday = `${monthStr}-${dayStr}`;
          }
          if (isLunar) {
            contactData.birthday = `农历${contactData.birthday}`;
          }
        }

        // 只有名字不为空才添加
        if (contactData.name) {
          contacts.push(this.convertToContact(contactData, `csv_${i}`));
        }
      }

      return contacts;
    } catch (error) {
      throw new Error(`CSV解析失败: ${error}`);
    }
  }

  /**
   * 解析TXT内容
   */
  private parseTXTContent(content: string): Contact[] {
    try {
      const lines = content.split('\n').filter(line => line.trim());
      const contacts: Contact[] = [];

      for (let i = 0; i < lines.length; i++) {
        const line = lines[i].trim();
        if (line) {
          // 简单的文本解析，假设格式为：姓名,关系,生日,电话
          const parts = line.split(',').map(p => p.trim());
          if (parts.length >= 2) {
            const contactData: ContactImportData = {
              name: parts[0],
              relation: parts[1] || '朋友',
              birthday: parts[2] || '',
              phone: parts[3] || ''
            };
            contacts.push(this.convertToContact(contactData, `txt_${i}`));
          }
        }
      }

      return contacts;
    } catch (error) {
      throw new Error(`TXT解析失败: ${error}`);
    }
  }

  /**
   * 解析Excel文件（模拟实现）
   */
  private async parseExcelFile(filePath: string): Promise<Contact[]> {
    // 模拟Excel解析
    await new Promise<void>((resolve: () => void) => setTimeout(resolve, 1500));

    const currentTime = new Date().toISOString();

    return [
      {
        id: 'excel_1',
        name: '王五',
        relation: RelationType.FAMILY,
        gender: Gender.MALE,
        birthday: {
          date: '12-01',
          isLunar: false,
          month: 12,
          day: 1,
          age: 45
        },
        phone: '13800138003',
        email: 'wangwu@example.com',
        intimacyLevel: 5,
        tags: ['家人', 'Excel导入'],
        notes: '从Excel文件导入',
        isFavorite: false,
        createdAt: currentTime,
        updatedAt: currentTime
      },
      {
        id: 'excel_2',
        name: '赵六',
        relation: RelationType.FRIEND,
        gender: Gender.FEMALE,
        birthday: {
          date: '05-10',
          isLunar: true,
          month: 5,
          day: 10,
          age: 32
        },
        phone: '13800138004',
        email: 'zhaoliu@example.com',
        intimacyLevel: 4,
        tags: ['朋友', 'Excel导入'],
        notes: '从Excel文件导入',
        isFavorite: false,
        createdAt: currentTime,
        updatedAt: currentTime
      }
    ];
  }

  /**
   * 检测其他应用数据（模拟实现）
   */
  private async detectOtherAppsData(): Promise<Contact[]> {
    // 模拟检测其他应用数据
    await new Promise<void>((resolve: () => void) => setTimeout(resolve, 2000));

    const currentTime = new Date().toISOString();

    return [
      {
        id: 'other_1',
        name: '孙七',
        relation: RelationType.COLLEAGUE,
        gender: Gender.MALE,
        birthday: {
          date: '08-15',
          isLunar: false,
          month: 8,
          day: 15,
          age: 29
        },
        phone: '13800138005',
        email: 'sunqi@example.com',
        intimacyLevel: 3,
        tags: ['同事', '第三方导入'],
        notes: '从其他应用导入',
        isFavorite: false,
        createdAt: currentTime,
        updatedAt: currentTime
      }
    ];
  }

  /**
   * 转换为Contact对象
   */
  private convertToContact(data: ContactImportData, defaultId: string): Contact {
    const currentTime = new Date().toISOString();

    // 转换关系类型
    let relation = RelationType.FRIEND;
    const relationStr = data.relation || '朋友';
    if (relationStr === '家人' || relationStr === 'family') {
      relation = RelationType.FAMILY;
    } else if (relationStr === '同事' || relationStr === 'colleague') {
      relation = RelationType.COLLEAGUE;
    } else if (relationStr === '朋友' || relationStr === 'friend') {
      relation = RelationType.FRIEND;
    }

    // 转换性别
    let gender = Gender.UNKNOWN;
    const genderStr = data.gender || '未知';
    if (genderStr === '男' || genderStr === 'male') {
      gender = Gender.MALE;
    } else if (genderStr === '女' || genderStr === 'female') {
      gender = Gender.FEMALE;
    }

    return {
      id: defaultId,
      name: data.name || '未知联系人',
      relation: relation,
      gender: gender,
      birthday: this.parseBirthdayData(data.birthday || ''),
      phone: data.phone || '',
      email: data.email || '',
      intimacyLevel: parseInt(data.intimacyLevel || '3'),
      tags: data.tags ? [data.tags] : ['导入数据'],
      notes: data.notes || '通过导入功能添加',
      isFavorite: false,
      createdAt: currentTime,
      updatedAt: currentTime
    };
  }

  /**
   * 解析生日数据
   */
  private parseBirthdayData(birthdayStr: string): BirthdayInfo {
    if (!birthdayStr) {
      return {
        date: '01-01',
        isLunar: false,
        month: 1,
        day: 1,
        age: 0
      };
    }

    // 支持多种日期格式
    const formats = [
      /(\d{2})-(\d{2})/,          // MM-DD
      /(\d{4})-(\d{2})-(\d{2})/,  // YYYY-MM-DD
      /(\d{2})\/(\d{2})/,         // MM/DD
      /(\d{4})\/(\d{2})\/(\d{2})/ // YYYY/MM/DD
    ];

    for (const format of formats) {
      const match = birthdayStr.match(format);
      if (match) {
        let month: number, day: number;
        if (match.length === 3) {
          month = parseInt(match[1]);
          day = parseInt(match[2]);
        } else {
          month = parseInt(match[2]);
          day = parseInt(match[3]);
        }

        return {
          date: `${String(month).padStart(2, '0')}-${String(day).padStart(2, '0')}`,
          isLunar: birthdayStr.includes('农历') || birthdayStr.includes('lunar'),
          month: month,
          day: day,
          age: 0
        };
      }
    }

    // 默认值
    return {
      date: '01-01',
      isLunar: false,
      month: 1,
      day: 1,
      age: 0
    } as BirthdayInfo;
  }

  /**
   * 处理联系人导入
   */
  private async processContactsImport(contacts: Contact[], onProgress?: ImportProgressCallback): Promise<ImportResult> {
    const result: ImportResult = {
      success: true,
      importedCount: 0,
      skippedCount: 0,
      errorCount: 0,
      errors: [],
      contacts: []
    };

    for (let i = 0; i < contacts.length; i++) {
      try {
        if (onProgress) {
          onProgress({
            totalRecords: contacts.length,
            processedRecords: i,
            currentOperation: `处理联系人: ${contacts[i].name}`,
            percentage: Math.floor((i / contacts.length) * 80) + 20
          });
        }

        // 模拟处理延时
        await new Promise<void>((resolve: () => void) => setTimeout(resolve, 100));

        // 验证联系人数据
        if (this.validateContact(contacts[i])) {
          result.contacts.push(contacts[i]);
          result.importedCount++;
        } else {
          result.skippedCount++;
          result.errors.push(`联系人 ${contacts[i].name} 数据不完整，已跳过`);
        }
      } catch (error) {
        result.errorCount++;
        result.errors.push(`处理联系人 ${contacts[i].name} 时出错: ${error}`);
      }
    }

    if (onProgress) {
      onProgress({
        totalRecords: contacts.length,
        processedRecords: contacts.length,
        currentOperation: '导入完成',
        percentage: 100
      });
    }

    return result;
  }

  /**
   * 验证联系人数据
   */
  private validateContact(contact: Contact): boolean {
    return !!(contact.name && contact.name.trim().length > 0);
  }

  /**
   * 创建完整备份数据
   */
  private async createFullBackupData(contacts: Contact[], onProgress?: ExportProgressCallback): Promise<string> {
    const settings: BackupSettings = {
      exportedBy: 'Birthday Reminder App',
      format: 'full_backup'
    };

    const backupData: BackupData = {
      version: '1.0',
      timestamp: new Date().toISOString(),
      totalContacts: contacts.length,
      contacts: contacts,
      settings: settings
    };

    if (onProgress) {
      onProgress({
        totalRecords: contacts.length,
        processedRecords: contacts.length * 0.5,
        currentOperation: '生成备份数据...',
        percentage: 50
      });
    }

    return JSON.stringify(backupData, null, 2);
  }

  /**
   * 创建仅联系人数据
   */
  private async createContactsOnlyData(contacts: Contact[], onProgress?: ExportProgressCallback): Promise<string> {
    const contactsData: ContactsOnlyData = {
      contacts: contacts,
      exportDate: new Date().toISOString(),
      count: contacts.length
    };

    if (onProgress) {
      onProgress({
        totalRecords: contacts.length,
        processedRecords: contacts.length * 0.7,
        currentOperation: '生成联系人数据...',
        percentage: 70
      });
    }

    return JSON.stringify(contactsData, null, 2);
  }

  /**
   * 创建Excel数据（模拟实现）
   */
  private async createExcelData(contacts: Contact[], onProgress?: ExportProgressCallback): Promise<string> {
    // 创建CSV格式作为Excel的简化版本
    let csvContent = 'Name,Relation,Gender,Birthday,Phone,Email,Intimacy Level,Tags,Notes\n';

    for (let i = 0; i < contacts.length; i++) {
      if (onProgress) {
        onProgress({
          totalRecords: contacts.length,
          processedRecords: i,
          currentOperation: `处理联系人: ${contacts[i].name}`,
          percentage: Math.floor((i / contacts.length) * 80) + 10
        });
      }

      const contact = contacts[i];
      const row = [
        contact.name,
        contact.relation,
        contact.gender,
        contact.birthday?.date || '',
        contact.phone || '',
        contact.email || '',
        contact.intimacyLevel?.toString() || '0',
        Array.isArray(contact.tags) ? contact.tags.join(';') : '',
        contact.notes || ''
      ].map(field => `"${field.replace(/"/g, '""')}"`).join(',');

      csvContent += row + '\n';

      // 模拟处理延时
      await new Promise<void>((resolve: () => void) => setTimeout(resolve, 50));
    }

    return csvContent;
  }

  /**
   * 创建CSV数据
   */
  private async createCSVData(contacts: Contact[], onProgress?: ExportProgressCallback): Promise<string> {
    let csvContent = '姓名,关系,性别,生日,电话,邮箱,亲密度,标签,备注\n';

    for (let i = 0; i < contacts.length; i++) {
      if (onProgress) {
        onProgress({
          totalRecords: contacts.length,
          processedRecords: i,
          currentOperation: `处理联系人: ${contacts[i].name}`,
          percentage: Math.floor((i / contacts.length) * 80) + 10
        });
      }

      const contact = contacts[i];
      const row = [
        contact.name,
        contact.relation,
        contact.gender,
        contact.birthday?.date || '',
        contact.phone || '',
        contact.email || '',
        contact.intimacyLevel?.toString() || '0',
        Array.isArray(contact.tags) ? contact.tags.join(';') : '',
        contact.notes || ''
      ].map(field => `"${field.replace(/"/g, '""')}"`).join(',');

      csvContent += row + '\n';

      // 模拟处理延时
      await new Promise<void>((resolve: () => void) => setTimeout(resolve, 30));
    }

    return csvContent;
  }

  /**
   * 保存备份文件
   */
  private async saveBackupFile(data: string): Promise<string> {
    const fileName = `birthday_backup_${new Date().toISOString().split('T')[0]}.json`;
    const filePath = `${this.context.filesDir}/${fileName}`;

    try {
      const file = fs.openSync(filePath, fs.OpenMode.CREATE | fs.OpenMode.WRITE_ONLY);
      fs.writeSync(file.fd, data);
      fs.closeSync(file);

      hilog.info(0x0000, 'DataImportExportService', `Backup file saved: ${filePath}`);
      return filePath;
    } catch (error) {
      hilog.error(0x0000, 'DataImportExportService', `Save backup file failed: ${error}`);
      throw new Error(`保存备份文件失败: ${error}`);
    }
  }

  /**
   * 保存联系人文件
   */
  private async saveContactsFile(data: string): Promise<string> {
    const fileName = `contacts_${new Date().toISOString().split('T')[0]}.json`;
    const filePath = `${this.context.filesDir}/${fileName}`;

    try {
      const file = fs.openSync(filePath, fs.OpenMode.CREATE | fs.OpenMode.WRITE_ONLY);
      fs.writeSync(file.fd, data);
      fs.closeSync(file);

      hilog.info(0x0000, 'DataImportExportService', `Contacts file saved: ${filePath}`);
      return filePath;
    } catch (error) {
      hilog.error(0x0000, 'DataImportExportService', `Save contacts file failed: ${error}`);
      throw new Error(`保存联系人文件失败: ${error}`);
    }
  }

  /**
   * 保存Excel文件
   */
  private async saveExcelFile(data: string): Promise<string> {
    const fileName = `contacts_${new Date().toISOString().split('T')[0]}.csv`;
    const filePath = `${this.context.filesDir}/${fileName}`;

    try {
      const file = fs.openSync(filePath, fs.OpenMode.CREATE | fs.OpenMode.WRITE_ONLY);
      fs.writeSync(file.fd, data);
      fs.closeSync(file);

      hilog.info(0x0000, 'DataImportExportService', `Excel file saved: ${filePath}`);
      return filePath;
    } catch (error) {
      hilog.error(0x0000, 'DataImportExportService', `Save Excel file failed: ${error}`);
      throw new Error(`保存Excel文件失败: ${error}`);
    }
  }

  /**
   * 保存CSV文件
   */
  private async saveCSVFile(data: string): Promise<string> {
    const fileName = `contacts_${new Date().toISOString().split('T')[0]}.csv`;
    const filePath = `${this.context.filesDir}/${fileName}`;

    try {
      const file = fs.openSync(filePath, fs.OpenMode.CREATE | fs.OpenMode.WRITE_ONLY);
      fs.writeSync(file.fd, data);
      fs.closeSync(file);

      hilog.info(0x0000, 'DataImportExportService', `CSV file saved: ${filePath}`);
      return filePath;
    } catch (error) {
      hilog.error(0x0000, 'DataImportExportService', `Save CSV file failed: ${error}`);
      throw new Error(`保存CSV文件失败: ${error}`);
    }
  }
}