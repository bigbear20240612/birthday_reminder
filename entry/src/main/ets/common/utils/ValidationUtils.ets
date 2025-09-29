/**
 * 数据验证工具类
 * 提供各种数据格式验证功能
 */

import { RegexConstants } from '../constants/AppConstants';
import { ValidationResult } from '../types/CommonTypes';

export class ValidationUtils {
  
  /**
   * 验证手机号码
   * @param phone 手机号码
   * @returns 是否有效
   */
  static validatePhone(phone: string): boolean {
    if (!phone || phone.trim() === '') {
      return false;
    }
    
    const regex = new RegExp(RegexConstants.PHONE_REGEX);
    return regex.test(phone.trim());
  }
  
  /**
   * 验证邮箱地址
   * @param email 邮箱地址
   * @returns 是否有效
   */
  static validateEmail(email: string): boolean {
    if (!email || email.trim() === '') {
      return false;
    }
    
    const regex = new RegExp(RegexConstants.EMAIL_REGEX);
    return regex.test(email.trim());
  }
  
  /**
   * 验证姓名
   * @param name 姓名
   * @param type 姓名类型（chinese | english | mixed）
   * @returns 是否有效
   */
  static validateName(name: string, type: 'chinese' | 'english' | 'mixed' = 'mixed'): boolean {
    if (!name || name.trim() === '') {
      return false;
    }
    
    const trimmedName = name.trim();
    
    switch (type) {
      case 'chinese': {
        const regex = new RegExp(RegexConstants.CHINESE_NAME_REGEX);
        return regex.test(trimmedName);
      }
      case 'english': {
        const regex = new RegExp(RegexConstants.ENGLISH_NAME_REGEX);
        return regex.test(trimmedName);
      }
      case 'mixed':
      default: {
        const regex = new RegExp(RegexConstants.MIXED_NAME_REGEX);
        return regex.test(trimmedName);
      }
    }
  }
  
  /**
   * 验证日期格式
   * @param date 日期字符串
   * @param format 期望格式（目前只支持YYYY-MM-DD）
   * @returns 是否有效
   */
  static validateDate(date: string, format: string = 'YYYY-MM-DD'): boolean {
    if (!date || date.trim() === '') {
      return false;
    }
    
    // 验证格式
    if (format === 'YYYY-MM-DD') {
      const regex = new RegExp(RegexConstants.DATE_REGEX);
      if (!regex.test(date)) {
        return false;
      }
      
      // 验证日期是否存在
      const parts = date.split('-');
      const year = parseInt(parts[0], 10);
      const month = parseInt(parts[1], 10);
      const day = parseInt(parts[2], 10);
      
      const dateObj = new Date(year, month - 1, day);
      return dateObj.getFullYear() === year &&
             dateObj.getMonth() === month - 1 &&
             dateObj.getDate() === day;
    }
    
    return false;
  }
  
  /**
   * 验证时间格式
   * @param time 时间字符串（HH:MM格式）
   * @returns 是否有效
   */
  static validateTime(time: string): boolean {
    if (!time || time.trim() === '') {
      return false;
    }
    
    const regex = new RegExp(RegexConstants.TIME_REGEX);
    return regex.test(time.trim());
  }
  
  /**
   * 验证URL
   * @param url URL字符串
   * @returns 是否有效
   */
  static validateURL(url: string): boolean {
    if (!url || url.trim() === '') {
      return false;
    }
    
    // 使用正则表达式验证URL格式，避免使用原生URL类
    const regex = new RegExp(RegexConstants.URL_REGEX);
    return regex.test(url);
  }
  
  /**
   * 验证版本号
   * @param version 版本号字符串
   * @returns 是否有效
   */
  static validateVersion(version: string): boolean {
    if (!version || version.trim() === '') {
      return false;
    }
    
    const regex = new RegExp(RegexConstants.VERSION_REGEX);
    return regex.test(version.trim());
  }
  
  /**
   * 验证字符串长度
   * @param str 字符串
   * @param minLength 最小长度
   * @param maxLength 最大长度
   * @returns 验证结果
   */
  static validateStringLength(str: string, minLength: number = 0, maxLength: number = Infinity): ValidationResult {
    const errors: string[] = [];
    
    if (!str) {
      if (minLength > 0) {
        errors.push(`内容不能为空`);
      }
      return { isValid: errors.length === 0, errors };
    }
    
    const length = str.trim().length;
    
    if (length < minLength) {
      errors.push(`内容长度不能少于${minLength}个字符`);
    }
    
    if (length > maxLength) {
      errors.push(`内容长度不能超过${maxLength}个字符`);
    }
    
    return {
      isValid: errors.length === 0,
      errors
    };
  }
  
