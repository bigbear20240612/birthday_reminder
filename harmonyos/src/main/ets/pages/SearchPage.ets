/**
 * 搜索页面
 * 全局搜索联系人、祝福语等内容
 */

import { AppHeader } from '../components/common/AppHeader';
import { PageLoadingView } from '../components/common/LoadingView';
import { SearchEmptyView } from '../components/common/EmptyView';
import { appRouter } from '../common/router/AppRouter';
import { ContactService } from '../services/data/ContactService';
import { GreetingService } from '../services/greeting/GreetingService';
import { Contact } from '../common/types/ContactTypes';
import { Greeting } from '../common/types/GreetingTypes';
import { RelationType } from '../common/types/CommonTypes';
import { DateUtils } from '../common/utils/DateUtils';
import { hilog } from '@kit.PerformanceAnalysisKit';
import { LogConstants } from '../common/constants/AppConstants';

interface SearchResult {
  contacts: Contact[];
  greetings: Greeting[];
  total: number;
}

@Entry
@Component
struct SearchPage {
  @State searchKeyword: string = '';
  @State searchResult: SearchResult = { contacts: [], greetings: [], total: 0 };
  @State loading: boolean = false;
  @State activeTab: string = 'all'; // all, contacts, greetings
  @State searchHistory: string[] = [];
  @State hotSearches: string[] = ['生日祝福', '家人', '朋友', '温馨祝福', '幽默祝福'];

  private contactService = ContactService.getInstance();
  private greetingService = GreetingService.getInstance();
  private searchTimer: number = -1;

  /**
   * 页面生命周期 - 即将出现
   */
  aboutToAppear() {
    hilog.info(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, 'SearchPage aboutToAppear');
    this.loadSearchHistory();
    
    // 获取路由参数
    const params = appRouter.getCurrentParams();
    const searchType = params['searchType'] as string;
    if (searchType) {
      this.activeTab = searchType;
    }
  }

  /**
   * 加载搜索历史
   */
  private loadSearchHistory(): void {
    // TODO: 从本地存储加载搜索历史
    this.searchHistory = ['张三', '生日祝福', '朋友聚会'];
  }

  /**
   * 保存搜索历史
   */
  private saveSearchHistory(keyword: string): void {
    if (keyword.trim() && !this.searchHistory.includes(keyword)) {
      this.searchHistory.unshift(keyword);
      if (this.searchHistory.length > 10) {
        this.searchHistory = this.searchHistory.slice(0, 10);
      }
      // TODO: 保存到本地存储
    }
  }

  /**
   * 清除搜索历史
   */
  private clearSearchHistory(): void {
    this.searchHistory = [];
    // TODO: 清除本地存储
  }

  /**
   * 搜索输入处理
   */
  private onSearchInput(value: string): void {
    this.searchKeyword = value;
    
    // 防抖搜索
    if (this.searchTimer !== -1) {
      clearTimeout(this.searchTimer);
    }
    
    if (value.trim()) {
      this.searchTimer = setTimeout(() => {
        this.performSearch(value.trim());
      }, 500);
    } else {
      this.searchResult = { contacts: [], greetings: [], total: 0 };
    }
  }

  /**
   * 执行搜索
   */
  private async performSearch(keyword: string): Promise<void> {
    try {
      this.loading = true;
      
      // 并行搜索联系人和祝福语
      const [contacts, greetings] = await Promise.all([
        this.searchContacts(keyword),
        this.searchGreetings(keyword)
      ]);
      
      this.searchResult = {
        contacts,
        greetings,
        total: contacts.length + greetings.length
      };
      
      // 保存搜索历史
      this.saveSearchHistory(keyword);
      
    } catch (error) {
      hilog.error(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, `Search failed: ${error}`);
    } finally {
      this.loading = false;
    }
  }

  /**
   * 搜索联系人
   */
  private async searchContacts(keyword: string): Promise<Contact[]> {
    if (this.activeTab === 'greetings') return [];
    
    return await this.contactService.searchContacts({
      keyword,
      pageSize: 50
    });
  }

  /**
   * 搜索祝福语
   */
  private async searchGreetings(keyword: string): Promise<Greeting[]> {
    if (this.activeTab === 'contacts') return [];
    
    return await this.greetingService.searchGreetings({
      keyword,
      pageSize: 50
    });
  }

