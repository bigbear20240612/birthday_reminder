/**
 * 联系人编辑页面
 * 支持添加和编辑联系人，包含完整的属性录入功能
 */

import { router } from '@kit.ArkUI';
import { hilog } from '@kit.PerformanceAnalysisKit';
import { LogConstants } from '../../common/constants/AppConstants';
import { 
  Contact, 
  CreateContactParams, 
  UpdateContactParams, 
  BirthdayInfo,
  CustomAttribute,
  ExtendedContactInfo 
} from '../../common/types/ContactTypes';
import { RelationType, Gender } from '../../common/types/CommonTypes';
import { DatabaseService } from '../../services/database/DatabaseService';
import { ContactEntity } from '../../common/database/DatabaseSchema';
import { LunarCalendar } from '../../common/utils/LunarCalendar';

// SelectOption接口定义
interface SelectOptionItem {
  value: ResourceStr;
  text: ResourceStr;
}

@Entry
@Component
struct ContactEditPage {
  @State isEditMode: boolean = false;
  @State contactId: string = '';
  @State isLoading: boolean = false;
  @State isSaving: boolean = false;
  
  // 基本信息
  @State name: string = '';
  @State relation: RelationType = RelationType.FRIEND;
  @State gender: Gender = Gender.UNKNOWN;
  @State phone: string = '';
  @State email: string = '';
  @State avatar: string = '';
  @State notes: string = '';
  @State intimacyLevel: number = 3;
  @State tags: string[] = [];
  
  // 生日信息
  @State birthdayType: 'solar' | 'lunar' = 'solar';
  @State hasYear: boolean = true;
  @State birthdayYear: number = new Date().getFullYear();
  @State birthdayMonth: number = new Date().getMonth() + 1;
  @State birthdayDay: number = new Date().getDate();
  @State lunarMonth: number = 1;
  @State lunarDay: number = 1;
  @State age: number = 0;
  
  // 扩展信息
  @State interests: string[] = [];
  @State dislikes: string[] = [];
  @State favoriteFoods: string[] = [];
  @State taboos: string[] = [];
  @State occupation: string = '';
  @State company: string = '';
  @State department: string = '';
  @State positionField: string = '';
  @State address: string = '';
  @State socialMedia: Map<string, string> = new Map();
  @State customAttributes: CustomAttribute[] = [];
  
  // UI状态
  @State showAdvancedOptions: boolean = false;
  @State newTagText: string = '';
  @State newInterestText: string = '';
  @State newCustomAttrName: string = '';
  @State newCustomAttrValue: string = '';
  @State selectedSocialPlatform: string = '';
  @State socialMediaValue: string = '';
  
  private databaseService = DatabaseService.getInstance();
  
  // 辅助方法：复制社交媒体对象
  private copySocialMediaObject(socialMedia: Map<string, string>): Map<string, string> {
    const copy = new Map<string, string>();
    socialMedia.forEach((value, key) => {
      copy.set(key, value);
    });
    return copy;
  }
  
  aboutToAppear() {
    const params = router.getParams() as Record<string, string>;
    if (params && params.contactId) {
      this.contactId = params.contactId;
      this.isEditMode = true;
      this.loadContact();
    }
    hilog.info(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, 
      `ContactEditPage opened in ${this.isEditMode ? 'edit' : 'add'} mode`);
  }
  
  /**
   * 加载联系人数据
   */
  private async loadContact() {
    try {
      this.isLoading = true;
      // 等待数据库初始化
      if (!this.databaseService.isDbInitialized()) {
        let waitCount = 0;
        while (!this.databaseService.isDbInitialized() && waitCount < 50) {
          await new Promise<void>((resolve: () => void) => setTimeout(resolve, 100));
          waitCount++;
        }
      }
      const dbContact = await this.databaseService.getContactById(Number(this.contactId));
      let contact: Contact | null = null;
      if (dbContact) {
        contact = this.convertDbContactToPageContact(dbContact);
      }
      if (contact) {
        this.fillFormWithContact(contact);
      }
    } catch (error) {
      hilog.error(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, `Failed to load contact: ${error}`);
    } finally {
      this.isLoading = false;
    }
  }
  
  /**
   * 用联系人数据填充表单
   */
  private fillFormWithContact(contact: Contact) {
    this.name = contact.name;
    this.relation = contact.relation;
    this.gender = contact.gender;
    this.phone = contact.phone || '';
    this.email = contact.email || '';
    this.avatar = contact.avatar || '';
    this.notes = contact.notes || '';
    this.intimacyLevel = contact.intimacyLevel;
    this.tags = [...contact.tags];
    
    // 生日信息
    const birthday = contact.birthday;
    this.birthdayType = birthday.isLunar ? 'lunar' : 'solar';
    this.hasYear = birthday.year !== undefined;
    if (birthday.year) this.birthdayYear = birthday.year;

    if (birthday.isLunar) {
      this.lunarMonth = birthday.month;
      this.lunarDay = birthday.day;
    } else {
      this.birthdayMonth = birthday.month;
      this.birthdayDay = birthday.day;
    }

    if (birthday.age) this.age = birthday.age;
    
    // 扩展信息
    this.interests = contact.interests ? [...contact.interests] : [];
    this.dislikes = contact.dislikes ? [...contact.dislikes] : [];
    this.favoriteFoods = contact.favoriteFoods ? [...contact.favoriteFoods] : [];
    this.taboos = contact.taboos ? [...contact.taboos] : [];
    this.occupation = contact.occupation || '';
    this.company = contact.company || '';
    this.department = contact.department || '';
    this.positionField = contact.position || '';
    this.address = contact.address || '';
    this.socialMedia = contact.socialMedia ? this.copySocialMediaObject(contact.socialMedia) : new Map();
    this.customAttributes = contact.customAttributes ? [...contact.customAttributes] : [];
  }
  
