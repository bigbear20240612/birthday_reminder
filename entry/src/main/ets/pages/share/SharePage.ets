/**
 * 分享页面
 * 提供祝福语和生日提醒的分享功能
 */

import { SocialShareService, SharePlatform, ShareTemplate, ShareContentType } from '../../services/social/SocialShareService';
import { Contact } from '../../common/types/ContactTypes';
import { Greeting } from '../../common/types/GreetingTypes';
import { UIConstants } from '../../common/constants/AppConstants';

@Entry
@Component
struct SharePage {
  @State shareContent: string = '';
  @State shareTitle: string = '';
  @State availablePlatforms: SharePlatform[] = [];
  @State shareTemplates: ShareTemplate[] = [];
  @State selectedTemplate: string = '';
  @State showTemplateDialog: boolean = false;
  @State showCustomContentDialog: boolean = false;
  @State customContent: string = '';
  @State isGeneratingImage: boolean = false;
  @State shareImageUrl: string = '';

  // 传入的数据
  @State contact: Contact | null = null;
  @State greeting: Greeting | null = null;
  @State shareType: 'greeting' | 'birthday' | 'contact' = 'greeting';

  private socialShareService = SocialShareService.getInstance();

  aboutToAppear() {
    this.initializePage();
  }

  /**
   * 初始化页面
   */
  async initializePage() {
    try {
      // 获取可用的分享平台
      this.availablePlatforms = await this.socialShareService.getAvailableSharePlatforms();
      
      // 获取分享模板
      this.shareTemplates = this.socialShareService.getShareTemplates();
      
      // 生成默认分享内容
      this.generateShareContent();
      
    } catch (error) {
      console.error('Failed to initialize share page:', error);
    }
  }

  /**
   * 生成分享内容
   */
  generateShareContent() {
    if (this.shareType === 'greeting' && this.greeting && this.contact) {
      this.shareTitle = `给${this.contact.name}的生日祝福`;
      this.shareContent = `🎉 给${this.contact.name}的生日祝福：\n\n${this.greeting.content}\n\n来自生日提醒助手 💝`;
    } else if (this.shareType === 'birthday' && this.contact) {
      this.shareTitle = '生日提醒';
      this.shareContent = this.formatBirthdayContent();
    } else if (this.shareType === 'contact' && this.contact) {
      this.shareTitle = '联系人信息';
      this.shareContent = this.formatContactContent();
    }
  }

  /**
   * 分享到指定平台
   */
  async shareToplatform(platform: SharePlatform) {
    try {
      let result;
      
      if (this.shareType === 'greeting' && this.greeting && this.contact) {
        result = await this.socialShareService.shareGreeting(this.greeting, this.contact, {
          platform,
          content: this.shareContent,
          title: this.shareTitle
        });
      } else if (this.shareType === 'birthday' && this.contact) {
        result = await this.socialShareService.shareBirthdayReminder(this.contact, {
          platform,
          content: this.shareContent,
          title: this.shareTitle
        });
      } else if (this.shareType === 'contact' && this.contact) {
        result = await this.socialShareService.shareContact(this.contact, {
          platform,
          content: this.shareContent,
          title: this.shareTitle
        });
      }

      if (result?.success) {
        this.showSuccessToast('分享成功');
      } else {
        this.showErrorToast(result?.message || '分享失败');
      }
    } catch (error) {
      console.error('Share failed:', error);
      this.showErrorToast('分享失败');
    }
  }

  /**
   * 使用模板
   */
  async useTemplate(templateId: string) {
    try {
      const template = this.shareTemplates.find(t => t.id === templateId);
      if (!template) return;

      const templateData = {
        contactName: this.contact?.name || '',
        greetingContent: this.greeting?.content || '',
        birthdayDate: this.contact?.birthday.date ? this.formatBirthdayDate(this.contact.birthday.date) : '',
        relationText: this.contact?.relation ? `关系：${this.contact.relation}` : '',
        timeText: this.getBirthdayTimeText()
      };

      this.shareContent = await this.socialShareService.useShareTemplate(templateId, templateData);
      this.selectedTemplate = templateId;
      this.showTemplateDialog = false;
      
      this.showSuccessToast('模板应用成功');
    } catch (error) {
      console.error('Failed to use template:', error);
      this.showErrorToast('模板应用失败');
    }
  }

