/**
 * 编辑联系人页面
 * 提供完整的联系人信息编辑功能，包括基本信息、生日设置、联系方式等
 */

import { ContactService } from '../services/data/ContactService';
import { Contact, BirthdayInfo, UpdateContactParams, CreateContactParams } from '../common/types/ContactTypes';
import { RelationType, Gender } from '../common/types/CommonTypes';
import { hilog } from '@kit.PerformanceAnalysisKit';
import { LogConstants } from '../common/constants/AppConstants';
import { promptAction } from '@kit.ArkUI';
import router from '@ohos.router';
import { BusinessError } from '@ohos.base';

@Entry
@Component
struct EditContactPage {
  @State contact: Contact | null = null;
  @State loading: boolean = true;
  @State saving: boolean = false;

  // 表单数据
  @State name: string = '';
  @State phone: string = '';
  @State email: string = '';
  @State relation: RelationType = RelationType.FRIEND;
  @State gender: Gender = Gender.MALE;
  @State birthday: string = '01-01';
  @State isLunar: boolean = false;
  @State notes: string = '';
  @State intimacyLevel: number = 3;

  // 关系选项
  private relationOptions: RelationType[] = [RelationType.FAMILY, RelationType.FRIEND, RelationType.COLLEAGUE, RelationType.OTHER];
  private genderOptions: Gender[] = [Gender.MALE, Gender.FEMALE];

  private contactService = ContactService.getInstance();

  async aboutToAppear() {
    hilog.info(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, '[EditContact] Page aboutToAppear');
    await this.loadContactInfo();
  }

  aboutToDisappear() {
    hilog.info(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, '[EditContact] Page aboutToDisappear');
  }

  private async loadContactInfo(): Promise<void> {
    try {
      this.loading = true;
      const params = router.getParams() as Record<string, Object>;
      const contactId = params?.contactId as string;

      if (contactId) {
        this.contact = await this.contactService.getContactById(contactId);
        // 填充表单数据
        this.name = this.contact?.name || '';
        this.phone = this.contact?.phone || '';
        this.email = this.contact?.email || '';
        this.relation = this.contact?.relation || RelationType.FRIEND;
        this.gender = this.contact?.gender || Gender.MALE;
        this.birthday = this.contact?.birthday?.date || '01-01';
        this.isLunar = this.contact?.birthday?.isLunar || false;
        this.notes = this.contact?.notes || '';
        this.intimacyLevel = this.contact?.intimacyLevel || 3;
      }
    } catch (error) {
      hilog.error(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, `[EditContact] Failed to load contact: ${error}`);
      promptAction.showToast({
        message: '加载联系人信息失败',
        duration: 2000
      });
      setTimeout(() => router.back(), 1500);
    } finally {
      this.loading = false;
    }
  }