  /**
   * 保存联系人
   */
  private async saveContact() {
    hilog.info(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, 'saveContact called');
    // 表单验证
    if (!this.validateForm()) {
      hilog.error(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, 'Form validation failed');
      return;
    }
    hilog.info(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, 'Form validation passed');
    
    try {
      this.isSaving = true;
      
      const birthdayInfo = this.createBirthdayInfo();
      const extendedInfo: ExtendedContactInfo = {
        interests: this.interests.length > 0 ? this.interests : undefined,
        dislikes: this.dislikes.length > 0 ? this.dislikes : undefined,
        favoriteFoods: this.favoriteFoods.length > 0 ? this.favoriteFoods : undefined,
        taboos: this.taboos.length > 0 ? this.taboos : undefined,
        occupation: this.occupation || undefined,
        company: this.company || undefined,
        department: this.department || undefined,
        position: this.positionField || undefined,
        address: this.address || undefined,
        socialMedia: this.socialMedia.size > 0 ? this.socialMedia : undefined,
        customAttributes: this.customAttributes.length > 0 ? this.customAttributes : undefined
      };
      
      if (this.isEditMode) {
        const updateParams: UpdateContactParams = {
          name: this.name,
          relation: this.relation,
          gender: this.gender,
          phone: this.phone || undefined,
          email: this.email || undefined,
          avatar: this.avatar || undefined,
          tags: this.tags,
          notes: this.notes || undefined,
          birthday: birthdayInfo,
          intimacyLevel: this.intimacyLevel
        };
        // 更新数据库中的联系人
        const updateEntity: Partial<ContactEntity> = this.convertPageContactToDbContact(updateParams);
        await this.databaseService.updateContact(Number(this.contactId), updateEntity);
      } else {
        const createParams: CreateContactParams = {
          name: this.name,
          relation: this.relation,
          birthday: birthdayInfo,
          gender: this.gender,
          phone: this.phone || undefined,
          email: this.email || undefined,
          avatar: this.avatar || undefined,
          tags: this.tags,
          notes: this.notes || undefined,
          intimacyLevel: this.intimacyLevel,
          interests: extendedInfo.interests,
          dislikes: extendedInfo.dislikes,
          favoriteFoods: extendedInfo.favoriteFoods,
          taboos: extendedInfo.taboos,
          occupation: extendedInfo.occupation,
          company: extendedInfo.company,
          department: extendedInfo.department,
          position: this.positionField || undefined,
          address: extendedInfo.address,
          socialMedia: extendedInfo.socialMedia,
          customAttributes: extendedInfo.customAttributes
        };
        // 在数据库中创建联系人
        const createEntity: ContactEntity = this.convertPageContactToDbContact(createParams);
        const contactId: number = await this.databaseService.addContact(createEntity);
        const createdContact: Contact = {
          id: String(contactId),
          name: createParams.name || '',
          phone: createParams.phone || '',
          email: createParams.email || '',
          relation: createParams.relation || RelationType.FRIEND,
          gender: createParams.gender || Gender.UNKNOWN,
          birthday: createParams.birthday || { date: '2025-01-01', isLunar: false, month: 1, day: 1, age: 0 },
          address: createParams.address || '',
          notes: createParams.notes || '',
          intimacyLevel: createParams.intimacyLevel || 50,
          tags: createParams.tags || [],
          avatar: createParams.avatar || '',
          isFavorite: false,
          createdAt: new Date().toISOString(),
          updatedAt: new Date().toISOString()
        };
        hilog.info(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, `Contact created successfully: ${createdContact.name}`);
      }
      
      // 显示成功提示
      AlertDialog.show({
        title: '成功',
        message: '联系人保存成功！',
        confirm: {
          value: '确定',
          action: () => {
            router.back();
          }
        }
      });
    } catch (error) {
      hilog.error(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, `Failed to save contact: ${error}`);
      this.showErrorToast('保存失败：' + error);
    } finally {
      this.isSaving = false;
    }
  }
  
  /**
   * 创建生日信息
   */
  private createBirthdayInfo(): BirthdayInfo {
    const birthday: BirthdayInfo = {
      date: this.birthdayType === 'solar' ? 
        (this.hasYear ? `${this.birthdayYear}-${this.birthdayMonth.toString().padStart(2, '0')}-${this.birthdayDay.toString().padStart(2, '0')}` 
        : `${this.birthdayMonth.toString().padStart(2, '0')}-${this.birthdayDay.toString().padStart(2, '0')}`) :
        `${this.lunarMonth.toString().padStart(2, '0')}-${this.lunarDay.toString().padStart(2, '0')}`,
      isLunar: this.birthdayType === 'lunar',
      year: this.hasYear && this.birthdayType === 'solar' ? this.birthdayYear : undefined,
      month: this.birthdayType === 'solar' ? this.birthdayMonth : this.lunarMonth,
      day: this.birthdayType === 'solar' ? this.birthdayDay : this.lunarDay,
      age: this.birthdayType === 'lunar' && this.age > 0 ? this.age : undefined
    };
    
    return birthday;
  }
  
