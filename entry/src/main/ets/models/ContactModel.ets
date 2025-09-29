/**
 * 联系人数据模型
 * 封装联系人数据的业务逻辑和数据操作
 */

import { Contact, BirthdayInfo, CreateContactParams, UpdateContactParams, ContactValidationRules } from '../common/types/ContactTypes';
import { RelationType, Gender, ValidationResult } from '../common/types/CommonTypes';
import { DateUtils } from '../common/utils/DateUtils';
import { LunarUtils } from '../common/utils/LunarUtils';
import { ValidationUtils } from '../common/utils/ValidationUtils';
import { LunarCalendar } from '../common/utils/LunarCalendar';

interface BirthdayInput {
  date: string;
  isLunar: boolean;
}


export class ContactModel {
  private contact: Contact;

  constructor(contact: Contact) {
    this.contact = contact;
  }

  // 静态方法：创建联系人
  static create(params: CreateContactParams): Contact {
    const now = new Date().toISOString();
    const id = ContactModel.generateId();
    
    const birthdayInfo = ContactModel.createBirthdayInfo(params.birthday);
    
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

  // 辅助方法：复制社交媒体对象
  private copySocialMedia(socialMedia: Map<string, string>): Map<string, string> {
    const copy = new Map<string, string>();
    socialMedia.forEach((value, key) => {
      copy.set(key, value);
    });
    return copy;
  }

  // 静态方法：创建生日信息
  private static createBirthdayInfo(birthday: BirthdayInfo): BirthdayInfo {
    const birthdayInfo: BirthdayInfo = {
      date: birthday.date,
      isLunar: birthday.isLunar,
      year: birthday.year,
      month: birthday.month,
      day: birthday.day
    };

    if (birthday.isLunar) {
      // 农历生日处理
      birthdayInfo.lunarDate = birthday.date;
      if (birthday.year) {
        // 如果有年份，使用LunarCalendar转换为公历
        try {
          const solarDate = LunarCalendar.lunarToSolar(birthday.year, birthday.month, birthday.day);
          if (solarDate) {
            birthdayInfo.date = `${solarDate.year}-${solarDate.month.toString().padStart(2, '0')}-${solarDate.day.toString().padStart(2, '0')}`;
          }
        } catch (error) {
          // 转换失败，保持原日期
          birthdayInfo.date = birthday.date;
        }
      }
    } else {
      // 公历生日
      if (birthday.year) {
        birthdayInfo.date = `${birthday.year}-${birthday.month.toString().padStart(2, '0')}-${birthday.day.toString().padStart(2, '0')}`;
      } else {
        birthdayInfo.date = `${birthday.month.toString().padStart(2, '0')}-${birthday.day.toString().padStart(2, '0')}`;
      }
    }

    // 计算年龄（只有在有年份的情况下）
    if (birthday.year && !birthday.isLunar) {
      const birthDateObj = new Date(birthdayInfo.date);
      birthdayInfo.age = DateUtils.calculateAge(birthDateObj);
    } else if (birthday.age) {
      // 对于农历生日或用户提供的年龄
      birthdayInfo.age = birthday.age;
    }

    // 计算下次生日和倒计时
    const birthDateObj = new Date(birthdayInfo.date);
    const nextBirthday = DateUtils.getNextBirthday(birthDateObj);
    const daysUntil = DateUtils.getDaysUntilBirthday(birthDateObj);

    birthdayInfo.nextBirthday = nextBirthday.toISOString();
    birthdayInfo.daysUntilBirthday = daysUntil;

    return birthdayInfo;
  }

  // 获取联系人信息
  getContact(): Contact {
    return {
      id: this.contact.id,
      name: this.contact.name,
      avatar: this.contact.avatar,
      phone: this.contact.phone,
      email: this.contact.email,
      relation: this.contact.relation,
      gender: this.contact.gender,
      tags: this.contact.tags.slice(),
      notes: this.contact.notes,
      birthday: {
        date: this.contact.birthday.date,
        isLunar: this.contact.birthday.isLunar,
        lunarDate: this.contact.birthday.lunarDate,
        year: this.contact.birthday.year,
        month: this.contact.birthday.month,
        day: this.contact.birthday.day,
        age: this.contact.birthday.age,
        nextBirthday: this.contact.birthday.nextBirthday,
        daysUntilBirthday: this.contact.birthday.daysUntilBirthday
      },
      intimacyLevel: this.contact.intimacyLevel,
      isFavorite: this.contact.isFavorite,
      lastContactDate: this.contact.lastContactDate,
      createdAt: this.contact.createdAt,
      updatedAt: this.contact.updatedAt,
      // 扩展属性
      interests: this.contact.interests ? this.contact.interests.slice() : undefined,
      dislikes: this.contact.dislikes ? this.contact.dislikes.slice() : undefined,
      favoriteFoods: this.contact.favoriteFoods ? this.contact.favoriteFoods.slice() : undefined,
      taboos: this.contact.taboos ? this.contact.taboos.slice() : undefined,
      occupation: this.contact.occupation,
      company: this.contact.company,
      department: this.contact.department,
      position: this.contact.position,
      address: this.contact.address,
      socialMedia: this.contact.socialMedia ? this.copySocialMedia(this.contact.socialMedia) : undefined,
      customAttributes: this.contact.customAttributes ? this.contact.customAttributes.slice() : undefined
    };
  }

  // 更新联系人信息
  update(params: UpdateContactParams): Contact {
    const updatedContact: Contact = {
      id: this.contact.id,
      name: this.contact.name,
      avatar: this.contact.avatar,
      phone: this.contact.phone,
      email: this.contact.email,
      relation: this.contact.relation,
      gender: this.contact.gender,
      tags: this.contact.tags.slice(),
      notes: this.contact.notes,
      birthday: this.contact.birthday,
      intimacyLevel: this.contact.intimacyLevel,
      isFavorite: this.contact.isFavorite,
      lastContactDate: this.contact.lastContactDate,
      createdAt: this.contact.createdAt,
      updatedAt: this.contact.updatedAt
    };
    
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
      updatedContact.tags = params.tags.slice();
    }
    
    if (params.notes !== undefined) {
      updatedContact.notes = params.notes?.trim();
    }
    
    if (params.intimacyLevel !== undefined) {
      updatedContact.intimacyLevel = params.intimacyLevel;
    }

    // 如果生日信息更新，重新计算相关信息
    if (params.birthday) {
      updatedContact.birthday = params.birthday;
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
      date: birthday.date,
      isLunar: birthday.isLunar,
      year: birthday.year,
      month: birthday.month,
      day: birthday.day,
      age: birthday.age,
      lunarDate: birthday.lunarDate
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
    const rules = ContactModel.getValidationRules();

    // 验证姓名
    if (data.name !== undefined) {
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
      const birthdayDate = typeof data.birthday === 'string' ? data.birthday : data.birthday.date;
      
      // 解析日期字符串并验证
      const dateMatch = birthdayDate.match(/^(\d{4})-(\d{2})-(\d{2})$/);
      if (!dateMatch) {
        errors.push('生日日期格式不正确，应为YYYY-MM-DD格式');
      } else {
        const year = parseInt(dateMatch[1], 10);
        const month = parseInt(dateMatch[2], 10);
        const day = parseInt(dateMatch[3], 10);
        
        if (!DateUtils.isValidDate(year, month, day)) {
          errors.push('生日日期不是有效日期');
        } else {
          const date = new Date(year, month - 1, day);
          const minDateStr = rules.birthday.minDate || '1900-01-01';
          const maxDateStr = rules.birthday.maxDate || new Date().toISOString().split('T')[0];
          const minDate = new Date(minDateStr);
          const maxDate = new Date(maxDateStr);
          
          if (date < minDate) {
            errors.push(`生日不能早于${minDateStr}`);
          }
          if (date > maxDate) {
            errors.push(`生日不能晚于${maxDateStr}`);
          }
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
    const relation = this.contact.relation;
    if (relation === RelationType.FAMILY) return '家人';
    if (relation === RelationType.FRIEND) return '朋友';
    if (relation === RelationType.COLLEAGUE) return '同事';
    if (relation === RelationType.OTHER) return '其他';
    return '未知';
  }

  // 获取性别显示文本
  getGenderText(): string {
    const gender = this.contact.gender;
    if (gender === Gender.MALE) return '男';
    if (gender === Gender.FEMALE) return '女';
    if (gender === Gender.UNKNOWN) return '未知';
    return '未知';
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
        const birthdayDate = new Date(nextBirthday);
        return DateUtils.formatDate(birthdayDate, 'MM月DD日');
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
    const birthdayDate = new Date(birthday.date);
    let text = DateUtils.formatDate(birthdayDate, 'MM月DD日');
    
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