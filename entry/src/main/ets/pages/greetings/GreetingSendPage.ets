/**
 * 祝福语发送页面
 * 支持选择祝福语、AI生成和自定义编辑，然后发送给联系人
 */

import { AppHeader } from '../../components/common/AppHeader';
import { PageLoadingView, LoadingButton } from '../../components/common/LoadingView';
import { EmptyView } from '../../components/common/EmptyView';
import { appRouter } from '../../common/router/AppRouter';
import { ContactService } from '../../services/data/ContactService';
import { GreetingService } from '../../services/greeting/GreetingService';
import { Contact } from '../../common/types/ContactTypes';
import { Greeting, AIGreetingRequest, GreetingSendRequest } from '../../common/types/GreetingTypes';
import { GreetingStyle, GreetingOccasion, GreetingLanguage, NotificationMethod } from '../../common/types/CommonTypes';
import { DateUtils } from '../../common/utils/DateUtils';
import { hilog } from '@kit.PerformanceAnalysisKit';
import { LogConstants } from '../../common/constants/AppConstants';

@Entry
@Component
struct GreetingSendPage {
  @State contact: Contact | null = null;
  @State selectedGreeting: Greeting | null = null;
  @State customContent: string = '';
  @State loading: boolean = true;
  @State aiGenerating: boolean = false;
  @State sending: boolean = false;
  @State aiSuggestions: string[] = [];
  @State selectedStyle: GreetingStyle = GreetingStyle.WARM;
  @State selectedOccasion: GreetingOccasion = GreetingOccasion.BIRTHDAY;
  @State sendMethod: NotificationMethod = NotificationMethod.PUSH;
  @State showStyleSelector: boolean = false;
  @State showPreview: boolean = false;

  private contactId: string = '';
  private greetingId?: string;
  private contactService = ContactService.getInstance();
  private greetingService = GreetingService.getInstance();

  /**
   * 页面生命周期 - 即将出现
   */
  aboutToAppear() {
    // 获取路由参数
    const params = appRouter.getCurrentParams();
    const paramsRecord = params as Record<string, string>;
    this.contactId = paramsRecord.contactId;
    this.greetingId = paramsRecord.greetingId;
    
    if (this.contactId) {
      this.initializePage();
    } else {
      hilog.error(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, 'Contact ID not found');
      appRouter.back();
    }
  }

  /**
   * 初始化页面
   */
  private async initializePage(): Promise<void> {
    try {
      this.loading = true;
      
      // 加载联系人信息
      this.contact = await this.contactService.getContactById(this.contactId);
      
      if (!this.contact) {
        throw new Error('联系人不存在');
      }

      // 如果指定了祝福语ID，加载祝福语
      if (this.greetingId) {
        this.selectedGreeting = await this.greetingService.getGreetingById(this.greetingId);
        if (this.selectedGreeting) {
          this.customContent = this.selectedGreeting.content;
          this.selectedStyle = this.selectedGreeting.style;
          this.selectedOccasion = this.selectedGreeting.occasion;
        }
      }

      // 根据联系人生日情况设置默认场合
      if (this.contact.birthday.daysUntilBirthday === 0) {
        this.selectedOccasion = GreetingOccasion.BIRTHDAY;
      }

      // 生成AI祝福语建议
      await this.generateAISuggestions();
      
    } catch (error) {
      hilog.error(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, `Failed to initialize page: ${error}`);
    } finally {
      this.loading = false;
    }
  }

  /**
   * 生成AI祝福语建议
   */
  private async generateAISuggestions(): Promise<void> {
    try {
      this.aiGenerating = true;
      
      const request: AIGreetingRequest = {
        occasion: this.selectedOccasion,
        style: this.selectedStyle,
        contactName: this.contact!.name,
        contactRelation: this.contact!.relation,
        contactAge: this.contact!.birthday.age,
        language: GreetingLanguage.ZH_CN,
        customRequirements: `为${this.contact!.name}生成个性化祝福语`
      };

      const response = await this.greetingService.generateGreeting(request);
      
      if (response.success && response.candidates.length > 0) {
        this.aiSuggestions = response.candidates;
        
        // 如果还没有选择祝福语内容，使用第一个AI建议
        if (!this.customContent.trim()) {
          this.customContent = response.candidates[0];
        }
      }
    } catch (error) {
      hilog.error(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, `Failed to generate AI suggestions: ${error}`);
    } finally {
      this.aiGenerating = false;
    }
  }

