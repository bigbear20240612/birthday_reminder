/**
 * AR生日卡片创建页面
 * 提供AR卡片创建、预览、编辑功能界面
 */

import { router } from '@kit.ArkUI';
import { hilog } from '@kit.PerformanceAnalysisKit';
import { 
  ARCardService, 
  ARCardType, 
  ARCardData, 
  ARSceneConfig 
} from '../../services/ar/ARCardService';
import { Contact } from '../../common/types/ContactTypes';
import { ContactService } from '../../services/data/ContactService';
import { LogConstants } from '../../common/constants/AppConstants';

@Entry
@Component
struct ARCardCreatorPage {
  @State private selectedContact: Contact | null = null;
  @State private selectedCardType: ARCardType = ARCardType.BIRTHDAY_CAKE;
  @State private personalMessage: string = '';
  @State private availableTemplates: ARSceneConfig[] = [];
  @State private isCreating: boolean = false;
  @State private isPreviewMode: boolean = false;
  @State private createdCard: ARCardData | null = null;
  @State private currentStep: number = 0;

  private arCardService = ARCardService.getInstance();
  private contactService = ContactService.getInstance();

  // 创建步骤
  private steps = [
    '选择联系人',
    '选择卡片类型', 
    '编辑个性化信息',
    '预览和调整',
    '生成AR卡片'
  ];

  aboutToAppear() {
    this.loadTemplates();
    this.loadContactFromParams();
  }

  build() {
    Column() {
      // 标题栏
      this.buildHeader()
      
      // 进度条
      this.buildProgressBar()
      
      // 内容区域
      if (this.isCreating) {
        this.buildCreatingView()
      } else {
        this.buildStepContent()
      }
      
      // 底部操作区
      this.buildBottomActions()
    }
    .width('100%')
    .height('100%')
    .backgroundColor($r('app.color.background_light'))
  }

  /**
   * 构建头部
   */
  @Builder
  buildHeader() {
    Row() {
      Button() {
        Image($r('app.media.ic_back'))
          .width('24vp')
          .height('24vp')
          .fillColor($r('app.color.text_primary'))
      }
      .type(ButtonType.Normal)
      .backgroundColor(Color.Transparent)
      .onClick(() => {
        router.back();
      })

      Text('创建AR生日卡片')
        .fontSize(20)
        .fontColor($r('app.color.text_primary'))
        .fontWeight(FontWeight.Medium)
        .layoutWeight(1)
        .textAlign(TextAlign.Center)
        .margin({ left: -44 })

      Blank().width('44vp')
    }
    .width('100%')
    .height('56vp')
    .padding({ left: 16, right: 16 })
    .alignItems(VerticalAlign.Center)
    .backgroundColor(Color.White)
    .shadow({
      radius: 2,
      color: Color.Black,
      offsetX: 0,
      offsetY: 1
    })
  }

  /**
   * 构建进度条
   */
  @Builder
  buildProgressBar() {
    Column({ space: 8 }) {
      // 步骤指示器
      Row({ space: 0 }) {
        ForEach(this.steps, (step: string, index: number) => {
          Row() {
            // 步骤圆点
            Circle({ width: 24, height: 24 })
              .fill(index <= this.currentStep ? $r('app.color.primary') : $r('app.color.surface'))
              .stroke(index <= this.currentStep ? $r('app.color.primary') : $r('app.color.border'), 2)
              .overlay(
                Text((index + 1).toString())
                  .fontSize(12)
                  .fontColor(index <= this.currentStep ? Color.White : $r('app.color.text_secondary'))
                  .textAlign(TextAlign.Center)
              )

            // 连接线
            if (index < this.steps.length - 1) {
              Line()
                .width('60vp')
                .height('2vp')
                .stroke(index < this.currentStep ? $r('app.color.primary') : $r('app.color.border'), 2)
                .margin({ left: 8, right: 8 })
            }
          }
          .alignItems(VerticalAlign.Center)
        })
      }
      .width('100%')
      .justifyContent(FlexAlign.Center)

      // 当前步骤标题
      Text(this.steps[this.currentStep])
        .fontSize(14)
        .fontColor($r('app.color.text_primary'))
        .fontWeight(FontWeight.Medium)
    }
    .width('100%')
    .padding(20)
    .backgroundColor(Color.White)
  }

