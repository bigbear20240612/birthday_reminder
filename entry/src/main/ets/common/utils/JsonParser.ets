/**
 * JSON解析工具类
 * 用于解析联系人批量导入的JSON数据
 */

import { ContactImportData } from '../types/ContactTypes';

export interface JsonParseResult {
  success: boolean;
  data: ContactImportData[];
  errors: string[];
  warnings: string[];
  totalRecords: number;
  validRecords: number;
}

interface JsonValidationResult {
  isValid: boolean;
  errors: string[];
}

interface TemplateContact {
  name: string;
  relation: string;
  gender: string;
  phone: string;
  email?: string;
  birthday: string;
  birthdayYear?: number;
  birthdayMonth?: number;
  birthdayDay?: number;
  isLunar: boolean;
  age?: number;
  tags?: string[];
  notes?: string;
  intimacyLevel?: number;
  interests?: string[];
  dislikes?: string[];
  favoriteFoods?: string[];
  taboos?: string[];
  occupation?: string;
  company?: string;
  department?: string;
  position?: string;
  address?: string;
  socialMedia?: SocialMediaData;
}

interface CustomField {
  id: string;
  name: string;
  value: string;
  category: string;
  color: string;
}

interface SocialMediaData {
  wechat: string;
  qq: string;
}

export class JsonParser {
  
  /**
   * 解析JSON内容为联系人导入数据
   * @param jsonContent JSON文件内容
   * @returns 解析结果
   */
  static parseJsonContent(jsonContent: string): JsonParseResult {
    const result: JsonParseResult = {
      success: false,
      data: [],
      errors: [],
      warnings: [],
      totalRecords: 0,
      validRecords: 0
    };

    try {
      if (!jsonContent || jsonContent.trim().length === 0) {
        result.errors.push('JSON内容为空');
        return result;
      }

      let parsed: Record<string, string | number | boolean | Record<string, string | number | boolean> | Array<string | number | boolean>> | Array<Record<string, string | number | boolean | Record<string, string | number | boolean> | Array<string | number | boolean>>>;
      try {
        parsed = JSON.parse(jsonContent) as Record<string, string | number | boolean | Record<string, string | number | boolean> | Array<string | number | boolean>> | Array<Record<string, string | number | boolean | Record<string, string | number | boolean> | Array<string | number | boolean>>>;
      } catch (parseError) {
        result.errors.push(`JSON格式错误: ${parseError instanceof Error ? parseError.message : String(parseError)}`);
        return result;
      }

      // 支持单个对象或对象数组
      let dataArray: Array<Record<string, string | number | boolean | Record<string, string | number | boolean> | Array<string | number | boolean>>>;
      if (Array.isArray(parsed)) {
        dataArray = parsed;
      } else if (typeof parsed === 'object' && parsed !== null) {
        dataArray = [parsed];
      } else {
        result.errors.push('JSON数据必须是对象或对象数组');
        return result;
      }

      result.totalRecords = dataArray.length;

      // 解析每个联系人对象
      for (let i = 0; i < dataArray.length; i++) {
        try {
          const item = dataArray[i];
          const contactData = JsonParser.convertObjectToContactData(item, i + 1);
          if (contactData) {
            result.data.push(contactData);
            result.validRecords++;
          }
        } catch (error) {
          result.errors.push(`第${i + 1}个对象解析失败: ${error instanceof Error ? error.message : String(error)}`);
        }
      }

      result.success = result.data.length > 0;
      
    } catch (error) {
      result.errors.push(`JSON解析失败: ${error instanceof Error ? error.message : String(error)}`);
    }

    return result;
  }

