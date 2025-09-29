/**
 * 联系人管理页面
 * 显示联系人列表，支持搜索、筛选和管理功能
 */

import { AppHeader } from '../components/common/AppHeader';
import { LoadingView, PageLoadingView } from '../components/common/LoadingView';
import { ContactsEmptyView, SearchEmptyView } from '../components/common/EmptyView';
import { appRouter } from '../common/router/AppRouter';
import { ContactService } from '../services/data/ContactService';
import { DatabaseService } from '../services/database/DatabaseService';
import { ContactEntity } from '../common/database/DatabaseSchema';
import { Contact, ContactSearchParams } from '../common/types/ContactTypes';
import { RelationType, Gender } from '../common/types/CommonTypes';
import { hilog } from '@kit.PerformanceAnalysisKit';
import { LogConstants } from '../common/constants/AppConstants';

@Entry
@Component
struct ContactsPage {
  @State contacts: Contact[] = [];
  @State filteredContacts: Contact[] = [];
  @State loading: boolean = true;
  @State searching: boolean = false;
  @State searchKeyword: string = '';
  @State selectedFilter: string = 'all'; // all, family, friend, colleague, other
  @State showFilterMenu: boolean = false;
  @State selectedContacts: Set<string> = new Set();
  @State isSelectionMode: boolean = false;

  // 服务实例
  private contactService = ContactService.getInstance();
  private databaseService = DatabaseService.getInstance();

  /**
   * 页面生命周期 - 即将出现
   */
  aboutToAppear() {
    hilog.info(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, 'ContactsPage aboutToAppear');
    hilog.info(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, `DatabaseService instance initialized`);
    this.loadContacts();
  }

  /**
   * 页面生命周期 - 页面显示时
   */
  onPageShow() {
    hilog.info(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, 'ContactsPage onPageShow - refreshing contacts');
    this.loadContacts();
  }

  /**
   * 加载联系人数据
   */
  private async loadContacts(): Promise<void> {
    try {
      this.loading = true;
      hilog.info(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, 'Starting to load contacts from ContactService...');

      const contacts = await this.contactService.getAllContacts();
      hilog.info(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, `ContactService returned ${contacts.length} contacts`);

      this.contacts = contacts;

      hilog.info(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, `Final result: ${this.contacts.length} contacts loaded`);
      this.contacts.forEach((contact, index) => {
        hilog.info(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, `Contact ${index + 1}: ${contact.name} (${contact.id}) - ${contact.birthday.isLunar ? 'Lunar' : 'Solar'}`);
      });

      this.applyFilters();
    } catch (error) {
      const err = error as Error;
      hilog.error(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, `Failed to load contacts: ${err.message}`, err.stack);
      this.contacts = [];
      this.applyFilters();
    } finally {
      this.loading = false;
    }
  }