  /**
   * 构建步骤内容
   */
  @Builder
  buildStepContent() {
    Column() {
      switch (this.currentStep) {
        case 0:
          this.buildContactSelection();
          break;
        case 1:
          this.buildCardTypeSelection();
          break;
        case 2:
          this.buildMessageEditor();
          break;
        case 3:
          this.buildPreviewAndAdjust();
          break;
        case 4:
          this.buildFinalGeneration();
          break;
      }
    }
    .layoutWeight(1)
    .width('100%')
    .padding(16)
  }

  /**
   * 构建联系人选择
   */
  @Builder
  buildContactSelection() {
    Column({ space: 16 }) {
      Text('选择要制作生日卡片的联系人')
        .fontSize(16)
        .fontColor($r('app.color.text_primary'))
        .width('100%')

      if (this.selectedContact) {
        // 已选择联系人的显示
        Row({ space: 16 }) {
          // 头像
          if (this.selectedContact.avatar) {
            Image(this.selectedContact.avatar)
              .width('64vp')
              .height('64vp')
              .borderRadius(32)
          } else {
            Circle({ width: 64, height: 64 })
              .fill($r('app.color.primary'))
              .overlay(
                Text(this.getInitials(this.selectedContact.name))
                  .fontSize(24)
                  .fontColor(Color.White)
                  .textAlign(TextAlign.Center)
              )
          }

          Column({ space: 4 }) {
            Text(this.selectedContact.name)
              .fontSize(18)
              .fontColor($r('app.color.text_primary'))
              .fontWeight(FontWeight.Medium)
              .alignRules({ left: { anchor: '__container__', align: HorizontalAlign.Start } })

            Text(`生日：${this.formatBirthday(this.selectedContact.birthday.date)}`)
              .fontSize(14)
              .fontColor($r('app.color.text_secondary'))
              .alignRules({ left: { anchor: '__container__', align: HorizontalAlign.Start } })

            if (this.selectedContact.relation) {
              Text(this.selectedContact.relation)
                .fontSize(12)
                .fontColor($r('app.color.primary'))
                .alignRules({ left: { anchor: '__container__', align: HorizontalAlign.Start } })
            }
          }
          .alignItems(HorizontalAlign.Start)
          .layoutWeight(1)

          Button('更换')
            .type(ButtonType.Normal)
            .backgroundColor($r('app.color.surface'))
            .fontColor($r('app.color.primary'))
            .fontSize(12)
            .onClick(() => {
              this.showContactPicker();
            })
        }
        .width('100%')
        .padding(16)
        .backgroundColor(Color.White)
        .borderRadius(12)
        .alignItems(VerticalAlign.Center)
      } else {
        // 联系人选择按钮
        Button() {
          Column({ space: 8 }) {
            Image($r('app.media.ic_add_person'))
              .width('48vp')
              .height('48vp')
              .fillColor($r('app.color.text_secondary'))

            Text('选择联系人')
              .fontSize(16)
              .fontColor($r('app.color.text_secondary'))
          }
        }
        .type(ButtonType.Normal)
        .backgroundColor(Color.White)
        .width('100%')
        .height('120vp')
        .borderWidth(2)
        .borderColor($r('app.color.border'))
        .borderStyle(BorderStyle.Dashed)
        .borderRadius(12)
        .onClick(() => {
          this.showContactPicker();
        })
      }

      // 提示信息
      Text('选择一个联系人来为他们创建专属的AR生日卡片')
        .fontSize(12)
        .fontColor($r('app.color.text_secondary'))
        .width('100%')
        .textAlign(TextAlign.Center)
        .margin({ top: 16 })
    }
    .width('100%')
  }

  /**
   * 构建卡片类型选择
   */
  @Builder
  buildCardTypeSelection() {
    Column({ space: 16 }) {
      Text('选择AR卡片类型')
        .fontSize(16)
        .fontColor($r('app.color.text_primary'))
        .width('100%')

      Grid() {
        ForEach(this.availableTemplates, (template: ARSceneConfig) => {
          GridItem() {
            this.buildTemplateCard(template)
          }
        })
      }
      .columnsTemplate('1fr 1fr')
      .rowsGap(16)
      .columnsGap(16)
      .width('100%')

      // 选中模板的详细信息
      if (this.selectedCardType) {
        this.buildSelectedTemplateDetails()
      }
    }
    .width('100%')
  }

