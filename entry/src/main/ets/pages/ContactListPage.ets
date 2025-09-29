/**
 * 联系人列表页面
 * 提供完整的联系人列表功能，包括搜索、筛选、排序等
 */

import { ContactService } from '../services/data/ContactService';
import { Contact } from '../common/types/ContactTypes';
import { RelationType, Gender } from '../common/types/CommonTypes';
import { hilog } from '@kit.PerformanceAnalysisKit';
import { LogConstants } from '../common/constants/AppConstants';
import { promptAction } from '@kit.ArkUI';
import router from '@ohos.router';
import { BusinessError } from '@ohos.base';

@Entry
@Component
struct ContactListPage {
  @State contacts: Contact[] = [];
  @State filteredContacts: Contact[] = [];
  @State loading: boolean = true;
  @State searchKeyword: string = '';
  @State selectedRelation: string = '全部';
  @State selectedGender: string = '全部';
  @State showLunarOnly: boolean = false;
  @State sortBy: string = '姓名';
  @State sortOrder: string = 'asc';

  // 筛选选项
  private relationOptions: string[] = ['全部', '家人', '朋友', '同事', '同学', '其他'];
  private genderOptions: string[] = ['全部', '男', '女'];
  private sortOptions: string[] = ['姓名', '生日', '亲密度', '创建时间'];

  private contactService = ContactService.getInstance();

  async aboutToAppear() {
    hilog.info(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, '[ContactListPage] Page aboutToAppear');
    await this.loadContacts();
  }

  private async loadContacts(): Promise<void> {
    try {
      this.loading = true;
      this.contacts = await this.contactService.getAllContacts();
      this.applyFiltersAndSort();
      hilog.info(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, `[ContactListPage] Loaded ${this.contacts.length} contacts`);
    } catch (error) {
      hilog.error(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, `[ContactListPage] Failed to load contacts: ${error}`);
      promptAction.showToast({
        message: '加载联系人失败',
        duration: 2000
      });
    } finally {
      this.loading = false;
    }
  }

  private applyFiltersAndSort(): void {
    let filtered = [...this.contacts];

    // 搜索筛选
    if (this.searchKeyword.trim()) {
      const keyword = this.searchKeyword.trim().toLowerCase();
      filtered = filtered.filter(contact =>
        contact.name.toLowerCase().includes(keyword) ||
        contact.relation.toLowerCase().includes(keyword) ||
        (contact.phone && contact.phone.includes(keyword)) ||
        (contact.email && contact.email.toLowerCase().includes(keyword)) ||
        contact.tags.some(tag => tag.toLowerCase().includes(keyword))
      );
    }

    // 关系筛选
    if (this.selectedRelation !== '全部') {
      filtered = filtered.filter(contact => {
        switch (this.selectedRelation) {
          case '家人':
            return contact.relation === RelationType.FAMILY;
          case '朋友':
            return contact.relation === RelationType.FRIEND;
          case '同事':
            return contact.relation === RelationType.COLLEAGUE;
          case '同学':
            return contact.relation === RelationType.OTHER;
          default:
            return contact.relation === RelationType.OTHER;
        }
      });
    }

    // 性别筛选
    if (this.selectedGender !== '全部') {
      filtered = filtered.filter(contact => {
        switch (this.selectedGender) {
          case '男':
            return contact.gender === Gender.MALE;
          case '女':
            return contact.gender === Gender.FEMALE;
          default:
            return true;
        }
      });
    }

    // 农历筛选
    if (this.showLunarOnly) {
      filtered = filtered.filter(contact => contact.birthday.isLunar);
    }

    // 排序
    filtered.sort((a, b) => {
      let compareResult = 0;

      switch (this.sortBy) {
        case '姓名':
          compareResult = a.name.localeCompare(b.name);
          break;
        case '生日':
          compareResult = (a.birthday.daysUntilBirthday || 365) - (b.birthday.daysUntilBirthday || 365);
          break;
        case '亲密度':
          compareResult = (a.intimacyLevel || 3) - (b.intimacyLevel || 3);
          break;
        case '创建时间':
          compareResult = new Date(a.createdAt).getTime() - new Date(b.createdAt).getTime();
          break;
      }

      return this.sortOrder === 'desc' ? -compareResult : compareResult;
    });

    this.filteredContacts = filtered;
  }

