/**
 * 联系人详情页面
 * 显示联系人的详细信息和相关操作
 */

import { AppHeader } from '../../components/common/AppHeader';
import { PageLoadingView } from '../../components/common/LoadingView';
import { EmptyView } from '../../components/common/EmptyView';
import { appRouter } from '../../common/router/AppRouter';
import { ContactService } from '../../services/data/ContactService';
import { GreetingService } from '../../services/greeting/GreetingService';
import { LunarService } from '../../services/lunar/LunarService';
import { Contact } from '../../common/types/ContactTypes';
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
  private contactService = ContactService.getInstance();
  private greetingService = GreetingService.getInstance();
  private lunarService = LunarService.getInstance();

  /**
   * 页面生命周期 - 即将出现
   */
  aboutToAppear() {
    // 获取路由参数
    const params = appRouter.getCurrentParams();
    this.contactId = params['contactId'] as string;
    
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
      
      // 加载联系人信息
      this.contact = await this.contactService.getContactById(this.contactId);
      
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
   * 删除联系人
   */
  private async deleteContact(): Promise<void> {
    try {
      if (this.contact) {
        await this.contactService.deleteContact(this.contact.id);
        appRouter.back();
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
        await this.contactService.updateContact({
          id: this.contact.id,
          isFavorite: !this.contact.isFavorite
        });
        
        // 更新本地状态
        this.contact = {
          ...this.contact,
          isFavorite: !this.contact.isFavorite
        };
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
      actionIcon: $r('app.media.ic_more'),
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
          Image(this.contact!.avatar || $r('app.media.ic_avatar_default'))
            .width(80)
            .height(80)
            .borderRadius(40)
            .objectFit(ImageFit.Cover)
          
          if (this.contact!.isFavorite) {
            Image($r('app.media.ic_favorite_filled'))
              .width(24)
              .height(24)
              .fillColor('#ff6b6b')
              .position({ x: 56, y: 0 })
          }
        }
        .width(80)
        .height(80)
        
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
        Flex({ wrap: FlexWrap.Wrap, space: { main: 8, cross: 8 } }) {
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
          this.buildContactItem('电话', this.contact!.phone, $r('app.media.ic_phone'), () => {
            // TODO: 拨打电话
          })
        }
        
        if (this.contact!.email) {
          this.buildContactItem('邮箱', this.contact!.email, $r('app.media.ic_email'), () => {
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
        .height(48)
        .onClick(() => {
          appRouter.goGreetingSend(this.contact!.id);
        })
      
      Button('编辑')
        .type(ButtonType.Capsule)
        .backgroundColor('#34c759')
        .fontColor('#ffffff')
        .fontSize(16)
        .layoutWeight(1)
        .height(48)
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
        .width(60)
      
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
  buildContactItem(label: string, value: string, icon: Resource, onTap?: () => void) {
    Row({ space: 12 }) {
      Image(icon)
        .width(20)
        .height(20)
        .fillColor('#007AFF')
      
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
        Image($r('app.media.ic_arrow_right'))
          .width(16)
          .height(16)
          .fillColor('#cccccc')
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
        
        Text(DateUtils.getRelativeTime(history.createdAt))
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
          .height(56)
          .backgroundColor('#ffffff')
          .fontColor('#333333')
          .fontSize(16)
          .onClick(() => {
            this.toggleFavorite();
            this.showActionSheet = false;
          })
        
        Button('分享联系人')
          .width('100%')
          .height(56)
          .backgroundColor('#ffffff')
          .fontColor('#333333')
          .fontSize(16)
          .onClick(() => {
            // TODO: 分享功能
            this.showActionSheet = false;
          })
        
        Button('删除联系人')
          .width('100%')
          .height(56)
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
          .height(56)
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
    const labels: Record<RelationType, string> = {
      [RelationType.FAMILY]: '家人',
      [RelationType.FRIEND]: '朋友',
      [RelationType.COLLEAGUE]: '同事',
      [RelationType.OTHER]: '其他'
    };
    return labels[relation] || '其他';
  }

  /**
   * 获取关系颜色
   */
  private getRelationColor(relation: RelationType): string {
    const colors: Record<RelationType, string> = {
      [RelationType.FAMILY]: '#ff6b6b',
      [RelationType.FRIEND]: '#4ecdc4',
      [RelationType.COLLEAGUE]: '#45b7d1',
      [RelationType.OTHER]: '#96ceb4'
    };
    return colors[relation] || '#96ceb4';
  }

  /**
   * 获取性别标签
   */
  private getGenderLabel(gender: Gender): string {
    const labels: Record<Gender, string> = {
      [Gender.MALE]: '男',
      [Gender.FEMALE]: '女',
      [Gender.UNKNOWN]: '未知'
    };
    return labels[gender] || '未知';
  }
}