  /**
   * 构建模板卡片
   */
  @Builder
  buildTemplateCard(template: ARSceneConfig) {
    Column({ space: 8 }) {
      // 模板预览图
      Image(this.getTemplatePreviewImage(template.type))
        .width('100%')
        .height('80vp')
        .borderRadius(8)
        .objectFit(ImageFit.Cover)

      Text(template.name)
        .fontSize(14)
        .fontColor($r('app.color.text_primary'))
        .fontWeight(FontWeight.Medium)
        .textAlign(TextAlign.Center)

      Text(template.description)
        .fontSize(10)
        .fontColor($r('app.color.text_secondary'))
        .maxLines(2)
        .textAlign(TextAlign.Center)
        .textOverflow({ overflow: TextOverflow.Ellipsis })
    }
    .width('100%')
    .padding(12)
    .backgroundColor(this.selectedCardType === template.type ? $r('app.color.primary_background') : Color.White)
    .borderRadius(12)
    .borderWidth(this.selectedCardType === template.type ? 2 : 1)
    .borderColor(this.selectedCardType === template.type ? $r('app.color.primary') : $r('app.color.border'))
    .onClick(() => {
      this.selectedCardType = template.type;
    })
  }

  /**
   * 构建选中模板详情
   */
  @Builder
  buildSelectedTemplateDetails() {
    const template = this.availableTemplates.find(t => t.type === this.selectedCardType);
    if (!template) return;

    Column({ space: 12 }) {
      Row({ space: 8 }) {
        Image($r('app.media.ic_info'))
          .width('16vp')
          .height('16vp')
          .fillColor($r('app.color.primary'))

        Text('模板详情')
          .fontSize(14)
          .fontColor($r('app.color.primary'))
          .fontWeight(FontWeight.Medium)
      }

      Column({ space: 8 }) {
        Row() {
          Text('动画时长：')
            .fontSize(12)
            .fontColor($r('app.color.text_secondary'))

          Text(`${template.duration}秒`)
            .fontSize(12)
            .fontColor($r('app.color.text_primary'))
        }
        .width('100%')

        Row() {
          Text('背景音乐：')
            .fontSize(12)
            .fontColor($r('app.color.text_secondary'))

          Text(template.backgroundMusic || '无')
            .fontSize(12)
            .fontColor($r('app.color.text_primary'))
        }
        .width('100%')

        Row() {
          Text('循环播放：')
            .fontSize(12)
            .fontColor($r('app.color.text_secondary'))

          Text(template.loopAnimation ? '是' : '否')
            .fontSize(12)
            .fontColor($r('app.color.text_primary'))
        }
        .width('100%')
      }
    }
    .width('100%')
    .padding(16)
    .backgroundColor($r('app.color.surface'))
    .borderRadius(12)
    .margin({ top: 16 })
  }

  /**
   * 构建消息编辑器
   */
  @Builder
  buildMessageEditor() {
    Column({ space: 16 }) {
      Text('编辑个性化祝福信息')
        .fontSize(16)
        .fontColor($r('app.color.text_primary'))
        .width('100%')

      // 文本输入
      Column({ space: 8 }) {
        Text('祝福文字')
          .fontSize(14)
          .fontColor($r('app.color.text_primary'))
          .width('100%')
          .alignRules({ left: { anchor: '__container__', align: HorizontalAlign.Start } })

        TextArea({ 
          placeholder: '输入你的生日祝福...',
          text: this.personalMessage 
        })
          .width('100%')
          .height('120vp')
          .backgroundColor(Color.White)
          .borderRadius(8)
          .padding(12)
          .onChange((value: string) => {
            this.personalMessage = value;
          })

        Text(`${this.personalMessage.length}/200`)
          .fontSize(10)
          .fontColor($r('app.color.text_secondary'))
          .width('100%')
          .textAlign(TextAlign.End)
      }

      // 快速模板
      Column({ space: 8 }) {
        Text('快速模板')
          .fontSize(14)
          .fontColor($r('app.color.text_primary'))
          .width('100%')
          .alignRules({ left: { anchor: '__container__', align: HorizontalAlign.Start } })

        Scroll() {
          Row({ space: 8 }) {
            ForEach(this.getMessageTemplates(), (template: string) => {
              Button(template)
                .type(ButtonType.Normal)
                .backgroundColor($r('app.color.surface'))
                .fontColor($r('app.color.text_primary'))
                .fontSize(12)
                .padding({ left: 12, right: 12, top: 8, bottom: 8 })
                .borderRadius(16)
                .onClick(() => {
                  this.personalMessage = template;
                })
            })
          }
          .padding({ left: 0, right: 16 })
        }
        .scrollable(ScrollDirection.Horizontal)
        .scrollBar(BarState.Off)
      }

      // 语音录制
      Column({ space: 8 }) {
        Text('语音留言（可选）')
          .fontSize(14)
          .fontColor($r('app.color.text_primary'))
          .width('100%')
          .alignRules({ left: { anchor: '__container__', align: HorizontalAlign.Start } })

        Button() {
          Row({ space: 8 }) {
            Image($r('app.media.ic_mic'))
              .width('20vp')
              .height('20vp')
              .fillColor($r('app.color.primary'))

            Text('录制语音留言')
              .fontSize(14)
              .fontColor($r('app.color.primary'))
          }
        }
        .type(ButtonType.Normal)
        .backgroundColor(Color.White)
        .borderWidth(1)
        .borderColor($r('app.color.primary'))
        .borderRadius(8)
        .height('44vp')
        .onClick(() => {
          this.startVoiceRecording();
        })
      }
    }
    .width('100%')
  }