  private async saveContact(): Promise<void> {
    if (!this.name.trim()) {
      promptAction.showToast({
        message: '请输入姓名',
        duration: 2000
      });
      return;
    }

    this.saving = true;
    try {
      // 构建生日信息对象
      const birthdayInfo: BirthdayInfo = {
        date: this.birthday,
        isLunar: this.isLunar,
        month: parseInt(this.birthday.split('-')[0]),
        day: parseInt(this.birthday.split('-')[1]),
        age: 0
      };

      const updateData: UpdateContactParams = {
        name: this.name.trim(),
        phone: this.phone.trim() || undefined,
        email: this.email.trim() || undefined,
        relation: this.relation,
        gender: this.gender,
        birthday: birthdayInfo,
        notes: this.notes.trim() || undefined,
        intimacyLevel: this.intimacyLevel
      };

      if (this.contact) {
        // 更新现有联系人
        await this.contactService.updateContact(this.contact.id, updateData);
        hilog.info(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, `[EditContact] Contact updated: ${this.contact.id}`);
      } else {
        // 创建新联系人
        const createData: CreateContactParams = {
          name: this.name.trim(),
          relation: this.relation,
          birthday: birthdayInfo,
          gender: this.gender,
          phone: this.phone.trim() || undefined,
          email: this.email.trim() || undefined,
          notes: this.notes.trim() || undefined,
          intimacyLevel: this.intimacyLevel
        };
        const createdContact = await this.contactService.createContact(createData);
        hilog.info(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, `[EditContact] Contact created: ${createdContact.id}`);
      }

      promptAction.showToast({
        message: this.contact ? '联系人信息已更新' : '联系人已创建',
        duration: 2000
      });

      // 保存成功后返回上一页
      setTimeout(() => router.back(), 1500);

    } catch (error) {
      hilog.error(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, `[EditContact] Failed to save contact: ${error}`);
      promptAction.showToast({
        message: '保存失败，请重试',
        duration: 2000
      });
    } finally {
      this.saving = false;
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

        Text(this.contact ? '编辑联系人' : '添加联系人')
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
      } else {
        Scroll() {
          Column({ space: 16 }) {
            // 基本信息
            Column({ space: 12 }) {
              Text('基本信息')
                .fontSize(16)
                .fontWeight(FontWeight.Medium)
                .fontColor('#333333')
                .alignSelf(ItemAlign.Start)

              // 姓名
              Column({ space: 4 }) {
                Text('姓名')
                  .fontSize(14)
                  .fontColor('#666666')
                  .alignSelf(ItemAlign.Start)

                TextInput({ placeholder: '请输入姓名' })
                  .width('100%')
                  .height(40)
                  .backgroundColor('#f8f9fa')
                  .borderRadius(8)
                  .fontSize(14)
                  .onChange((value: string) => {
                    this.name = value;
                  })
              }

              // 关系
              Column({ space: 8 }) {
                Text('关系')
                  .fontSize(14)
                  .fontColor('#666666')
                  .alignSelf(ItemAlign.Start)

                Row({ space: 8 }) {
                  ForEach(this.relationOptions, (option: RelationType) => {
                    Button(option)
                      .type(ButtonType.Capsule)
                      .fontSize(12)
                      .height(28)
                      .backgroundColor(this.relation === option ? '#4ECDC4' : '#f0f0f0')
                      .fontColor(this.relation === option ? '#FFFFFF' : '#666666')
                      .padding({ left: 12, right: 12 })
                      .onClick(() => {
                        this.relation = option;
                      })
                  })
                }
                .width('100%')
                .justifyContent(FlexAlign.Start)
              }

              // 性别
              Row({ space: 24 }) {
                Text('性别')
                  .fontSize(14)
                  .fontColor('#666666')

                Row({ space: 16 }) {
                  ForEach(this.genderOptions, (option: Gender) => {
                    Row({ space: 4 }) {
                      Radio({ value: option, group: 'genderGroup' })
                        .checked(this.gender === option)
                        .onChange((isChecked: boolean) => {
                          if (isChecked) {
                            this.gender = option;
                          }
                        })

                      Text(option === Gender.MALE ? '男' : '女')
                        .fontSize(14)
                        .fontColor('#333333')
                    }
                    .onClick(() => {
                      this.gender = option;
                    })
                  })
                }
              }
              .width('100%')
              .alignItems(VerticalAlign.Center)
            }
            .width('100%')
            .padding(16)
            .backgroundColor('#ffffff')
            .borderRadius(12)

            // 生日设置
            Column({ space: 12 }) {
              Text('生日设置')
                .fontSize(16)
                .fontWeight(FontWeight.Medium)
                .fontColor('#333333')
                .alignSelf(ItemAlign.Start)

              // 日期选择
              Row({ space: 12 }) {
                Text('日期')
                  .fontSize(14)
                  .fontColor('#666666')

                Row({ space: 8 }) {
                  // 月份选择
                  Select([
                    { value: '1月' }, { value: '2月' }, { value: '3月' }, { value: '4月' },
                    { value: '5月' }, { value: '6月' }, { value: '7月' }, { value: '8月' },
                    { value: '9月' }, { value: '10月' }, { value: '11月' }, { value: '12月' }
                  ])
                    .selected(parseInt(this.birthday.split('-')[0]) - 1)
                    .value(`${parseInt(this.birthday.split('-')[0])}月`)
                    .font({ size: 14 })
                    .fontColor('#333333')
                    .onSelect((index: number) => {
                      const month = (index + 1).toString().padStart(2, '0');
                      const day = this.birthday.split('-')[1];
                      this.birthday = `${month}-${day}`;
                    })
                    .width(80)
                    .height(36)

                  Text('月')
                    .fontSize(14)
                    .fontColor('#666666')

                  // 日期选择
                  Select([
                    { value: '1日' }, { value: '2日' }, { value: '3日' }, { value: '4日' }, { value: '5日' },
                    { value: '6日' }, { value: '7日' }, { value: '8日' }, { value: '9日' }, { value: '10日' },
                    { value: '11日' }, { value: '12日' }, { value: '13日' }, { value: '14日' }, { value: '15日' },
                    { value: '16日' }, { value: '17日' }, { value: '18日' }, { value: '19日' }, { value: '20日' },
                    { value: '21日' }, { value: '22日' }, { value: '23日' }, { value: '24日' }, { value: '25日' },
                    { value: '26日' }, { value: '27日' }, { value: '28日' }, { value: '29日' }, { value: '30日' }, { value: '31日' }
                  ])
                    .selected(parseInt(this.birthday.split('-')[1]) - 1)
                    .value(`${parseInt(this.birthday.split('-')[1])}日`)
                    .font({ size: 14 })
                    .fontColor('#333333')
                    .onSelect((index: number) => {
                      const month = this.birthday.split('-')[0];
                      const day = (index + 1).toString().padStart(2, '0');
                      this.birthday = `${month}-${day}`;
                    })
                    .width(80)
                    .height(36)

                  Text('日')
                    .fontSize(14)
                    .fontColor('#666666')
                }
              }
              .width('100%')
              .alignItems(VerticalAlign.Center)

              // 农历/公历选择
              Row({ space: 12 }) {
                Text('类型')
                  .fontSize(14)
                  .fontColor('#666666')

                Row({ space: 16 }) {
                  Row({ space: 4 }) {
                    Radio({ value: 'solar', group: 'calendarType' })
                      .checked(!this.isLunar)
                      .onChange((isChecked: boolean) => {
                        if (isChecked) {
                          this.isLunar = false;
                        }
                      })

                    Text('公历')
                      .fontSize(14)
                      .fontColor('#333333')
                  }
                  .onClick(() => {
                    this.isLunar = false;
                  })

                  Row({ space: 4 }) {
                    Radio({ value: 'lunar', group: 'calendarType' })
                      .checked(this.isLunar)
                      .onChange((isChecked: boolean) => {
                        if (isChecked) {
                          this.isLunar = true;
                        }
                      })

                    Text('农历')
                      .fontSize(14)
                      .fontColor('#333333')
                  }
                  .onClick(() => {
                    this.isLunar = true;
                  })
                }
              }
              .width('100%')
              .alignItems(VerticalAlign.Center)
            }
            .width('100%')
            .padding(16)
            .backgroundColor('#ffffff')
            .borderRadius(12)

            // 联系方式
            Column({ space: 12 }) {
              Text('联系方式')
                .fontSize(16)
                .fontWeight(FontWeight.Medium)
                .fontColor('#333333')
                .alignSelf(ItemAlign.Start)

              // 电话
              Column({ space: 4 }) {
                Text('电话')
                  .fontSize(14)
                  .fontColor('#666666')
                  .alignSelf(ItemAlign.Start)

                TextInput({ placeholder: '请输入电话号码（可选）' })
                  .width('100%')
                  .height(40)
                  .backgroundColor('#f8f9fa')
                  .borderRadius(8)
                  .fontSize(14)
                  .onChange((value: string) => {
                    this.phone = value;
                  })
              }

              // 邮箱
              Column({ space: 4 }) {
                Text('邮箱')
                  .fontSize(14)
                  .fontColor('#666666')
                  .alignSelf(ItemAlign.Start)

                TextInput({ placeholder: '请输入邮箱地址（可选）' })
                  .width('100%')
                  .height(40)
                  .backgroundColor('#f8f9fa')
                  .borderRadius(8)
                  .fontSize(14)
                  .onChange((value: string) => {
                    this.email = value;
                  })
              }
            }
            .width('100%')
            .padding(16)
            .backgroundColor('#ffffff')
            .borderRadius(12)

            // 亲密度
            Column({ space: 12 }) {
              Text('亲密度')
                .fontSize(16)
                .fontWeight(FontWeight.Medium)
                .fontColor('#333333')
                .alignSelf(ItemAlign.Start)

              Row({ space: 4 }) {
                ForEach([1, 2, 3, 4, 5], (level: number) => {
                  Text('⭐')
                    .fontSize(24)
                    .opacity(level <= this.intimacyLevel ? 1 : 0.3)
                    .onClick(() => {
                      this.intimacyLevel = level;
                    })
                })
              }
              .width('100%')
              .justifyContent(FlexAlign.Center)
            }
            .width('100%')
            .padding(16)
            .backgroundColor('#ffffff')
            .borderRadius(12)

            // 备注
            Column({ space: 8 }) {
              Text('备注')
                .fontSize(14)
                .fontColor('#666666')
                .alignSelf(ItemAlign.Start)

              TextArea({ placeholder: '添加备注信息（可选）' })
                .width('100%')
                .height(80)
                .backgroundColor('#f8f9fa')
                .borderRadius(8)
                .fontSize(14)
                .onChange((value: string) => {
                  this.notes = value;
                })
            }
            .width('100%')
            .padding(16)
            .backgroundColor('#ffffff')
            .borderRadius(12)

            // 保存按钮
            Button(this.saving ? '保存中...' : '保存')
              .type(ButtonType.Capsule)
              .fontSize(16)
              .fontWeight(FontWeight.Bold)
              .backgroundColor(this.saving ? '#cccccc' : '#4ECDC4')
              .fontColor('#FFFFFF')
              .width('100%')
              .height(48)
              .enabled(!this.saving && this.name.trim().length > 0)
              .onClick(() => {
                this.saveContact();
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
}