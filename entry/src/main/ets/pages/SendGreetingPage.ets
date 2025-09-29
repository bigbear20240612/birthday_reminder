/**
 * 发送祝福页面
 * 提供生日祝福发送功能，包括祝福语模板选择、自定义编辑和发送
 */

import { ContactService } from '../services/data/ContactService';
import { Contact } from '../common/types/ContactTypes';
import { hilog } from '@kit.PerformanceAnalysisKit';
import { LogConstants } from '../common/constants/AppConstants';
import { promptAction } from '@kit.ArkUI';
import router from '@ohos.router';
import { BusinessError } from '@ohos.base';

interface GreetingTemplate {
  id: string;
  title: string;
  content: string;
  category: string;
  isHot: boolean;
}

@Entry
@Component
struct SendGreetingPage {
  @State contact: Contact | null = null;
  @State loading: boolean = true;
  @State selectedTemplate: GreetingTemplate | null = null;
  @State customMessage: string = '';
  @State selectedCategory: string = '通用';
  @State sending: boolean = false;

  // 祝福语模板
  private greetingTemplates: GreetingTemplate[] = [
    {
      id: '1',
      title: '温馨通用',
      content: '愿你的生日充满无穷的快乐，愿你今天的回忆温馨，愿你今天的梦想甜美，愿你这一年称心如意！生日快乐！',
      category: '通用',
      isHot: true
    },
    {
      id: '2',
      title: '朋友祝福',
      content: '在你生日的这一天，将快乐的音符，作为礼物送给你，愿你拥有365个美丽的日子！祝你生日快乐，友谊长存！',
      category: '朋友',
      isHot: true
    },
    {
      id: '3',
      title: '家人祝福',
      content: '亲爱的家人，愿美妙的香味时刻围绕着你，使你的人生充满幸福喜悦，永浴于无止境的欢乐年华！生日快乐！',
      category: '家人',
      isHot: false
    },
    {
      id: '4',
      title: '同事祝福',
      content: '在这特殊的日子里，祝你身体健康，工作顺利，生活幸福！愿新的一年带给你更多的成功和快乐！',
      category: '同事',
      isHot: false
    },
    {
      id: '5',
      title: '长辈祝福',
      content: '您的生日让我想起您对我的体贴，还有您为我所做的一切。我希望您所有的日子都充满着幸福、欢乐与温馨！',
      category: '长辈',
      isHot: true
    },
    {
      id: '6',
      title: '创意祝福',
      content: '今天是你的生日，我用彩虹为你织一件外衣，用阳光为你酿一壶美酒，用星星为你点亮生日蜡烛。祝你生日快乐！',
      category: '通用',
      isHot: false
    }
  ];

  private contactService = ContactService.getInstance();

  async aboutToAppear() {
    hilog.info(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, '[SendGreeting] Page aboutToAppear');
    await this.loadContactInfo();
  }

  aboutToDisappear() {
    hilog.info(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, '[SendGreeting] Page aboutToDisappear');
  }

  private async loadContactInfo(): Promise<void> {
    try {
      this.loading = true;
      const params = router.getParams() as Record<string, Object>;
      const contactId = params?.contactId as string;

      if (contactId) {
        this.contact = await this.contactService.getContactById(contactId);
        // 根据联系人关系智能推荐祝福语类别
        if (this.contact) {
          this.selectedCategory = this.getRecommendedCategory(this.contact.relation);
        }
      }
    } catch (error) {
      hilog.error(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, `[SendGreeting] Failed to load contact: ${error}`);
      promptAction.showToast({
        message: '加载联系人信息失败',
        duration: 2000
      });
      setTimeout(() => router.back(), 1500);
    } finally {
      this.loading = false;
    }
  }

  private getRecommendedCategory(relation: string): string {
    switch (relation) {
      case '家人':
        return '家人';
      case '朋友':
        return '朋友';
      case '同事':
        return '同事';
      case '同学':
        return '朋友';
      default:
        return '通用';
    }
  }

  private getFilteredTemplates(): GreetingTemplate[] {
    return this.greetingTemplates.filter(template =>
      this.selectedCategory === '通用' || template.category === this.selectedCategory
    );
  }

  private selectTemplate(template: GreetingTemplate): void {
    this.selectedTemplate = template;
    this.customMessage = template.content;
  }

