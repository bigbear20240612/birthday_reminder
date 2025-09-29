/**
 * AI智能助手聊天页面
 * 提供对话式交互界面和智能助手功能
 */

import { router, Curves } from '@kit.ArkUI';
import { hilog } from '@kit.PerformanceAnalysisKit';
import { 
  AIAssistantService, 
  ChatMessage, 
  MessageType, 
  MessageSender, 
  SuggestedAction,
  ActionType,
  AIResponse 
} from '../../services/ai/AIAssistantService';
import { ChatbotEngine } from '../../services/ai/ChatbotEngine';
import { VoiceService } from '../../services/media/VoiceService';
import { LogConstants } from '../../common/constants/AppConstants';

@Entry
@Component
struct AIAssistantPage {
  @State private messages: ChatMessage[] = [];
  @State private inputText: string = '';
  @State private isTyping: boolean = false;
  @State private isListening: boolean = false;
  @State private currentSuggestions: SuggestedAction[] = [];
  @State private isLoading: boolean = false;
  @State private sessionId: string = '';
  
  private aiAssistant = AIAssistantService.getInstance();
  private chatbotEngine = ChatbotEngine.getInstance();
  private voiceService = VoiceService.getInstance();
  private scrollController = new Scroller();

  aboutToAppear() {
    this.initializeChat();
  }