  /**
   * 生成分享图片
   */
  async generateShareImage() {
    if (!this.contact) return;

    try {
      this.isGeneratingImage = true;
      this.shareImageUrl = await this.socialShareService.createShareImage(
        this.shareContent,
        this.contact,
        'birthday_card'
      );
      this.showSuccessToast('图片生成成功');
    } catch (error) {
      console.error('Failed to generate share image:', error);
      this.showErrorToast('图片生成失败');
    } finally {
      this.isGeneratingImage = false;
    }
  }

  /**
   * 自定义分享内容
   */
  onCustomContent() {
    this.customContent = this.shareContent;
    this.showCustomContentDialog = true;
  }

  /**
   * 确认自定义内容
   */
  confirmCustomContent() {
    this.shareContent = this.customContent;
    this.showCustomContentDialog = false;
    this.showSuccessToast('内容更新成功');
  }

  build() {
    Column() {
      // 导航栏
      Row() {
        Button() {
          Image($r('app.media.ic_back'))
            .width('20vp')
            .height('20vp')
            .fillColor($r('app.color.text_primary'))
        }
        .type(ButtonType.Circle)
        .backgroundColor(Color.Transparent)
        .onClick(() => {
          // 返回上一页
        })

        Text('分享')
          .fontSize(UIConstants.FONT_SIZE_TITLE)
          .fontWeight(FontWeight.Medium)
          .fontColor($r('app.color.text_primary'))
          .layoutWeight(1)
          .textAlign(TextAlign.Center)

        Button() {
          Image($r('app.media.ic_more'))
            .width('20vp')
            .height('20vp')
            .fillColor($r('app.color.text_primary'))
        }
        .type(ButtonType.Circle)
        .backgroundColor(Color.Transparent)
        .onClick(() => {
          this.showTemplateDialog = true;
        })
      }
      .width('100%')
      .height('56vp')
      .padding({
        left: UIConstants.DEFAULT_PADDING,
        right: UIConstants.DEFAULT_PADDING
      })
      .justifyContent(FlexAlign.SpaceBetween)
      .alignItems(VerticalAlign.Center)

      Scroll() {
        Column({ space: UIConstants.LARGE_PADDING }) {
          // 分享预览卡片
          Card() {
            Column({ space: UIConstants.DEFAULT_PADDING }) {
              Row() {
                Text(this.shareTitle)
                  .fontSize(UIConstants.FONT_SIZE_HEADING)
                  .fontWeight(FontWeight.Medium)
                  .fontColor($r('app.color.text_primary'))
                  .layoutWeight(1)

                Button('编辑')
                  .type(ButtonType.Normal)
                  .backgroundColor($r('app.color.secondary'))
                  .fontColor(Color.White)
                  .fontSize(UIConstants.FONT_SIZE_CAPTION)
                  .padding({ left: 12, right: 12, top: 6, bottom: 6 })
                  .onClick(() => this.onCustomContent())
              }
              .width('100%')

              Text(this.shareContent)
                .fontSize(UIConstants.FONT_SIZE_BODY)
                .fontColor($r('app.color.text_secondary'))
                .lineHeight(20)
                .maxLines(6)
                .textOverflow({ overflow: TextOverflow.Ellipsis })

              // 联系人信息
              if (this.contact) {
                Row({ space: UIConstants.SMALL_PADDING }) {
                  if (this.contact.avatar) {
                    Image(this.contact.avatar)
                      .width('32vp')
                      .height('32vp')
                      .borderRadius(16)
                  } else {
                    Circle({ width: 32, height: 32 })
                      .fill($r('app.color.primary'))
                      .overlay(
                        Text(this.contact.name.charAt(0))
                          .fontSize(14)
                          .fontColor(Color.White)
                          .textAlign(TextAlign.Center)
                      )
                  }

                  Column({ space: 2 }) {
                    Text(this.contact.name)
                      .fontSize(UIConstants.FONT_SIZE_BODY)
                      .fontWeight(FontWeight.Medium)
                      .fontColor($r('app.color.text_primary'))

                    if (this.contact.relation) {
                      Text(this.contact.relation)
                        .fontSize(UIConstants.FONT_SIZE_CAPTION)
                        .fontColor($r('app.color.text_secondary'))
                    }
                  }
                  .alignItems(HorizontalAlign.Start)
                }
                .width('100%')
                .padding({
                  top: UIConstants.SMALL_PADDING,
                  bottom: UIConstants.SMALL_PADDING
                })
                .backgroundColor($r('app.color.background'))
                .borderRadius(UIConstants.BORDER_RADIUS)
              }
            }
            .width('100%')
            .padding(UIConstants.DEFAULT_PADDING)
          }

          // 生成分享图片
          Card() {
            Column({ space: UIConstants.DEFAULT_PADDING }) {
              Row() {
                Text('分享图片')
                  .fontSize(UIConstants.FONT_SIZE_HEADING)
                  .fontWeight(FontWeight.Medium)
                  .fontColor($r('app.color.text_primary'))
                  .layoutWeight(1)

                Button() {
                  if (this.isGeneratingImage) {
                    LoadingProgress()
                      .width('16vp')
                      .height('16vp')
                      .color(Color.White)
                  } else {
                    Text('生成图片')
                      .fontSize(UIConstants.FONT_SIZE_CAPTION)
                      .fontColor(Color.White)
                  }
                }
                .type(ButtonType.Normal)
                .backgroundColor($r('app.color.primary'))
                .padding({ left: 16, right: 16, top: 8, bottom: 8 })
                .enabled(!this.isGeneratingImage)
                .onClick(() => this.generateShareImage())
              }
              .width('100%')

              if (this.shareImageUrl) {
                Image(this.shareImageUrl)
                  .width('100%')
                  .height('200vp')
                  .objectFit(ImageFit.Cover)
                  .borderRadius(UIConstants.BORDER_RADIUS)
              } else {
                Column() {
                  Image($r('app.media.ic_image'))
                    .width('48vp')
                    .height('48vp')
                    .fillColor($r('app.color.text_secondary'))

                  Text('点击生成精美的分享图片')
                    .fontSize(UIConstants.FONT_SIZE_BODY)
                    .fontColor($r('app.color.text_secondary'))
                    .margin({ top: UIConstants.SMALL_PADDING })
                }
                .width('100%')
                .height('120vp')
                .justifyContent(FlexAlign.Center)
                .alignItems(HorizontalAlign.Center)
                .backgroundColor($r('app.color.background'))
                .borderRadius(UIConstants.BORDER_RADIUS)
              }
            }
            .width('100%')
            .padding(UIConstants.DEFAULT_PADDING)
          }

          // 分享平台
          Card() {
            Column({ space: UIConstants.DEFAULT_PADDING }) {
              Text('选择分享方式')
                .fontSize(UIConstants.FONT_SIZE_HEADING)
                .fontWeight(FontWeight.Medium)
                .fontColor($r('app.color.text_primary'))

              Grid() {
                ForEach(this.availablePlatforms, (platform: SharePlatform) => {
                  GridItem() {
                    this.buildPlatformItem(platform)
                  }
                })
              }
              .columnsTemplate('1fr 1fr 1fr 1fr')
              .rowsGap(UIConstants.DEFAULT_PADDING)
              .columnsGap(UIConstants.DEFAULT_PADDING)
              .width('100%')
            }
            .width('100%')
            .padding(UIConstants.DEFAULT_PADDING)
          }
        }
        .width('100%')
        .padding(UIConstants.DEFAULT_PADDING)
      }
      .layoutWeight(1)
    }
    .width('100%')
    .height('100%')
    .backgroundColor($r('app.color.background'))
    // 模板选择对话框
    .bindSheet($$this.showTemplateDialog, this.buildTemplateDialog(), {
      height: 400,
      dragBar: true
    })
    // 自定义内容对话框
    .bindSheet($$this.showCustomContentDialog, this.buildCustomContentDialog(), {
      height: 300,
      dragBar: true
    })
  }