  /**
   * 验证数字范围
   * @param num 数字
   * @param min 最小值
   * @param max 最大值
   * @returns 验证结果
   */
  static validateNumberRange(num: number, min: number = -Infinity, max: number = Infinity): ValidationResult {
    const errors: string[] = [];
    
    if (isNaN(num)) {
      errors.push('必须是有效数字');
      return { isValid: false, errors };
    }
    
    if (num < min) {
      errors.push(`数值不能小于${min}`);
    }
    
    if (num > max) {
      errors.push(`数值不能大于${max}`);
    }
    
    return {
      isValid: errors.length === 0,
      errors
    };
  }
  
  /**
   * 验证数组长度
   * @param arr 数组
   * @param minLength 最小长度
   * @param maxLength 最大长度
   * @returns 验证结果
   */
  static validateArrayLength<T>(arr: T[], minLength: number = 0, maxLength: number = Infinity): ValidationResult {
    const errors: string[] = [];
    
    if (!Array.isArray(arr)) {
      errors.push('必须是数组类型');
      return { isValid: false, errors };
    }
    
    const length = arr.length;
    
    if (length < minLength) {
      errors.push(`数组长度不能少于${minLength}`);
    }
    
    if (length > maxLength) {
      errors.push(`数组长度不能超过${maxLength}`);
    }
    
    return {
      isValid: errors.length === 0,
      errors
    };
  }
  
  /**
   * 验证对象属性
   * @param obj 对象
   * @param requiredProps 必需属性列表
   * @returns 验证结果
   */
  static validateRequiredProperties(obj: Object, requiredProps: string[]): ValidationResult {
    const errors: string[] = [];
    
    if (!obj || typeof obj !== 'object') {
      errors.push('必须是对象类型');
      return { isValid: false, errors };
    }
    
    for (const prop of requiredProps) {
      const objectKeys = Object.keys(obj);
      if (!objectKeys.includes(prop)) {
        errors.push(`缺少必需属性: ${prop}`);
      }
    }
    
    return {
      isValid: errors.length === 0,
      errors
    };
  }
  
  /**
   * 验证文件大小
   * @param fileSize 文件大小（字节）
   * @param maxSize 最大大小（字节）
   * @returns 验证结果
   */
  static validateFileSize(fileSize: number, maxSize: number): ValidationResult {
    const errors: string[] = [];
    
    if (fileSize <= 0) {
      errors.push('文件大小无效');
    } else if (fileSize > maxSize) {
      const maxSizeMB = Math.round(maxSize / (1024 * 1024) * 100) / 100;
      errors.push(`文件大小不能超过${maxSizeMB}MB`);
    }
    
    return {
      isValid: errors.length === 0,
      errors
    };
  }
  
  /**
   * 验证文件类型
   * @param fileName 文件名
   * @param allowedExtensions 允许的扩展名列表
   * @returns 验证结果
   */
  static validateFileType(fileName: string, allowedExtensions: string[]): ValidationResult {
    const errors: string[] = [];
    
    if (!fileName || fileName.trim() === '') {
      errors.push('文件名不能为空');
      return { isValid: false, errors };
    }
    
    const extension = fileName.toLowerCase().substring(fileName.lastIndexOf('.'));
    const normalizedExtensions = allowedExtensions.map(ext => ext.toLowerCase());
    
    if (!normalizedExtensions.includes(extension)) {
      errors.push(`不支持的文件类型，支持的格式：${allowedExtensions.join(', ')}`);
    }
    
    return {
      isValid: errors.length === 0,
      errors
    };
  }
  