  /**
   * 发送祝福语
   */
  private async sendGreeting(): Promise<void> {
    try {
      if (!this.customContent.trim()) {
        // TODO: 显示提示信息
        return;
      }

      this.sending = true;

      const request: GreetingSendRequest = {
        contactId: this.contactId,
        greetingId: this.selectedGreeting?.id,
        content: this.customContent.trim(),
        occasion: this.selectedOccasion,
        style: this.selectedStyle,
        method: this.sendMethod
      };

      const result = await this.greetingService.sendGreeting(request);
      
      if (result.success) {
        // TODO: 显示发送成功提示
        appRouter.back();
      } else {
        // TODO: 显示发送失败提示
      }
    } catch (error) {
      hilog.error(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, `Failed to send greeting: ${error}`);
    } finally {
      this.sending = false;
    }
  }

  /**
   * 选择AI建议
   */
  private selectAISuggestion(suggestion: string): void {
    this.customContent = suggestion;
  }

  build() {
    Column() {
      // 页面头部
      this.buildHeader()
      
      if (this.loading) {
        PageLoadingView({ message: '准备祝福语发送...' })
      } else if (!this.contact) {
        EmptyView({ 
          message: '联系人不存在',
          showAction: true,
          actionText: '返回',
          onAction: () => appRouter.back()
        })
      } else {
        this.buildContent()
      }

      // 样式选择器
      if (this.showStyleSelector) {
        this.buildStyleSelector()
      }

      // 预览对话框
      if (this.showPreview) {
        this.buildPreviewDialog()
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
      title: `发送祝福给${this.contact?.name || ''}`,
      showBack: true,
      showAction: true,
      actionText: '预览',
      onAction: () => {
        this.showPreview = true;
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
        // 联系人信息卡片
        this.buildContactInfoCard()
        
        // 祝福语编辑区域
        this.buildGreetingEditor()
        
        // AI建议
        if (this.aiSuggestions.length > 0) {
          this.buildAISuggestions()
        }
        
        // 发送设置
        this.buildSendSettings()
        
        // 发送按钮
        this.buildSendButton()
      }
      .padding(16)
    }
    .layoutWeight(1)
    .scrollBar(BarState.Off)
  }

  /**
   * 构建联系人信息卡片
   */
  @Builder
  buildContactInfoCard() {
    Row({ space: 16 }) {
      // 头像
      if (this.contact!.avatar) {
        Image(this.contact!.avatar)
          .width('60vp')
          .height('60vp')
          .borderRadius(30)
          .objectFit(ImageFit.Cover)
      } else {
        Text(this.contact!.name.charAt(0))
          .width('60vp')
          .height('60vp')
          .borderRadius(30)
          .backgroundColor('#007AFF')
          .fontColor('#ffffff')
          .fontSize(20)
          .fontWeight(FontWeight.Medium)
          .textAlign(TextAlign.Center)
      }
      
      // 信息
      Column({ space: 4 }) {
        Text(this.contact!.name)
          .fontSize(18)
          .fontWeight(FontWeight.Medium)
          .fontColor('#333333')
        
        if (this.contact!.birthday.daysUntilBirthday === 0) {
          Text('🎉 今天生日!')
            .fontSize(14)
            .fontColor('#ff6b6b')
            .fontWeight(FontWeight.Bold)
        } else if (this.contact!.birthday.daysUntilBirthday && this.contact!.birthday.daysUntilBirthday <= 7) {
          Text(`🎂 ${this.contact!.birthday.daysUntilBirthday}天后生日`)
            .fontSize(14)
            .fontColor('#ff9500')
        } else {
          Text(`${this.contact!.birthday.age}岁`)
            .fontSize(14)
            .fontColor('#666666')
        }
        
        Text(this.getRelationLabel(this.contact!.relation))
          .fontSize(12)
          .fontColor('#999999')
      }
      .alignItems(HorizontalAlign.Start)
      .layoutWeight(1)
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
   * 构建祝福语编辑器
   */
  @Builder
  buildGreetingEditor() {
    Column({ space: 12 }) {
      Row() {
        Text('祝福语内容')
          .fontSize(16)
          .fontWeight(FontWeight.Medium)
          .fontColor('#333333')
          .layoutWeight(1)
        
        // 样式选择按钮
        Button(this.getStyleLabel(this.selectedStyle))
          .type(ButtonType.Capsule)
          .fontSize(12)
          .backgroundColor('#f0f0f0')
          .fontColor('#666666')
          .height('28vp')
          .onClick(() => {
            this.showStyleSelector = true;
          })
        
        // 重新生成按钮
        Button() {
          if (this.aiGenerating) {
            LoadingProgress()
              .width('16vp')
              .height('16vp')
              .color('#007AFF')
          } else {
            Text('🔄')
              .fontSize(16)
              .fontColor('#007AFF')
          }
        }
        .type(ButtonType.Circle)
        .width('32vp')
        .height('32vp')
        .backgroundColor('transparent')
        .enabled(!this.aiGenerating)
        .onClick(() => {
          this.generateAISuggestions();
        })
      }
      
      // 文本编辑区域
      TextArea({
        placeholder: '在这里输入或编辑祝福语...',
        text: this.customContent
      })
        .fontSize(16)
        .fontColor('#333333')
        .backgroundColor('#ffffff')
        .borderRadius(8)
        .padding(12)
        .height('120vp')
        .onChange((value: string) => {
          this.customContent = value;
        })
      
      // 字数统计
      Text(`${this.customContent.length}/200`)
        .fontSize(12)
        .fontColor('#999999')
        .alignSelf(ItemAlign.End)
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
   * 构建AI建议
   */
  @Builder
  buildAISuggestions() {
    Column({ space: 12 }) {
      Row() {
        Text('AI生成建议')
          .fontSize(16)
          .fontWeight(FontWeight.Medium)
          .fontColor('#333333')
          .layoutWeight(1)
        
        if (this.aiGenerating) {
          Row({ space: 4 }) {
            LoadingProgress()
              .width('16vp')
              .height('16vp')
              .color('#007AFF')
            Text('生成中...')
              .fontSize(12)
              .fontColor('#007AFF')
          }
        }
      }
      
      if (this.aiGenerating) {
        // 加载状态
        Column({ space: 8 }) {
          ForEach([1, 2, 3], () => {
            Row()
              .width('100%')
              .height('40vp')
              .backgroundColor('#f0f0f0')
              .borderRadius(8)
              .opacity(0.6)
          })
        }
      } else {
        // AI建议列表
        Column({ space: 8 }) {
          ForEach(this.aiSuggestions, (suggestion: string, index: number) => {
            Column({ space: 8 }) {
              Text(suggestion)
                .fontSize(14)
                .fontColor('#333333')
                .lineHeight(20)
                .width('100%')
              
              Row() {
                Text(`建议${index + 1}`)
                  .fontSize(12)
                  .fontColor('#999999')
                
                Blank()
                
                Button('使用')
                  .type(ButtonType.Capsule)
                  .fontSize(12)
                  .backgroundColor('#007AFF')
                  .fontColor('#ffffff')
                  .width('50vp')
                  .height('24vp')
                  .onClick(() => {
                    this.selectAISuggestion(suggestion);
                  })
              }
            }
            .width('100%')
            .padding(12)
            .backgroundColor(this.customContent === suggestion ? '#e8f4ff' : '#f8f9fa')
            .borderRadius(8)
            .onClick(() => {
              this.selectAISuggestion(suggestion);
            })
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
   * 构建发送设置
   */
  @Builder
  buildSendSettings() {
    Column({ space: 12 }) {
      Text('发送设置')
        .fontSize(16)
        .fontWeight(FontWeight.Medium)
        .fontColor('#333333')
        .alignSelf(ItemAlign.Start)
      
      // 发送方式选择
      Column({ space: 8 }) {
        Text('发送方式')
          .fontSize(14)
          .fontColor('#666666')
          .alignSelf(ItemAlign.Start)
        
        Row({ space: 12 }) {
          this.buildSendMethodOption('推送通知', NotificationMethod.PUSH, '📱')
          this.buildSendMethodOption('短信', NotificationMethod.SMS, '💬')
          this.buildSendMethodOption('邮件', NotificationMethod.EMAIL, '📧')
        }
      }
      
      // 场合选择
      Column({ space: 8 }) {
        Text('祝福场合')
          .fontSize(14)
          .fontColor('#666666')
          .alignSelf(ItemAlign.Start)
        
        Row({ space: 8 }) {
          this.buildOccasionChip('生日', GreetingOccasion.BIRTHDAY)
          this.buildOccasionChip('节日', GreetingOccasion.HOLIDAY)
          this.buildOccasionChip('其他', GreetingOccasion.OTHER)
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
   * 构建发送方式选项
   */
  @Builder
  buildSendMethodOption(label: string, method: NotificationMethod, icon: string) {
    Column({ space: 4 }) {
      Text(icon)
        .fontSize(24)
        .width('24vp')
        .height('24vp')
        .textAlign(TextAlign.Center)
      
      Text(label)
        .fontSize(12)
        .fontColor(this.sendMethod === method ? '#007AFF' : '#666666')
    }
    .width('60vp')
    .padding(8)
    .borderRadius(8)
    .backgroundColor(this.sendMethod === method ? '#e8f4ff' : '#f8f9fa')
    .onClick(() => {
      this.sendMethod = method;
    })
  }

  /**
   * 构建场合标签
   */
  @Builder
  buildOccasionChip(label: string, occasion: GreetingOccasion) {
    Button(label)
      .type(ButtonType.Capsule)
      .fontSize(14)
      .fontColor(this.selectedOccasion === occasion ? '#ffffff' : '#666666')
      .backgroundColor(this.selectedOccasion === occasion ? '#007AFF' : '#f0f0f0')
      .height('32vp')
      .onClick(() => {
        this.selectedOccasion = occasion;
        this.generateAISuggestions();
      })
  }

  /**
   * 构建发送按钮
   */
  @Builder
  buildSendButton() {
    LoadingButton({
      text: '发送祝福',
      loadingText: '发送中...',
      loading: this.sending,
      disabled: !this.customContent.trim(),
      backgroundColorStr: '#ff6b6b',
      heightValue: 48,
      onButtonClick: () => {
        this.sendGreeting();
      }
    })
  }

  /**
   * 构建样式选择器
   */
  @Builder
  buildStyleSelector() {
    Column() {
      // 背景遮罩
      Row()
        .width('100%')
        .layoutWeight(1)
        .backgroundColor('rgba(0,0,0,0.3)')
        .onClick(() => {
          this.showStyleSelector = false;
        })
      
      // 选择器内容
      Column({ space: 16 }) {
        Text('选择祝福语风格')
          .fontSize(18)
          .fontWeight(FontWeight.Medium)
          .fontColor('#333333')
        
        Column({ space: 8 }) {
          this.buildStyleOption('温馨', GreetingStyle.WARM, '温暖贴心，适合亲密关系')
          this.buildStyleOption('正式', GreetingStyle.FORMAL, '庄重得体，适合正式场合')
          this.buildStyleOption('幽默', GreetingStyle.HUMOROUS, '轻松诙谐，增添欢乐气氛')
          this.buildStyleOption('诗意', GreetingStyle.POETIC, '优美文雅，富有诗意')
          this.buildStyleOption('简洁', GreetingStyle.SIMPLE, '简单直接，朴实真诚')
        }
        
        Button('确定')
          .width('100%')
          .height('44vp')
          .backgroundColor('#007AFF')
          .fontColor('#ffffff')
          .fontSize(16)
          .onClick(() => {
            this.showStyleSelector = false;
            this.generateAISuggestions();
          })
      }
      .width('100%')
      .padding(16)
      .backgroundColor('#ffffff')
      .borderRadius({ topLeft: 16, topRight: 16 })
    }
    .width('100%')
    .height('100%')
    .position({ x: 0, y: 0 })
  }

  /**
   * 构建样式选项
   */
  @Builder
  buildStyleOption(label: string, style: GreetingStyle, description: string) {
    Row({ space: 12 }) {
      Radio({ value: style.toString(), group: 'style' })
        .checked(this.selectedStyle === style)
        .onChange((isChecked: boolean) => {
          if (isChecked) {
            this.selectedStyle = style;
          }
        })
      
      Column({ space: 4 }) {
        Text(label)
          .fontSize(16)
          .fontColor('#333333')
          .alignSelf(ItemAlign.Start)
        
        Text(description)
          .fontSize(12)
          .fontColor('#666666')
          .alignSelf(ItemAlign.Start)
      }
      .alignItems(HorizontalAlign.Start)
      .layoutWeight(1)
    }
    .width('100%')
    .padding(12)
    .borderRadius(8)
    .backgroundColor('#f8f9fa')
    .onClick(() => {
      this.selectedStyle = style;
    })
  }

  /**
   * 构建预览对话框
   */
  @Builder
  buildPreviewDialog() {
    Column() {
      // 背景遮罩
      Row()
        .width('100%')
        .layoutWeight(1)
        .backgroundColor('rgba(0,0,0,0.3)')
        .onClick(() => {
          this.showPreview = false;
        })
      
      // 预览内容
      Column({ space: 16 }) {
        Row() {
          Text('祝福语预览')
            .fontSize(18)
            .fontWeight(FontWeight.Medium)
            .fontColor('#333333')
            .layoutWeight(1)
          
          Button() {
            Text('✕')
              .fontSize(20)
              .fontColor('#666666')
          }
          .type(ButtonType.Circle)
          .width('32vp')
          .height('32vp')
          .backgroundColor('transparent')
          .onClick(() => {
            this.showPreview = false;
          })
        }
        
        // 预览卡片
        Column({ space: 12 }) {
          Row({ space: 8 }) {
            Text('发送给:')
              .fontSize(14)
              .fontColor('#666666')
            
            Text(this.contact!.name)
              .fontSize(14)
              .fontColor('#333333')
              .fontWeight(FontWeight.Medium)
          }
          .alignSelf(ItemAlign.Start)
          
          Text(this.customContent || '暂无内容')
            .fontSize(16)
            .fontColor('#333333')
            .lineHeight(24)
            .backgroundColor('#f8f9fa')
            .padding(16)
            .borderRadius(8)
            .width('100%')
          
          Row({ space: 8 }) {
            Text('方式:')
              .fontSize(12)
              .fontColor('#666666')
            
            Text(this.getSendMethodLabel(this.sendMethod))
              .fontSize(12)
              .fontColor('#666666')
            
            Text('风格:')
              .fontSize(12)
              .fontColor('#666666')
            
            Text(this.getStyleLabel(this.selectedStyle))
              .fontSize(12)
              .fontColor('#666666')
          }
          .alignSelf(ItemAlign.Start)
        }
        
        Row({ space: 12 }) {
          Button('编辑')
            .layoutWeight(1)
            .height('44vp')
            .backgroundColor('#f0f0f0')
            .fontColor('#333333')
            .onClick(() => {
              this.showPreview = false;
            })
          
          LoadingButton({
            text: '确认发送',
            loadingText: '发送中...',
            loading: this.sending,
            widthValue: 120,
            heightValue: 44,
            backgroundColorStr: '#ff6b6b',
            onButtonClick: () => {
              this.showPreview = false;
              this.sendGreeting();
            }
          })
        }
      }
      .width('90%')
      .padding(20)
      .backgroundColor('#ffffff')
      .borderRadius(16)
    }
    .width('100%')
    .height('100%')
    .justifyContent(FlexAlign.Center)
    .position({ x: 0, y: 0 })
  }

  /**
   * 获取关系标签
   */
  private getRelationLabel(relation: string): string {
    switch (relation) {
      case 'family':
        return '家人';
      case 'friend':
        return '朋友';
      case 'colleague':
        return '同事';
      case 'other':
        return '其他';
      default:
        return '其他';
    }
  }

  /**
   * 获取样式标签
   */
  private getStyleLabel(style: GreetingStyle): string {
    switch (style) {
      case GreetingStyle.WARM:
        return '温馨';
      case GreetingStyle.FORMAL:
        return '正式';
      case GreetingStyle.HUMOROUS:
        return '幽默';
      case GreetingStyle.POETIC:
        return '诗意';
      case GreetingStyle.SIMPLE:
        return '简洁';
      default:
        return '简洁';
    }
  }

  /**
   * 获取发送方式标签
   */
  private getSendMethodLabel(method: NotificationMethod): string {
    switch (method) {
      case NotificationMethod.PUSH:
        return '推送通知';
      case NotificationMethod.SMS:
        return '短信';
      case NotificationMethod.EMAIL:
        return '邮件';
      default:
        return '推送通知';
    }
  }
}