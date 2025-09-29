/**
 * 联系人详情页面
 * 显示联系人的详细信息和相关操作
 */

import { AppHeader } from '../../components/common/AppHeader';
import { PageLoadingView } from '../../components/common/LoadingView';
import { EmptyView } from '../../components/common/EmptyView';
import { appRouter } from '../../common/router/AppRouter';
import { DatabaseService } from '../../services/database/DatabaseService';
import { ContactEntity } from '../../common/database/DatabaseSchema';
import { GreetingService } from '../../services/greeting/GreetingService';
import { LunarService } from '../../services/lunar/LunarService';
import { Contact, UpdateContactParams } from '../../common/types/ContactTypes';
import { GreetingHistory } from '../../common/types/GreetingTypes';
import { RelationType, Gender } from '../../common/types/CommonTypes';
import { DateUtils } from '../../common/utils/DateUtils';
import { hilog } from '@kit.PerformanceAnalysisKit';
import { LogConstants } from '../../common/constants/AppConstants';


@Entry
@Component
struct ContactDetailPage {
  @State contact: Contact | null = null;
  @State greetingHistory: GreetingHistory[] = [];
  @State loading: boolean = true;
  @State showActionSheet: boolean = false;
  
  private contactId: string = '';
  private databaseService = DatabaseService.getInstance();
  private greetingService = GreetingService.getInstance();
  private lunarService = LunarService.getInstance();

  /**
   * 页面生命周期 - 即将出现
   */
  aboutToAppear() {
    // 获取路由参数
    const params = appRouter.getCurrentParams();
    const paramsRecord = params as Record<string, string>;
    this.contactId = paramsRecord.contactId;
    
    if (this.contactId) {
      this.loadContactDetail();
    } else {
      hilog.error(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, 'Contact ID not found');
      appRouter.back();
    }
  }