  build() {
    Navigation() {
      if (this.isLoading) {
        Column() {
          LoadingProgress()
            .width('50vp')
            .height('50vp')
            .color('#4ECDC4')
          
          Text('加载中...')
            .fontSize(16)
            .fontColor('#666666')
            .margin({ top: 16 })
        }
        .width('100%')
        .height('100%')
        .justifyContent(FlexAlign.Center)
      } else {
        Scroll() {
          Column({ space: 24 }) {
            // 基本信息区域
            this.buildBasicInfoSection()
            
            // 生日信息区域
            this.buildBirthdaySection()
            
            // 扩展信息区域
            this.buildExtendedInfoSection()
            
            // 保存按钮
            this.buildSaveButton()
          }
          .width('100%')
          .padding(16)
        }
        .layoutWeight(1)
      }
    }
    .title(this.isEditMode ? '编辑联系人' : '添加联系人')
    .titleMode(NavigationTitleMode.Mini)
    .hideBackButton(false)
  }
  
  /**
   * 构建基本信息区域
   */
  @Builder
  buildBasicInfoSection() {
    Column({ space: 16 }) {
      Text('基本信息')
        .fontSize(20)
        .fontWeight(FontWeight.Bold)
        .fontColor('#333333')
        .alignSelf(ItemAlign.Start)
      
      // 姓名
      Column({ space: 8 }) {
        Row() {
          Text('姓名')
            .fontSize(16)
            .fontColor('#333333')
          Text('*')
            .fontSize(16)
            .fontColor('#FF6B6B')
        }
        .width('100%')
        
        TextInput({ placeholder: '请输入姓名（必填）', text: this.name })
          .fontSize(16)
          .backgroundColor(this.name.trim() ? '#ffffff' : '#fef0f0')
          .onChange((value: string) => {
            this.name = value;
          })
      }
      
      // 关系
      Column({ space: 8 }) {
        Text('关系')
          .fontSize(16)
          .fontColor('#333333')
          .alignSelf(ItemAlign.Start)
        
        Select([
          {value: '家人', text: '家人'} as SelectOptionItem,
          {value: '朋友', text: '朋友'} as SelectOptionItem,
          {value: '同事', text: '同事'} as SelectOptionItem,
          {value: '其他', text: '其他'} as SelectOptionItem
        ] as SelectOptionItem[])
          .selected(this.getRelationIndex(this.relation))
          .value(this.getRelationText(this.relation))
          .font({ size: 16, weight: FontWeight.Normal })
          .fontColor('#333333')
          .selectedOptionFont({ size: 16, weight: FontWeight.Normal })
          .optionFont({ size: 16, weight: FontWeight.Normal })
          .width('100%')
          .height('48vp')
          .onSelect((index: number, value: string) => {
            if (value === '家人') {
              this.relation = RelationType.FAMILY;
            } else if (value === '朋友') {
              this.relation = RelationType.FRIEND;
            } else if (value === '同事') {
              this.relation = RelationType.COLLEAGUE;
            } else {
              this.relation = RelationType.OTHER;
            }
          })
      }
      
      // 性别
      Column({ space: 8 }) {
        Text('性别')
          .fontSize(16)
          .fontColor('#333333')
          .alignSelf(ItemAlign.Start)
        
        Select([
          {value: '男', text: '男'} as SelectOptionItem,
          {value: '女', text: '女'} as SelectOptionItem,
          {value: '未知', text: '未知'} as SelectOptionItem
        ] as SelectOptionItem[])
          .selected(this.getGenderIndex(this.gender))
          .value(this.getGenderText(this.gender))
          .font({ size: 16, weight: FontWeight.Normal })
          .fontColor('#333333')
          .selectedOptionFont({ size: 16, weight: FontWeight.Normal })
          .optionFont({ size: 16, weight: FontWeight.Normal })
          .width('100%')
          .height('48vp')
          .onSelect((index: number, value: string) => {
            if (value === '男') {
              this.gender = Gender.MALE;
            } else if (value === '女') {
              this.gender = Gender.FEMALE;
            } else {
              this.gender = Gender.UNKNOWN;
            }
          })
      }
      
      // 联系方式
      Column({ space: 8 }) {
        Text('手机号')
          .fontSize(16)
          .fontColor('#333333')
          .alignSelf(ItemAlign.Start)
        
        TextInput({ placeholder: '请输入手机号', text: this.phone })
          .fontSize(16)
          .type(InputType.PhoneNumber)
          .onChange((value: string) => {
            this.phone = value;
          })
      }
      
      Column({ space: 8 }) {
        Text('邮箱')
          .fontSize(16)
          .fontColor('#333333')
          .alignSelf(ItemAlign.Start)
        
        TextInput({ placeholder: '请输入邮箱', text: this.email })
          .fontSize(16)
          .type(InputType.Email)
          .onChange((value: string) => {
            this.email = value;
          })
      }
      
      // 亲密度
      Column({ space: 8 }) {
        Text(`亲密度: ${this.intimacyLevel}`)
          .fontSize(16)
          .fontColor('#333333')
          .alignSelf(ItemAlign.Start)
        
        Slider({
          value: this.intimacyLevel,
          min: 1,
          max: 5,
          step: 1,
          style: SliderStyle.OutSet
        })
          .width('100%')
          .selectedColor('#4ECDC4')
          .onChange((value: number) => {
            this.intimacyLevel = Math.round(value);
          })
        
        Row() {
          Text('1')
            .fontSize(12)
            .fontColor('#999999')
          Blank()
          Text('5')
            .fontSize(12)
            .fontColor('#999999')
        }
        .width('100%')
      }
    }
    .width('100%')
    .padding(16)
    .backgroundColor('#ffffff')
    .borderRadius(12)
  }
  
