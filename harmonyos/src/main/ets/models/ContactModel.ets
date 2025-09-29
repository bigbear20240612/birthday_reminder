/**
 * 联系人数据模型
 * 封装联系人数据的业务逻辑和数据操作
 */

import { Contact, BirthdayInfo, CreateContactParams, UpdateContactParams, ContactValidationRules } from '../common/types/ContactTypes';
import { RelationType, Gender, ValidationResult } from '../common/types/CommonTypes';
import { DateUtils } from '../common/utils/DateUtils';
import { LunarUtils } from '../common/utils/LunarUtils';
import { ValidationUtils } from '../common/utils/ValidationUtils';

export class ContactModel {
  private contact: Contact;

  constructor(contact: Contact) {
    this.contact = contact;
  }

  // 静态方法：创建联系人
  static create(params: CreateContactParams): Contact {
    const now = new Date().toISOString();
    const id = this.generateId();
    
    const birthdayInfo = this.createBirthdayInfo(params.birthday);
    
    const contact: Contact = {
      id,
      name: params.name.trim(),
      avatar: params.avatar,
      phone: params.phone?.trim(),
      email: params.email?.trim(),
      relation: params.relation,
      gender: params.gender || Gender.UNKNOWN,
      tags: params.tags || [],
      notes: params.notes?.trim(),
      birthday: birthdayInfo,
      intimacyLevel: params.intimacyLevel || 3,
      isFavorite: false,
      createdAt: now,
      updatedAt: now
    };

    return contact;
  }

  // 静态方法：生成唯一ID
  private static generateId(): string {
    return `contact_${Date.now()}_${Math.random().toString(36).substr(2, 9)}`;
  }

  // 静态方法：创建生日信息
  private static createBirthdayInfo(birthday: { date: string; isLunar: boolean }): BirthdayInfo {
    const birthdayInfo: BirthdayInfo = {
      date: birthday.date,
      isLunar: birthday.isLunar
    };

    if (birthday.isLunar) {
      // 农历生日处理
      birthdayInfo.lunarDate = birthday.date;
      // 转换为公历日期用于计算
      const solarDate = LunarUtils.lunarToSolar(birthday.date);
      if (solarDate) {
        birthdayInfo.date = solarDate;
      }
    }

    // 计算年龄和下次生日
    const age = DateUtils.calculateAge(birthdayInfo.date);
    const nextBirthday = DateUtils.getNextBirthday(birthdayInfo.date, birthday.isLunar);
    const daysUntil = DateUtils.getDaysUntilBirthday(birthdayInfo.date, birthday.isLunar);

    birthdayInfo.age = age;
    birthdayInfo.nextBirthday = nextBirthday;
    birthdayInfo.daysUntilBirthday = daysUntil;

    return birthdayInfo;
  }

  // 获取联系人信息
  getContact(): Contact {
    return { ...this.contact };
  }

  // 更新联系人信息
  update(params: UpdateContactParams): Contact {
    const updatedContact = { ...this.contact };
    
    if (params.name !== undefined) {
      updatedContact.name = params.name.trim();
    }
    
    if (params.phone !== undefined) {
      updatedContact.phone = params.phone?.trim();
    }
    
    if (params.email !== undefined) {
      updatedContact.email = params.email?.trim();
    }
    
    if (params.relation !== undefined) {
      updatedContact.relation = params.relation;
    }
    
    if (params.gender !== undefined) {
      updatedContact.gender = params.gender;
    }
    
    if (params.avatar !== undefined) {
      updatedContact.avatar = params.avatar;
    }
    
    if (params.tags !== undefined) {
      updatedContact.tags = [...params.tags];
    }
    
    if (params.notes !== undefined) {
      updatedContact.notes = params.notes?.trim();
    }
    
    if (params.intimacyLevel !== undefined) {
      updatedContact.intimacyLevel = params.intimacyLevel;
    }

    // 如果生日信息更新，重新计算相关信息
    if (params.birthday) {
      updatedContact.birthday = ContactModel.createBirthdayInfo(params.birthday);
    }
    
    updatedContact.updatedAt = new Date().toISOString();
    
    this.contact = updatedContact;
    return this.getContact();
  }