  /**
   * 点击搜索建议
   */
  private onSearchSuggestionTap(suggestion: string): void {
    this.searchKeyword = suggestion;
    this.performSearch(suggestion);
  }

  /**
   * Tab切换
   */
  private onTabChange(tab: string): void {
    this.activeTab = tab;
    if (this.searchKeyword.trim()) {
      this.performSearch(this.searchKeyword.trim());
    }
  }

  build() {
    Column() {
      // 搜索栏
      this.buildSearchBar()
      
      // 内容区域
      if (!this.searchKeyword.trim()) {
        this.buildSearchSuggestions()
      } else if (this.loading) {
        PageLoadingView({ message: '搜索中...' })
      } else {
        this.buildSearchResults()
      }
    }
    .width('100%')
    .height('100%')
    .backgroundColor('#f5f5f5')
  }

  /**
   * 构建搜索栏
   */
  @Builder
  buildSearchBar() {
    Column({ space: 16 }) {
      // 搜索输入框
      Row({ space: 12 }) {
        Button() {
          Image($r('app.media.ic_back'))
            .width(24)
            .height(24)
            .fillColor('#666666')
        }
        .type(ButtonType.Circle)
        .width(40)
        .height(40)
        .backgroundColor('transparent')
        .onClick(() => {
          appRouter.back();
        })
        
        TextInput({ 
          placeholder: '搜索联系人、祝福语...',
          text: this.searchKeyword
        })
          .fontSize(16)
          .backgroundColor('#f0f0f0')
          .borderRadius(20)
          .padding({ left: 16, right: 16 })
          .layoutWeight(1)
          .onChange((value: string) => {
            this.onSearchInput(value);
          })
          .onSubmit((enterType: EnterKeyType) => {
            if (this.searchKeyword.trim()) {
              this.performSearch(this.searchKeyword.trim());
            }
          })
        
        if (this.searchKeyword) {
          Button() {
            Image($r('app.media.ic_close'))
              .width(20)
              .height(20)
              .fillColor('#666666')
          }
          .type(ButtonType.Circle)
          .width(32)
          .height(32)
          .backgroundColor('transparent')
          .onClick(() => {
            this.searchKeyword = '';
            this.searchResult = { contacts: [], greetings: [], total: 0 };
          })
        }
      }
      .width('100%')
      .height(48)
      
      // 搜索结果Tab（有搜索结果时显示）
      if (this.searchKeyword.trim() && this.searchResult.total > 0) {
        this.buildSearchTabs()
      }
    }
    .width('100%')
    .padding(16)
    .backgroundColor('#ffffff')
  }

  /**
   * 构建搜索标签页
   */
  @Builder
  buildSearchTabs() {
    Row({ space: 20 }) {
      this.buildTabItem('全部', 'all', this.searchResult.total)
      this.buildTabItem('联系人', 'contacts', this.searchResult.contacts.length)
      this.buildTabItem('祝福语', 'greetings', this.searchResult.greetings.length)
    }
    .width('100%')
  }

  /**
   * 构建Tab项
   */
  @Builder
  buildTabItem(title: string, key: string, count: number) {
    Column({ space: 4 }) {
      Text(`${title}(${count})`)
        .fontSize(14)
        .fontColor(this.activeTab === key ? '#007AFF' : '#666666')
        .fontWeight(this.activeTab === key ? FontWeight.Medium : FontWeight.Normal)
      
      if (this.activeTab === key) {
        Divider()
          .strokeWidth(2)
          .color('#007AFF')
          .width(20)
      }
    }
    .onClick(() => {
      this.onTabChange(key);
    })
  }

  /**
   * 构建搜索建议
   */
  @Builder
  buildSearchSuggestions() {
    Scroll() {
      Column({ space: 24 }) {
        // 搜索历史
        if (this.searchHistory.length > 0) {
          this.buildSearchHistorySection()
        }
        
        // 热门搜索
        this.buildHotSearchSection()
      }
      .padding(16)
    }
    .layoutWeight(1)
    .scrollBar(BarState.Off)
  }