  /**
   * 验证密码强度
   * @param password 密码
   * @param minLength 最小长度
   * @param requireUppercase 是否需要大写字母
   * @param requireLowercase 是否需要小写字母
   * @param requireNumbers 是否需要数字
   * @param requireSpecialChars 是否需要特殊字符
   * @returns 验证结果
   */
  static validatePassword(
    password: string,
    minLength: number = 8,
    requireUppercase: boolean = true,
    requireLowercase: boolean = true,
    requireNumbers: boolean = true,
    requireSpecialChars: boolean = false
  ): ValidationResult {
    const errors: string[] = [];
    
    if (!password) {
      errors.push('密码不能为空');
      return { isValid: false, errors };
    }
    
    if (password.length < minLength) {
      errors.push(`密码长度不能少于${minLength}位`);
    }
    
    if (requireUppercase && !/[A-Z]/.test(password)) {
      errors.push('密码必须包含大写字母');
    }
    
    if (requireLowercase && !/[a-z]/.test(password)) {
      errors.push('密码必须包含小写字母');
    }
    
    if (requireNumbers && !/\d/.test(password)) {
      errors.push('密码必须包含数字');
    }
    
    if (requireSpecialChars && !/[!@#$%^&*()_+\-=\[\]{};':"\\|,.<>\/?]/.test(password)) {
      errors.push('密码必须包含特殊字符');
    }
    
    return {
      isValid: errors.length === 0,
      errors
    };
  }
  
  /**
   * 验证年龄
   * @param age 年龄
   * @param minAge 最小年龄
   * @param maxAge 最大年龄
   * @returns 验证结果
   */
  static validateAge(age: number, minAge: number = 0, maxAge: number = 150): ValidationResult {
    const errors: string[] = [];
    
    if (!Number.isInteger(age) || age < 0) {
      errors.push('年龄必须是非负整数');
    } else {
      if (age < minAge) {
        errors.push(`年龄不能小于${minAge}岁`);
      }
      
      if (age > maxAge) {
        errors.push(`年龄不能大于${maxAge}岁`);
      }
    }
    
    return {
      isValid: errors.length === 0,
      errors
    };
  }
  
  /**
   * 验证生日日期
   * @param birthDate 生日日期
   * @param minYear 最早年份
   * @param maxYear 最晚年份
   * @returns 验证结果
   */
  static validateBirthDate(birthDate: string, minYear: number = 1900, maxYear: number = new Date().getFullYear()): ValidationResult {
    const errors: string[] = [];
    
    // 验证日期格式
    if (!ValidationUtils.validateDate(birthDate)) {
      errors.push('生日日期格式不正确');
      return { isValid: false, errors };
    }
    
    const date = new Date(birthDate);
    const year = date.getFullYear();
    const today = new Date();
    
    // 验证年份范围
    if (year < minYear) {
      errors.push(`生日年份不能早于${minYear}年`);
    }
    
    if (year > maxYear) {
      errors.push(`生日年份不能晚于${maxYear}年`);
    }
    
    // 验证不能是未来日期
    if (date > today) {
      errors.push('生日不能是未来日期');
    }
    
    return {
      isValid: errors.length === 0,
      errors
    };
  }
  
  /**
   * 批量验证
   * @param validators 验证器数组
   * @returns 合并的验证结果
   */
  static batchValidate(validators: Array<() => ValidationResult>): ValidationResult {
    const allErrors: string[] = [];
    const allWarnings: string[] = [];
    
    for (const validator of validators) {
      const result = validator();
      if (!result.isValid) {
        allErrors.push(...result.errors);
      }
      if (result.warnings) {
        allWarnings.push(...result.warnings);
      }
    }
    
    return {
      isValid: allErrors.length === 0,
      errors: allErrors,
      warnings: allWarnings.length > 0 ? allWarnings : undefined
    };
  }
  
  /**
   * 清理输入字符串（去除危险字符）
   * @param input 输入字符串
   * @returns 清理后的字符串
   */
  static sanitizeInput(input: string): string {
    if (!input) return '';
    
    return input
      .trim()
      .replace(/<script\b[^<]*(?:(?!<\/script>)<[^<]*)*<\/script>/gi, '') // 移除script标签
      .replace(/[<>&"']/g, (match) => { // 转义HTML特殊字符
        if (match === '<') return '&lt;';
        if (match === '>') return '&gt;';
        if (match === '&') return '&amp;';
        if (match === '"') return '&quot;';
        if (match === "'") return '&#x27;';
        return match;
      });
  }
  
  /**
   * 验证JSON字符串
   * @param jsonString JSON字符串
   * @returns 验证结果
   */
  static validateJSON(jsonString: string): ValidationResult {
    const errors: string[] = [];
    
    if (!jsonString || jsonString.trim() === '') {
      errors.push('JSON字符串不能为空');
      return { isValid: false, errors };
    }
    
    try {
      JSON.parse(jsonString);
    } catch (error) {
      errors.push('JSON格式不正确');
      return { isValid: false, errors };
    }
    
    return {
      isValid: true,
      errors: []
    };
  }
}