  private async sendGreeting(): Promise<void> {
    if (!this.contact) {
      promptAction.showToast({
        message: '联系人信息错误',
        duration: 2000
      });
      return;
    }

    if (!this.customMessage.trim()) {
      promptAction.showToast({
        message: '请输入祝福内容',
        duration: 2000
      });
      return;
    }

    this.sending = true;
    try {
      // 模拟发送祝福的过程
      await new Promise<void>(resolve => setTimeout(resolve, 2000));

      hilog.info(LogConstants.DOMAIN_APP, LogConstants.TAG_APP,
        `[SendGreeting] Sent greeting to ${this.contact.name}: ${this.customMessage.substring(0, 20)}...`);

      promptAction.showToast({
        message: `祝福已发送给 ${this.contact.name}！`,
        duration: 3000
      });

      // 发送成功后返回上一页
      setTimeout(() => router.back(), 2000);

    } catch (error) {
      hilog.error(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, `[SendGreeting] Failed to send greeting: ${error}`);
      promptAction.showToast({
        message: '发送失败，请重试',
        duration: 2000
      });
    } finally {
      this.sending = false;
    }
  }

  build() {
    Column() {
      // 标题栏
      Row() {
        Button('←')
          .type(ButtonType.Circle)
          .width(40)
          .height(40)
          .backgroundColor('#f0f0f0')
          .fontColor('#333333')
          .fontSize(18)
          .onClick(() => {
            router.back();
          })

        Text('发送祝福')
          .fontSize(20)
          .fontWeight(FontWeight.Bold)
          .fontColor('#333333')
          .layoutWeight(1)
          .textAlign(TextAlign.Center)

        Text('    ') // 占位符，保持居中对齐
          .width(40)
      }
      .width('100%')
      .padding({ left: 16, right: 16, top: 8, bottom: 8 })
      .backgroundColor('#ffffff')

      if (this.loading) {
        // 加载状态
        Column() {
          LoadingProgress()
            .width(48)
            .height(48)
            .color('#4ECDC4')

          Text('加载中...')
            .fontSize(14)
            .fontColor('#666666')
            .margin({ top: 16 })
        }
        .width('100%')
        .height('100%')
        .justifyContent(FlexAlign.Center)
      } else if (this.contact) {
        Scroll() {
          Column({ space: 16 }) {
            // 收件人信息
            Column({ space: 12 }) {
              Text('收件人')
                .fontSize(16)
                .fontWeight(FontWeight.Medium)
                .fontColor('#333333')
                .alignSelf(ItemAlign.Start)

              Row({ space: 12 }) {
                // 头像
                Column() {
                  Text(this.contact.name.charAt(0))
                    .fontSize(18)
                    .fontWeight(FontWeight.Bold)
                    .fontColor('#FFFFFF')
                }
                .width(48)
                .height(48)
                .borderRadius(24)
                .backgroundColor('#4ECDC4')
                .justifyContent(FlexAlign.Center)

                // 信息
                Column({ space: 4 }) {
                  Row({ space: 8 }) {
                    Text(this.contact.name)
                      .fontSize(16)
                      .fontWeight(FontWeight.Medium)
                      .fontColor('#333333')

                    if (this.contact.birthday.isLunar) {
                      Text('农历')
                        .fontSize(10)
                        .fontColor('#ff6b6b')
                        .backgroundColor('#fff0f0')
                        .padding({ left: 6, right: 6, top: 2, bottom: 2 })
                        .borderRadius(8)
                    }
                  }
                  .alignItems(VerticalAlign.Center)

                  Text(`${this.contact.relation} • ${this.contact.birthday.date}`)
                    .fontSize(12)
                    .fontColor('#666666')
                }
                .alignItems(HorizontalAlign.Start)
                .layoutWeight(1)
              }
              .width('100%')
              .alignItems(VerticalAlign.Center)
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

            // 祝福语类别选择
            Column({ space: 12 }) {
              Text('祝福语类别')
                .fontSize(16)
                .fontWeight(FontWeight.Medium)
                .fontColor('#333333')
                .alignSelf(ItemAlign.Start)

              Row({ space: 8 }) {
                ForEach(['通用', '朋友', '家人', '同事', '长辈'], (category: string) => {
                  Button(category)
                    .type(ButtonType.Capsule)
                    .fontSize(12)
                    .height(28)
                    .backgroundColor(this.selectedCategory === category ? '#4ECDC4' : '#f0f0f0')
                    .fontColor(this.selectedCategory === category ? '#FFFFFF' : '#666666')
                    .padding({ left: 12, right: 12 })
                    .onClick(() => {
                      this.selectedCategory = category;
                    })
                })
              }
              .width('100%')
              .justifyContent(FlexAlign.Start)
            }
            .width('100%')
            .padding(16)
            .backgroundColor('#ffffff')
            .borderRadius(12)

            // 祝福语模板
            Column({ space: 12 }) {
              Text('祝福语模板')
                .fontSize(16)
                .fontWeight(FontWeight.Medium)
                .fontColor('#333333')
                .alignSelf(ItemAlign.Start)

              ForEach(this.getFilteredTemplates(), (template: GreetingTemplate) => {
                this.buildTemplateCard(template)
              })
            }
            .width('100%')

            // 自定义祝福语
            Column({ space: 12 }) {
              Text('自定义祝福语')
                .fontSize(16)
                .fontWeight(FontWeight.Medium)
                .fontColor('#333333')
                .alignSelf(ItemAlign.Start)

              TextArea({
                placeholder: '在此编辑祝福内容，或选择上方模板...',
                text: this.customMessage
              })
                .width('100%')
                .height(120)
                .backgroundColor('#f8f9fa')
                .borderRadius(12)
                .placeholderColor('#999999')
                .fontSize(14)
                .onChange((value: string) => {
                  this.customMessage = value;
                })

              Text(`${this.customMessage.length}/500`)
                .fontSize(12)
                .fontColor('#999999')
                .alignSelf(ItemAlign.End)
            }
            .width('100%')
            .padding(16)
            .backgroundColor('#ffffff')
            .borderRadius(12)

            // 发送按钮
            Button(this.sending ? '发送中...' : '发送祝福')
              .type(ButtonType.Capsule)
              .fontSize(16)
              .fontWeight(FontWeight.Bold)
              .backgroundColor(this.sending ? '#cccccc' : '#4ECDC4')
              .fontColor('#FFFFFF')
              .width('100%')
              .height(48)
              .enabled(!this.sending && this.customMessage.trim().length > 0)
              .onClick(() => {
                this.sendGreeting();
              })
          }
          .padding(16)
        }
        .layoutWeight(1)
        .scrollBar(BarState.Auto)
      }
    }
    .width('100%')
    .height('100%')
    .backgroundColor('#f5f5f5')
  }

  @Builder
  buildTemplateCard(template: GreetingTemplate) {
    Column({ space: 8 }) {
      Row() {
        Text(template.title)
          .fontSize(14)
          .fontWeight(FontWeight.Medium)
          .fontColor('#333333')
          .layoutWeight(1)

        if (template.isHot) {
          Text('🔥 热门')
            .fontSize(10)
            .fontColor('#ff6b6b')
            .backgroundColor('#fff0f0')
            .padding({ left: 6, right: 6, top: 2, bottom: 2 })
            .borderRadius(8)
        }

        Text(template.category)
          .fontSize(10)
          .fontColor('#4ECDC4')
          .backgroundColor('#f0f9ff')
          .padding({ left: 6, right: 6, top: 2, bottom: 2 })
          .borderRadius(8)
      }
      .width('100%')
      .alignItems(VerticalAlign.Center)

      Text(template.content)
        .fontSize(13)
        .fontColor('#666666')
        .lineHeight(18)
        .width('100%')

      Row({ space: 12 }) {
        Button('使用此模板')
          .type(ButtonType.Capsule)
          .fontSize(12)
          .backgroundColor('#4ECDC4')
          .fontColor('#FFFFFF')
          .flexGrow(1)
          .height(32)
          .onClick(() => {
            this.selectTemplate(template);
          })

        Button('预览')
          .type(ButtonType.Capsule)
          .fontSize(12)
          .backgroundColor('#95E1A3')
          .fontColor('#FFFFFF')
          .width(60)
          .height(32)
          .onClick(() => {
            promptAction.showDialog({
              title: template.title,
              message: template.content,
              buttons: [
                {
                  text: '使用',
                  color: '#4ECDC4'
                },
                {
                  text: '关闭',
                  color: '#999999'
                }
              ]
            }).then((result) => {
              if (result.index === 0) {
                this.selectTemplate(template);
              }
            });
          })
      }
      .width('100%')
    }
    .width('100%')
    .padding(16)
    .backgroundColor(this.selectedTemplate?.id === template.id ? '#f0f9ff' : '#ffffff')
    .borderRadius(12)
    .border({
      width: this.selectedTemplate?.id === template.id ? 2 : 0,
      color: this.selectedTemplate?.id === template.id ? '#4ECDC4' : 'transparent'
    })
    .shadow({
      radius: 4,
      color: 'rgba(0,0,0,0.05)',
      offsetX: 0,
      offsetY: 2
    })
    .onClick(() => {
      this.selectTemplate(template);
    })
  }
}