  private onSearchChange(value: string): void {
    this.searchKeyword = value;
    this.applyFiltersAndSort();
  }

  private onFilterChange(): void {
    this.applyFiltersAndSort();
  }

  private navigateToContactDetail(contact: Contact): void {
    router.pushUrl({
      url: 'pages/ContactDetailPage',
      params: {
        contactId: contact.id
      }
    }).catch((error: BusinessError) => {
      console.error(`[ContactListPage] Failed to navigate to contact detail: ${error.message}`);
      promptAction.showToast({
        message: '无法打开联系人详情',
        duration: 2000
      });
    });
  }

  private navigateToEditContact(contact: Contact): void {
    router.pushUrl({
      url: 'pages/EditContactPage',
      params: {
        contactId: contact.id
      }
    }).catch((error: BusinessError) => {
      console.error(`[ContactListPage] Failed to navigate to edit contact: ${error.message}`);
      promptAction.showToast({
        message: '无法编辑联系人',
        duration: 2000
      });
    });
  }

  private navigateToAddContact(): void {
    router.pushUrl({
      url: 'pages/EditContactPage'
    }).catch((error: BusinessError) => {
      console.error(`[ContactListPage] Failed to navigate to add contact: ${error.message}`);
      promptAction.showToast({
        message: '无法添加联系人',
        duration: 2000
      });
    });
  }