  /**
   * 构建分享平台项
   */
  @Builder
  buildPlatformItem(platform: SharePlatform) {
    Column({ space: UIConstants.SMALL_PADDING }) {
      Image(this.getPlatformIcon(platform))
        .width('40vp')
        .height('40vp')
        .fillColor($r('app.color.primary'))

      Text(this.getPlatformName(platform))
        .fontSize(UIConstants.FONT_SIZE_CAPTION)
        .fontColor($r('app.color.text_primary'))
        .maxLines(1)
        .textOverflow({ overflow: TextOverflow.Ellipsis })
    }
    .width('100%')
    .padding(UIConstants.DEFAULT_PADDING)
    .backgroundColor($r('app.color.card_background'))
    .borderRadius(UIConstants.CARD_BORDER_RADIUS)
    .alignItems(HorizontalAlign.Center)
    .onClick(() => this.shareToplatform(platform))
  }

  /**
   * 构建模板选择对话框
   */
  @Builder
  buildTemplateDialog() {
    Column({ space: UIConstants.DEFAULT_PADDING }) {
      Text('选择分享模板')
        .fontSize(UIConstants.FONT_SIZE_HEADING)
        .fontWeight(FontWeight.Medium)
        .fontColor($r('app.color.text_primary'))

      Scroll() {
        Column({ space: UIConstants.SMALL_PADDING }) {
          ForEach(this.shareTemplates, (template: ShareTemplate) => {
            Row({ space: UIConstants.DEFAULT_PADDING }) {
              Column({ space: 4 }) {
                Text(template.name)
                  .fontSize(UIConstants.FONT_SIZE_BODY)
                  .fontWeight(FontWeight.Medium)
                  .fontColor($r('app.color.text_primary'))

                Text(template.description)
                  .fontSize(UIConstants.FONT_SIZE_CAPTION)
                  .fontColor($r('app.color.text_secondary'))
                  .maxLines(2)
                  .textOverflow({ overflow: TextOverflow.Ellipsis })

                Row({ space: 4 }) {
                  ForEach(template.tags.slice(0, 3), (tag: string) => {
                    Text(tag)
                      .fontSize(UIConstants.FONT_SIZE_CAPTION)
                      .fontColor($r('app.color.primary'))
                      .padding({ left: 6, right: 6, top: 2, bottom: 2 })
                      .backgroundColor($r('app.color.primary_background'))
                      .borderRadius(4)
                  })
                }
                .margin({ top: 4 })
              }
              .layoutWeight(1)
              .alignItems(HorizontalAlign.Start)

              Button('使用')
                .type(ButtonType.Normal)
                .backgroundColor(this.selectedTemplate === template.id ? $r('app.color.primary') : $r('app.color.secondary'))
                .fontColor(Color.White)
                .fontSize(UIConstants.FONT_SIZE_CAPTION)
                .padding({ left: 12, right: 12, top: 6, bottom: 6 })
                .onClick(() => this.useTemplate(template.id))
            }
            .width('100%')
            .padding(UIConstants.DEFAULT_PADDING)
            .backgroundColor($r('app.color.card_background'))
            .borderRadius(UIConstants.BORDER_RADIUS)
          })
        }
      }
      .layoutWeight(1)
    }
    .width('100%')
    .height('100%')
    .padding(UIConstants.LARGE_PADDING)
  }

