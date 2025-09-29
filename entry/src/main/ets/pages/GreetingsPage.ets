/**
 * 祝福语管理页面
 * 显示祝福语库，支持创建、编辑和AI生成祝福语
 */

import { AppHeader } from '../components/common/AppHeader';
import { PageLoadingView } from '../components/common/LoadingView';
import { GreetingsEmptyView, SearchEmptyView } from '../components/common/EmptyView';
import { appRouter, RoutePaths } from '../common/router/AppRouter';
import { GreetingService } from '../services/greeting/GreetingService';
import { Greeting, GreetingSearchParams } from '../common/types/GreetingTypes';
import { GreetingStyle, GreetingOccasion, GreetingLanguage } from '../common/types/CommonTypes';
import { hilog } from '@kit.PerformanceAnalysisKit';
import { LogConstants } from '../common/constants/AppConstants';


@Entry
@Component
struct GreetingsPage {
  @State greetings: Greeting[] = [];
  @State filteredGreetings: Greeting[] = [];
  @State loading: boolean = true;
  @State searchKeyword: string = '';
  @State selectedStyle: string = 'all'; // all, warm, formal, humorous, poetic, simple
  @State selectedOccasion: string = 'all'; // all, birthday, holiday, anniversary, graduation, other
  @State showFilterMenu: boolean = false;
  @State selectedGreetings: Set<string> = new Set();
  @State isSelectionMode: boolean = false;

  // 服务实例
  private greetingService = GreetingService.getInstance();

  /**
   * 页面生命周期 - 即将出现
   */
  aboutToAppear() {
    hilog.info(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, 'GreetingsPage aboutToAppear');
    this.loadGreetings();
  }

  /**
   * 加载祝福语数据
   */
  private async loadGreetings(): Promise<void> {
    try {
      this.loading = true;
      this.greetings = await this.greetingService.searchGreetings({
        pageSize: 1000 // 加载所有祝福语
      } as GreetingSearchParams);
      this.applyFilters();
    } catch (error) {
      hilog.error(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, `Failed to load greetings: ${error}`);
    } finally {
      this.loading = false;
    }
  }

  /**
   * 应用筛选条件
   */
  private applyFilters(): void {
    let filtered: Greeting[] = [];
    for (const greeting of this.greetings) {
      filtered.push(greeting);
    }

    // 应用搜索关键词
    if (this.searchKeyword.trim()) {
      const keyword = this.searchKeyword.trim().toLowerCase();
      filtered = filtered.filter((greeting: Greeting): boolean => 
        greeting.content.toLowerCase().includes(keyword) ||
        (greeting.tags !== undefined && greeting.tags.some((tag: string): boolean => tag.toLowerCase().includes(keyword)))
      );
    }

    // 应用样式筛选
    if (this.selectedStyle !== 'all') {
      filtered = filtered.filter((greeting: Greeting) => greeting.style === this.selectedStyle);
    }

    // 应用场合筛选
    if (this.selectedOccasion !== 'all') {
      filtered = filtered.filter((greeting: Greeting) => greeting.occasion === this.selectedOccasion);
    }

    this.filteredGreetings = filtered;
  }

  /**
   * 搜索输入处理
   */
  private onSearchInput(value: string): void {
    this.searchKeyword = value;
    this.applyFilters();
  }

  /**
   * 筛选变更处理
   */
  private onFilterChange(type: string, value: string): void {
    if (type === 'style') {
      this.selectedStyle = value;
    } else if (type === 'occasion') {
      this.selectedOccasion = value;
    }
    this.showFilterMenu = false;
    this.applyFilters();
  }

  /**
   * 进入选择模式
   */
  private enterSelectionMode(): void {
    this.isSelectionMode = true;
    this.selectedGreetings.clear();
  }

  /**
   * 退出选择模式
   */
  private exitSelectionMode(): void {
    this.isSelectionMode = false;
    this.selectedGreetings.clear();
  }

  /**
   * 切换祝福语选择状态
   */
  private toggleGreetingSelection(greetingId: string): void {
    if (this.selectedGreetings.has(greetingId)) {
      this.selectedGreetings.delete(greetingId);
    } else {
      this.selectedGreetings.add(greetingId);
    }
    // 触发状态更新
    this.selectedGreetings = new Set(this.selectedGreetings);
  }

  /**
   * 删除选中的祝福语
   */
  private async deleteSelectedGreetings(): Promise<void> {
    try {
      const selectedIds = Array.from(this.selectedGreetings);
      if (selectedIds.length === 0) return;

      for (const id of selectedIds) {
        await this.greetingService.deleteGreeting(id);
      }
      
      // 刷新列表
      await this.loadGreetings();
      this.exitSelectionMode();
    } catch (error) {
      hilog.error(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, `Failed to delete greetings: ${error}`);
    }
  }