  build() {
    Column() {
      // 标题栏
      this.buildHeader()
      
      // 聊天消息区域
      this.buildChatArea()
      
      // 建议操作
      if (this.currentSuggestions.length > 0) {
        this.buildSuggestions()
      }
      
      // 输入区域
      this.buildInputArea()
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

      Column({ space: 4 }) {
        Text('AI助手小贝')
          .fontSize(18)
          .fontColor($r('app.color.text_primary'))
          .fontWeight(FontWeight.Medium)

        Row({ space: 4 }) {
          Circle({ width: 8, height: 8 })
            .fill('#4CAF50')

          Text('在线')
            .fontSize(12)
            .fontColor($r('app.color.text_secondary'))
        }
      }
      .alignItems(HorizontalAlign.Start)
      .layoutWeight(1)
      .margin({ left: 16 })

      // 功能按钮
      Row({ space: 12 }) {
        Button() {
          Image($r('app.media.ic_voice'))
            .width('20vp')
            .height('20vp')
            .fillColor($r('app.color.text_primary'))
        }
        .type(ButtonType.Normal)
        .backgroundColor(Color.Transparent)
        .onClick(() => {
          this.toggleVoiceMode();
        })

        Button() {
          Image($r('app.media.ic_more'))
            .width('20vp')
            .height('20vp')
            .fillColor($r('app.color.text_primary'))
        }
        .type(ButtonType.Normal)
        .backgroundColor(Color.Transparent)
        .onClick(() => {
          this.showChatMenu();
        })
      }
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
   * 构建聊天区域
   */
  @Builder
  buildChatArea() {
    Scroll(this.scrollController) {
      Column({ space: 16 }) {
        ForEach(this.messages, (message: ChatMessage, index: number) => {
          this.buildMessageItem(message, index)
        })

        // 正在输入指示器
        if (this.isTyping) {
          this.buildTypingIndicator()
        }
      }
      .width('100%')
      .padding(16)
    }
    .layoutWeight(1)
    .align(Alignment.Bottom)
    .scrollable(ScrollDirection.Vertical)
    .scrollBar(BarState.Auto)
    .onScrollEdge((side: Edge) => {
      if (side === Edge.Bottom) {
        this.loadMoreMessages();
      }
    })
  }

  /**
   * 构建消息项
   */
  @Builder
  buildMessageItem(message: ChatMessage, index: number) {
    Row() {
      if (message.sender === MessageSender.USER) {
        // 用户消息 - 右对齐
        Blank().layoutWeight(1)
        this.buildUserMessage(message)
      } else {
        // AI消息 - 左对齐
        this.buildAssistantMessage(message)
        Blank().layoutWeight(1)
      }
    }
    .width('100%')
    .alignItems(VerticalAlign.Top)
  }

  /**
   * 构建用户消息
   */
  @Builder
  buildUserMessage(message: ChatMessage) {
    Column({ space: 8 }) {
      Column() {
        Text(message.content)
          .fontSize(14)
          .fontColor(Color.White)
          .lineHeight(20)
          .maxLines(10)
      }
      .padding(12)
      .backgroundColor($r('app.color.primary'))
      .borderRadius(16)
      .constraintSize({ maxWidth: '75%' })

      // 时间戳
      Text(this.formatMessageTime(message.timestamp))
        .fontSize(10)
        .fontColor($r('app.color.text_secondary'))
        .alignSelf(ItemAlign.End)
    }
    .alignItems(HorizontalAlign.End)
  }

  /**
   * 构建助手消息
   */
  @Builder
  buildAssistantMessage(message: ChatMessage) {
    Row({ space: 12 }) {
      // 助手头像
      Circle({ width: 32, height: 32 })
        .fill($r('app.color.primary'))
        .overlay(
          Image($r('app.media.ic_robot'))
            .width('20vp')
            .height('20vp')
            .fillColor(Color.White)
        )

      Column({ space: 8 }) {
        Column() {
          if (message.type === MessageType.TEXT) {
            Text(message.content)
              .fontSize(14)
              .fontColor($r('app.color.text_primary'))
              .lineHeight(20)
              .maxLines(20)
          } else if (message.type === MessageType.CARD) {
            this.buildMessageCard(message)
          }
        }
        .padding(12)
        .backgroundColor(Color.White)
        .borderRadius(16)
        .constraintSize({ maxWidth: '75%' })
        .shadow({
          radius: 4,
          color: Color.Black,
          offsetX: 0,
          offsetY: 2
        })

        // 时间戳
        Text(this.formatMessageTime(message.timestamp))
          .fontSize(10)
          .fontColor($r('app.color.text_secondary'))
          .alignSelf(ItemAlign.Start)
      }
      .alignItems(HorizontalAlign.Start)
      .layoutWeight(1)
    }
    .width('100%')
    .alignItems(VerticalAlign.Top)
  }

  /**
   * 构建消息卡片
   */
  @Builder
  buildMessageCard(message: ChatMessage) {
    // 可以根据消息metadata显示不同类型的卡片
    Column({ space: 12 }) {
      Text(message.content)
        .fontSize(14)
        .fontColor($r('app.color.text_primary'))

      // 示例：生日卡片
      if (message.metadata?.cardType === 'birthday') {
        this.buildBirthdayCard(message.metadata)
      }
    }
    .width('100%')
    .alignItems(HorizontalAlign.Start)
  }

  /**
   * 构建生日卡片
   */
  @Builder
  buildBirthdayCard(metadata: Map<string, string | number | boolean>) {
    Column({ space: 8 }) {
      Row({ space: 12 }) {
        Image($r('app.media.ic_cake'))
          .width('24vp')
          .height('24vp')
          .fillColor('#FF5722')

        Text(`${metadata.name}的生日`)
          .fontSize(16)
          .fontColor($r('app.color.text_primary'))
          .fontWeight(FontWeight.Medium)
      }
      .width('100%')

      Text(`${metadata.date} (还有${metadata.daysLeft}天)`)
        .fontSize(12)
        .fontColor($r('app.color.text_secondary'))

      Button('发送祝福')
        .type(ButtonType.Normal)
        .backgroundColor('#FF5722')
        .fontColor(Color.White)
        .fontSize(12)
        .width('80vp')
        .height('28vp')
        .onClick(() => {
          this.sendGreeting(metadata.contactId);
        })
    }
    .width('100%')
    .padding(8)
    .backgroundColor($r('app.color.surface'))
    .borderRadius(8)
    .alignItems(HorizontalAlign.Start)
  }

  /**
   * 构建正在输入指示器
   */
  @Builder
  buildTypingIndicator() {
    Row({ space: 12 }) {
      Circle({ width: 32, height: 32 })
        .fill($r('app.color.primary'))
        .overlay(
          Image($r('app.media.ic_robot'))
            .width('20vp')
            .height('20vp')
            .fillColor(Color.White)
        )

      Row({ space: 4 }) {
        ForEach([1, 2, 3], (index: number) => {
          Circle({ width: 6, height: 6 })
            .fill($r('app.color.text_secondary'))
            .animation({
              duration: 600,
              curve: Curves.easeInOut,
              iterations: -1,
              playMode: PlayMode.Alternate
            })
            .opacity(0.3 + index * 0.2)
        })
      }
      .padding(12)
      .backgroundColor(Color.White)
      .borderRadius(16)
      .shadow({
        radius: 4,
        color: Color.Black,
        offsetX: 0,
        offsetY: 2
      })

      Blank()
    }
    .width('100%')
    .alignItems(VerticalAlign.Center)
  }

  /**
   * 构建建议操作
   */
  @Builder
  buildSuggestions() {
    Column({ space: 8 }) {
      Text('建议操作')
        .fontSize(12)
        .fontColor($r('app.color.text_secondary'))
        .width('100%')
        .textAlign(TextAlign.Start)
        .margin({ left: 16 })

      Scroll() {
        Row({ space: 8 }) {
          ForEach(this.currentSuggestions, (suggestion: SuggestedAction) => {
            Button(suggestion.title)
              .type(ButtonType.Normal)
              .backgroundColor(Color.White)
              .fontColor($r('app.color.primary'))
              .fontSize(12)
              .padding({ left: 16, right: 16, top: 8, bottom: 8 })
              .borderWidth(1)
              .borderColor($r('app.color.primary'))
              .borderRadius(16)
              .onClick(() => {
                this.executeSuggestion(suggestion);
              })
          })
        }
        .padding({ left: 16, right: 16 })
      }
      .scrollable(ScrollDirection.Horizontal)
      .scrollBar(BarState.Off)
    }
    .width('100%')
    .padding({ bottom: 8 })
  }

  /**
   * 构建输入区域
   */
  @Builder
  buildInputArea() {
    Column() {
      Divider()
        .color($r('app.color.divider'))
        .strokeWidth(0.5)

      Row({ space: 12 }) {
        // 语音按钮
        Button() {
          Image(this.isListening ? $r('app.media.ic_mic_on') : $r('app.media.ic_mic'))
            .width('24vp')
            .height('24vp')
            .fillColor(this.isListening ? '#FF5722' : $r('app.color.text_secondary'))
        }
        .type(ButtonType.Circle)
        .backgroundColor(this.isListening ? '#FFF3E0' : $r('app.color.surface'))
        .width('40vp')
        .height('40vp')
        .onClick(() => {
          this.toggleVoiceInput();
        })

        // 文本输入框
        TextInput({ placeholder: '有什么可以帮你的吗...', text: this.inputText })
          .layoutWeight(1)
          .height('40vp')
          .backgroundColor($r('app.color.surface'))
          .borderRadius(20)
          .padding({ left: 16, right: 16 })
          .onChange((value: string) => {
            this.inputText = value;
          })
          .onSubmit(() => {
            this.sendMessage();
          })

        // 发送按钮
        Button() {
          if (this.isLoading) {
            LoadingProgress()
              .width('20vp')
              .height('20vp')
              .color(Color.White)
          } else {
            Image($r('app.media.ic_send'))
              .width('24vp')
              .height('24vp')
              .fillColor(Color.White)
          }
        }
        .type(ButtonType.Circle)
        .backgroundColor(this.inputText ? $r('app.color.primary') : $r('app.color.text_secondary'))
        .width('40vp')
        .height('40vp')
        .enabled(!!this.inputText && !this.isLoading)
        .onClick(() => {
          this.sendMessage();
        })
      }
      .width('100%')
      .padding(16)
    }
    .backgroundColor(Color.White)
  }

  // 私有方法

  /**
   * 初始化聊天
   */
  private async initializeChat(): Promise<void> {
    try {
      this.sessionId = await this.aiAssistant.startNewConversation();
      this.messages = this.aiAssistant.getConversationHistory(this.sessionId);
      
      // 获取初始建议
      this.currentSuggestions = await this.aiAssistant.getSmartSuggestions();
      
      hilog.info(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, 'Chat initialized');
    } catch (error) {
      hilog.error(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, `Failed to initialize chat: ${error}`);
    }
  }

  /**
   * 发送消息
   */
  private async sendMessage(): Promise<void> {
    if (!this.inputText.trim() || this.isLoading) {
      return;
    }

    try {
      const messageText = this.inputText.trim();
      this.inputText = '';
      this.isLoading = true;
      this.isTyping = true;

      // 滚动到底部
      this.scrollToBottom();

      // 发送消息并获取响应
      const response: AIResponse = await this.aiAssistant.sendMessage(messageText, this.sessionId);
      
      // 更新消息列表
      this.messages = this.aiAssistant.getConversationHistory(this.sessionId);
      
      // 更新建议
      this.currentSuggestions = response.suggestions;
      
      // 语音播放响应（如果启用）
      if (this.shouldPlayVoiceResponse()) {
        await this.playVoiceResponse(response.message.content);
      }
      
      this.isTyping = false;
      this.isLoading = false;
      
      // 滚动到底部
      setTimeout(() => {
        this.scrollToBottom();
      }, 100);
      
    } catch (error) {
      this.isTyping = false;
      this.isLoading = false;
      hilog.error(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, `Failed to send message: ${error}`);
      
      // 显示错误消息
      this.showErrorMessage('发送消息失败，请稍后重试。');
    }
  }

  /**
   * 执行建议操作
   */
  private async executeSuggestion(suggestion: SuggestedAction): Promise<void> {
    try {
      switch (suggestion.type) {
        case ActionType.VIEW_BIRTHDAYS:
          await this.sendMessage();
          this.inputText = '查看生日列表';
          break;
        case ActionType.ADD_CONTACT:
          this.inputText = '我想添加联系人';
          await this.sendMessage();
          break;
        case ActionType.OPEN_CALENDAR:
          router.pushUrl({ url: 'pages/main/CalendarPage' });
          break;
        default:
          this.inputText = suggestion.title;
          await this.sendMessage();
      }
    } catch (error) {
      hilog.error(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, `Failed to execute suggestion: ${error}`);
    }
  }

  /**
   * 切换语音输入
   */
  private async toggleVoiceInput(): Promise<void> {
    try {
      if (this.isListening) {
        // 停止录音
        await this.stopVoiceInput();
      } else {
        // 开始录音
        await this.startVoiceInput();
      }
    } catch (error) {
      hilog.error(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, `Voice input error: ${error}`);
    }
  }

  /**
   * 开始语音输入
   */
  private async startVoiceInput(): Promise<void> {
    try {
      this.isListening = true;
      await this.voiceService.startRecording({ duration: 10 });
      
      hilog.info(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, 'Voice input started');
    } catch (error) {
      this.isListening = false;
      throw error;
    }
  }

  /**
   * 停止语音输入
   */
  private async stopVoiceInput(): Promise<void> {
    try {
      const audioPath = await this.voiceService.stopRecording();
      const recognitionResult = await this.voiceService.recognizeSpeech(audioPath);
      
      if (recognitionResult.text) {
        this.inputText = recognitionResult.text;
        await this.sendMessage();
      }
      
      this.isListening = false;
      hilog.info(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, 'Voice input stopped');
    } catch (error) {
      this.isListening = false;
      throw error;
    }
  }

  /**
   * 切换语音模式
   */
  private toggleVoiceMode(): void {
    // TODO: 实现语音对话模式切换
    hilog.info(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, 'Toggle voice mode');
  }

  /**
   * 显示聊天菜单
   */
  private showChatMenu(): void {
    // TODO: 实现聊天菜单
    hilog.info(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, 'Show chat menu');
  }

  /**
   * 发送祝福
   */
  private sendGreeting(contactId: string): void {
    this.inputText = `为联系人${contactId}发送生日祝福`;
    this.sendMessage();
  }

  /**
   * 加载更多消息
   */
  private loadMoreMessages(): void {
    // TODO: 实现历史消息加载
    hilog.info(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, 'Load more messages');
  }

  /**
   * 滚动到底部
   */
  private scrollToBottom(): void {
    this.scrollController.scrollEdge(Edge.Bottom);
  }

  /**
   * 是否应该播放语音响应
   */
  private shouldPlayVoiceResponse(): boolean {
    // TODO: 检查用户设置
    return false;
  }

  /**
   * 播放语音响应
   */
  private async playVoiceResponse(text: string): Promise<void> {
    try {
      await this.voiceService.speakText(text);
    } catch (error) {
      hilog.error(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, `Failed to play voice response: ${error}`);
    }
  }

  /**
   * 显示错误消息
   */
  private showErrorMessage(message: string): void {
    const errorMessage: ChatMessage = {
      id: `error_${Date.now()}`,
      content: message,
      type: MessageType.TEXT,
      sender: MessageSender.SYSTEM,
      timestamp: new Date().toISOString()
    };
    
    this.messages.push(errorMessage);
  }

  /**
   * 格式化消息时间
   */
  private formatMessageTime(timestamp: string): string {
    try {
      const date = new Date(timestamp);
      const now = new Date();
      
      if (date.toDateString() === now.toDateString()) {
        // 今天 - 显示时间
        return `${String(date.getHours()).padStart(2, '0')}:${String(date.getMinutes()).padStart(2, '0')}`;
      } else {
        // 其他日期 - 显示日期和时间
        return `${date.getMonth() + 1}/${date.getDate()} ${String(date.getHours()).padStart(2, '0')}:${String(date.getMinutes()).padStart(2, '0')}`;
      }
    } catch (error) {
      return '';
    }
  }
}