  /**
   * 构建自定义内容对话框
   */
  @Builder
  buildCustomContentDialog() {
    Column({ space: UIConstants.LARGE_PADDING }) {
      Text('编辑分享内容')
        .fontSize(UIConstants.FONT_SIZE_HEADING)
        .fontWeight(FontWeight.Medium)
        .fontColor($r('app.color.text_primary'))

      TextArea({ text: this.customContent, placeholder: '请输入分享内容...' })
        .width('100%')
        .height('120vp')
        .borderRadius(UIConstants.BORDER_RADIUS)
        .backgroundColor($r('app.color.background'))
        .onChange((value: string) => {
          this.customContent = value;
        })

      Row({ space: UIConstants.DEFAULT_PADDING }) {
        Button('取消')
          .type(ButtonType.Normal)
          .backgroundColor($r('app.color.divider'))
          .fontColor($r('app.color.text_primary'))
          .layoutWeight(1)
          .onClick(() => {
            this.showCustomContentDialog = false;
          })

        Button('确定')
          .type(ButtonType.Normal)
          .backgroundColor($r('app.color.primary'))
          .fontColor(Color.White)
          .layoutWeight(1)
          .onClick(() => this.confirmCustomContent())
      }
      .width('100%')
    }
    .width('100%')
    .padding(UIConstants.LARGE_PADDING)
  }

  // 辅助方法