  /**
   * 构建搜索历史区域
   */
  @Builder
  buildSearchHistorySection() {
    Column({ space: 12 }) {
      Row() {
        Text('搜索历史')
          .fontSize(16)
          .fontWeight(FontWeight.Medium)
          .fontColor('#333333')
          .layoutWeight(1)
        
        Button('清除')
          .type(ButtonType.Capsule)
          .fontSize(12)
          .backgroundColor('#f0f0f0')
          .fontColor('#666666')
          .width(50)
          .height(24)
          .onClick(() => {
            this.clearSearchHistory();
          })
      }
      .width('100%')
      
      Flex({ wrap: FlexWrap.Wrap, space: { main: 8, cross: 8 } }) {
        ForEach(this.searchHistory, (keyword: string) => {
          this.buildSearchTag(keyword, () => {
            this.onSearchSuggestionTap(keyword);
          })
        })
      }
      .width('100%')
    }
    .width('100%')
  }

  /**
   * 构建热门搜索区域
   */
  @Builder
  buildHotSearchSection() {
    Column({ space: 12 }) {
      Row() {
        Image($r('app.media.ic_hot'))
          .width(16)
          .height(16)
          .fillColor('#ff6b6b')
        
        Text('热门搜索')
          .fontSize(16)
          .fontWeight(FontWeight.Medium)
          .fontColor('#333333')
          .margin({ left: 4 })
      }
      .alignSelf(ItemAlign.Start)
      
      Flex({ wrap: FlexWrap.Wrap, space: { main: 8, cross: 8 } }) {
        ForEach(this.hotSearches, (keyword: string) => {
          this.buildSearchTag(keyword, () => {
            this.onSearchSuggestionTap(keyword);
          }, '#ffebee')
        })
      }
      .width('100%')
    }
    .width('100%')
  }

  /**
   * 构建搜索标签
   */
  @Builder
  buildSearchTag(text: string, onTap: () => void, backgroundColor: string = '#f0f0f0') {
    Text(text)
      .fontSize(14)
      .fontColor('#666666')
      .padding({ left: 12, right: 12, top: 6, bottom: 6 })
      .backgroundColor(backgroundColor)
      .borderRadius(16)
      .onClick(onTap)
  }

  /**
   * 构建搜索结果
   */
  @Builder
  buildSearchResults() {
    if (this.searchResult.total === 0) {
      SearchEmptyView({ searchKeyword: this.searchKeyword })
    } else {
      List({ space: 16 }) {
        // 联系人结果
        if ((this.activeTab === 'all' || this.activeTab === 'contacts') && this.searchResult.contacts.length > 0) {
          ListItem() {
            this.buildContactResults()
          }
        }
        
        // 祝福语结果
        if ((this.activeTab === 'all' || this.activeTab === 'greetings') && this.searchResult.greetings.length > 0) {
          ListItem() {
            this.buildGreetingResults()
          }
        }
      }
      .width('100%')
      .layoutWeight(1)
      .padding(16)
      .scrollBar(BarState.Off)
    }
  }

  /**
   * 构建联系人搜索结果
   */
  @Builder
  buildContactResults() {
    Column({ space: 12 }) {
      Text(`联系人 (${this.searchResult.contacts.length})`)
        .fontSize(16)
        .fontWeight(FontWeight.Medium)
        .fontColor('#333333')
        .alignSelf(ItemAlign.Start)
      
      Column({ space: 1 }) {
        ForEach(this.searchResult.contacts.slice(0, this.activeTab === 'contacts' ? 50 : 5), (contact: Contact) => {
          this.buildContactResultItem(contact)
        })
        
        if (this.activeTab === 'all' && this.searchResult.contacts.length > 5) {
          Row() {
            Text(`查看全部${this.searchResult.contacts.length}个联系人`)
              .fontSize(14)
              .fontColor('#007AFF')
          }
          .width('100%')
          .height(48)
          .justifyContent(FlexAlign.Center)
          .backgroundColor('#f8f9fa')
          .onClick(() => {
            this.onTabChange('contacts');
          })
        }
      }
      .backgroundColor('#ffffff')
      .borderRadius(12)
      .shadow({
        radius: 8,
        color: 'rgba(0,0,0,0.1)',
        offsetX: 0,
        offsetY: 2
      })
    }
  }

