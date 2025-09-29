/**
 * CSV解析工具类
 * 用于解析联系人批量导入的CSV数据
 */

import { ContactImportData } from '../types/ContactTypes';

export interface CsvParseResult {
  success: boolean;
  data: ContactImportData[];
  errors: string[];
  totalRows: number;
  validRows: number;
}

interface CsvValidationResult {
  isValid: boolean;
  errors: string[];
}

export class CsvParser {
  
  /**
   * 解析CSV内容为联系人导入数据
   * @param csvContent CSV文件内容
   * @returns 解析结果
   */
  static parseCsvContent(csvContent: string): CsvParseResult {
    const result: CsvParseResult = {
      success: false,
      data: [],
      errors: [],
      totalRows: 0,
      validRows: 0
    };

    try {
      if (!csvContent || csvContent.trim().length === 0) {
        result.errors.push('CSV内容为空');
        return result;
      }

      const lines = CsvParser.splitCsvLines(csvContent);
      
      if (lines.length < 2) {
        result.errors.push('CSV文件至少需要包含标题行和数据行');
        return result;
      }

      result.totalRows = lines.length - 1; // 减去标题行

      // 解析标题行
      const headers = CsvParser.parseCsvRow(lines[0]);
      const headerMap = CsvParser.createHeaderMap(headers);

      // 验证必需的列
      if (headerMap.name === undefined) {
        result.errors.push('CSV文件必须包含"name"或"姓名"列');
        return result;
      }

      // 解析数据行
      for (let i = 1; i < lines.length; i++) {
        try {
          const rowData = CsvParser.parseCsvRow(lines[i]);
          if (rowData.length === 0 || rowData.every(cell => !cell.trim())) {
            continue; // 跳过空行
          }

          const contactData = CsvParser.convertRowToContactData(rowData, headerMap, i + 1);
          if (contactData) {
            result.data.push(contactData);
            result.validRows++;
          }
        } catch (error) {
          result.errors.push(`第${i + 1}行解析失败: ${error}`);
        }
      }

      result.success = result.data.length > 0;
      
    } catch (error) {
      result.errors.push(`CSV解析失败: ${error}`);
    }

    return result;
  }

  /**
   * 分割CSV行，处理多行字段
   */
  private static splitCsvLines(content: string): string[] {
    const lines: string[] = [];
    let currentLine = '';
    let inQuotes = false;
    
    for (let i = 0; i < content.length; i++) {
      const char = content[i];
      
      if (char === '"') {
        inQuotes = !inQuotes;
        currentLine += char;
      } else if (char === '\n' && !inQuotes) {
        if (currentLine.trim()) {
          lines.push(currentLine);
        }
        currentLine = '';
      } else if (char === '\r' && !inQuotes) {
        // 跳过 \r
        continue;
      } else {
        currentLine += char;
      }
    }
    
    if (currentLine.trim()) {
      lines.push(currentLine);
    }
    
    return lines;
  }

  /**
   * 解析CSV行为字段数组
   */
  private static parseCsvRow(line: string): string[] {
    const fields: string[] = [];
    let currentField = '';
    let inQuotes = false;
    
    for (let i = 0; i < line.length; i++) {
      const char = line[i];
      
      if (char === '"') {
        if (inQuotes && line[i + 1] === '"') {
          // 双引号转义
          currentField += '"';
          i++; // 跳过下一个引号
        } else {
          inQuotes = !inQuotes;
        }
      } else if (char === ',' && !inQuotes) {
        fields.push(currentField.trim());
        currentField = '';
      } else {
        currentField += char;
      }
    }
    
    fields.push(currentField.trim());
    return fields;
  }

  /**
   * 创建标题映射
   */
  private static createHeaderMap(headers: string[]): Record<string, number> {
    const map: Record<string, number> = {};
    
    for (let headerIndex = 0; headerIndex < headers.length; headerIndex++) {
      const header = headers[headerIndex].trim().toLowerCase();
      map[header] = headerIndex;
      
      // 中英文映射  
      const mappings = new Map<string, string[]>([
        ['name', ['姓名', 'name']],
        ['phone', ['电话', '手机', 'phone', 'mobile']],
        ['email', ['邮箱', '电子邮箱', 'email']],
        ['relation', ['关系', 'relation', 'relationship']],
        ['gender', ['性别', 'gender', 'sex']],
        ['birthday', ['生日', 'birthday', '出生日期']],
        ['birthday_year', ['出生年份', 'birth_year', 'year']],
        ['birthday_month', ['出生月份', 'birth_month', 'month']],
        ['birthday_day', ['出生日期', 'birth_day', 'day']],
        ['is_lunar', ['农历', '是否农历', 'is_lunar', 'lunar']],
        ['age', ['年龄', 'age']],
        ['tags', ['标签', 'tags', '分类']],
        ['notes', ['备注', 'notes', '说明']],
        ['intimacy_level', ['亲密度', 'intimacy_level', 'intimacy']],
        ['interests', ['兴趣', '爱好', 'interests', 'hobbies']],
        ['dislikes', ['讨厌', '不喜欢', 'dislikes']],
        ['favorite_foods', ['喜欢的美食', '美食', 'favorite_foods', 'foods']],
        ['taboos', ['禁忌', 'taboos']],
        ['occupation', ['职业', 'occupation', 'job']],
        ['company', ['公司', 'company']],
        ['department', ['部门', 'department']],
        ['position', ['职位', 'position', 'title']],
        ['address', ['地址', 'address']]
      ]);
      
      const mappingEntries = Array.from(mappings.entries());
      for (let i = 0; i < mappingEntries.length; i++) {
        const key = mappingEntries[i][0];
        const aliases = mappingEntries[i][1];
        if (aliases.includes(header)) {
          map[key] = headerIndex;
        }
      }
    }
    
    return map;
  }