  /**
   * 构建生日信息区域
   */
  @Builder
  buildBirthdaySection() {
    Column({ space: 16 }) {
      Text('生日信息')
        .fontSize(20)
        .fontWeight(FontWeight.Bold)
        .fontColor('#333333')
        .alignSelf(ItemAlign.Start)
      
      // 生日类型选择
      Column({ space: 8 }) {
        Text('生日类型')
          .fontSize(16)
          .fontColor('#333333')
          .alignSelf(ItemAlign.Start)
        
        Row({ space: 12 }) {
          Button('公历')
            .type(ButtonType.Normal)
            .fontSize(14)
            .fontColor(this.birthdayType === 'solar' ? '#ffffff' : '#666666')
            .backgroundColor(this.birthdayType === 'solar' ? '#4ECDC4' : '#f8f9fa')
            .border({ width: 1, color: this.birthdayType === 'solar' ? '#4ECDC4' : '#e9ecef' })
            .borderRadius(8)
            .layoutWeight(1)
            .onClick(() => {
              this.birthdayType = 'solar';
            })
          
          Button('农历')
            .type(ButtonType.Normal)
            .fontSize(14)
            .fontColor(this.birthdayType === 'lunar' ? '#ffffff' : '#666666')
            .backgroundColor(this.birthdayType === 'lunar' ? '#4ECDC4' : '#f8f9fa')
            .border({ width: 1, color: this.birthdayType === 'lunar' ? '#4ECDC4' : '#e9ecef' })
            .borderRadius(8)
            .layoutWeight(1)
            .onClick(() => {
              this.birthdayType = 'lunar';
            })
        }
        .width('100%')
      }
      
      if (this.birthdayType === 'solar') {
        // 公历生日录入
        this.buildSolarBirthdayInput()
      } else {
        // 农历生日录入
        this.buildLunarBirthdayInput()
      }
    }
    .width('100%')
    .padding(16)
    .backgroundColor('#ffffff')
    .borderRadius(12)
  }
  
  /**
   * 构建公历生日录入
   */
  @Builder
  buildSolarBirthdayInput() {
    Column({ space: 16 }) {
      // 是否包含年份
      Row() {
        Toggle({ type: ToggleType.Switch, isOn: this.hasYear })
          .selectedColor('#4ECDC4')
          .onChange((isOn: boolean) => {
            this.hasYear = isOn;
          })
        
        Text('包含出生年份')
          .fontSize(16)
          .fontColor('#333333')
          .margin({ left: 8 })
      }
      .width('100%')
      
      if (this.hasYear) {
        // 年份选择
        Column({ space: 8 }) {
          Text('出生年份')
            .fontSize(16)
            .fontColor('#333333')
            .alignSelf(ItemAlign.Start)
          
          Select(this.getYearOptions() as SelectOptionItem[])
            .selected(this.getYearIndex(this.birthdayYear))
            .value(`${this.birthdayYear}年`)
            .font({ size: 16, weight: FontWeight.Normal })
            .fontColor('#333333')
            .selectedOptionFont({ size: 16, weight: FontWeight.Normal })
            .optionFont({ size: 16, weight: FontWeight.Normal })
            .width('100%')
            .height('48vp')
            .onSelect((index: number, value: string) => {
              this.birthdayYear = parseInt(value.replace('年', ''));
            })
        }
      }
      
      // 月份和日期
      Row({ space: 16 }) {
        Column({ space: 8 }) {
          Text('月份')
            .fontSize(16)
            .fontColor('#333333')
          
          Select(this.getMonthOptions() as SelectOptionItem[])
            .selected(this.birthdayMonth - 1)
            .value(`${this.birthdayMonth}月`)
            .font({ size: 16, weight: FontWeight.Normal })
            .fontColor('#333333')
            .selectedOptionFont({ size: 16, weight: FontWeight.Normal })
            .optionFont({ size: 16, weight: FontWeight.Normal })
            .height('48vp')
            .onSelect((index: number, value: string) => {
              this.birthdayMonth = parseInt(value.replace('月', ''));
            })
        }
        .layoutWeight(1)
        
        Column({ space: 8 }) {
          Text('日期')
            .fontSize(16)
            .fontColor('#333333')
          
          Select(this.getDayOptions() as SelectOptionItem[])
            .selected(this.birthdayDay - 1)
            .value(`${this.birthdayDay}日`)
            .font({ size: 16, weight: FontWeight.Normal })
            .fontColor('#333333')
            .selectedOptionFont({ size: 16, weight: FontWeight.Normal })
            .optionFont({ size: 16, weight: FontWeight.Normal })
            .height('48vp')
            .onSelect((index: number, value: string) => {
              this.birthdayDay = parseInt(value.replace('日', ''));
            })
        }
        .layoutWeight(1)
      }
      .width('100%')
    }
  }
  