  /**
   * 构建联系人结果项
   */
  @Builder
  buildContactResultItem(contact: Contact) {
    Row({ space: 12 }) {
      // 头像
      Image(contact.avatar || $r('app.media.ic_avatar_default'))
        .width(40)
        .height(40)
        .borderRadius(20)
        .objectFit(ImageFit.Cover)
      
      // 信息
      Column({ space: 4 }) {
        Text(contact.name)
          .fontSize(16)
          .fontColor('#333333')
          .fontWeight(FontWeight.Medium)
        
        Row({ space: 8 }) {
          Text(this.getRelationLabel(contact.relation))
            .fontSize(12)
            .fontColor('#666666')
          
          if (contact.phone) {
            Text(contact.phone)
              .fontSize(12)
              .fontColor('#999999')
          }
          
          if (contact.birthday.daysUntilBirthday === 0) {
            Text('今天生日')
              .fontSize(12)
              .fontColor('#ff6b6b')
              .fontWeight(FontWeight.Bold)
          }
        }
      }
      .alignItems(HorizontalAlign.Start)
      .layoutWeight(1)
      
      Image($r('app.media.ic_arrow_right'))
        .width(16)
        .height(16)
        .fillColor('#cccccc')
    }
    .width('100%')
    .height(60)
    .padding({ left: 16, right: 16 })
    .onClick(() => {
      appRouter.goContactDetail(contact.id);
    })
  }

  /**
   * 构建祝福语搜索结果
   */
  @Builder
  buildGreetingResults() {
    Column({ space: 12 }) {
      Text(`祝福语 (${this.searchResult.greetings.length})`)
        .fontSize(16)
        .fontWeight(FontWeight.Medium)
        .fontColor('#333333')
        .alignSelf(ItemAlign.Start)
      
      Column({ space: 1 }) {
        ForEach(this.searchResult.greetings.slice(0, this.activeTab === 'greetings' ? 50 : 3), (greeting: Greeting) => {
          this.buildGreetingResultItem(greeting)
        })
        
        if (this.activeTab === 'all' && this.searchResult.greetings.length > 3) {
          Row() {
            Text(`查看全部${this.searchResult.greetings.length}条祝福语`)
              .fontSize(14)
              .fontColor('#007AFF')
          }
          .width('100%')
          .height(48)
          .justifyContent(FlexAlign.Center)
          .backgroundColor('#f8f9fa')
          .onClick(() => {
            this.onTabChange('greetings');
          })
        }
      }
      .backgroundColor('#ffffff')
      .borderRadius(12)
      .shadow({
        radius: 8,
        color: 'rgba(0,0,0,0.1)',
        offsetX: 0,
        offsetY: 2
      })
    }
  }

  /**
   * 构建祝福语结果项
   */
  @Builder
  buildGreetingResultItem(greeting: Greeting) {
    Column({ space: 8 }) {
      Text(greeting.content)
        .fontSize(14)
        .fontColor('#333333')
        .lineHeight(20)
        .maxLines(2)
        .textOverflow({ overflow: TextOverflow.Ellipsis })
        .width('100%')
      
      Row({ space: 8 }) {
        Text(this.getStyleLabel(greeting.style))
          .fontSize(10)
          .fontColor('#ffffff')
          .backgroundColor('#007AFF')
          .padding({ left: 6, right: 6, top: 2, bottom: 2 })
          .borderRadius(4)
        
        Text(this.getOccasionLabel(greeting.occasion))
          .fontSize(10)
          .fontColor('#666666')
          .backgroundColor('#f0f0f0')
          .padding({ left: 6, right: 6, top: 2, bottom: 2 })
          .borderRadius(4)
        
        Blank()
        
        Row({ space: 4 }) {
          Image($r('app.media.ic_usage'))
            .width(12)
            .height(12)
            .fillColor('#999999')
          
          Text(greeting.usageCount.toString())
            .fontSize(12)
            .fontColor('#999999')
        }
      }
      .width('100%')
    }
    .width('100%')
    .padding(16)
    .alignItems(HorizontalAlign.Start)
    .onClick(() => {
      // TODO: 跳转到祝福语详情
    })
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
   * 获取样式标签
   */
  private getStyleLabel(style: string): string {
    const labels: Record<string, string> = {
      'warm': '温馨',
      'formal': '正式',
      'humorous': '幽默',
      'poetic': '诗意',
      'simple': '简洁'
    };
    return labels[style] || '简洁';
  }

  /**
   * 获取场合标签
   */
  private getOccasionLabel(occasion: string): string {
    const labels: Record<string, string> = {
      'birthday': '生日',
      'holiday': '节日',
      'anniversary': '纪念日',
      'graduation': '毕业',
      'other': '其他'
    };
    return labels[occasion] || '其他';
  }
}