  /**
   * 加载联系人详情
   */
  private async loadContactDetail(): Promise<void> {
    try {
      this.loading = true;
      
      // 等待数据库初始化
      if (!this.databaseService.isDbInitialized()) {
        let waitCount = 0;
        while (!this.databaseService.isDbInitialized() && waitCount < 50) {
          await new Promise<void>((resolve: () => void) => setTimeout(resolve, 100));
          waitCount++;
        }
      }

      // 加载联系人信息
      // 尝试从数据库获取联系人（处理数字ID格式）
      let dbContact: ContactEntity | null = null;

      // 检查contactId是否为纯数字格式
      const isNumericId = /^\d+$/.test(this.contactId);

      if (isNumericId) {
        // 数字ID格式，直接查询数据库
        dbContact = await this.databaseService.getContactById(Number(this.contactId));
      } else {
        // 字符串ID格式，需要从所有联系人中查找
        const allContacts = await this.databaseService.getAllContacts();
        dbContact = allContacts.find(contact => String(contact.id) === this.contactId) || null;
      }

      if (dbContact) {
        this.contact = this.convertDbContactToPageContact(dbContact);
      }
      
      if (this.contact) {
        // 加载祝福语历史
        this.greetingHistory = await this.greetingService.getGreetingHistory(this.contactId, 10);
      }
    } catch (error) {
      hilog.error(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, `Failed to load contact detail: ${error}`);
    } finally {
      this.loading = false;
    }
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
   * 删除联系人
   */
  private async deleteContact(): Promise<void> {
    try {
      if (this.contact) {
        const success = await this.databaseService.deleteContact(Number(this.contact.id));
        if (success) {
          appRouter.back();
        }
      }
    } catch (error) {
      hilog.error(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, `Failed to delete contact: ${error}`);
    }
  }

  /**
   * 切换收藏状态
   */
  private async toggleFavorite(): Promise<void> {
    try {
      if (this.contact) {
        // 更新数据库中的联系人信息（暂时不支持isFavorite字段）
        // const success = await this.databaseService.updateContact(Number(this.contact.id), { ... });
        
        // 更新本地状态
        if (this.contact) {
          this.contact = {
            id: this.contact.id,
            name: this.contact.name,
            avatar: this.contact.avatar,
            relation: this.contact.relation,
            gender: this.contact.gender,
            phone: this.contact.phone,
            email: this.contact.email,
            birthday: this.contact.birthday,
            tags: this.contact.tags,
            notes: this.contact.notes,
            isFavorite: !this.contact.isFavorite,
            intimacyLevel: this.contact.intimacyLevel,
            createdAt: this.contact.createdAt,
            updatedAt: this.contact.updatedAt
          };
        }
      }
    } catch (error) {
      hilog.error(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, `Failed to toggle favorite: ${error}`);
    }
  }

  build() {
    Column() {
      // 页面头部
      this.buildHeader()
      
      if (this.loading) {
        PageLoadingView({ message: '加载联系人信息中...' })
      } else if (!this.contact) {
        EmptyView({ 
          message: '联系人不存在',
          description: '该联系人可能已被删除',
          showAction: true,
          actionText: '返回',
          onAction: () => appRouter.back()
        })
      } else {
        this.buildContent()
      }
      
      // 操作菜单
      if (this.showActionSheet) {
        this.buildActionSheet()
      }
    }
    .width('100%')
    .height('100%')
    .backgroundColor('#f5f5f5')
  }

  /**
   * 构建页面头部
   */
  @Builder
  buildHeader() {
    AppHeader({
      title: '联系人详情',
      showBack: true,
      showAction: true,
      actionText: '⋮',
      onAction: () => {
        this.showActionSheet = true;
      }
    })
  }

  /**
   * 构建页面内容
   */
  @Builder
  buildContent() {
    Scroll() {
      Column({ space: 16 }) {
        // 基本信息卡片
        this.buildBasicInfoCard()
        
        // 生日信息卡片
        this.buildBirthdayInfoCard()
        
        // 联系方式卡片
        this.buildContactInfoCard()
        
        // 备注信息卡片
        if (this.contact!.notes) {
          this.buildNotesCard()
        }
        
        // 祝福语历史卡片
        this.buildGreetingHistoryCard()
        
        // 操作按钮
        this.buildActionButtons()
      }
      .padding(16)
    }
    .layoutWeight(1)
    .scrollBar(BarState.Off)
  }

  /**
   * 构建基本信息卡片
   */
  @Builder
  buildBasicInfoCard() {
    Column({ space: 16 }) {
      // 头像和姓名
      Column({ space: 12 }) {
        Stack() {
          if (this.contact!.avatar) {
            Image(this.contact!.avatar)
              .width('80vp')
              .height('80vp')
              .borderRadius(40)
              .objectFit(ImageFit.Cover)
          } else {
            Text(this.contact!.name.charAt(0))
              .width('80vp')
              .height('80vp')
              .borderRadius(40)
              .backgroundColor('#007AFF')
              .fontColor('#ffffff')
              .fontSize(24)
              .textAlign(TextAlign.Center)
          }
          
          if (this.contact!.isFavorite) {
            Text('❤️')
              .fontSize(24)
              .position({ x: 56, y: 0 })
          }
        }
        .width('80vp')
        .height('80vp')
        
        Text(this.contact!.name)
          .fontSize(24)
          .fontWeight(FontWeight.Bold)
          .fontColor('#333333')
        
        Row({ space: 8 }) {
          Text(this.getRelationLabel(this.contact!.relation))
            .fontSize(12)
            .fontColor('#ffffff')
            .backgroundColor(this.getRelationColor(this.contact!.relation))
            .padding({ left: 8, right: 8, top: 4, bottom: 4 })
            .borderRadius(12)
          
          if (this.contact!.gender) {
            Text(this.getGenderLabel(this.contact!.gender))
              .fontSize(12)
              .fontColor('#666666')
              .backgroundColor('#f0f0f0')
              .padding({ left: 8, right: 8, top: 4, bottom: 4 })
              .borderRadius(12)
          }
          
          Text(`亲密度: ${this.contact!.intimacyLevel}/5`)
            .fontSize(12)
            .fontColor('#666666')
            .backgroundColor('#f0f0f0')
            .padding({ left: 8, right: 8, top: 4, bottom: 4 })
            .borderRadius(12)
        }
      }
      .width('100%')
      .alignItems(HorizontalAlign.Center)
      
      // 标签
      if (this.contact!.tags.length > 0) {
        Flex({ wrap: FlexWrap.Wrap }) {
          ForEach(this.contact!.tags, (tag: string) => {
            Text(`#${tag}`)
              .fontSize(12)
              .fontColor('#007AFF')
              .backgroundColor('#e8f4ff')
              .padding({ left: 6, right: 6, top: 2, bottom: 2 })
              .borderRadius(4)
          })
        }
        .width('100%')
      }
    }
    .width('100%')
    .padding(20)
    .backgroundColor('#ffffff')
    .borderRadius(12)
    .shadow({
      radius: 8,
      color: 'rgba(0,0,0,0.1)',
      offsetX: 0,
      offsetY: 2
    })
  }

  /**
   * 构建生日信息卡片
   */
  @Builder
  buildBirthdayInfoCard() {
    Column({ space: 12 }) {
      Row() {
        Text('生日信息')
          .fontSize(16)
          .fontWeight(FontWeight.Medium)
          .fontColor('#333333')
          .layoutWeight(1)
        
        if (this.contact!.birthday.daysUntilBirthday === 0) {
          Text('今天生日！')
            .fontSize(14)
            .fontColor('#ff6b6b')
            .fontWeight(FontWeight.Bold)
        } else if (this.contact!.birthday.daysUntilBirthday && this.contact!.birthday.daysUntilBirthday <= 30) {
          Text(`${this.contact!.birthday.daysUntilBirthday}天后`)
            .fontSize(14)
            .fontColor('#ff9500')
        }
      }
      
      // 生日详情
      Column({ space: 8 }) {
        this.buildInfoItem('生日日期', this.contact!.birthday.date)
        this.buildInfoItem('年龄', `${this.contact!.birthday.age}岁`)
        
        if (this.contact!.birthday.isLunar) {
          this.buildInfoItem('农历', this.contact!.birthday.lunarDate || '农历生日')
        }
        
        if (this.contact!.birthday.nextBirthday) {
          this.buildInfoItem('下次生日', this.contact!.birthday.nextBirthday)
        }
      }
    }
    .width('100%')
    .padding(16)
    .backgroundColor('#ffffff')
    .borderRadius(12)
    .shadow({
      radius: 8,
      color: 'rgba(0,0,0,0.1)',
      offsetX: 0,
      offsetY: 2
    })
  }

  /**
   * 构建联系方式卡片
   */
  @Builder
  buildContactInfoCard() {
    Column({ space: 12 }) {
      Text('联系方式')
        .fontSize(16)
        .fontWeight(FontWeight.Medium)
        .fontColor('#333333')
        .alignSelf(ItemAlign.Start)
      
      Column({ space: 8 }) {
        if (this.contact!.phone) {
          this.buildContactItem('电话', this.contact!.phone, '📞', () => {
            // TODO: 拨打电话
          })
        }
        
        if (this.contact!.email) {
          this.buildContactItem('邮箱', this.contact!.email, '📧', () => {
            // TODO: 发送邮件
          })
        }
      }
    }
    .width('100%')
    .padding(16)
    .backgroundColor('#ffffff')
    .borderRadius(12)
    .shadow({
      radius: 8,
      color: 'rgba(0,0,0,0.1)',
      offsetX: 0,
      offsetY: 2
    })
  }

  /**
   * 构建备注卡片
   */
  @Builder
  buildNotesCard() {
    Column({ space: 12 }) {
      Text('备注')
        .fontSize(16)
        .fontWeight(FontWeight.Medium)
        .fontColor('#333333')
        .alignSelf(ItemAlign.Start)
      
      Text(this.contact!.notes!)
        .fontSize(14)
        .fontColor('#666666')
        .lineHeight(20)
        .width('100%')
    }
    .width('100%')
    .padding(16)
    .backgroundColor('#ffffff')
    .borderRadius(12)
    .shadow({
      radius: 8,
      color: 'rgba(0,0,0,0.1)',
      offsetX: 0,
      offsetY: 2
    })
  }

  /**
   * 构建祝福语历史卡片
   */
  @Builder
  buildGreetingHistoryCard() {
    Column({ space: 12 }) {
      Row() {
        Text('祝福记录')
          .fontSize(16)
          .fontWeight(FontWeight.Medium)
          .fontColor('#333333')
          .layoutWeight(1)
        
        if (this.greetingHistory.length > 0) {
          Text('查看更多')
            .fontSize(14)
            .fontColor('#007AFF')
            .onClick(() => {
              // TODO: 跳转到祝福历史页面
            })
        }
      }
      
      if (this.greetingHistory.length === 0) {
        Text('还没有发送过祝福语')
          .fontSize(14)
          .fontColor('#999999')
          .textAlign(TextAlign.Center)
          .width('100%')
          .padding(20)
      } else {
        Column({ space: 8 }) {
          ForEach(this.greetingHistory.slice(0, 3), (history: GreetingHistory) => {
            this.buildGreetingHistoryItem(history)
          })
        }
      }
    }
    .width('100%')
    .padding(16)
    .backgroundColor('#ffffff')
    .borderRadius(12)
    .shadow({
      radius: 8,
      color: 'rgba(0,0,0,0.1)',
      offsetX: 0,
      offsetY: 2
    })
  }

  /**
   * 构建操作按钮
   */
  @Builder
  buildActionButtons() {
    Row({ space: 16 }) {
      Button('发祝福')
        .type(ButtonType.Capsule)
        .backgroundColor('#007AFF')
        .fontColor('#ffffff')
        .fontSize(16)
        .layoutWeight(1)
        .height('48vp')
        .onClick(() => {
          appRouter.goGreetingSend(this.contact!.id);
        })
      
      Button('编辑')
        .type(ButtonType.Capsule)
        .backgroundColor('#34c759')
        .fontColor('#ffffff')
        .fontSize(16)
        .layoutWeight(1)
        .height('48vp')
        .onClick(() => {
          appRouter.goContactEdit(this.contact!.id);
        })
    }
    .width('100%')
  }

  /**
   * 构建信息项
   */
  @Builder
  buildInfoItem(label: string, value: string) {
    Row() {
      Text(label)
        .fontSize(14)
        .fontColor('#666666')
        .width('60vp')
      
      Text(value)
        .fontSize(14)
        .fontColor('#333333')
        .layoutWeight(1)
    }
    .width('100%')
    .alignItems(VerticalAlign.Center)
  }

  /**
   * 构建联系方式项
   */
  @Builder
  buildContactItem(label: string, value: string, icon: string, onTap?: () => void) {
    Row({ space: 12 }) {
      Text(icon)
        .fontSize(20)
      
      Column({ space: 2 }) {
        Text(label)
          .fontSize(12)
          .fontColor('#666666')
        
        Text(value)
          .fontSize(14)
          .fontColor('#333333')
      }
      .alignItems(HorizontalAlign.Start)
      .layoutWeight(1)
      
      if (onTap) {
        Text('›')
          .fontSize(20)
          .fontColor('#cccccc')
      }
    }
    .width('100%')
    .padding(8)
    .borderRadius(8)
    .backgroundColor('#f8f9fa')
    .onClick(onTap)
  }

  /**
   * 构建祝福历史项
   */
  @Builder
  buildGreetingHistoryItem(history: GreetingHistory) {
    Column({ space: 4 }) {
      Row() {
        Text(history.occasion)
          .fontSize(12)
          .fontColor('#666666')
        
        Blank()
        
        Text(DateUtils.getRelativeTime(new Date(history.createdAt)))
          .fontSize(12)
          .fontColor('#999999')
      }
      .width('100%')
      
      Text(history.content)
        .fontSize(14)
        .fontColor('#333333')
        .maxLines(2)
        .textOverflow({ overflow: TextOverflow.Ellipsis })
        .width('100%')
    }
    .width('100%')
    .padding(12)
    .backgroundColor('#f8f9fa')
    .borderRadius(8)
  }

  /**
   * 构建操作菜单
   */
  @Builder
  buildActionSheet() {
    Column() {
      // 背景遮罩
      Row()
        .width('100%')
        .layoutWeight(1)
        .backgroundColor('rgba(0,0,0,0.3)')
        .onClick(() => {
          this.showActionSheet = false;
        })
      
      // 操作菜单
      Column({ space: 1 }) {
        Button(this.contact!.isFavorite ? '取消收藏' : '收藏联系人')
          .width('100%')
          .height('56vp')
          .backgroundColor('#ffffff')
          .fontColor('#333333')
          .fontSize(16)
          .onClick(() => {
            this.toggleFavorite();
            this.showActionSheet = false;
          })
        
        Button('分享联系人')
          .width('100%')
          .height('56vp')
          .backgroundColor('#ffffff')
          .fontColor('#333333')
          .fontSize(16)
          .onClick(() => {
            // TODO: 分享功能
            this.showActionSheet = false;
          })
        
        Button('删除联系人')
          .width('100%')
          .height('56vp')
          .backgroundColor('#ffffff')
          .fontColor('#ff3b30')
          .fontSize(16)
          .onClick(() => {
            this.deleteContact();
            this.showActionSheet = false;
          })
        
        // 取消按钮
        Button('取消')
          .width('100%')
          .height('56vp')
          .backgroundColor('#ffffff')
          .fontColor('#007AFF')
          .fontSize(16)
          .margin({ top: 8 })
          .onClick(() => {
            this.showActionSheet = false;
          })
      }
      .padding(16)
      .backgroundColor('transparent')
    }
    .width('100%')
    .height('100%')
    .position({ x: 0, y: 0 })
  }

  /**
   * 获取关系标签
   */
  private getRelationLabel(relation: RelationType): string {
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
        return '其他';
    }
  }

  /**
   * 获取关系颜色
   */
  private getRelationColor(relation: RelationType): string {
    switch (relation) {
      case RelationType.FAMILY:
        return '#ff6b6b';
      case RelationType.FRIEND:
        return '#4ecdc4';
      case RelationType.COLLEAGUE:
        return '#45b7d1';
      case RelationType.OTHER:
        return '#96ceb4';
      default:
        return '#96ceb4';
    }
  }

  /**
   * 获取性别标签
   */
  private getGenderLabel(gender: Gender): string {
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
}