  /**
   * 将CSV行数据转换为联系人导入数据
   */
  private static convertRowToContactData(
    rowData: string[], 
    headerMap: Record<string, number>, 
    rowNumber: number
  ): ContactImportData | null {
    const getValue = (key: string): string => {
      const index = headerMap[key];
      return index !== undefined ? rowData[index]?.trim() || '' : '';
    };

    const name = getValue('name') || getValue('姓名');
    if (!name) {
      return null; // 姓名是必需的
    }

    const contactData: ContactImportData = {
      name: name,
      relation: getValue('relation') || getValue('关系'),
      gender: getValue('gender') || getValue('性别'),
      phone: getValue('phone') || getValue('电话'),
      email: getValue('email') || getValue('邮箱'),
      tags: getValue('tags') || getValue('标签'),
      notes: getValue('notes') || getValue('备注'),
      intimacyLevel: getValue('intimacy_level') || getValue('亲密度'),
      
      // 生日相关
      birthday: getValue('birthday') || getValue('生日'),
      birthdayYear: getValue('birthday_year') || getValue('出生年份'),
      birthdayMonth: getValue('birthday_month') || getValue('出生月份'),
      birthdayDay: getValue('birthday_day') || getValue('出生日期'),
      isLunar: getValue('is_lunar') || getValue('农历'),
      age: getValue('age') || getValue('年龄'),
      
      // 扩展属性
      interests: getValue('interests') || getValue('兴趣'),
      dislikes: getValue('dislikes') || getValue('讨厌'),
      favoriteFoods: getValue('favorite_foods') || getValue('喜欢的美食'),
      taboos: getValue('taboos') || getValue('禁忌'),
      occupation: getValue('occupation') || getValue('职业'),
      company: getValue('company') || getValue('公司'),
      department: getValue('department') || getValue('部门'),
      position: getValue('position') || getValue('职位'),
      address: getValue('address') || getValue('地址')
    };

    return contactData;
  }

  /**
   * 生成CSV模板
   * @returns CSV模板内容
   */
  static generateCsvTemplate(): string {
    const headers = [
      '姓名', '关系', '性别', '电话', '邮箱', 
      '生日', '出生年份', '出生月份', '出生日期', '农历', '年龄',
      '标签', '备注', '亲密度',
      '兴趣', '讨厌', '喜欢的美食', '禁忌', 
      '职业', '公司', '部门', '职位', '地址'
    ];

    const sampleData = [
      '张三', '朋友', '男', '13800138000', 'zhangsan@example.com',
      '1990-05-15', '1990', '5', '15', '否', '33',
      '运动,音乐', '很好的朋友', '4',
      '篮球,听音乐', '熬夜', '火锅,烧烤', '海鲜过敏',
      '软件工程师', '科技公司', '研发部', '高级工程师', '北京市朝阳区'
    ];

    return headers.join(',') + '\n' + sampleData.join(',') + '\n';
  }

  /**
   * 验证CSV格式
   * @param csvContent CSV内容
   * @returns 验证结果
   */
  static validateCsvFormat(csvContent: string): CsvValidationResult {
    const errors: string[] = [];
    
    if (!csvContent || csvContent.trim().length === 0) {
      errors.push('CSV内容不能为空');
      return { isValid: false, errors };
    }

    try {
      const lines = CsvParser.splitCsvLines(csvContent);
      
      if (lines.length < 2) {
        errors.push('CSV文件需要至少包含标题行和一行数据');
      }

      // 检查标题行
      const headers = CsvParser.parseCsvRow(lines[0]);
      const hasNameColumn = headers.some(h => 
        ['name', '姓名'].includes(h.trim().toLowerCase())
      );
      
      if (!hasNameColumn) {
        errors.push('CSV文件必须包含"姓名"或"name"列');
      }

      // 检查数据行格式
      let validDataRows = 0;
      for (let i = 1; i < Math.min(lines.length, 11); i++) { // 只检查前10行数据
        const rowData = CsvParser.parseCsvRow(lines[i]);
        if (rowData.length > 0 && rowData[0].trim()) {
          validDataRows++;
        }
      }

      if (validDataRows === 0) {
        errors.push('CSV文件没有有效的数据行');
      }

    } catch (error) {
      errors.push(`CSV格式错误: ${error instanceof Error ? error.message : String(error)}`);
    }

    return {
      isValid: errors.length === 0,
      errors
    };
  }
}