  /**
   * 将JSON对象转换为联系人导入数据
   */
  private static convertObjectToContactData(obj: Record<string, string | number | boolean | Record<string, string | number | boolean> | Array<string | number | boolean>>, index: number): ContactImportData | null {
    if (!obj || typeof obj !== 'object') {
      throw new Error('数据项必须是对象');
    }

    // 检查必需字段
    const nameValue = obj.name || obj.姓名 || obj.Name;
    const name = typeof nameValue === 'string' ? nameValue : String(nameValue);
    if (!name || !name.trim()) {
      throw new Error('缺少必需的姓名字段');
    }

    const contactData: ContactImportData = {
      name: name.trim(),
      relation: JsonParser.getStringValue(obj, ['relation', '关系', 'relationship']),
      gender: JsonParser.getStringValue(obj, ['gender', '性别', 'sex']),
      phone: JsonParser.getStringValue(obj, ['phone', '电话', '手机', 'mobile', 'phoneNumber']),
      email: JsonParser.getStringValue(obj, ['email', '邮箱', '电子邮箱', 'emailAddress']),
      tags: JsonParser.getArrayValue(obj, ['tags', '标签', 'categories']),
      notes: JsonParser.getStringValue(obj, ['notes', '备注', '说明', 'description']),
      intimacyLevel: JsonParser.getNumberValue(obj, ['intimacyLevel', '亲密度', 'intimacy']),
      
      // 生日相关
      birthday: JsonParser.getStringValue(obj, ['birthday', '生日', 'birthDate', 'dateOfBirth']),
      birthdayYear: JsonParser.getNumberValue(obj, ['birthdayYear', '出生年份', 'birthYear', 'year']),
      birthdayMonth: JsonParser.getNumberValue(obj, ['birthdayMonth', '出生月份', 'birthMonth', 'month']),
      birthdayDay: JsonParser.getNumberValue(obj, ['birthdayDay', '出生日期', 'birthDay', 'day']),
      isLunar: JsonParser.getBooleanValue(obj, ['isLunar', '农历', '是否农历', 'lunar']),
      age: JsonParser.getNumberValue(obj, ['age', '年龄']),
      
      // 扩展属性
      interests: JsonParser.getArrayValue(obj, ['interests', '兴趣', '爱好', 'hobbies']),
      dislikes: JsonParser.getArrayValue(obj, ['dislikes', '讨厌', '不喜欢']),
      favoriteFoods: JsonParser.getArrayValue(obj, ['favoriteFoods', '喜欢的美食', '美食', 'foods']),
      taboos: JsonParser.getArrayValue(obj, ['taboos', '禁忌']),
      occupation: JsonParser.getStringValue(obj, ['occupation', '职业', 'job', 'profession']),
      company: JsonParser.getStringValue(obj, ['company', '公司', 'employer']),
      department: JsonParser.getStringValue(obj, ['department', '部门']),
      position: JsonParser.getStringValue(obj, ['position', '职位', 'title', 'jobTitle']),
      address: JsonParser.getStringValue(obj, ['address', '地址', 'location']),
      socialMedia: JsonParser.getObjectValue(obj, ['socialMedia', '社交媒体', 'social']),
      customAttributes: JsonParser.getCustomAttributes(obj)
    };

    return contactData;
  }

  /**
   * 获取字符串值
   */
  private static getStringValue(obj: Record<string, string | number | boolean | Record<string, string | number | boolean> | Array<string | number | boolean>>, keys: string[]): string | undefined {
    for (const key of keys) {
      if (obj[key] !== undefined && obj[key] !== null) {
        return String(obj[key]).trim() || undefined;
      }
    }
    return undefined;
  }

  /**
   * 获取数字值
   */
  private static getNumberValue(obj: Record<string, string | number | boolean | Record<string, string | number | boolean> | Array<string | number | boolean>>, keys: string[]): number | string | undefined {
    for (const key of keys) {
      if (obj[key] !== undefined && obj[key] !== null) {
        const value = obj[key];
        if (typeof value === 'number') {
          return value;
        }
        if (typeof value === 'string') {
          const num = parseInt(value.trim(), 10);
          return isNaN(num) ? value.trim() : num;
        }
        return String(value);
      }
    }
    return undefined;
  }

  /**
   * 获取布尔值
   */
  private static getBooleanValue(obj: Record<string, string | number | boolean | Record<string, string | number | boolean> | Array<string | number | boolean>>, keys: string[]): boolean | string | undefined {
    for (const key of keys) {
      if (obj[key] !== undefined && obj[key] !== null) {
        const value = obj[key];
        if (typeof value === 'boolean') {
          return value;
        }
        if (typeof value === 'string') {
          const str = value.trim().toLowerCase();
          if (str === 'true' || str === '1' || str === '是' || str === 'yes') {
            return true;
          }
          if (str === 'false' || str === '0' || str === '否' || str === 'no') {
            return false;
          }
          return value.trim();
        }
        if (typeof value === 'number') {
          return value !== 0;
        }
        return String(value);
      }
    }
    return undefined;
  }

  /**
   * 获取数组值
   */
  private static getArrayValue(obj: Record<string, string | number | boolean | Record<string, string | number | boolean> | Array<string | number | boolean>>, keys: string[]): string | string[] | undefined {
    for (const key of keys) {
      if (obj[key] !== undefined && obj[key] !== null) {
        const value = obj[key];
        if (Array.isArray(value)) {
          return value.filter(item => item && String(item).trim()).map(item => String(item).trim());
        }
        if (typeof value === 'string') {
          const trimmed = value.trim();
          if (trimmed.startsWith('[') || trimmed.startsWith('{')) {
            try {
              const parsed: Array<string | number | boolean> = JSON.parse(trimmed) as Array<string | number | boolean>;
              if (Array.isArray(parsed)) {
                return parsed.filter((item: string | number | boolean) => item && String(item).trim()).map((item: string | number | boolean) => String(item).trim());
              }
            } catch {
              // 继续处理为逗号分隔字符串
            }
          }
          // 按逗号分隔
          return trimmed.split(',').map(item => item.trim()).filter(item => item);
        }
        return [String(value).trim()].filter(item => item);
      }
    }
    return undefined;
  }

