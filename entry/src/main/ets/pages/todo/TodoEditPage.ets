/**
 * 代办事项创建/编辑页面
 */

import { AppHeader } from '../../components/common/AppHeader';
import { PageLoadingView } from '../../components/common/LoadingView';
import { appRouter } from '../../common/router/AppRouter';
import { TodoService } from '../../services/todo/TodoService';
import { 
  Todo, 
  CreateTodoParams, 
  UpdateTodoParams, 
  TodoPriority, 
  TodoStatus, 
  TodoType 
} from '../../common/types/TodoTypes';
import { DateUtils } from '../../common/utils/DateUtils';
import { hilog } from '@kit.PerformanceAnalysisKit';
import { LogConstants } from '../../common/constants/AppConstants';

// 代办事项类型项接口
interface TodoTypeItem {
  type: TodoType;
  label: string;
}

// 代办事项优先级项接口
interface TodoPriorityItem {
  priority: TodoPriority;
  label: string;
  color: string;
}

@Entry
@Component
struct TodoEditPage {
  @State loading: boolean = false;
  @State saving: boolean = false;
  @State todo: Todo | null = null;
  @State title: string = '';
  @State description: string = '';
  @State date: string = '';
  @State time: string = '';
  @State type: TodoType = TodoType.PERSONAL;
  @State priority: TodoPriority = TodoPriority.MEDIUM;
  @State tags: string = '';
  @State isAllDay: boolean = false;
  @State reminder: boolean = false;
  @State reminderTime: string = '30'; // 默认提前30分钟提醒

  private todoService = TodoService.getInstance();
  private editMode: boolean = false;
  private todoId: string = '';

  /**
   * 页面生命周期 - 即将出现
   */
  aboutToAppear() {
    hilog.info(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, 'TodoEditPage aboutToAppear');
    
    // 获取路由参数
    const params = appRouter.getCurrentParams();
    const paramsRecord = params as Record<string, string>;
    
    if (paramsRecord.id) {
      // 编辑模式
      this.editMode = true;
      this.todoId = paramsRecord.id;
      this.loadTodo();
    } else if (paramsRecord.date) {
      // 创建模式，带默认日期
      this.date = paramsRecord.date;
    } else {
      // 创建模式，默认今天
      this.date = DateUtils.formatDate(new Date());
    }
  }

  /**
   * 加载代办事项
   */
  private async loadTodo(): Promise<void> {
    try {
      this.loading = true;
      this.todo = await this.todoService.getTodo(this.todoId);
      
      if (this.todo) {
        this.title = this.todo.title;
        this.description = this.todo.description || '';
        this.date = this.todo.date;
        this.time = this.todo.time || '';
        this.type = this.todo.type;
        this.priority = this.todo.priority;
        this.tags = this.todo.tags?.join(', ') || '';
        this.isAllDay = this.todo.isAllDay;
        this.reminder = this.todo.reminder || false;
        this.reminderTime = this.todo.reminderTime || '30';
      }
    } catch (error) {
      hilog.error(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, `Failed to load todo: ${error}`);
    } finally {
      this.loading = false;
    }
  }

  /**
   * 保存代办事项
   */
  private async saveTodo(): Promise<void> {
    if (!this.title.trim()) {
      hilog.error(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, 'Title is required');
      return;
    }

    try {
      this.saving = true;

      const tagsArray = this.tags.split(',')
        .map(tag => tag.trim())
        .filter(tag => tag.length > 0);

      if (this.editMode && this.todo) {
        // 更新代办事项
        const updateParams: UpdateTodoParams = {
          id: this.todoId,
          title: this.title.trim(),
          description: this.description.trim() || undefined,
          date: this.date,
          time: this.time || undefined,
          type: this.type,
          priority: this.priority,
          tags: tagsArray.length > 0 ? tagsArray : undefined,
          isAllDay: this.isAllDay,
          reminder: this.reminder,
          reminderTime: this.reminder ? this.reminderTime : undefined
        };

        await this.todoService.updateTodo(updateParams);
      } else {
        // 创建代办事项
        const createParams: CreateTodoParams = {
          title: this.title.trim(),
          description: this.description.trim() || undefined,
          date: this.date,
          time: this.time || undefined,
          type: this.type,
          priority: this.priority,
          tags: tagsArray.length > 0 ? tagsArray : undefined,
          isAllDay: this.isAllDay,
          reminder: this.reminder,
          reminderTime: this.reminder ? this.reminderTime : undefined
        };

        await this.todoService.createTodo(createParams);
      }

      // 返回上一页
      appRouter.back();
    } catch (error) {
      hilog.error(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, `Failed to save todo: ${error}`);
    } finally {
      this.saving = false;
    }
  }