  build() {
    Column() {
      // 页面头部
      this.buildHeader()
      
      // 搜索和筛选栏
      this.buildSearchAndFilter()
      
      // 祝福语列表
      if (this.loading) {
        PageLoadingView({ message: '加载祝福语中...' })
      } else {
        this.buildGreetingsList()
      }
      
      // 筛选菜单
      if (this.showFilterMenu) {
        this.buildFilterMenu()
      }
      
      // 浮动操作按钮
      this.buildFloatingActionButton()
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
      title: this.isSelectionMode ? `已选择 ${this.selectedGreetings.size} 条` : '祝福语库',
      showBack: !this.isSelectionMode,
      showAction: true,
      actionText: this.isSelectionMode ? '取消' : '选择',
      onAction: () => {
        if (this.isSelectionMode) {
          this.exitSelectionMode();
        } else {
          this.enterSelectionMode();
        }
      }
    })
  }

  /**
   * 构建搜索和筛选栏
   */
  @Builder
  buildSearchAndFilter() {
    Column({ space: 12 }) {
      // 搜索框
      Row({ space: 12 }) {
        TextInput({ placeholder: '搜索祝福语内容或标签' })
          .fontSize(16)
          .backgroundColor('#ffffff')
          .borderRadius(8)
          .padding({ left: 16, right: 16 })
          .layoutWeight(1)
          .onChange((value: string) => {
            this.onSearchInput(value);
          })
        
        // 筛选按钮
        Button() {
          Text('⚙')
            .fontSize(24)
            .fontColor('#666666')
        }
        .type(ButtonType.Circle)
        .width('48vp')
        .height('48vp')
        .backgroundColor('#ffffff')
        .onClick(() => {
          this.showFilterMenu = !this.showFilterMenu;
        })
      }
      .width('100%')
      .height('48vp')
      
      // 快速筛选标签
      Scroll() {
        Row({ space: 8 }) {
          this.buildFilterChip('全部', 'all', this.greetings.length)
          this.buildFilterChip('生日', 'birthday', this.greetings.filter((g: Greeting): boolean => g.occasion === GreetingOccasion.BIRTHDAY).length)
          this.buildFilterChip('节日', 'holiday', this.greetings.filter((g: Greeting): boolean => g.occasion === GreetingOccasion.HOLIDAY).length)
          this.buildFilterChip('自定义', 'custom', this.greetings.filter((g: Greeting): boolean => g.isCustom).length)
        }
      }
      .scrollable(ScrollDirection.Horizontal)
      .scrollBarWidth(0)
      .width('100%')
      .height('40vp')
      
      // 选择模式操作栏
      if (this.isSelectionMode) {
        this.buildSelectionActions()
      }
    }
    .width('100%')
    .padding(16)
    .backgroundColor('#ffffff')
  }

  /**
   * 构建筛选标签
   */
  @Builder
  buildFilterChip(label: string, value: string, count: number) {
    Button(`${label}(${count})`)
      .type(ButtonType.Capsule)
      .fontSize(14)
      .fontColor(this.selectedOccasion === value || (value === 'all' && this.selectedOccasion === 'all') ? '#ffffff' : '#666666')
      .backgroundColor(this.selectedOccasion === value || (value === 'all' && this.selectedOccasion === 'all') ? '#007AFF' : '#f0f0f0')
      .height('32vp')
      .constraintSize({ minWidth: 60 })
      .padding({ left: 12, right: 12 })
      .onClick(() => {
        this.onFilterChange('occasion', value === 'custom' ? 'all' : value);
      })
  }

  /**
   * 构建选择模式操作栏
   */
  @Builder
  buildSelectionActions() {
    Row({ space: 16 }) {
      Button(`全选(${this.filteredGreetings.length})`)
        .type(ButtonType.Capsule)
        .fontSize(14)
        .backgroundColor('#f0f0f0')
        .fontColor('#333333')
        .height('32vp')
        .onClick(() => {
          if (this.selectedGreetings.size === this.filteredGreetings.length) {
            this.selectedGreetings.clear();
          } else {
            this.filteredGreetings.forEach(greeting => {
              this.selectedGreetings.add(greeting.id);
            });
          }
          this.selectedGreetings = new Set(this.selectedGreetings);
        })
      
      Button(`删除(${this.selectedGreetings.size})`)
        .type(ButtonType.Capsule)
        .fontSize(14)
        .backgroundColor('#ff4444')
        .fontColor('#ffffff')
        .height('32vp')
        .enabled(this.selectedGreetings.size > 0)
        .onClick(() => {
          this.deleteSelectedGreetings();
        })
    }
    .width('100%')
    .justifyContent(FlexAlign.Start)
  }

  /**
   * 构建祝福语列表
   */
  @Builder
  buildGreetingsList() {
    if (this.filteredGreetings.length === 0) {
      if (this.searchKeyword.trim()) {
        SearchEmptyView({ searchKeyword: this.searchKeyword })
      } else {
        GreetingsEmptyView({
          onCreateGreeting: () => {
            appRouter.push(RoutePaths.GREETING_SEND);
          }
        })
      }
    } else {
      List({ space: 1 }) {
        ForEach(this.filteredGreetings, (greeting: Greeting) => {
          ListItem() {
            this.buildGreetingItem(greeting)
          }
          .onClick(() => {
            if (this.isSelectionMode) {
              this.toggleGreetingSelection(greeting.id);
            } else {
              appRouter.push(RoutePaths.GREETING_SEND, {
                params: { greetingId: greeting.id }
              });
            }
          })
        })
      }
      .width('100%')
      .layoutWeight(1)
      .backgroundColor('#ffffff')
      .divider({
        strokeWidth: 1,
        color: '#f0f0f0',
        startMargin: 16,
        endMargin: 16
      })
    }
  }

  /**
   * 构建祝福语项
   */
  @Builder
  buildGreetingItem(greeting: Greeting) {
    Row({ space: 16 }) {
      // 选择框（选择模式下）
      if (this.isSelectionMode) {
        Checkbox()
          .select(this.selectedGreetings.has(greeting.id))
          .onChange((value: boolean) => {
            this.toggleGreetingSelection(greeting.id);
          })
      }
      
      // 主要内容
      Column({ space: 8 }) {
        // 祝福语内容
        Text(greeting.content)
          .fontSize(16)
          .fontColor('#333333')
          .lineHeight(22)
          .maxLines(3)
          .textOverflow({ overflow: TextOverflow.Ellipsis })
          .width('100%')
        
        // 标签和信息
        Row({ space: 8 }) {
          // 样式标签
          Text(this.getStyleLabel(greeting.style))
            .fontSize(10)
            .fontColor('#ffffff')
            .backgroundColor(this.getStyleColor(greeting.style))
            .padding({ left: 6, right: 6, top: 2, bottom: 2 })
            .borderRadius(4)
          
          // 场合标签
          Text(this.getOccasionLabel(greeting.occasion))
            .fontSize(10)
            .fontColor('#666666')
            .backgroundColor('#f0f0f0')
            .padding({ left: 6, right: 6, top: 2, bottom: 2 })
            .borderRadius(4)
          
          // 自定义标记
          if (greeting.isCustom) {
            Text('自定义')
              .fontSize(10)
              .fontColor('#007AFF')
              .backgroundColor('#e8f4ff')
              .padding({ left: 6, right: 6, top: 2, bottom: 2 })
              .borderRadius(4)
          }
          
          Blank()
          
          // 使用次数和评分
          Row({ space: 4 }) {
            Text('👁')
              .fontSize(12)
            
            Text(greeting.usageCount.toString())
              .fontSize(12)
              .fontColor('#999999')
            
            if (greeting.rating > 0) {
              Text('⭐')
                .fontSize(12)
              
              Text(greeting.rating.toFixed(1))
                .fontSize(12)
                .fontColor('#999999')
            }
          }
        }
        .width('100%')
        
        // 标签
        if (greeting.tags && greeting.tags.length > 0) {
          Flex({ wrap: FlexWrap.Wrap }) {
            ForEach(greeting.tags.slice(0, 5), (tag: string) => {
              Text(`#${tag}`)
                .fontSize(10)
                .fontColor('#007AFF')
                .backgroundColor('#e8f4ff')
                .padding({ left: 4, right: 4, top: 1, bottom: 1 })
                .borderRadius(2)
            })
            
            if (greeting.tags.length > 5) {
              Text(`+${greeting.tags.length - 5}`)
                .fontSize(10)
                .fontColor('#999999')
            }
          }
          .width('100%')
        }
      }
      .alignItems(HorizontalAlign.Start)
      .layoutWeight(1)
      
      // 更多操作按钮
      if (!this.isSelectionMode) {
        Button() {
          Text('⋮')
            .fontSize(20)
            .fontColor('#666666')
        }
        .type(ButtonType.Circle)
        .width('32vp')
        .height('32vp')
        .backgroundColor('transparent')
        .onClick(() => {
          // TODO: 显示更多操作菜单
        })
      }
    }
    .width('100%')
    .padding(16)
    .alignItems(VerticalAlign.Top)
  }

  /**
   * 构建筛选菜单
   */
  @Builder
  buildFilterMenu() {
    Column() {
      // 背景遮罩
      Row()
        .width('100%')
        .layoutWeight(1)
        .backgroundColor('rgba(0,0,0,0.3)')
        .onClick(() => {
          this.showFilterMenu = false;
        })
      
      // 菜单内容
      Column({ space: 16 }) {
        // 样式筛选
        Column({ space: 8 }) {
          Text('祝福语样式')
            .fontSize(16)
            .fontWeight(FontWeight.Medium)
            .fontColor('#333333')
            .alignSelf(ItemAlign.Start)
          
          Flex({ wrap: FlexWrap.Wrap }) {
            this.buildFilterOption('全部', 'all', 'style')
            this.buildFilterOption('温馨', GreetingStyle.WARM, 'style')
            this.buildFilterOption('正式', GreetingStyle.FORMAL, 'style')
            this.buildFilterOption('幽默', GreetingStyle.HUMOROUS, 'style')
            this.buildFilterOption('诗意', GreetingStyle.POETIC, 'style')
            this.buildFilterOption('简洁', GreetingStyle.SIMPLE, 'style')
          }
        }
        
        // 场合筛选
        Column({ space: 8 }) {
          Text('祝福场合')
            .fontSize(16)
            .fontWeight(FontWeight.Medium)
            .fontColor('#333333')
            .alignSelf(ItemAlign.Start)
          
          Flex({ wrap: FlexWrap.Wrap }) {
            this.buildFilterOption('全部', 'all', 'occasion')
            this.buildFilterOption('生日', GreetingOccasion.BIRTHDAY, 'occasion')
            this.buildFilterOption('节日', GreetingOccasion.HOLIDAY, 'occasion')
            this.buildFilterOption('纪念日', GreetingOccasion.ANNIVERSARY, 'occasion')
            this.buildFilterOption('毕业', GreetingOccasion.GRADUATION, 'occasion')
            this.buildFilterOption('其他', GreetingOccasion.OTHER, 'occasion')
          }
        }
        
        // 确定按钮
        Button('确定')
          .width('100%')
          .height('44vp')
          .backgroundColor('#007AFF')
          .fontColor('#ffffff')
          .fontSize(16)
          .onClick(() => {
            this.showFilterMenu = false;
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
   * 构建筛选选项
   */
  @Builder
  buildFilterOption(label: string, value: string, type: string) {
    Button(label)
      .type(ButtonType.Capsule)
      .fontSize(14)
      .fontColor((type === 'style' ? 
        (this.selectedStyle === value) : 
        (this.selectedOccasion === value)) ? '#ffffff' : '#666666')
      .backgroundColor((type === 'style' ? 
        (this.selectedStyle === value) : 
        (this.selectedOccasion === value)) ? '#007AFF' : '#f0f0f0')
      .height('32vp')
      .onClick(() => {
        this.onFilterChange(type, value);
      })
  }

  /**
   * 构建浮动操作按钮
   */
  @Builder
  buildFloatingActionButton() {
    Stack() {
      // AI生成按钮
      Button() {
        Text('🤖')
          .fontSize(24)
      }
      .type(ButtonType.Circle)
      .width('56vp')
      .height('56vp')
      .backgroundColor('#ff6b6b')
      .position({ x: '100%', y: '100%' })
      .translate({ x: -80, y: -140 })
      .onClick(() => {
        // TODO: AI生成祝福语
      })
      
      // 创建祝福语按钮
      Button() {
        Text('+')
          .fontSize(28)
          .fontColor('#ffffff')
      }
      .type(ButtonType.Circle)
      .width('64vp')
      .height('64vp')
      .backgroundColor('#007AFF')
      .position({ x: '100%', y: '100%' })
      .translate({ x: -80, y: -80 })
      .onClick(() => {
        appRouter.push(RoutePaths.GREETING_SEND);
      })
    }
    .width('100%')
    .height('0vp')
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
   * 获取样式颜色
   */
  private getStyleColor(style: GreetingStyle): string {
    switch (style) {
      case GreetingStyle.WARM:
        return '#ff6b6b';
      case GreetingStyle.FORMAL:
        return '#495057';
      case GreetingStyle.HUMOROUS:
        return '#ffa500';
      case GreetingStyle.POETIC:
        return '#9c88ff';
      case GreetingStyle.SIMPLE:
        return '#20c997';
      default:
        return '#20c997';
    }
  }

  /**
   * 获取场合标签
   */
  private getOccasionLabel(occasion: GreetingOccasion): string {
    switch (occasion) {
      case GreetingOccasion.BIRTHDAY:
        return '生日';
      case GreetingOccasion.HOLIDAY:
        return '节日';
      case GreetingOccasion.ANNIVERSARY:
        return '纪念日';
      case GreetingOccasion.GRADUATION:
        return '毕业';
      case GreetingOccasion.OTHER:
        return '其他';
      default:
        return '其他';
    }
  }
}