  /**
   * 构建预览和调整
   */
  @Builder
  buildPreviewAndAdjust() {
    Column({ space: 16 }) {
      Text('预览和调整')
        .fontSize(16)
        .fontColor($r('app.color.text_primary'))
        .width('100%')

      // AR预览区域
      this.buildARPreview()

      // 调整选项
      this.buildAdjustmentOptions()
    }
    .width('100%')
  }

  /**
   * 构建AR预览
   */
  @Builder
  buildARPreview() {
    Column({ space: 12 }) {
      Text('AR预览')
        .fontSize(14)
        .fontColor($r('app.color.text_primary'))
        .width('100%')
        .alignRules({ left: { anchor: '__container__', align: HorizontalAlign.Start } })

      // AR预览容器
      Stack() {
        // 预览占位图
        Image(this.getTemplatePreviewImage(this.selectedCardType))
          .width('100%')
          .height('200vp')
          .borderRadius(12)
          .objectFit(ImageFit.Cover)

        // 预览控制按钮
        Column({ space: 8 }) {
          Button() {
            Image($r('app.media.ic_play'))
              .width('24vp')
              .height('24vp')
              .fillColor(Color.White)
          }
          .type(ButtonType.Circle)
          .backgroundColor('rgba(0,0,0,0.6)')
          .width('48vp')
          .height('48vp')
          .onClick(() => {
            this.previewARAnimation();
          })

          Text('点击预览')
            .fontSize(12)
            .fontColor(Color.White)
            .backgroundColor('rgba(0,0,0,0.6)')
            .padding({ left: 8, right: 8, top: 4, bottom: 4 })
            .borderRadius(8)
        }
      }
      .width('100%')
      .borderRadius(12)
      .backgroundColor(Color.White)
    }
  }

  /**
   * 构建调整选项
   */
  @Builder
  buildAdjustmentOptions() {
    Column({ space: 16 }) {
      Text('个性化调整')
        .fontSize(14)
        .fontColor($r('app.color.text_primary'))
        .width('100%')
        .alignRules({ left: { anchor: '__container__', align: HorizontalAlign.Start } })

      // 调整选项网格
      Grid() {
        GridItem() {
          this.buildAdjustmentCard('颜色主题', '修改卡片颜色', $r('app.media.ic_palette'))
        }
        
        GridItem() {
          this.buildAdjustmentCard('动画速度', '调整播放速度', $r('app.media.ic_speed'))
        }
        
        GridItem() {
          this.buildAdjustmentCard('音效设置', '开关音效', $r('app.media.ic_volume'))
        }
        
        GridItem() {
          this.buildAdjustmentCard('文字样式', '调整字体', $r('app.media.ic_text'))
        }
      }
      .columnsTemplate('1fr 1fr')
      .rowsGap(12)
      .columnsGap(12)
      .width('100%')
    }
    .width('100%')
    .padding(16)
    .backgroundColor(Color.White)
    .borderRadius(12)
  }