  /**
   * 删除代办事项
   */
  private async deleteTodo(): Promise<void> {
    if (!this.editMode || !this.todo) {
      return;
    }

    try {
      await this.todoService.deleteTodo(this.todoId);
      appRouter.back();
    } catch (error) {
      hilog.error(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, `Failed to delete todo: ${error}`);
    }
  }

  build() {
    Column() {
      // 页面头部
      this.buildHeader()

      if (this.loading) {
        this.buildLoadingView()
      } else {
        Scroll() {
          Column({ space: 24 }) {
            // 基本信息
            this.buildBasicInfoSection()
            
            // 时间设置
            this.buildTimeSection()
            
            // 分类和优先级
            this.buildCategorySection()
            
            // 提醒设置
            this.buildReminderSection()
            
            // 操作按钮
            if (this.editMode) {
              this.buildEditActions()
            }
          }
          .padding(16)
        }
        .layoutWeight(1)
        .scrollBar(BarState.Off)
      }
    }
    .width('100%')
    .height('100%')
    .backgroundColor('#f5f5f5')
  }

  /**
   * 构建基本信息区域
   */
  @Builder
  buildBasicInfoSection() {
    Column({ space: 16 }) {
      Text('基本信息')
        .fontSize(18)
        .fontWeight(FontWeight.Medium)
        .fontColor('#333333')
        .alignSelf(ItemAlign.Start)

      // 标题
      Column({ space: 8 }) {
        Text('标题')
          .fontSize(14)
          .fontWeight(FontWeight.Medium)
          .fontColor('#333333')
          .alignSelf(ItemAlign.Start)
        
        TextInput({ 
          placeholder: '请输入代办事项标题',
          text: this.title
        })
          .fontSize(16)
          .backgroundColor('#ffffff')
          .borderRadius(8)
          .padding(12)
          .onChange((value: string) => {
            this.title = value;
          })
      }
      .width('100%')

      // 描述
      Column({ space: 8 }) {
        Text('描述（可选）')
          .fontSize(14)
          .fontWeight(FontWeight.Medium)
          .fontColor('#333333')
          .alignSelf(ItemAlign.Start)
        
        TextArea({ 
          placeholder: '请输入详细描述',
          text: this.description
        })
          .fontSize(14)
          .backgroundColor('#ffffff')
          .borderRadius(8)
          .padding(12)
          .onChange((value: string) => {
            this.description = value;
          })
      }
      .width('100%')

      // 标签
      Column({ space: 8 }) {
        Text('标签（可选）')
          .fontSize(14)
          .fontWeight(FontWeight.Medium)
          .fontColor('#333333')
          .alignSelf(ItemAlign.Start)
        
        TextInput({ 
          placeholder: '用逗号分隔多个标签',
          text: this.tags
        })
          .fontSize(14)
          .backgroundColor('#ffffff')
          .borderRadius(8)
          .padding(12)
          .onChange((value: string) => {
            this.tags = value;
          })
      }
      .width('100%')
    }
    .width('100%')
    .padding(16)
    .backgroundColor('#ffffff')
    .borderRadius(12)
  }