  /**
   * 获取对象值
   */
  private static getObjectValue(obj: Record<string, string | number | boolean | Record<string, string | number | boolean> | Array<string | number | boolean>>, keys: string[]): string | Record<string, string> | undefined {
    for (const key of keys) {
      if (obj[key] !== undefined && obj[key] !== null) {
        const value = obj[key];
        if (typeof value === 'object' && !Array.isArray(value)) {
          const result: Record<string, string> = {};
          const objectValue = value as Record<string, string | number | boolean>;
          const keys = Object.keys(objectValue);
          for (let i = 0; i < keys.length; i++) {
            const k = keys[i];
            const v = objectValue[k];
            if (v !== undefined && v !== null) {
              result[k] = String(v);
            }
          }
          return Object.keys(result).length > 0 ? result : undefined;
        }
        if (typeof value === 'string') {
          const trimmed = value.trim();
          if (trimmed.startsWith('{')) {
            try {
              const parsed: Record<string, string | number | boolean> = JSON.parse(trimmed) as Record<string, string | number | boolean>;
              if (typeof parsed === 'object' && !Array.isArray(parsed)) {
                const result: Record<string, string> = {};
                const parsedObject = parsed as Record<string, string | number | boolean>;
                const keys = Object.keys(parsedObject);
                for (let i = 0; i < keys.length; i++) {
                  const k = keys[i];
                  const v = parsedObject[k];
                  if (v !== undefined && v !== null) {
                    result[k] = String(v);
                  }
                }
                return Object.keys(result).length > 0 ? result : undefined;
              }
            } catch {
              // 继续处理为字符串
            }
          }
          return trimmed;
        }
        return String(value);
      }
    }
    return undefined;
  }

  /**
   * 获取自定义属性
   */
  private static getCustomAttributes(obj: Record<string, string | number | boolean | Record<string, string | number | boolean> | Array<string | number | boolean>>): string | CustomField[] | undefined {
    const keys = ['customAttributes', '自定义属性', 'custom'];
    
    for (const key of keys) {
      if (obj[key] !== undefined && obj[key] !== null) {
        const value = obj[key];
        if (Array.isArray(value)) {
          // Only return if the array contains objects that could be CustomFields
          const potentialCustomFields: CustomField[] = [];
          for (let i = 0; i < value.length; i++) {
            const item = value[i];
            if (typeof item === 'object' && item !== null) {
              const objItem = item as Record<string, string | number | boolean>;
              if (objItem.name && objItem.value) {
                const customField: CustomField = {
                  id: objItem.id ? String(objItem.id) : `imported_${Date.now()}_${i}`,
                  name: String(objItem.name),
                  value: String(objItem.value),
                  category: objItem.category ? String(objItem.category) : 'imported',
                  color: objItem.color ? String(objItem.color) : '#4ECDC4'
                };
                potentialCustomFields.push(customField);
              }
            }
          }
          return potentialCustomFields.length > 0 ? potentialCustomFields : undefined;
        }
        if (typeof value === 'string') {
          try {
            const parsed = JSON.parse(value) as CustomField[];
            if (Array.isArray(parsed)) {
              return parsed.filter(item => item && typeof item === 'object' && item.name);
            }
          } catch {
            return value.trim();
          }
        }
        if (typeof value === 'object') {
          const objValue = value as Record<string, string | number | boolean>;
          if (objValue.name && objValue.value) {
            const customField: CustomField = {
              id: objValue.id ? String(objValue.id) : `imported_${Date.now()}`,
              name: String(objValue.name),
              value: String(objValue.value),
              category: objValue.category ? String(objValue.category) : 'imported',
              color: objValue.color ? String(objValue.color) : '#4ECDC4'
            };
            return [customField];
          }
        }
      }
    }
    
    // 查找其他可能的自定义字段
    const customFields: CustomField[] = [];
    const standardFields = [
      'name', '姓名', 'relation', '关系', 'gender', '性别', 'phone', '电话', '手机',
      'email', '邮箱', 'birthday', '生日', 'tags', '标签', 'notes', '备注',
      'interests', '兴趣', 'dislikes', '讨厌', 'favoriteFoods', '美食',
      'taboos', '禁忌', 'occupation', '职业', 'company', '公司',
      'department', '部门', 'position', '职位', 'address', '地址',
      'socialMedia', '社交媒体', 'intimacyLevel', '亲密度',
      'birthdayYear', 'birthdayMonth', 'birthdayDay', 'isLunar', 'age'
    ];
    
    const objKeys = Object.keys(obj);
    for (let i = 0; i < objKeys.length; i++) {
      const key = objKeys[i];
      const value = obj[key];
      if (!standardFields.includes(key) && value !== undefined && value !== null) {
        const customField: CustomField = {
          id: `custom_${Date.now()}_${Math.random().toString(36).substr(2, 9)}`,
          name: key,
          value: String(value),
          category: 'imported',
          color: '#4ECDC4'
        };
        customFields.push(customField);
      }
    }
    
    return customFields.length > 0 ? customFields : undefined;
  }