  private getPlatformIcon(platform: SharePlatform): Resource {
    const iconMap = {
      [SharePlatform.WECHAT]: $r('app.media.ic_wechat'),
      [SharePlatform.WECHAT_MOMENTS]: $r('app.media.ic_wechat_moments'),
      [SharePlatform.QQ]: $r('app.media.ic_qq'),
      [SharePlatform.QQ_ZONE]: $r('app.media.ic_qq_zone'),
      [SharePlatform.WEIBO]: $r('app.media.ic_weibo'),
      [SharePlatform.DINGTALK]: $r('app.media.ic_dingtalk'),
      [SharePlatform.SMS]: $r('app.media.ic_sms'),
      [SharePlatform.EMAIL]: $r('app.media.ic_email'),
      [SharePlatform.SYSTEM]: $r('app.media.ic_share')
    };
    return iconMap[platform] || $r('app.media.ic_share');
  }

  private getPlatformName(platform: SharePlatform): string {
    const nameMap = {
      [SharePlatform.WECHAT]: '微信好友',
      [SharePlatform.WECHAT_MOMENTS]: '朋友圈',
      [SharePlatform.QQ]: 'QQ好友',
      [SharePlatform.QQ_ZONE]: 'QQ空间',
      [SharePlatform.WEIBO]: '微博',
      [SharePlatform.DINGTALK]: '钉钉',
      [SharePlatform.SMS]: '短信',
      [SharePlatform.EMAIL]: '邮件',
      [SharePlatform.SYSTEM]: '更多'
    };
    return nameMap[platform] || '分享';
  }

  private formatBirthdayContent(): string {
    if (!this.contact || !this.contact.birthday.date) return '';

    const birthday = new Date(this.contact.birthday.date);
    const today = new Date();
    const thisYear = today.getFullYear();
    const thisYearBirthday = new Date(thisYear, birthday.getMonth(), birthday.getDate());
    
    let nextBirthday = thisYearBirthday;
    if (thisYearBirthday < today) {
      nextBirthday = new Date(thisYear + 1, birthday.getMonth(), birthday.getDate());
    }

    const daysUntil = Math.ceil((nextBirthday.getTime() - today.getTime()) / (1000 * 60 * 60 * 24));
    const dateStr = `${birthday.getMonth() + 1}月${birthday.getDate()}日`;

    if (daysUntil === 0) {
      return `🎂 今天是${this.contact.name}的生日（${dateStr}）！\n别忘记送上祝福哦～\n\n来自生日提醒助手 🎈`;
    } else {
      return `📅 ${this.contact.name}的生日还有${daysUntil}天！\n生日：${dateStr}\n${this.contact.relation ? `关系：${this.contact.relation}` : ''}\n\n来自生日提醒助手 ⏰`;
    }
  }

  private formatContactContent(): string {
    if (!this.contact) return '';

    let content = `👤 ${this.contact.name}\n`;
    
    if (this.contact.birthday.date) {
      const birthday = new Date(this.contact.birthday.date);
      content += `🎂 生日：${birthday.getMonth() + 1}月${birthday.getDate()}日\n`;
    }
    
    if (this.contact.relation) {
      content += `💫 关系：${this.contact.relation}\n`;
    }
    
    if (this.contact.phone) {
      content += `📱 电话：${this.contact.phone}\n`;
    }
    
    if (this.contact.email) {
      content += `✉️ 邮箱：${this.contact.email}\n`;
    }

    content += '\n来自生日提醒助手 📱';
    
    return content;
  }

  private formatBirthdayDate(dateStr: string): string {
    const date = new Date(dateStr);
    return `${date.getMonth() + 1}月${date.getDate()}日`;
  }

  private getBirthdayTimeText(): string {
    if (!this.contact || !this.contact.birthday.date) return '';

    const birthday = new Date(this.contact.birthday.date);
    const today = new Date();
    const thisYear = today.getFullYear();
    const thisYearBirthday = new Date(thisYear, birthday.getMonth(), birthday.getDate());
    
    let nextBirthday = thisYearBirthday;
    if (thisYearBirthday < today) {
      nextBirthday = new Date(thisYear + 1, birthday.getMonth(), birthday.getDate());
    }

    const daysUntil = Math.ceil((nextBirthday.getTime() - today.getTime()) / (1000 * 60 * 60 * 24));
    
    if (daysUntil === 0) {
      return '就是今天';
    } else if (daysUntil === 1) {
      return '是明天';
    } else {
      return `还有${daysUntil}天`;
    }
  }

  private showSuccessToast(message: string) {
    // TODO: 实现成功提示
    console.log('Success:', message);
  }

  private showErrorToast(message: string) {
    // TODO: 实现错误提示
    console.error('Error:', message);
  }
}