  /**
   * 构建调整选项卡片
   */
  @Builder
  buildAdjustmentCard(title: string, description: string, icon: Resource) {
    Column({ space: 8 }) {
      Image(icon)
        .width('32vp')
        .height('32vp')
        .fillColor($r('app.color.primary'))

      Text(title)
        .fontSize(12)
        .fontColor($r('app.color.text_primary'))
        .fontWeight(FontWeight.Medium)
        .textAlign(TextAlign.Center)

      Text(description)
        .fontSize(10)
        .fontColor($r('app.color.text_secondary'))
        .textAlign(TextAlign.Center)
    }
    .width('100%')
    .height('80vp')
    .justifyContent(FlexAlign.Center)
    .backgroundColor($r('app.color.surface'))
    .borderRadius(8)
    .onClick(() => {
      this.openAdjustmentPanel(title);
    })
  }

  /**
   * 构建最终生成
   */
  @Builder
  buildFinalGeneration() {
    Column({ space: 16 }) {
      Text('生成AR生日卡片')
        .fontSize(16)
        .fontColor($r('app.color.text_primary'))
        .width('100%')

      // 生成摘要
      this.buildGenerationSummary()

      // 生成选项
      this.buildGenerationOptions()
    }
    .width('100%')
  }

  /**
   * 构建生成摘要
   */
  @Builder
  buildGenerationSummary() {
    Column({ space: 12 }) {
      Text('卡片摘要')
        .fontSize(14)
        .fontColor($r('app.color.text_primary'))
        .width('100%')
        .alignRules({ left: { anchor: '__container__', align: HorizontalAlign.Start } })

      Column({ space: 8 }) {
        Row() {
          Text('收件人：')
            .fontSize(12)
            .fontColor($r('app.color.text_secondary'))
          Text(this.selectedContact?.name || '')
            .fontSize(12)
            .fontColor($r('app.color.text_primary'))
        }
        .width('100%')

        Row() {
          Text('卡片类型：')
            .fontSize(12)
            .fontColor($r('app.color.text_secondary'))
          Text(this.getCardTypeName(this.selectedCardType))
            .fontSize(12)
            .fontColor($r('app.color.text_primary'))
        }
        .width('100%')

        Row() {
          Text('祝福信息：')
            .fontSize(12)
            .fontColor($r('app.color.text_secondary'))
          Text(this.personalMessage.substring(0, 30) + (this.personalMessage.length > 30 ? '...' : ''))
            .fontSize(12)
            .fontColor($r('app.color.text_primary'))
        }
        .width('100%')
      }
    }
    .width('100%')
    .padding(16)
    .backgroundColor(Color.White)
    .borderRadius(12)
  }

  /**
   * 构建生成选项
   */
  @Builder
  buildGenerationOptions() {
    Column({ space: 12 }) {
      Text('生成选项')
        .fontSize(14)
        .fontColor($r('app.color.text_primary'))
        .width('100%')
        .alignRules({ left: { anchor: '__container__', align: HorizontalAlign.Start } })

      Row({ space: 16 }) {
        Toggle({ type: ToggleType.Checkbox, isOn: true })
          .onChange((isOn: boolean) => {
            // 处理二维码生成选项
          })

        Column({ space: 4 }) {
          Text('生成二维码')
            .fontSize(12)
            .fontColor($r('app.color.text_primary'))
            .alignRules({ left: { anchor: '__container__', align: HorizontalAlign.Start } })

          Text('生成二维码方便分享')
            .fontSize(10)
            .fontColor($r('app.color.text_secondary'))
            .alignRules({ left: { anchor: '__container__', align: HorizontalAlign.Start } })
        }
        .alignItems(HorizontalAlign.Start)
        .layoutWeight(1)
      }
      .width('100%')
      .alignItems(VerticalAlign.Top)

      Row({ space: 16 }) {
        Toggle({ type: ToggleType.Checkbox, isOn: true })
          .onChange((isOn: boolean) => {
            // 处理保存到相册选项
          })

        Column({ space: 4 }) {
          Text('保存到相册')
            .fontSize(12)
            .fontColor($r('app.color.text_primary'))
            .alignRules({ left: { anchor: '__container__', align: HorizontalAlign.Start } })

          Text('自动保存预览图到相册')
            .fontSize(10)
            .fontColor($r('app.color.text_secondary'))
            .alignRules({ left: { anchor: '__container__', align: HorizontalAlign.Start } })
        }
        .alignItems(HorizontalAlign.Start)
        .layoutWeight(1)
      }
      .width('100%')
      .alignItems(VerticalAlign.Top)
    }
    .width('100%')
    .padding(16)
    .backgroundColor(Color.White)
    .borderRadius(12)
  }