  // 切换收藏状态
  toggleFavorite(): Contact {
    this.contact.isFavorite = !this.contact.isFavorite;
    this.contact.updatedAt = new Date().toISOString();
    return this.getContact();
  }

  // 添加标签
  addTag(tag: string): Contact {
    const trimmedTag = tag.trim();
    if (trimmedTag && !this.contact.tags.includes(trimmedTag)) {
      this.contact.tags.push(trimmedTag);
      this.contact.updatedAt = new Date().toISOString();
    }
    return this.getContact();
  }

  // 移除标签
  removeTag(tag: string): Contact {
    const index = this.contact.tags.indexOf(tag);
    if (index > -1) {
      this.contact.tags.splice(index, 1);
      this.contact.updatedAt = new Date().toISOString();
    }
    return this.getContact();
  }

  // 更新亲密度
  updateIntimacyLevel(level: number): Contact {
    if (level >= 1 && level <= 5) {
      this.contact.intimacyLevel = level;
      this.contact.updatedAt = new Date().toISOString();
    }
    return this.getContact();
  }

  // 更新最后联系日期
  updateLastContactDate(): Contact {
    this.contact.lastContactDate = new Date().toISOString();
    this.contact.updatedAt = new Date().toISOString();
    return this.getContact();
  }

  // 刷新生日信息（用于定期更新年龄和倒计时）
  refreshBirthdayInfo(): Contact {
    const birthday = this.contact.birthday;
    const refreshedInfo = ContactModel.createBirthdayInfo({
      date: birthday.isLunar ? birthday.lunarDate! : birthday.date,
      isLunar: birthday.isLunar
    });
    
    this.contact.birthday = refreshedInfo;
    this.contact.updatedAt = new Date().toISOString();
    return this.getContact();
  }

  // 静态方法：验证联系人数据
  static validate(data: CreateContactParams | UpdateContactParams): ValidationResult {
    const errors: string[] = [];
    const warnings: string[] = [];

    // 获取验证规则
    const rules = this.getValidationRules();

    // 验证姓名
    if ('name' in data && data.name !== undefined) {
      if (!data.name || data.name.trim().length === 0) {
        if (rules.name.required) {
          errors.push('姓名不能为空');
        }
      } else {
        const name = data.name.trim();
        if (name.length < rules.name.minLength) {
          errors.push(`姓名至少需要${rules.name.minLength}个字符`);
        }
        if (name.length > rules.name.maxLength) {
          errors.push(`姓名不能超过${rules.name.maxLength}个字符`);
        }
        if (rules.name.pattern && !rules.name.pattern.test(name)) {
          errors.push('姓名包含无效字符');
        }
      }
    }

    // 验证手机号
    if (data.phone) {
      if (!ValidationUtils.validatePhone(data.phone)) {
        errors.push('手机号格式不正确');
      }
    }

    // 验证邮箱
    if (data.email) {
      if (!ValidationUtils.validateEmail(data.email)) {
        errors.push('邮箱格式不正确');
      }
    }

    // 验证生日
    if (data.birthday) {
      if (!DateUtils.isValidDate(data.birthday.date)) {
        errors.push('生日日期格式不正确');
      } else {
        const date = new Date(data.birthday.date);
        const minDate = rules.birthday.minDate ? new Date(rules.birthday.minDate) : new Date('1900-01-01');
        const maxDate = rules.birthday.maxDate ? new Date(rules.birthday.maxDate) : new Date();
        
        if (date < minDate) {
          errors.push(`生日不能早于${rules.birthday.minDate}`);
        }
        if (date > maxDate) {
          errors.push(`生日不能晚于${rules.birthday.maxDate}`);
        }
      }
    }

    // 验证亲密度
    if (data.intimacyLevel !== undefined) {
      if (data.intimacyLevel < rules.intimacyLevel.min || data.intimacyLevel > rules.intimacyLevel.max) {
        errors.push(`亲密度必须在${rules.intimacyLevel.min}-${rules.intimacyLevel.max}之间`);
      }
    }

    // 验证标签
    if (data.tags) {
      if (data.tags.length > rules.tags.maxCount) {
        errors.push(`标签数量不能超过${rules.tags.maxCount}个`);
      }
      
      for (const tag of data.tags) {
        if (tag.length > rules.tags.maxLength) {
          errors.push(`标签"${tag}"长度不能超过${rules.tags.maxLength}个字符`);
        }
      }
    }

    return {
      isValid: errors.length === 0,
      errors,
      warnings
    };
  }