  /**
   * 生成JSON模板
   * @returns JSON模板内容
   */
  static generateJsonTemplate(): string {
    const firstContactSocialMedia: SocialMediaData = {
      wechat: "zhangsan_wx",
      qq: "123456789"
    };

    const firstContactTags: string[] = ["运动", "音乐"];
    const firstContactInterests: string[] = ["篮球", "听音乐"];
    const firstContactDislikes: string[] = ["熬夜"];
    const firstContactFavoriteFoods: string[] = ["火锅", "烧烤"];
    const firstContactTaboos: string[] = ["海鲜过敏"];

    const firstContact: TemplateContact = {
      name: "张三",
      relation: "朋友",
      gender: "男",
      phone: "13800138000",
      email: "zhangsan@example.com",
      birthday: "1990-05-15",
      birthdayYear: 1990,
      birthdayMonth: 5,
      birthdayDay: 15,
      isLunar: false,
      age: 33,
      tags: firstContactTags,
      notes: "很好的朋友",
      intimacyLevel: 4,
      interests: firstContactInterests,
      dislikes: firstContactDislikes,
      favoriteFoods: firstContactFavoriteFoods,
      taboos: firstContactTaboos,
      occupation: "软件工程师",
      company: "科技公司",
      department: "研发部",
      position: "高级工程师",
      address: "北京市朝阳区",
      socialMedia: firstContactSocialMedia
    };

    const secondContactTags: string[] = ["阅读"];

    const secondContact: TemplateContact = {
      name: "李四",
      relation: "同事",
      gender: "女",
      phone: "13900139000",
      birthday: "1985-10-20",
      isLunar: true,
      tags: secondContactTags,
      notes: "部门同事"
    };

    const template: TemplateContact[] = [firstContact, secondContact];
    
    return JSON.stringify(template, null, 2);
  }

  /**
   * 验证JSON格式
   * @param jsonContent JSON内容
   * @returns 验证结果
   */
  static validateJsonFormat(jsonContent: string): JsonValidationResult {
    const errors: string[] = [];
    
    if (!jsonContent || jsonContent.trim().length === 0) {
      errors.push('JSON内容不能为空');
      return { isValid: false, errors };
    }

    try {
      const parsed: Record<string, string | number | boolean | object> | Array<Record<string, string | number | boolean | object>> = JSON.parse(jsonContent) as Record<string, string | number | boolean | object> | Array<Record<string, string | number | boolean | object>>;
      
      // 检查是否为对象或数组
      if (typeof parsed !== 'object' || parsed === null) {
        errors.push('JSON数据必须是对象或数组');
        return { isValid: false, errors };
      }

      // 如果是数组，检查数组元素
      if (Array.isArray(parsed)) {
        if (parsed.length === 0) {
          errors.push('JSON数组不能为空');
        } else {
          // 检查前几个元素
          for (let i = 0; i < Math.min(parsed.length, 5); i++) {
            const item: Record<string, string | number | boolean | object> = parsed[i];
            if (typeof item !== 'object' || item === null) {
              errors.push(`数组第${i + 1}个元素必须是对象`);
              continue;
            }
            const itemObj = item as Record<string, string | number | boolean>;
            if (!itemObj.name && !itemObj.姓名) {
              errors.push(`数组第${i + 1}个元素缺少姓名字段`);
            }
          }
        }
      } else {
        // 单个对象
        const parsedObj = parsed as Record<string, string | number | boolean>;
        if (!parsedObj.name && !parsedObj.姓名) {
          errors.push('对象缺少姓名字段');
        }
      }

    } catch (error) {
      errors.push(`JSON格式错误: ${error}`);
    }

    return {
      isValid: errors.length === 0,
      errors
    };
  }
}