  /**
   * 将数据库联系人转换为页面联系人类型
   */
  private convertDbContactsToPageContacts(dbContacts: ContactEntity[]): Contact[] {
    return dbContacts.map((dbContact: ContactEntity): Contact => {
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
    });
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
   * 应用筛选条件
   */
  private applyFilters(): void {
    let filtered = [...this.contacts];

    // 应用搜索关键词
    if (this.searchKeyword.trim()) {
      const keyword = this.searchKeyword.trim().toLowerCase();
      filtered = filtered.filter(contact => 
        contact.name.toLowerCase().includes(keyword) ||
        contact.phone?.toLowerCase().includes(keyword) ||
        contact.email?.toLowerCase().includes(keyword) ||
        contact.notes?.toLowerCase().includes(keyword)
      );
    }

    // 应用关系筛选
    if (this.selectedFilter !== 'all') {
      // 将英文筛选值转换为RelationType枚举进行匹配
      let targetRelation: RelationType | null = null;
      if (this.selectedFilter === 'family') {
        targetRelation = RelationType.FAMILY;
      } else if (this.selectedFilter === 'friend') {
        targetRelation = RelationType.FRIEND;
      } else if (this.selectedFilter === 'colleague') {
        targetRelation = RelationType.COLLEAGUE;
      } else if (this.selectedFilter === 'other') {
        targetRelation = RelationType.OTHER;
      }
      if (targetRelation !== null) {
        filtered = filtered.filter(contact => contact.relation === targetRelation);
      }
    }

    this.filteredContacts = filtered;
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
  private onFilterChange(filter: string): void {
    this.selectedFilter = filter;
    this.showFilterMenu = false;
    this.applyFilters();
  }

  /**
   * 进入选择模式
   */
  private enterSelectionMode(): void {
    this.isSelectionMode = true;
    this.selectedContacts.clear();
  }

  /**
   * 退出选择模式
   */
  private exitSelectionMode(): void {
    this.isSelectionMode = false;
    this.selectedContacts.clear();
  }

  /**
   * 切换联系人选择状态
   */
  private toggleContactSelection(contactId: string): void {
    if (this.selectedContacts.has(contactId)) {
      this.selectedContacts.delete(contactId);
    } else {
      this.selectedContacts.add(contactId);
    }
    // 触发状态更新
    this.selectedContacts = new Set(this.selectedContacts);
  }

  /**
   * 删除选中的联系人
   */
  private async deleteSelectedContacts(): Promise<void> {
    try {
      const selectedIds = Array.from(this.selectedContacts);
      if (selectedIds.length === 0) return;

      // 批量删除联系人
      let deletedCount = 0;
      for (const id of selectedIds) {
        const success = await this.databaseService.deleteContact(Number(id));
        if (success) {
          deletedCount++;
        }
      }
      
      if (deletedCount > 0) {
        // 刷新列表
        await this.loadContacts();
        this.exitSelectionMode();
      }
    } catch (error) {
      hilog.error(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, `Failed to delete contacts: ${error}`);
    }
  }

  build() {
    Column() {
      // 页面头部
      this.buildHeader()
      
      // 搜索和筛选栏
      this.buildSearchAndFilter()
      
      // 联系人列表
      if (this.loading) {
        PageLoadingView({ message: '加载联系人中...' })
      } else {
        this.buildContactsList()
      }
      
      // 筛选菜单
      if (this.showFilterMenu) {
        this.buildFilterMenu()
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
      title: this.isSelectionMode ? `已选择 ${this.selectedContacts.size} 人` : '联系人',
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
        TextInput({ placeholder: '搜索联系人姓名、电话、邮箱' })
          .fontSize(16)
          .backgroundColor('#ffffff')
          .borderRadius(8)
          .padding({ left: 16, right: 16 })
          .layoutWeight(1)
          .onChange((value: string) => {
            this.onSearchInput(value);
          })
        
        // 添加联系人按钮
        Button() {
          Text('➕')
            .width('24vp')
            .height('24vp')
            .fontColor('#ffffff')
        }
        .type(ButtonType.Circle)
        .width('48vp')
        .height('48vp')
        .backgroundColor('#007AFF')
        .onClick(() => {
          appRouter.goContactEdit();
        })
      }
      .width('100%')
      .height('48vp')
      
      // 筛选按钮行
      Row({ space: 12 }) {
        this.buildFilterChip('全部', 'all', this.contacts.length)
        this.buildFilterChip('家人', 'family', this.contacts.filter(c => c.relation === RelationType.FAMILY).length)
        this.buildFilterChip('朋友', 'friend', this.contacts.filter(c => c.relation === RelationType.FRIEND).length)
        this.buildFilterChip('同事', 'colleague', this.contacts.filter(c => c.relation === RelationType.COLLEAGUE).length)
        this.buildFilterChip('其他', 'other', this.contacts.filter(c => c.relation === RelationType.OTHER).length)
      }
      .width('100%')
      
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
      .fontColor(this.selectedFilter === value ? '#ffffff' : '#666666')
      .backgroundColor(this.selectedFilter === value ? '#007AFF' : '#f0f0f0')
      .height('32vp')
      .onClick(() => {
        this.onFilterChange(value);
      })
  }

  /**
   * 构建选择模式操作栏
   */
  @Builder
  buildSelectionActions() {
    Row({ space: 16 }) {
      Button(`全选(${this.filteredContacts.length})`)
        .type(ButtonType.Capsule)
        .fontSize(14)
        .backgroundColor('#f0f0f0')
        .fontColor('#333333')
        .height('32vp')
        .onClick(() => {
          if (this.selectedContacts.size === this.filteredContacts.length) {
            this.selectedContacts.clear();
          } else {
            this.filteredContacts.forEach(contact => {
              this.selectedContacts.add(contact.id);
            });
          }
          this.selectedContacts = new Set(this.selectedContacts);
        })
      
      Button(`删除(${this.selectedContacts.size})`)
        .type(ButtonType.Capsule)
        .fontSize(14)
        .backgroundColor('#ff4444')
        .fontColor('#ffffff')
        .height('32vp')
        .enabled(this.selectedContacts.size > 0)
        .onClick(() => {
          this.deleteSelectedContacts();
        })
    }
    .width('100%')
    .justifyContent(FlexAlign.Start)
  }

  /**
   * 构建联系人列表
   */
  @Builder
  buildContactsList() {
    if (this.filteredContacts.length === 0) {
      if (this.searchKeyword.trim()) {
        SearchEmptyView({ searchKeyword: this.searchKeyword })
      } else {
        ContactsEmptyView({
          onAddContact: () => {
            appRouter.goContactEdit();
          }
        })
      }
    } else {
      List({ space: 1 }) {
        ForEach(this.filteredContacts, (contact: Contact) => {
          ListItem() {
            this.buildContactItem(contact)
          }
          .onClick(() => {
            if (this.isSelectionMode) {
              this.toggleContactSelection(contact.id);
            } else {
              appRouter.goContactDetail(contact.id);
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
        startMargin: 72,
        endMargin: 16
      })
    }
  }

  /**
   * 构建联系人项
   */
  @Builder
  buildContactItem(contact: Contact) {
    Row({ space: 16 }) {
      // 选择框（选择模式下）
      if (this.isSelectionMode) {
        Checkbox()
          .select(this.selectedContacts.has(contact.id))
          .onChange((value: boolean) => {
            this.toggleContactSelection(contact.id);
          })
      }
      
      // 头像
      Text(contact.avatar ? '🖼️' : '👤')
        .width('48vp')
        .height('48vp')
        .borderRadius(24)
      
      // 基本信息
      Column({ space: 4 }) {
        Row({ space: 8 }) {
          Text(contact.name)
            .fontSize(16)
            .fontWeight(FontWeight.Medium)
            .fontColor('#333333')
          
          // 关系标签
          Text(this.getRelationLabel(contact.relation))
            .fontSize(10)
            .fontColor('#ffffff')
            .backgroundColor(this.getRelationColor(contact.relation))
            .padding({ left: 6, right: 6, top: 2, bottom: 2 })
            .borderRadius(4)
        }
        
        if (contact.phone) {
          Text(contact.phone)
            .fontSize(14)
            .fontColor('#666666')
        }
        
        // 生日信息
        Row({ space: 8 }) {
          Text(`${contact.birthday.age}岁`)
            .fontSize(12)
            .fontColor('#999999')

          if (contact.birthday.isLunar) {
            Text('农历')
              .fontSize(10)
              .fontColor('#666666')
              .backgroundColor('#f0f0f0')
              .padding({ left: 4, right: 4, top: 1, bottom: 1 })
              .borderRadius(2)
          }
        }
      }
      .alignItems(HorizontalAlign.Start)
      .layoutWeight(1)
      
      // 亲密度显示
      Text(`${contact.intimacyLevel}%`)
        .fontSize(10)
        .fontColor('#999999')
        .width('30vp')
        .textAlign(TextAlign.Center)
      
      // 更多操作按钮
      if (!this.isSelectionMode) {
        Button() {
          Text('⋯')
            .width('20vp')
            .height('20vp')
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
    .alignItems(VerticalAlign.Center)
  }

  /**
   * 构建筛选菜单
   */
  @Builder
  buildFilterMenu() {
    // 简化实现，实际应该是弹出菜单
    Column() {
      Text('筛选菜单占位符')
        .fontSize(16)
        .textAlign(TextAlign.Center)
        .padding(20)
    }
    .width('100%')
    .backgroundColor('#ffffff')
    .onClick(() => {
      this.showFilterMenu = false;
    })
  }

  /**
   * 获取关系标签
   */
  private getRelationLabel(relation: RelationType): string {
    switch (relation) {
      case RelationType.FAMILY: return '家人';
      case RelationType.FRIEND: return '朋友';
      case RelationType.COLLEAGUE: return '同事';
      case RelationType.OTHER: return '其他';
      default: return '其他';
    }
  }

  /**
   * 获取关系颜色
   */
  private getRelationColor(relation: RelationType): string {
    switch (relation) {
      case RelationType.FAMILY: return '#ff6b6b';
      case RelationType.FRIEND: return '#4ecdc4';
      case RelationType.COLLEAGUE: return '#45b7d1';
      case RelationType.OTHER: return '#96ceb4';
      default: return '#96ceb4';
    }
  }
}