  // 静态方法：获取验证规则
  private static getValidationRules(): ContactValidationRules {
    return {
      name: {
        required: true,
        minLength: 1,
        maxLength: 50,
        pattern: /^[\u4e00-\u9fa5a-zA-Z\s]+$/
      },
      phone: {
        pattern: /^1[3-9]\d{9}$/,
        required: false
      },
      email: {
        pattern: /^[^\s@]+@[^\s@]+\.[^\s@]+$/,
        required: false
      },
      birthday: {
        required: true,
        minDate: '1900-01-01',
        maxDate: new Date().toISOString().split('T')[0]
      },
      intimacyLevel: {
        min: 1,
        max: 5,
        default: 3
      },
      tags: {
        maxCount: 10,
        maxLength: 20
      }
    };
  }

  // 获取显示名称
  getDisplayName(): string {
    return this.contact.name;
  }

  // 获取头像URL或默认头像
  getAvatarUrl(): string {
    if (this.contact.avatar) {
      return this.contact.avatar;
    }
    
    // 根据性别返回默认头像
    switch (this.contact.gender) {
      case Gender.MALE:
        return 'assets/images/default_male_avatar.png';
      case Gender.FEMALE:
        return 'assets/images/default_female_avatar.png';
      default:
        return 'assets/images/default_avatar.png';
    }
  }

  // 获取关系类型显示文本
  getRelationText(): string {
    const relationMap = {
      [RelationType.FAMILY]: '家人',
      [RelationType.FRIEND]: '朋友',
      [RelationType.COLLEAGUE]: '同事',
      [RelationType.OTHER]: '其他'
    };
    
    return relationMap[this.contact.relation] || '未知';
  }

  // 获取性别显示文本
  getGenderText(): string {
    const genderMap = {
      [Gender.MALE]: '男',
      [Gender.FEMALE]: '女',
      [Gender.UNKNOWN]: '未知'
    };
    
    return genderMap[this.contact.gender] || '未知';
  }

  // 是否为今日生日
  isBirthdayToday(): boolean {
    return this.contact.birthday.daysUntilBirthday === 0;
  }

  // 是否为即将到来的生日（7天内）
  isUpcomingBirthday(days: number = 7): boolean {
    const daysUntil = this.contact.birthday.daysUntilBirthday || 365;
    return daysUntil > 0 && daysUntil <= days;
  }

  // 获取生日倒计时文本
  getBirthdayCountdownText(): string {
    const days = this.contact.birthday.daysUntilBirthday || 0;
    
    if (days === 0) {
      return '今天生日';
    } else if (days === 1) {
      return '明天生日';
    } else if (days <= 7) {
      return `${days}天后生日`;
    } else if (days <= 30) {
      return `${days}天后生日`;
    } else {
      const nextBirthday = this.contact.birthday.nextBirthday;
      if (nextBirthday) {
        return DateUtils.formatDate(nextBirthday, 'MM月DD日');
      }
      return '';
    }
  }

  // 获取年龄显示文本
  getAgeText(): string {
    if (this.contact.birthday.age !== undefined) {
      return `${this.contact.birthday.age}岁`;
    }
    return '';
  }

  // 获取生日显示文本
  getBirthdayText(): string {
    const birthday = this.contact.birthday;
    let text = DateUtils.formatDate(birthday.date, 'MM月DD日');
    
    if (birthday.isLunar && birthday.lunarDate) {
      const lunarText = LunarUtils.formatLunarDate(birthday.lunarDate);
      text += ` (农历${lunarText})`;
    }
    
    return text;
  }

  // 转换为JSON对象
  toJSON(): Contact {
    return this.getContact();
  }

  // 从JSON对象创建实例
  static fromJSON(json: Contact): ContactModel {
    return new ContactModel(json);
  }
}