  /**
   * 构建农历生日录入
   */
  @Builder
  buildLunarBirthdayInput() {
    Column({ space: 16 }) {
      // 农历月份和日期
      Row({ space: 16 }) {
        Column({ space: 8 }) {
          Text('农历月份')
            .fontSize(16)
            .fontColor('#333333')
          
          Select(this.getLunarMonthOptions() as SelectOptionItem[])
            .selected(this.lunarMonth - 1)
            .value(['正月', '二月', '三月', '四月', '五月', '六月', '七月', '八月', '九月', '十月', '冬月', '腊月'][this.lunarMonth - 1])
            .font({ size: 16, weight: FontWeight.Normal })
            .fontColor('#333333')
            .selectedOptionFont({ size: 16, weight: FontWeight.Normal })
            .optionFont({ size: 16, weight: FontWeight.Normal })
            .height('48vp')
            .onSelect((index: number, value: string) => {
              this.lunarMonth = index + 1;
            })
        }
        .layoutWeight(1)
        
        Column({ space: 8 }) {
          Text('农历日期')
            .fontSize(16)
            .fontColor('#333333')
          
          Select(this.getLunarDayOptions() as SelectOptionItem[])
            .selected(this.lunarDay - 1)
            .value(['初一', '初二', '初三', '初四', '初五', '初六', '初七', '初八', '初九', '初十',
                        '十一', '十二', '十三', '十四', '十五', '十六', '十七', '十八', '十九', '二十',
                        '廿一', '廿二', '廿三', '廿四', '廿五', '廿六', '廿七', '廿八', '廿九', '三十'][this.lunarDay - 1])
            .font({ size: 16, weight: FontWeight.Normal })
            .fontColor('#333333')
            .selectedOptionFont({ size: 16, weight: FontWeight.Normal })
            .optionFont({ size: 16, weight: FontWeight.Normal })
            .height('48vp')
            .onSelect((index: number, value: string) => {
              this.lunarDay = index + 1;
            })
        }
        .layoutWeight(1)
      }
      .width('100%')
      
      // 年龄输入
      Column({ space: 8 }) {
        Text('年龄（可选）')
          .fontSize(16)
          .fontColor('#333333')
          .alignSelf(ItemAlign.Start)
        
        TextInput({ 
          placeholder: '请输入年龄',
          text: this.age > 0 ? this.age.toString() : ''
        })
          .fontSize(16)
          .type(InputType.Number)
          .onChange((value: string) => {
            const age = parseInt(value, 10);
            this.age = !isNaN(age) && age > 0 ? age : 0;
          })
      }
    }
  }
  
  /**
   * 构建扩展信息区域
   */
  @Builder
  buildExtendedInfoSection() {
    Column({ space: 16 }) {
      Row() {
        Text('扩展信息')
          .fontSize(20)
          .fontWeight(FontWeight.Bold)
          .fontColor('#333333')
          .layoutWeight(1)
        
        Button(this.showAdvancedOptions ? '收起' : '展开')
          .type(ButtonType.Normal)
          .fontSize(14)
          .fontColor('#007AFF')
          .backgroundColor('transparent')
          .onClick(() => {
            this.showAdvancedOptions = !this.showAdvancedOptions;
          })
      }
      .width('100%')
      
      if (this.showAdvancedOptions) {
        Column({ space: 16 }) {
          // 职业信息
          this.buildCareerSection()
          
          // 兴趣爱好
          this.buildInterestsSection()
          
          // 自定义属性
          this.buildCustomAttributesSection()
          
          // 备注
          Column({ space: 8 }) {
            Text('备注')
              .fontSize(16)
              .fontColor('#333333')
              .alignSelf(ItemAlign.Start)
            
            TextArea({ placeholder: '请输入备注信息', text: this.notes })
              .fontSize(16)
              .height('100vp')
              .onChange((value: string) => {
                this.notes = value;
              })
          }
        }
      }
    }
    .width('100%')
    .padding(16)
    .backgroundColor('#ffffff')
    .borderRadius(12)
  }
  
  /**
   * 构建职业信息区域
   */
  @Builder
  buildCareerSection() {
    Column({ space: 16 }) {
      Text('职业信息')
        .fontSize(18)
        .fontWeight(FontWeight.Medium)
        .fontColor('#333333')
        .alignSelf(ItemAlign.Start)
      
      Column({ space: 8 }) {
        Text('职业')
          .fontSize(16)
          .fontColor('#333333')
          .alignSelf(ItemAlign.Start)
        
        TextInput({ placeholder: '请输入职业', text: this.occupation })
          .fontSize(16)
          .onChange((value: string) => {
            this.occupation = value;
          })
      }
      
      Column({ space: 8 }) {
        Text('公司')
          .fontSize(16)
          .fontColor('#333333')
          .alignSelf(ItemAlign.Start)
        
        TextInput({ placeholder: '请输入公司名称', text: this.company })
          .fontSize(16)
          .onChange((value: string) => {
            this.company = value;
          })
      }
      
      Row({ space: 16 }) {
        Column({ space: 8 }) {
          Text('部门')
            .fontSize(16)
            .fontColor('#333333')
          
          TextInput({ placeholder: '部门', text: this.department })
            .fontSize(16)
            .onChange((value: string) => {
              this.department = value;
            })
        }
        .layoutWeight(1)
        
        Column({ space: 8 }) {
          Text('职位')
            .fontSize(16)
            .fontColor('#333333')
          
          TextInput({ placeholder: '职位', text: this.positionField })
            .fontSize(16)
            .onChange((value: string) => {
              this.positionField = value;
            })
        }
        .layoutWeight(1)
      }
      .width('100%')
    }
  }
  