  /**
   * 构建创建中视图
   */
  @Builder
  buildCreatingView() {
    Column({ space: 24 }) {
      // 创建动画
      Column({ space: 16 }) {
        LoadingProgress()
          .width('80vp')
          .height('80vp')
          .color($r('app.color.primary'))

        Text('正在创建AR生日卡片...')
          .fontSize(18)
          .fontColor($r('app.color.text_primary'))
          .textAlign(TextAlign.Center)

        Text('这可能需要几秒钟时间，请稍候')
          .fontSize(14)
          .fontColor($r('app.color.text_secondary'))
          .textAlign(TextAlign.Center)
      }

      // 创建步骤
      Column({ space: 8 }) {
        ForEach(['生成3D模型', '渲染AR场景', '配置交互', '生成分享链接'], (step: string, index: number) => {
          Row({ space: 12 }) {
            Circle({ width: 16, height: 16 })
              .fill('#4CAF50')
              .overlay(
                Image($r('app.media.ic_check'))
                  .width('10vp')
                  .height('10vp')
                  .fillColor(Color.White)
              )

            Text(step)
              .fontSize(12)
              .fontColor($r('app.color.text_primary'))
          }
          .width('100%')
          .alignItems(VerticalAlign.Center)
        })
      }
      .width('100%')
    }
    .width('100%')
    .layoutWeight(1)
    .justifyContent(FlexAlign.Center)
    .alignItems(HorizontalAlign.Center)
  }

  /**
   * 构建底部操作
   */
  @Builder
  buildBottomActions() {
    Row({ space: 16 }) {
      if (this.currentStep > 0) {
        Button('上一步')
          .type(ButtonType.Normal)
          .backgroundColor($r('app.color.surface'))
          .fontColor($r('app.color.text_primary'))
          .layoutWeight(1)
          .height('44vp')
          .onClick(() => {
            this.previousStep();
          })
      }

      Button(this.getNextButtonText())
        .type(ButtonType.Normal)
        .backgroundColor($r('app.color.primary'))
        .fontColor(Color.White)
        .layoutWeight(this.currentStep > 0 ? 1 : 2)
        .height('44vp')
        .enabled(this.canProceedToNext())
        .onClick(() => {
          this.nextStep();
        })
    }
    .width('100%')
    .padding(16)
    .backgroundColor(Color.White)
    .borderRadius({ topLeft: 16, topRight: 16 })
    .shadow({
      radius: 8,
      color: Color.Black,
      offsetX: 0,
      offsetY: -2
    })
  }

  // 私有方法

  /**
   * 加载模板
   */
  private async loadTemplates(): Promise<void> {
    try {
      this.availableTemplates = this.arCardService.getAvailableTemplates();
      hilog.info(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, 'Templates loaded');
    } catch (error) {
      hilog.error(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, `Failed to load templates: ${error}`);
    }
  }

  /**
   * 从参数加载联系人
   */
  private loadContactFromParams(): void {
    try {
      const params = router.getParams() as Map<string, string | number | boolean>;
      if (params?.contactId) {
        this.loadContact(params.contactId);
      }
    } catch (error) {
      hilog.error(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, `Failed to load contact from params: ${error}`);
    }
  }

  /**
   * 加载联系人
   */
  private async loadContact(contactId: string): Promise<void> {
    try {
      this.selectedContact = await this.contactService.getContact(contactId);
    } catch (error) {
      hilog.error(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, `Failed to load contact: ${error}`);
    }
  }

  /**
   * 显示联系人选择器
   */
  private showContactPicker(): void {
    router.pushUrl({ 
      url: 'pages/contact/ContactPickerPage',
      params: { returnUrl: 'pages/ar/ARCardCreatorPage' }
    });
  }

  /**
   * 上一步
   */
  private previousStep(): void {
    if (this.currentStep > 0) {
      this.currentStep--;
    }
  }

  /**
   * 下一步
   */
  private async nextStep(): Promise<void> {
    if (this.currentStep < this.steps.length - 1) {
      this.currentStep++;
    } else {
      // 最后一步，创建AR卡片
      await this.createARCard();
    }
  }