  private async deleteContact(contact: Contact): Promise<void> {
    try {
      await this.contactService.deleteContact(contact.id);
      promptAction.showToast({
        message: `已删除联系人 ${contact.name}`,
        duration: 2000
      });
      await this.loadContacts();
    } catch (error) {
      console.error(`[ContactListPage] Failed to delete contact: ${error}`);
      promptAction.showToast({
        message: '删除联系人失败',
        duration: 2000
      });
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

        Text('联系人列表')
          .fontSize(20)
          .fontWeight(FontWeight.Bold)
          .fontColor('#333333')
          .layoutWeight(1)
          .textAlign(TextAlign.Center)

        Button('添加')
          .type(ButtonType.Capsule)
          .fontSize(14)
          .backgroundColor('#4ECDC4')
          .fontColor('#FFFFFF')
          .width(60)
          .height(32)
          .onClick(() => {
            this.navigateToAddContact();
          })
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
      } else {
        Scroll() {
          Column({ space: 16 }) {
            // 搜索栏
            Column({ space: 12 }) {
              Search({ placeholder: '搜索联系人姓名、关系或标签' })
                .searchButton('搜索')
                .width('100%')
                .height(40)
                .backgroundColor('#f8f9fa')
                .borderRadius(20)
                .placeholderColor('#999999')
                .placeholderFont({ size: 14 })
                .textFont({ size: 14 })
                .onSubmit((value: string) => {
                  this.onSearchChange(value);
                })
                .onChange((value: string) => {
                  this.onSearchChange(value);
                })

              // 筛选标签
              Row({ space: 8 }) {
                ForEach(this.relationOptions, (relation: string) => {
                  Button(relation)
                    .type(ButtonType.Capsule)
                    .fontSize(12)
                    .height(28)
                    .backgroundColor(this.selectedRelation === relation ? '#4ECDC4' : '#f0f0f0')
                    .fontColor(this.selectedRelation === relation ? '#FFFFFF' : '#666666')
                    .padding({ left: 12, right: 12 })
                    .onClick(() => {
                      this.selectedRelation = relation;
                      this.onFilterChange();
                    })
                })
              }
              .width('100%')
              .justifyContent(FlexAlign.Start)

              // 高级筛选
              Row({ space: 16 }) {
                // 性别筛选
                Row({ space: 8 }) {
                  Text('性别:')
                    .fontSize(12)
                    .fontColor('#666666')

                  ForEach(this.genderOptions, (gender: string) => {
                    Button(gender)
                      .type(ButtonType.Capsule)
                      .fontSize(10)
                      .height(24)
                      .backgroundColor(this.selectedGender === gender ? '#95E1A3' : '#f0f0f0')
                      .fontColor(this.selectedGender === gender ? '#FFFFFF' : '#666666')
                      .padding({ left: 8, right: 8 })
                      .onClick(() => {
                        this.selectedGender = gender;
                        this.onFilterChange();
                      })
                  })
                }

                // 农历筛选
                Row({ space: 8 }) {
                  Text('农历:')
                    .fontSize(12)
                    .fontColor('#666666')

                  Toggle({ type: ToggleType.Switch, isOn: this.showLunarOnly })
                    .selectedColor('#FFD93D')
                    .onChange((isOn: boolean) => {
                      this.showLunarOnly = isOn;
                      this.onFilterChange();
                    })
                }
              }
              .width('100%')
              .justifyContent(FlexAlign.Start)

              // 排序选项
              Row({ space: 16 }) {
                Text('排序:')
                  .fontSize(12)
                  .fontColor('#666666')

                ForEach(this.sortOptions, (option: string) => {
                  Button(option)
                    .type(ButtonType.Capsule)
                    .fontSize(10)
                    .height(24)
                    .backgroundColor(this.sortBy === option ? '#ff6b6b' : '#f0f0f0')
                    .fontColor(this.sortBy === option ? '#FFFFFF' : '#666666')
                    .padding({ left: 8, right: 8 })
                    .onClick(() => {
                      if (this.sortBy === option) {
                        this.sortOrder = this.sortOrder === 'asc' ? 'desc' : 'asc';
                      } else {
                        this.sortBy = option;
                        this.sortOrder = 'asc';
                      }
                      this.onFilterChange();
                    })
                })

                Text(`${this.sortOrder === 'asc' ? '↑' : '↓'}`)
                  .fontSize(14)
                  .fontColor('#666666')
              }
              .width('100%')
              .justifyContent(FlexAlign.Start)
            }
            .width('100%')
            .padding(16)
            .backgroundColor('#ffffff')
            .borderRadius(12)

            // 联系人统计
            Row() {
              Text(`共 ${this.filteredContacts.length} 位联系人`)
                .fontSize(14)
                .fontColor('#666666')
                .layoutWeight(1)

              if (this.searchKeyword || this.selectedRelation !== '全部' || this.selectedGender !== '全部' || this.showLunarOnly) {
                Button('清除筛选')
                  .type(ButtonType.Capsule)
                  .fontSize(12)
                  .height(32)
                  .backgroundColor('#95E1A3')
                  .fontColor('#FFFFFF')
                  .onClick(() => {
                    this.searchKeyword = '';
                    this.selectedRelation = '全部';
                    this.selectedGender = '全部';
                    this.showLunarOnly = false;
                    this.onFilterChange();
                  })
              }
            }
            .width('100%')
            .padding({ left: 16, right: 16 })

            // 联系人列表
            if (this.filteredContacts.length > 0) {
              ForEach(this.filteredContacts, (contact: Contact) => {
                this.buildContactItem(contact);
              })
            } else {
              // 空状态
              Column({ space: 16 }) {
                Text('📝')
                  .fontSize(64)
                  .opacity(0.3)

                Text('暂无联系人')
                  .fontSize(16)
                  .fontColor('#999999')

                Text('点击上方"添加"按钮创建第一个联系人')
                  .fontSize(14)
                  .fontColor('#cccccc')

                Button('立即添加')
                  .type(ButtonType.Capsule)
                  .fontSize(14)
                  .backgroundColor('#4ECDC4')
                  .fontColor('#FFFFFF')
                  .onClick(() => {
                    this.navigateToAddContact();
                  })
              }
              .width('100%')
              .padding(40)
              .justifyContent(FlexAlign.Center)
            }
          }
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
  buildContactItem(contact: Contact) {
    Row({ space: 12 }) {
      // 头像
      Column() {
        Text(contact.name.charAt(0))
          .fontSize(18)
          .fontWeight(FontWeight.Bold)
          .fontColor('#FFFFFF')
      }
      .width(48)
      .height(48)
      .borderRadius(24)
      .backgroundColor('#4ECDC4')
      .justifyContent(FlexAlign.Center)

      // 联系人信息
      Column({ space: 4 }) {
        Row({ space: 8 }) {
          Text(contact.name)
            .fontSize(16)
            .fontWeight(FontWeight.Medium)
            .fontColor('#333333')

          if (contact.birthday.isLunar) {
            Text('农历')
              .fontSize(10)
              .fontColor('#ff6b6b')
              .backgroundColor('#fff0f0')
              .padding({ left: 6, right: 6, top: 2, bottom: 2 })
              .borderRadius(8)
          }

          if (contact.isFavorite) {
            Text('⭐')
              .fontSize(12)
          }
        }
        .alignItems(VerticalAlign.Center)

        Row({ space: 12 }) {
          Text(contact.relation)
            .fontSize(12)
            .fontColor('#666666')

          Text(contact.birthday.date)
            .fontSize(12)
            .fontColor('#666666')

          if (contact.birthday.daysUntilBirthday !== undefined && contact.birthday.daysUntilBirthday <= 7) {
            Text(`${contact.birthday.daysUntilBirthday}天后生日`)
              .fontSize(10)
              .fontColor('#ff6b6b')
              .backgroundColor('#fff0f0')
              .padding({ left: 4, right: 4, top: 2, bottom: 2 })
              .borderRadius(6)
          }
        }

        // 亲密度星级
        Row({ space: 2 }) {
          ForEach(Array(5).fill(0), (_: number, index: number) => {
            Text('⭐')
              .fontSize(10)
              .opacity(index < (contact.intimacyLevel || 3) ? 1 : 0.3)
          })
        }

        // 标签
        if (contact.tags && contact.tags.length > 0) {
          Row({ space: 4 }) {
            ForEach(contact.tags.slice(0, 3), (tag: string) => {
              Text(tag)
                .fontSize(10)
                .fontColor('#4ECDC4')
                .backgroundColor('#f0f9ff')
                .padding({ left: 6, right: 6, top: 2, bottom: 2 })
                .borderRadius(8)
            })

            if (contact.tags.length > 3) {
              Text(`+${contact.tags.length - 3}`)
                .fontSize(10)
                .fontColor('#999999')
            }
          }
        }
      }
      .alignItems(HorizontalAlign.Start)
      .layoutWeight(1)

      // 操作按钮
      Column({ space: 8 }) {
        Button('详情')
          .type(ButtonType.Capsule)
          .fontSize(10)
          .backgroundColor('#007AFF')
          .fontColor('#FFFFFF')
          .width(50)
          .height(26)
          .onClick(() => {
            this.navigateToContactDetail(contact);
          })

        Button('编辑')
          .type(ButtonType.Capsule)
          .fontSize(10)
          .backgroundColor('#95E1A3')
          .fontColor('#FFFFFF')
          .width(50)
          .height(26)
          .onClick(() => {
            this.navigateToEditContact(contact);
          })
      }
    }
    .width('100%')
    .padding(16)
    .backgroundColor('#ffffff')
    .borderRadius(12)
    .margin({ left: 16, right: 16, bottom: 8 })
    .shadow({
      radius: 4,
      color: 'rgba(0,0,0,0.05)',
      offsetX: 0,
      offsetY: 2
    })
    .onClick(() => {
      this.navigateToContactDetail(contact);
    })
  }
}