  /**
   * 构建兴趣爱好区域
   */
  @Builder
  buildInterestsSection() {
    Column({ space: 16 }) {
      Text('个人偏好')
        .fontSize(18)
        .fontWeight(FontWeight.Medium)
        .fontColor('#333333')
        .alignSelf(ItemAlign.Start)
      
      // 兴趣爱好
      this.buildStringListInput('兴趣爱好', this.interests, this.newInterestText, (value: string) => {
        this.newInterestText = value;
      }, () => {
        if (this.newInterestText.trim() && !this.interests.includes(this.newInterestText.trim())) {
          this.interests.push(this.newInterestText.trim());
          this.newInterestText = '';
        }
      }, (index: number) => {
        this.interests.splice(index, 1);
      })
      
      // 类似地处理其他列表
      this.buildStringListInput('不喜欢的事', this.dislikes, '', () => {}, () => {}, (index: number) => {
        this.dislikes.splice(index, 1);
      })
      
      this.buildStringListInput('喜欢的美食', this.favoriteFoods, '', () => {}, () => {}, (index: number) => {
        this.favoriteFoods.splice(index, 1);
      })
      
      this.buildStringListInput('禁忌事项', this.taboos, '', () => {}, () => {}, (index: number) => {
        this.taboos.splice(index, 1);
      })
    }
  }
  
  /**
   * 构建自定义属性区域
   */
  @Builder
  buildCustomAttributesSection() {
    Column({ space: 16 }) {
      Text('自定义属性')
        .fontSize(18)
        .fontWeight(FontWeight.Medium)
        .fontColor('#333333')
        .alignSelf(ItemAlign.Start)
      
      // 现有自定义属性列表
      if (this.customAttributes.length > 0) {
        ForEach(this.customAttributes, (attr: CustomAttribute, index: number) => {
          Row({ space: 12 }) {
            Text(attr.name)
              .fontSize(14)
              .fontColor('#333333')
              .layoutWeight(1)
            
            Text(attr.value)
              .fontSize(14)
              .fontColor('#666666')
              .layoutWeight(2)
            
            Button('删除')
              .type(ButtonType.Normal)
              .fontSize(12)
              .fontColor('#ff6b6b')
              .backgroundColor('#fff0f0')
              .border({ width: 1, color: '#ff6b6b' })
              .borderRadius(6)
              .padding({ left: 8, right: 8, top: 4, bottom: 4 })
              .onClick(() => {
                this.customAttributes.splice(index, 1);
              })
          }
          .width('100%')
          .padding(8)
          .backgroundColor('#f8f9fa')
          .borderRadius(8)
        }, (attr: CustomAttribute) => attr.id)
      }
      
      // 添加新的自定义属性
      Column({ space: 8 }) {
        Row({ space: 12 }) {
          TextInput({ placeholder: '属性名称', text: this.newCustomAttrName })
            .fontSize(16)
            .layoutWeight(1)
            .onChange((value: string) => {
              this.newCustomAttrName = value;
            })
          
          TextInput({ placeholder: '属性值', text: this.newCustomAttrValue })
            .fontSize(16)
            .layoutWeight(1)
            .onChange((value: string) => {
              this.newCustomAttrValue = value;
            })
          
          Button('添加')
            .type(ButtonType.Normal)
            .fontSize(14)
            .fontColor('#4ECDC4')
            .backgroundColor('#f0fffe')
            .border({ width: 1, color: '#4ECDC4' })
            .borderRadius(8)
            .onClick(() => {
              if (this.newCustomAttrName.trim() && this.newCustomAttrValue.trim()) {
                const newAttr: CustomAttribute = {
                  id: `custom_${Date.now()}_${Math.random().toString(36).substr(2, 9)}`,
                  name: this.newCustomAttrName.trim(),
                  value: this.newCustomAttrValue.trim(),
                  category: 'custom',
                  icon: '🏷️',
                  color: '#4ECDC4'
                };
                this.customAttributes.push(newAttr);
                this.newCustomAttrName = '';
                this.newCustomAttrValue = '';
              }
            })
        }
        .width('100%')
      }
    }
  }
  
  /**
   * 构建保存按钮
   */
  @Builder
  buildSaveButton() {
    Button() {
      Row({ space: 8 }) {
        if (this.isSaving) {
          LoadingProgress()
            .width('16vp')
            .height('16vp')
            .color('#ffffff')
        }
        
        Text(this.isSaving ? '保存中...' : (this.isEditMode ? '保存修改' : '添加联系人'))
          .fontSize(18)
          .fontColor('#ffffff')
      }
    }
    .width('100%')
    .height('50vp')
    .backgroundColor(this.name.trim() ? '#4ECDC4' : '#cccccc')
    .borderRadius(12)
    .onClick(() => {
      hilog.info(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, 'Save button clicked');
      if (!this.name.trim()) {
        this.showErrorToast('请先输入联系人姓名');
        return;
      }
      if (this.isSaving) {
        return;
      }
      this.saveContact();
    })
  }
  
  // 辅助方法
  
  /**
   * 获取关系类型索引
   */
  getRelationIndex(relation: RelationType): number {
    const relations = [RelationType.FAMILY, RelationType.FRIEND, RelationType.COLLEAGUE, RelationType.OTHER];
    return relations.indexOf(relation);
  }
  
  /**
   * 获取关系类型文本
   */
  getRelationText(relation: RelationType): string {
    switch (relation) {
      case RelationType.FAMILY:
        return '家人';
      case RelationType.FRIEND:
        return '朋友';
      case RelationType.COLLEAGUE:
        return '同事';
      case RelationType.OTHER:
        return '其他';
      default:
        return '朋友';
    }
  }
  
  /**
   * 获取性别索引
   */
  getGenderIndex(gender: Gender): number {
    const genders = [Gender.MALE, Gender.FEMALE, Gender.UNKNOWN];
    return genders.indexOf(gender);
  }
  