  /**
   * 构建时间设置区域
   */
  @Builder
  buildTimeSection() {
    Column({ space: 16 }) {
      Text('时间设置')
        .fontSize(18)
        .fontWeight(FontWeight.Medium)
        .fontColor('#333333')
        .alignSelf(ItemAlign.Start)

      // 日期
      Column({ space: 8 }) {
        Text('日期')
          .fontSize(14)
          .fontWeight(FontWeight.Medium)
          .fontColor('#333333')
          .alignSelf(ItemAlign.Start)
        
        TextInput({ 
          placeholder: '选择日期',
          text: this.date
        })
          .fontSize(14)
          .backgroundColor('#ffffff')
          .borderRadius(8)
          .padding(12)
          .enabled(false) // 简化实现，实际应该使用日期选择器
      }
      .width('100%')

      // 全天选项
      Row() {
        Text('全天事件')
          .fontSize(14)
          .fontWeight(FontWeight.Medium)
          .fontColor('#333333')
          .layoutWeight(1)
        
        Toggle({ type: ToggleType.Switch, isOn: this.isAllDay })
          .onChange((isOn: boolean) => {
            this.isAllDay = isOn;
            if (isOn) {
              this.time = '';
            }
          })
      }
      .width('100%')

      // 时间（非全天时显示）
      if (!this.isAllDay) {
        Column({ space: 8 }) {
          Text('时间（可选）')
            .fontSize(14)
            .fontWeight(FontWeight.Medium)
            .fontColor('#333333')
            .alignSelf(ItemAlign.Start)
          
          TextInput({ 
            placeholder: '如：14:30',
            text: this.time
          })
            .fontSize(14)
            .backgroundColor('#ffffff')
            .borderRadius(8)
            .padding(12)
            .onChange((value: string) => {
              this.time = value;
            })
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
   * 构建分类和优先级区域
   */
  @Builder
  buildCategorySection() {
    Column({ space: 16 }) {
      Text('分类和优先级')
        .fontSize(18)
        .fontWeight(FontWeight.Medium)
        .fontColor('#333333')
        .alignSelf(ItemAlign.Start)

      // 类型选择
      Column({ space: 8 }) {
        Text('类型')
          .fontSize(14)
          .fontWeight(FontWeight.Medium)
          .fontColor('#333333')
          .alignSelf(ItemAlign.Start)
        
        Row() {
          ForEach([
            { type: TodoType.PERSONAL, label: '个人' },
            { type: TodoType.WORK, label: '工作' },
            { type: TodoType.BIRTHDAY, label: '生日' },
            { type: TodoType.HOLIDAY, label: '节日' },
            { type: TodoType.ANNIVERSARY, label: '纪念日' },
            { type: TodoType.OTHER, label: '其他' }
          ], (item: TodoTypeItem) => {
            Text(item.label)
              .fontSize(12)
              .fontColor(this.type === item.type ? '#ffffff' : '#666666')
              .backgroundColor(this.type === item.type ? '#007AFF' : '#f0f0f0')
              .padding({ left: 8, right: 8, top: 4, bottom: 4 })
              .borderRadius(4)
              .onClick(() => {
                this.type = item.type;
              })
          })
        }
        .width('100%')
        .justifyContent(FlexAlign.Start)
              }
      .width('100%')

      // 优先级选择
      Column({ space: 8 }) {
        Text('优先级')
          .fontSize(14)
          .fontWeight(FontWeight.Medium)
          .fontColor('#333333')
          .alignSelf(ItemAlign.Start)
        
        Row() {
          ForEach([
            { priority: TodoPriority.LOW, label: '低', color: '#4caf50' },
            { priority: TodoPriority.MEDIUM, label: '中', color: '#ff9800' },
            { priority: TodoPriority.HIGH, label: '高', color: '#f44336' },
            { priority: TodoPriority.URGENT, label: '紧急', color: '#9c27b0' }
          ], (item: TodoPriorityItem) => {
            Text(item.label)
              .fontSize(12)
              .fontColor(this.priority === item.priority ? '#ffffff' : '#666666')
              .backgroundColor(this.priority === item.priority ? item.color : '#f0f0f0')
              .padding({ left: 8, right: 8, top: 4, bottom: 4 })
              .borderRadius(4)
              .onClick(() => {
                this.priority = item.priority;
              })
          })
        }
        .width('100%')
        .justifyContent(FlexAlign.Start)
              }
      .width('100%')
    }
    .width('100%')
    .padding(16)
    .backgroundColor('#ffffff')
    .borderRadius(12)
  }

  /**
   * 构建提醒设置区域
   */
  @Builder
  buildReminderSection() {
    Column({ space: 16 }) {
      Row() {
        Text('提醒设置')
          .fontSize(18)
          .fontWeight(FontWeight.Medium)
          .fontColor('#333333')
          .layoutWeight(1)
        
        Toggle({ type: ToggleType.Switch, isOn: this.reminder })
          .onChange((isOn: boolean) => {
            this.reminder = isOn;
          })
      }
      .width('100%')

      if (this.reminder) {
        Column({ space: 8 }) {
          Text('提前提醒时间')
            .fontSize(14)
            .fontWeight(FontWeight.Medium)
            .fontColor('#333333')
            .alignSelf(ItemAlign.Start)
          
          TextInput({ 
            placeholder: '提前多少分钟提醒',
            text: this.reminderTime
          })
            .fontSize(14)
            .backgroundColor('#ffffff')
            .borderRadius(8)
            .padding(12)
            .onChange((value: string) => {
              this.reminderTime = value;
            })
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
   * 构建编辑模式操作按钮
   */
  @Builder
  buildEditActions() {
    Column({ space: 12 }) {
      // 删除按钮
      Button('删除代办事项')
        .type(ButtonType.Normal)
        .fontSize(14)
        .fontColor('#f44336')
        .backgroundColor('transparent')
        .width('100%')
        .height('44vp')
        .onClick(() => {
          this.deleteTodo();
        })
    }
    .width('100%')
  }

  /**
   * 构建页面头部
   */
  @Builder
  buildHeader() {
    AppHeader({
      title: this.editMode ? '编辑代办事项' : '新建代办事项',
      showBack: true,
      showAction: true,
      actionText: '保存',
      onAction: () => {
        this.saveTodo();
      }
    })
  }

  /**
   * 构建加载视图
   */
  @Builder
  buildLoadingView() {
    PageLoadingView({ message: '加载中...' })
  }
}