  /**
   * 检查是否可以进行下一步
   */
  private canProceedToNext(): boolean {
    switch (this.currentStep) {
      case 0:
        return !!this.selectedContact;
      case 1:
        return !!this.selectedCardType;
      case 2:
        return this.personalMessage.trim().length > 0;
      case 3:
      case 4:
        return true;
      default:
        return false;
    }
  }

  /**
   * 获取下一步按钮文本
   */
  private getNextButtonText(): string {
    if (this.currentStep === this.steps.length - 1) {
      return '创建AR卡片';
    }
    return '下一步';
  }

  /**
   * 创建AR卡片
   */
  private async createARCard(): Promise<void> {
    if (!this.selectedContact || !this.personalMessage.trim()) {
      return;
    }

    try {
      this.isCreating = true;

      const cardData = await this.arCardService.createARCard(
        this.selectedContact,
        this.selectedCardType,
        this.personalMessage.trim()
      );

      this.createdCard = cardData;
      this.isCreating = false;

      // 跳转到AR卡片预览页面
      router.replaceUrl({
        url: 'pages/ar/ARCardViewPage',
        params: { cardId: cardData.id }
      });
      
      hilog.info(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, 
        `AR card created successfully: ${cardData.id}`);
    } catch (error) {
      this.isCreating = false;
      hilog.error(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, `Failed to create AR card: ${error}`);
      
      // 显示错误提示
      this.showErrorAlert('创建失败', '创建AR卡片时出现错误，请重试。');
    }
  }

  /**
   * 预览AR动画
   */
  private previewARAnimation(): void {
    // TODO: 实现AR动画预览
    hilog.info(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, 'Preview AR animation');
  }

  /**
   * 开始语音录制
   */
  private startVoiceRecording(): void {
    // TODO: 实现语音录制功能
    hilog.info(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, 'Start voice recording');
  }

  /**
   * 打开调整面板
   */
  private openAdjustmentPanel(type: string): void {
    // TODO: 实现调整面板
    hilog.info(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, `Open adjustment panel: ${type}`);
  }

  /**
   * 辅助方法
   */
  private getInitials(name: string): string {
    if (!name) return '';
    return name.length > 0 ? name.charAt(name.length - 1) : '';
  }

  private formatBirthday(dateStr: string): string {
    try {
      const date = new Date(dateStr);
      return `${date.getMonth() + 1}月${date.getDate()}日`;
    } catch {
      return dateStr;
    }
  }

  private getTemplatePreviewImage(type: ARCardType): Resource {
    const imageMap: Record<ARCardType, Resource> = {
      [ARCardType.BIRTHDAY_CAKE]: $r('app.media.ar_cake_preview'),
      [ARCardType.FIREWORKS]: $r('app.media.ar_fireworks_preview'),
      [ARCardType.BALLOONS]: $r('app.media.ar_balloons_preview'),
      [ARCardType.GIFT_BOX]: $r('app.media.ar_gift_preview'),
      [ARCardType.CONFETTI]: $r('app.media.ar_confetti_preview'),
      [ARCardType.CUSTOM]: $r('app.media.ar_custom_preview')
    };
    
    return imageMap[type] || $r('app.media.ar_default_preview');
  }

  private getMessageTemplates(): string[] {
    return [
      '生日快乐！愿你的每一天都充满快乐！',
      '祝你生日快乐，心想事成！',
      '愿你的生日充满无穷的快乐！',
      '生日快乐！愿所有美好都属于你！',
      '祝生日快乐，前程似锦！'
    ];
  }

  private getCardTypeName(type: ARCardType): string {
    const nameMap: Record<ARCardType, string> = {
      [ARCardType.BIRTHDAY_CAKE]: '生日蛋糕',
      [ARCardType.FIREWORKS]: '烟花庆典',
      [ARCardType.BALLOONS]: '彩色气球',
      [ARCardType.GIFT_BOX]: '礼物盒子',
      [ARCardType.CONFETTI]: '彩带庆祝',
      [ARCardType.CUSTOM]: '自定义'
    };
    
    return nameMap[type] || '未知类型';
  }

  private showErrorAlert(title: string, message: string): void {
    // TODO: 显示错误提示对话框
    hilog.error(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, `${title}: ${message}`);
  }
}