  /**
   * 获取性别文本
   */
  getGenderText(gender: Gender): string {
    switch (gender) {
      case Gender.MALE:
        return '男';
      case Gender.FEMALE:
        return '女';
      case Gender.UNKNOWN:
        return '未知';
      default:
        return '未知';
    }
  }
  
  /**
   * 获取年份选项
   */
  getYearOptions(): SelectOptionItem[] {
    const currentYear = new Date().getFullYear();
    const options: SelectOptionItem[] = [];
    // 生成从当前年份到120年前的年份选项
    for (let i = 0; i <= 120; i++) {
      const year = currentYear - i;
      options.push({value: `${year}年`, text: `${year}年`});
    }
    return options;
  }
  
  /**
   * 获取年份索引
   */
  getYearIndex(year: number): number {
    const currentYear = new Date().getFullYear();
    return currentYear - year;
  }
  
  /**
   * 获取月份选项
   */
  getMonthOptions(): SelectOptionItem[] {
    const options: SelectOptionItem[] = [];
    for (let i = 1; i <= 12; i++) {
      options.push({value: `${i}月`, text: `${i}月`});
    }
    return options;
  }

  /**
   * 获取农历月份选项（中文显示）
   */
  getLunarMonthOptions(): SelectOptionItem[] {
    const chineseMonths = ['正月', '二月', '三月', '四月', '五月', '六月', 
                          '七月', '八月', '九月', '十月', '冬月', '腊月'];
    const options: SelectOptionItem[] = [];
    for (let i = 0; i < 12; i++) {
      options.push({value: chineseMonths[i], text: chineseMonths[i]});
    }
    return options;
  }

  /**
   * 获取农历月份的中文显示名称
   */
  private getLunarMonthDisplayName(month: number): string {
    const chineseMonths = ['正月', '二月', '三月', '四月', '五月', '六月', 
                          '七月', '八月', '九月', '十月', '冬月', '腊月'];
    if (month >= 1 && month <= 12) {
      return chineseMonths[month - 1];
    }
    return `${month}月`;
  }

  /**
   * 获取农历日期的中文显示名称
   */
  private getLunarDayDisplayName(day: number): string {
    const chineseDays = ['初一', '初二', '初三', '初四', '初五', '初六', '初七', '初八', '初九', '初十',
                        '十一', '十二', '十三', '十四', '十五', '十六', '十七', '十八', '十九', '二十',
                        '廿一', '廿二', '廿三', '廿四', '廿五', '廿六', '廿七', '廿八', '廿九', '三十'];
    if (day >= 1 && day <= 30) {
      return chineseDays[day - 1];
    }
    return `${day}日`;
  }
  
  /**
   * 获取日期选项
   */
  getDayOptions(): SelectOptionItem[] {
    const options: SelectOptionItem[] = [];
    for (let i = 1; i <= 31; i++) {
      options.push({value: `${i}日`, text: `${i}日`});
    }
    return options;
  }
  
  /**
   * 获取农历日期选项 (最多30天，中文显示)
   */
  getLunarDayOptions(): SelectOptionItem[] {
    const chineseDays = ['初一', '初二', '初三', '初四', '初五', '初六', '初七', '初八', '初九', '初十',
                        '十一', '十二', '十三', '十四', '十五', '十六', '十七', '十八', '十九', '二十',
                        '廿一', '廿二', '廿三', '廿四', '廿五', '廿六', '廿七', '廿八', '廿九', '三十'];
    const options: SelectOptionItem[] = [];
    for (let i = 0; i < 30; i++) {
      options.push({value: chineseDays[i], text: chineseDays[i]});
    }
    return options;
  }
  
  @Builder
  buildStringListInput(
    title: string,
    list: string[],
    inputValue: string,
    onInputChange: (value: string) => void,
    onAdd: () => void,
    onRemove: (index: number) => void
  ) {
    Column({ space: 8 }) {
      Text(title)
        .fontSize(16)
        .fontColor('#333333')
        .alignSelf(ItemAlign.Start)
      
      // 现有项目列表
      if (list.length > 0) {
        Flex({ wrap: FlexWrap.Wrap, justifyContent: FlexAlign.Start }) {
          ForEach(list, (item: string, index: number) => {
            Row({ space: 8 }) {
              Text(item)
                .fontSize(14)
                .fontColor('#4ECDC4')
              
              Text('×')
                .fontSize(16)
                .fontColor('#ff6b6b')
                .onClick(() => {
                  onRemove(index);
                })
            }
            .padding({ left: 12, right: 8, top: 6, bottom: 6 })
            .backgroundColor('#f0fffe')
            .border({ width: 1, color: '#4ECDC4' })
            .borderRadius(16)
          }, (item: string, index: number) => `${title}_${index}_${item}`)
        }
        .width('100%')
      }
      
      // 添加新项目的输入框和按钮
      Row({ space: 8 }) {
        TextInput({ placeholder: `添加${title}`, text: inputValue })
          .fontSize(16)
          .layoutWeight(1)
          .onChange(onInputChange)
        
        Button('添加')
          .type(ButtonType.Normal)
          .fontSize(14)
          .fontColor('#4ECDC4')
          .backgroundColor('#f0fffe')
          .border({ width: 1, color: '#4ECDC4' })
          .borderRadius(8)
          .onClick(onAdd)
      }
      .width('100%')
    }
  }
  
  /**
   * 表单验证
   */
  private validateForm(): boolean {
    hilog.info(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, `Validating form - name: "${this.name}"`);
    // 验证必填字段
    if (!this.name.trim()) {
      this.showErrorToast('请输入联系人姓名');
      return false;
    }
    
    // 验证邮箱格式
    if (this.email && !this.isValidEmail(this.email)) {
      this.showErrorToast('请输入正确的邮箱格式');
      return false;
    }
    
    // 验证手机号格式
    if (this.phone && !this.isValidPhone(this.phone)) {
      this.showErrorToast('请输入正确的手机号格式');
      return false;
    }
    
    // 验证生日日期
    if (this.birthdayType === 'solar' && this.hasYear) {
      const date = new Date(this.birthdayYear, this.birthdayMonth - 1, this.birthdayDay);
      if (date.getFullYear() !== this.birthdayYear || 
          date.getMonth() !== this.birthdayMonth - 1 || 
          date.getDate() !== this.birthdayDay) {
        this.showErrorToast('请输入正确的生日日期');
        return false;
      }
    }
    
    return true;
  }
  
  /**
   * 验证邮箱格式
   */
  private isValidEmail(email: string): boolean {
    const emailRegex = /^[^\s@]+@[^\s@]+\.[^\s@]+$/;
    return emailRegex.test(email);
  }
  
  /**
   * 验证手机号格式
   */
  private isValidPhone(phone: string): boolean {
    const phoneRegex = /^1[3-9]\d{9}$/;
    return phoneRegex.test(phone);
  }

  /**
   * 将数据库联系人转换为页面联系人类型
   */
  private convertDbContactToPageContact(dbContact: ContactEntity): Contact {
    const isLunar = dbContact.is_lunar_birthday || false;
    const contact: Contact = {
      id: String(dbContact.id || 0),
      name: dbContact.name,
      phone: dbContact.phone || '',
      email: dbContact.email || '',
      relation: this.mapRelationToEnum(dbContact.relation),
      gender: this.mapGenderToEnum(dbContact.gender || ''),
      birthday: {
        date: dbContact.birthday || '2025-01-01',
        isLunar: isLunar,
        month: isLunar ? (dbContact.lunar_birthday_month || 1) : parseInt((dbContact.birthday || '2025-01-01').split('-')[1]) || 1,
        day: isLunar ? (dbContact.lunar_birthday_day || 1) : parseInt((dbContact.birthday || '2025-01-01').split('-')[2]) || 1,
        age: dbContact.age || 0
      },
      address: dbContact.address || '',
      notes: dbContact.notes || '',
      intimacyLevel: 50,
      tags: [],
      avatar: '',
      isFavorite: false,
      createdAt: dbContact.created_at || new Date().toISOString(),
      updatedAt: dbContact.updated_at || new Date().toISOString()
    };
    return contact;
  }

  /**
   * 将页面联系人参数转换为数据库实体
   */
  private convertPageContactToDbContact(contact: CreateContactParams | UpdateContactParams): ContactEntity {
    const now = new Date().toISOString();
    const birthdayDate = contact.birthday ? contact.birthday.date : '2025-01-01';
    const isLunar = contact.birthday ? contact.birthday.isLunar : false;

    const entity: ContactEntity = {
      name: contact.name || '',
      relation: this.mapEnumToRelation(contact.relation || RelationType.FRIEND),
      birthday: birthdayDate,
      is_lunar_birthday: isLunar,
      lunar_birthday_month: isLunar && contact.birthday ? contact.birthday.month : undefined,
      lunar_birthday_day: isLunar && contact.birthday ? contact.birthday.day : undefined,
      gender: this.mapEnumToGender(contact.gender || Gender.UNKNOWN),
      age: contact.birthday ? contact.birthday.age : 0,
      preferences: '',
      phone: contact.phone || '',
      email: contact.email || '',
      address: (contact as CreateContactParams).address || '',
      notes: contact.notes || '',
      created_at: now,
      updated_at: now
    };
    return entity;
  }

  /**
   * 映射数据库关系到枚举类型
   */
  private mapRelationToEnum(relation: string): RelationType {
    switch (relation) {
      case '家人': return RelationType.FAMILY;
      case '朋友': return RelationType.FRIEND;
      case '同事': return RelationType.COLLEAGUE;
      case '其他': return RelationType.OTHER;
      default: return RelationType.FRIEND;
    }
  }

  /**
   * 映射枚举关系到数据库字符串
   */
  private mapEnumToRelation(relation: RelationType): string {
    switch (relation) {
      case RelationType.FAMILY: return '家人';
      case RelationType.FRIEND: return '朋友';
      case RelationType.COLLEAGUE: return '同事';
      case RelationType.OTHER: return '其他';
      default: return '朋友';
    }
  }

  /**
   * 映射数据库性别到枚举类型
   */
  private mapGenderToEnum(gender: string): Gender {
    switch (gender.toLowerCase()) {
      case '男':
      case 'male':
      case 'm':
        return Gender.MALE;
      case '女':
      case 'female':
      case 'f':
        return Gender.FEMALE;
      default:
        return Gender.UNKNOWN;
    }
  }

  /**
   * 映射枚举性别到数据库字符串
   */
  private mapEnumToGender(gender: Gender): string {
    switch (gender) {
      case Gender.MALE: return '男';
      case Gender.FEMALE: return '女';
      default: return '';
    }
  }

  /**
   * 显示错误提示
   */
  private showErrorToast(message: string): void {
    hilog.error(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, message);
    // 简单的错误提示实现
    AlertDialog.show({
      title: '提示',
      message: message,
      confirm: {
        value: '确定',
        action: () => {
          console.info('用户确认')
        }
      }
    });
  }
}