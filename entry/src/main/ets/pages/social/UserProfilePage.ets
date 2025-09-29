/**
 * 用户资料管理页面
 * 展示和编辑用户个人信息、统计数据、社区互动记录
 */

import { router } from '@kit.ArkUI';
import { hilog } from '@kit.PerformanceAnalysisKit';
import { 
  CommunityService,
  UserProfile,
  CommunityPost
} from '../../services/social/CommunityService';
import { LogConstants } from '../../common/constants/AppConstants';

@Entry
@Component
struct UserProfilePage {
  @State private userProfile: UserProfile | null = null;
  @State private userPosts: CommunityPost[] = [];
  @State private selectedTab: number = 0;
  @State private isLoading: boolean = true;
  @State private isEditing: boolean = false;
  @State private showAvatarDialog: boolean = false;
  
  // 编辑状态
  @State private editDisplayName: string = '';
  @State private editBio: string = '';
  @State private editLocation: string = '';

  private communityService = CommunityService.getInstance();
  private userId: string = '';
  private isOwnProfile: boolean = true;

  // 标签页选项
  private tabs = [
    { id: 'posts', name: '帖子', icon: 'post' },
    { id: 'activity', name: '动态', icon: 'activity' },
    { id: 'achievements', name: '成就', icon: 'achievement' },
    { id: 'settings', name: '设置', icon: 'settings' }
  ];

  aboutToAppear() {
    this.loadPageParams();
    this.loadUserProfile();
  }

  build() {
    Column() {
      // 标题栏
      this.buildHeader()
      
      if (this.isLoading) {
        this.buildLoadingView()
      } else if (!this.userProfile) {
        this.buildErrorView()
      } else {
        Column() {
          // 用户信息区域
          this.buildUserInfo()
          
          // 统计数据
          this.buildStatistics()
          
          // 标签栏
          this.buildTabBar()
          
          // 内容区域
          this.buildTabContent()
        }
        .width('100%')
        .height('100%')
      }
    }
    .width('100%')
    .height('100%')
    .backgroundColor($r('app.color.background_light'))
    .overlay(this.showAvatarDialog ? this.buildAvatarDialog() : null, { align: Alignment.Center })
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

      Text(this.isOwnProfile ? '我的资料' : '用户资料')
        .fontSize(18)
        .fontColor($r('app.color.text_primary'))
        .fontWeight(FontWeight.Medium)
        .layoutWeight(1)
        .textAlign(TextAlign.Center)
        .margin({ left: -44 })

      if (this.isOwnProfile) {
        Button(this.isEditing ? '保存' : '编辑')
          .type(ButtonType.Normal)
          .backgroundColor(Color.Transparent)
          .fontColor($r('app.color.primary'))
          .fontSize(14)
          .onClick(() => {
            if (this.isEditing) {
              this.saveProfile();
            } else {
              this.startEditing();
            }
          })
      } else {
        Button() {
          Image($r('app.media.ic_more'))
            .width('24vp')
            .height('24vp')
            .fillColor($r('app.color.text_primary'))
        }
        .type(ButtonType.Normal)
        .backgroundColor(Color.Transparent)
        .onClick(() => {
          this.showUserMenu();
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
   * 构建用户信息
   */
  @Builder
  buildUserInfo() {
    if (!this.userProfile) return;

    Column({ space: 16 }) {
      // 头像和基本信息
      Row({ space: 16 }) {
        Stack() {
          if (this.userProfile.avatar) {
            Image(this.userProfile.avatar)
              .width('80vp')
              .height('80vp')
              .borderRadius(40)
          } else {
            Circle({ width: 80, height: 80 })
              .fill($r('app.color.primary'))
              .overlay(
                Text(this.userProfile.displayName.charAt(0))
                  .fontSize(32)
                  .fontColor(Color.White)
                  .fontWeight(FontWeight.Bold)
              )
          }

          if (this.isEditing) {
            Button() {
              Image($r('app.media.ic_camera'))
                .width('16vp')
                .height('16vp')
                .fillColor(Color.White)
            }
            .type(ButtonType.Circle)
            .backgroundColor('#00000080')
            .width('28vp')
            .height('28vp')
            .position({ x: 52, y: 52 })
            .onClick(() => {
              this.showAvatarDialog = true;
            })
          }

          if (this.userProfile.isOnline) {
            Circle({ width: 16, height: 16 })
              .fill('#4CAF50')
              .stroke({ width: 2, color: Color.White })
              .position({ x: 60, y: 8 })
          }
        }

        Column({ space: 8 }) {
          // 用户名和认证
          Row({ space: 8 }) {
            if (this.isEditing) {
              TextInput({ text: this.editDisplayName, placeholder: '输入昵称' })
                .fontSize(18)
                .fontWeight(FontWeight.Bold)
                .backgroundColor($r('app.color.surface'))
                .borderRadius(4)
                .layoutWeight(1)
                .onChange((value: string) => {
                  this.editDisplayName = value;
                })
            } else {
              Text(this.userProfile.displayName)
                .fontSize(18)
                .fontColor($r('app.color.text_primary'))
                .fontWeight(FontWeight.Bold)
                .layoutWeight(1)
            }

            if (this.userProfile.isVerified) {
              Image($r('app.media.ic_verified'))
                .width('20vp')
                .height('20vp')
                .fillColor($r('app.color.primary'))
            }
          }
          .width('100%')

          // 用户名
          Text(`@${this.userProfile.username}`)
            .fontSize(12)
            .fontColor($r('app.color.text_secondary'))
            .width('100%')

          // 等级和积分
          Row({ space: 8 }) {
            Text(`Lv.${this.userProfile.level}`)
              .fontSize(10)
              .fontColor(Color.White)
              .padding({ left: 8, right: 8, top: 2, bottom: 2 })
              .backgroundColor($r('app.color.primary'))
              .borderRadius(8)

            Text(`${this.userProfile.points} 积分`)
              .fontSize(10)
              .fontColor($r('app.color.text_secondary'))

            Blank()

            Text(this.userProfile.isOnline ? '在线' : '离线')
              .fontSize(10)
              .fontColor(this.userProfile.isOnline ? '#4CAF50' : $r('app.color.text_secondary'))
          }
          .width('100%')
        }
        .alignItems(HorizontalAlign.Start)
        .layoutWeight(1)
      }
      .width('100%')

      // 个人简介
      if (this.isEditing) {
        TextArea({ text: this.editBio, placeholder: '写点什么介绍一下自己吧...' })
          .width('100%')
          .height('60vp')
          .backgroundColor($r('app.color.surface'))
          .borderRadius(8)
          .onChange((value: string) => {
            this.editBio = value;
          })
      } else if (this.userProfile.bio) {
        Text(this.userProfile.bio)
          .fontSize(14)
          .fontColor($r('app.color.text_primary'))
          .width('100%')
          .lineHeight(20)
      }

      // 位置信息
      if (this.isEditing) {
        TextInput({ text: this.editLocation, placeholder: '所在地' })
          .width('100%')
          .backgroundColor($r('app.color.surface'))
          .borderRadius(4)
          .onChange((value: string) => {
            this.editLocation = value;
          })
      } else if (this.userProfile.location) {
        Row({ space: 4 }) {
          Image($r('app.media.ic_location'))
            .width('14vp')
            .height('14vp')
            .fillColor($r('app.color.text_secondary'))

          Text(this.userProfile.location)
            .fontSize(12)
            .fontColor($r('app.color.text_secondary'))
        }
      }

      // 加入时间
      Row({ space: 4 }) {
        Image($r('app.media.ic_calendar'))
          .width('14vp')
          .height('14vp')
          .fillColor($r('app.color.text_secondary'))

        Text(`${this.formatJoinDate(this.userProfile.joinDate)} 加入`)
          .fontSize(12)
          .fontColor($r('app.color.text_secondary'))
      }

      // 徽章
      if (this.userProfile.badges.length > 0) {
        Scroll() {
          Row({ space: 8 }) {
            ForEach(this.userProfile.badges, (badge: string) => {
              Text(badge)
                .fontSize(10)
                .fontColor($r('app.color.primary'))
                .padding({ left: 8, right: 8, top: 4, bottom: 4 })
                .backgroundColor($r('app.color.primary_background'))
                .borderRadius(12)
            })
          }
          .padding({ right: 16 })
        }
        .scrollable(ScrollDirection.Horizontal)
        .scrollBar(BarState.Off)
        .width('100%')
      }

      // 操作按钮（非自己的资料）
      if (!this.isOwnProfile) {
        Row({ space: 12 }) {
          Button('关注')
            .type(ButtonType.Normal)
            .backgroundColor($r('app.color.primary'))
            .fontColor(Color.White)
            .layoutWeight(1)
            .onClick(() => {
              this.followUser();
            })

          Button('私信')
            .type(ButtonType.Normal)
            .backgroundColor($r('app.color.surface'))
            .fontColor($r('app.color.text_primary'))
            .layoutWeight(1)
            .onClick(() => {
              this.sendMessage();
            })

          Button() {
            Image($r('app.media.ic_share'))
              .width('20vp')
              .height('20vp')
              .fillColor($r('app.color.text_secondary'))
          }
          .type(ButtonType.Normal)
          .backgroundColor($r('app.color.surface'))
          .width('44vp')
          .height('44vp')
          .onClick(() => {
            this.shareProfile();
          })
        }
        .width('100%')
      }
    }
    .width('100%')
    .padding(16)
    .backgroundColor(Color.White)
  }

  /**
   * 构建统计数据
   */
  @Builder
  buildStatistics() {
    if (!this.userProfile) return;

    Row() {
      this.buildStatItem('帖子', this.userProfile.statistics.totalPosts.toString())
      this.buildStatItem('点赞', this.userProfile.statistics.totalLikes.toString())
      this.buildStatItem('关注者', this.userProfile.statistics.totalFollowers.toString())
      this.buildStatItem('关注', this.userProfile.statistics.totalFollowing.toString())
    }
    .width('100%')
    .padding(16)
    .backgroundColor(Color.White)
    .margin({ top: 1 })
  }

  /**
   * 构建统计项
   */
  @Builder
  buildStatItem(label: string, value: string) {
    Column({ space: 4 }) {
      Text(value)
        .fontSize(18)
        .fontColor($r('app.color.text_primary'))
        .fontWeight(FontWeight.Bold)

      Text(label)
        .fontSize(12)
        .fontColor($r('app.color.text_secondary'))
    }
    .layoutWeight(1)
    .alignItems(HorizontalAlign.Center)
  }

  /**
   * 构建标签栏
   */
  @Builder
  buildTabBar() {
    if (!this.isOwnProfile) {
      // 非本人资料只显示帖子
      return;
    }

    Row() {
      ForEach(this.tabs, (tab, index: number) => {
        Column({ space: 4 }) {
          Image($r(`app.media.ic_${tab.icon}`))
            .width('20vp')
            .height('20vp')
            .fillColor(this.selectedTab === index ? $r('app.color.primary') : $r('app.color.text_secondary'))

          Text(tab.name)
            .fontSize(12)
            .fontColor(this.selectedTab === index ? $r('app.color.primary') : $r('app.color.text_secondary'))
            .fontWeight(this.selectedTab === index ? FontWeight.Medium : FontWeight.Normal)

          if (this.selectedTab === index) {
            Divider()
              .width('20vp')
              .height('2vp')
              .color($r('app.color.primary'))
          }
        }
        .layoutWeight(1)
        .height('56vp')
        .justifyContent(FlexAlign.Center)
        .onClick(() => {
          this.selectedTab = index;
        })
      })
    }
    .width('100%')
    .backgroundColor(Color.White)
    .margin({ top: 1 })
  }

  /**
   * 构建标签内容
   */
  @Builder
  buildTabContent() {
    if (!this.isOwnProfile) {
      // 显示用户帖子
      this.buildUserPosts();
      return;
    }

    switch (this.selectedTab) {
      case 0:
        this.buildUserPosts();
        break;
      case 1:
        this.buildUserActivity();
        break;
      case 2:
        this.buildUserAchievements();
        break;
      case 3:
        this.buildUserSettings();
        break;
    }
  }

  /**
   * 构建用户帖子
   */
  @Builder
  buildUserPosts() {
    if (this.userPosts.length === 0) {
      this.buildEmptyPosts();
      return;
    }

    Scroll() {
      Column({ space: 8 }) {
        ForEach(this.userPosts, (post: CommunityPost) => {
          this.buildPostItem(post)
        })
      }
      .width('100%')
      .padding(16)
    }
    .layoutWeight(1)
    .scrollable(ScrollDirection.Vertical)
    .scrollBar(BarState.Auto)
  }

  /**
   * 构建帖子项
   */
  @Builder
  buildPostItem(post: CommunityPost) {
    Column({ space: 12 }) {
      if (post.title) {
        Text(post.title)
          .fontSize(16)
          .fontColor($r('app.color.text_primary'))
          .fontWeight(FontWeight.Medium)
          .maxLines(2)
          .textOverflow({ overflow: TextOverflow.Ellipsis })
          .width('100%')
      }

      Text(post.content)
        .fontSize(14)
        .fontColor($r('app.color.text_primary'))
        .maxLines(3)
        .textOverflow({ overflow: TextOverflow.Ellipsis })
        .width('100%')
        .lineHeight(20)

      Row({ space: 16 }) {
        Text(this.formatTime(post.createdAt))
          .fontSize(10)
          .fontColor($r('app.color.text_secondary'))

        Text(`${post.likes} 点赞`)
          .fontSize(10)
          .fontColor($r('app.color.text_secondary'))

        Text(`${post.comments} 评论`)
          .fontSize(10)
          .fontColor($r('app.color.text_secondary'))

        Text(`${post.views} 浏览`)
          .fontSize(10)
          .fontColor($r('app.color.text_secondary'))
      }
    }
    .width('100%')
    .padding(16)
    .backgroundColor(Color.White)
    .borderRadius(12)
    .alignItems(HorizontalAlign.Start)
    .onClick(() => {
      this.navigateToPost(post.id);
    })
  }

  /**
   * 构建用户动态
   */
  @Builder
  buildUserActivity() {
    Scroll() {
      Column({ space: 12 }) {
        Text('最近活动')
          .fontSize(16)
          .fontColor($r('app.color.text_primary'))
          .fontWeight(FontWeight.Medium)
          .width('100%')

        // 模拟活动数据
        this.buildActivityItem('点赞了帖子', '《今天是妈妈的生日》', '2小时前')
        this.buildActivityItem('评论了帖子', '《生日蛋糕制作分享》', '5小时前')
        this.buildActivityItem('关注了话题', '#生日祝福', '1天前')
        this.buildActivityItem('发布了帖子', '《朋友聚会的美好回忆》', '2天前')
      }
      .width('100%')
      .padding(16)
    }
    .layoutWeight(1)
    .scrollable(ScrollDirection.Vertical)
    .scrollBar(BarState.Auto)
  }

  /**
   * 构建活动项
   */
  @Builder
  buildActivityItem(action: string, content: string, time: string) {
    Row({ space: 12 }) {
      Circle({ width: 8, height: 8 })
        .fill($r('app.color.primary'))

      Column({ space: 2 }) {
        Row({ space: 4 }) {
          Text(action)
            .fontSize(12)
            .fontColor($r('app.color.text_secondary'))

          Text(content)
            .fontSize(12)
            .fontColor($r('app.color.primary'))
        }

        Text(time)
          .fontSize(10)
          .fontColor($r('app.color.text_secondary'))
      }
      .alignItems(HorizontalAlign.Start)
      .layoutWeight(1)
    }
    .width('100%')
    .padding(8)
    .backgroundColor(Color.White)
    .borderRadius(8)
    .alignItems(VerticalAlign.Top)
  }

  /**
   * 构建用户成就
   */
  @Builder
  buildUserAchievements() {
    Scroll() {
      Column({ space: 16 }) {
        Text('我的成就')
          .fontSize(16)
          .fontColor($r('app.color.text_primary'))
          .fontWeight(FontWeight.Medium)
          .width('100%')

        // 成就列表
        Grid() {
          this.buildAchievementItem('社交达人', '发布10篇帖子', true, '#FFD700')
          this.buildAchievementItem('点赞之王', '获得100个点赞', true, '#FF5722')
          this.buildAchievementItem('活跃用户', '连续登录7天', false, '#9E9E9E')
          this.buildAchievementItem('话题专家', '关注10个话题', true, '#4CAF50')
          this.buildAchievementItem('评论达人', '发表50条评论', false, '#9E9E9E')
          this.buildAchievementItem('分享大使', '分享20篇帖子', false, '#9E9E9E')
        }
        .columnsTemplate('1fr 1fr')
        .rowsGap(12)
        .columnsGap(12)
        .width('100%')
      }
      .width('100%')
      .padding(16)
    }
    .layoutWeight(1)
    .scrollable(ScrollDirection.Vertical)
    .scrollBar(BarState.Auto)
  }

  /**
   * 构建成就项
   */
  @Builder
  buildAchievementItem(title: string, description: string, achieved: boolean, color: string) {
    GridItem() {
      Column({ space: 8 }) {
        Circle({ width: 40, height: 40 })
          .fill(achieved ? color : '#F5F5F5')
          .overlay(
            Image($r('app.media.ic_trophy'))
              .width('20vp')
              .height('20vp')
              .fillColor(achieved ? Color.White : '#CCCCCC')
          )

        Text(title)
          .fontSize(12)
          .fontColor(achieved ? $r('app.color.text_primary') : $r('app.color.text_secondary'))
          .fontWeight(FontWeight.Medium)
          .textAlign(TextAlign.Center)

        Text(description)
          .fontSize(10)
          .fontColor($r('app.color.text_secondary'))
          .textAlign(TextAlign.Center)
          .maxLines(2)
      }
      .width('100%')
      .padding(12)
      .backgroundColor(Color.White)
      .borderRadius(8)
      .justifyContent(FlexAlign.Center)
      .opacity(achieved ? 1 : 0.6)
    }
  }

  /**
   * 构建用户设置
   */
  @Builder
  buildUserSettings() {
    Scroll() {
      Column({ space: 16 }) {
        // 隐私设置
        this.buildSettingSection('隐私设置', [
          { title: '公开资料', description: '允许其他用户查看你的资料', value: this.userProfile?.preferences.isPublic || false },
          { title: '接收消息', description: '允许其他用户给你发送私信', value: this.userProfile?.preferences.allowMessages || false },
          { title: '推送通知', description: '接收社区活动通知', value: this.userProfile?.preferences.allowNotifications || false }
        ])

        // 展示设置
        this.buildSettingSection('展示设置', [
          { title: '显示生日', description: '在资料中显示生日信息', value: this.userProfile?.preferences.showBirthdays || false },
          { title: '显示位置', description: '在资料中显示位置信息', value: this.userProfile?.preferences.showLocation || false }
        ])

        // 账号操作
        this.buildAccountActions()
      }
      .width('100%')
      .padding(16)
    }
    .layoutWeight(1)
    .scrollable(ScrollDirection.Vertical)
    .scrollBar(BarState.Auto)
  }

  /**
   * 构建设置区域
   */
  @Builder
  buildSettingSection(title: string, settings: Array<{ title: string, description: string, value: boolean }>) {
    Column({ space: 12 }) {
      Text(title)
        .fontSize(16)
        .fontColor($r('app.color.text_primary'))
        .fontWeight(FontWeight.Medium)
        .width('100%')

      Column({ space: 0 }) {
        ForEach(settings, (setting, index: number) => {
          Row() {
            Column({ space: 2 }) {
              Text(setting.title)
                .fontSize(14)
                .fontColor($r('app.color.text_primary'))
                .width('100%')

              Text(setting.description)
                .fontSize(12)
                .fontColor($r('app.color.text_secondary'))
                .width('100%')
            }
            .alignItems(HorizontalAlign.Start)
            .layoutWeight(1)

            Toggle({ type: ToggleType.Switch, isOn: setting.value })
              .onChange((isOn: boolean) => {
                this.updateSetting(setting.title, isOn);
              })
          }
          .width('100%')
          .padding(16)
          .alignItems(VerticalAlign.Center)

          if (index < settings.length - 1) {
            Divider()
              .width('100%')
              .height('1vp')
              .color($r('app.color.divider'))
              .margin({ left: 16 })
          }
        })
      }
      .width('100%')
      .backgroundColor(Color.White)
      .borderRadius(8)
    }
    .width('100%')
    .alignItems(HorizontalAlign.Start)
  }

  /**
   * 构建账号操作
   */
  @Builder
  buildAccountActions() {
    Column({ space: 12 }) {
      Text('账号操作')
        .fontSize(16)
        .fontColor($r('app.color.text_primary'))
        .fontWeight(FontWeight.Medium)
        .width('100%')

      Column({ space: 0 }) {
        this.buildActionItem('修改密码', 'ic_lock', () => this.changePassword())
        this.buildActionItem('注销登录', 'ic_logout', () => this.logout())
        this.buildActionItem('删除账号', 'ic_delete', () => this.deleteAccount(), true)
      }
      .width('100%')
      .backgroundColor(Color.White)
      .borderRadius(8)
    }
    .width('100%')
    .alignItems(HorizontalAlign.Start)
  }

  /**
   * 构建操作项
   */
  @Builder
  buildActionItem(title: string, icon: string, action: () => void, isDanger: boolean = false) {
    Button() {
      Row({ space: 12 }) {
        Image($r(`app.media.${icon}`))
          .width('20vp')
          .height('20vp')
          .fillColor(isDanger ? $r('app.color.error') : $r('app.color.text_secondary'))

        Text(title)
          .fontSize(14)
          .fontColor(isDanger ? $r('app.color.error') : $r('app.color.text_primary'))
          .layoutWeight(1)
          .textAlign(TextAlign.Start)

        Image($r('app.media.ic_arrow_right'))
          .width('16vp')
          .height('16vp')
          .fillColor($r('app.color.text_secondary'))
      }
      .width('100%')
      .alignItems(VerticalAlign.Center)
    }
    .type(ButtonType.Normal)
    .backgroundColor(Color.Transparent)
    .width('100%')
    .height('48vp')
    .padding({ left: 16, right: 16 })
    .onClick(action)
  }

  /**
   * 构建头像对话框
   */
  @Builder
  buildAvatarDialog() {
    Column({ space: 20 }) {
      Text('更换头像')
        .fontSize(18)
        .fontColor($r('app.color.text_primary'))
        .fontWeight(FontWeight.Bold)

      Column({ space: 12 }) {
        Button('拍照')
          .type(ButtonType.Normal)
          .backgroundColor($r('app.color.primary'))
          .fontColor(Color.White)
          .width('100%')
          .onClick(() => {
            this.takePhoto();
          })

        Button('从相册选择')
          .type(ButtonType.Normal)
          .backgroundColor($r('app.color.surface'))
          .fontColor($r('app.color.text_primary'))
          .width('100%')
          .onClick(() => {
            this.selectFromGallery();
          })

        Button('取消')
          .type(ButtonType.Normal)
          .backgroundColor(Color.Transparent)
          .fontColor($r('app.color.text_secondary'))
          .width('100%')
          .onClick(() => {
            this.showAvatarDialog = false;
          })
      }
    }
    .width('280vp')
    .padding(20)
    .backgroundColor(Color.White)
    .borderRadius(16)
    .shadow({
      radius: 8,
      color: Color.Black,
      offsetX: 0,
      offsetY: 4
    })
  }

  /**
   * 构建空帖子状态
   */
  @Builder
  buildEmptyPosts() {
    Column({ space: 16 }) {
      Image($r('app.media.ic_post_empty'))
        .width('80vp')
        .height('80vp')
        .fillColor($r('app.color.text_secondary'))
        .opacity(0.5)

      Text(this.isOwnProfile ? '还没有发布帖子' : '该用户还没有发布帖子')
        .fontSize(14)
        .fontColor($r('app.color.text_secondary'))

      if (this.isOwnProfile) {
        Button('发布第一篇帖子')
          .type(ButtonType.Normal)
          .backgroundColor($r('app.color.primary'))
          .fontColor(Color.White)
          .onClick(() => {
            this.createPost();
          })
      }
    }
    .layoutWeight(1)
    .width('100%')
    .justifyContent(FlexAlign.Center)
    .alignItems(HorizontalAlign.Center)
    .padding(40)
  }

  /**
   * 构建加载视图
   */
  @Builder
  buildLoadingView() {
    Column({ space: 16 }) {
      LoadingProgress()
        .width('40vp')
        .height('40vp')
        .color($r('app.color.primary'))

      Text('加载中...')
        .fontSize(14)
        .fontColor($r('app.color.text_secondary'))
    }
    .layoutWeight(1)
    .width('100%')
    .justifyContent(FlexAlign.Center)
    .alignItems(HorizontalAlign.Center)
  }

  /**
   * 构建错误视图
   */
  @Builder
  buildErrorView() {
    Column({ space: 16 }) {
      Image($r('app.media.ic_error'))
        .width('80vp')
        .height('80vp')
        .fillColor($r('app.color.text_secondary'))
        .opacity(0.5)

      Text('加载失败')
        .fontSize(16)
        .fontColor($r('app.color.text_secondary'))

      Button('重试')
        .type(ButtonType.Normal)
        .backgroundColor($r('app.color.primary'))
        .fontColor(Color.White)
        .onClick(() => {
          this.loadUserProfile();
        })
    }
    .layoutWeight(1)
    .width('100%')
    .justifyContent(FlexAlign.Center)
    .alignItems(HorizontalAlign.Center)
  }

  // 私有方法

  /**
   * 加载页面参数
   */
  private loadPageParams(): void {
    try {
      const params = router.getParams() as Record<string, any>;
      this.userId = params?.['userId'] || '';
      
      const currentUser = this.communityService.getCurrentUser();
      this.isOwnProfile = !this.userId || this.userId === currentUser?.id;
    } catch (error) {
      hilog.error(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, 
        `Failed to load page params: ${error}`);
    }
  }

  /**
   * 加载用户资料
   */
  private async loadUserProfile(): Promise<void> {
    try {
      this.isLoading = true;
      
      if (this.isOwnProfile) {
        this.userProfile = this.communityService.getCurrentUser();
        this.userPosts = await this.communityService.getCommunityPosts(undefined, undefined, this.userProfile?.id);
      } else {
        // TODO: 加载其他用户的资料
        this.userProfile = this.communityService.getCurrentUser(); // 临时使用当前用户
        this.userPosts = [];
      }
      
      if (this.userProfile) {
        this.editDisplayName = this.userProfile.displayName;
        this.editBio = this.userProfile.bio || '';
        this.editLocation = this.userProfile.location || '';
      }
      
      this.isLoading = false;
    } catch (error) {
      this.isLoading = false;
      hilog.error(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, 
        `Failed to load user profile: ${error}`);
    }
  }

  /**
   * 开始编辑
   */
  private startEditing(): void {
    this.isEditing = true;
  }

  /**
   * 保存资料
   */
  private async saveProfile(): Promise<void> {
    try {
      if (!this.userProfile) return;

      const updates = {
        displayName: this.editDisplayName.trim(),
        bio: this.editBio.trim(),
        location: this.editLocation.trim()
      };

      await this.communityService.updateUserProfile(updates);
      
      this.userProfile.displayName = updates.displayName;
      this.userProfile.bio = updates.bio;
      this.userProfile.location = updates.location;
      
      this.isEditing = false;
      
      hilog.info(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, 'Profile saved successfully');
    } catch (error) {
      hilog.error(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, 
        `Failed to save profile: ${error}`);
    }
  }

  /**
   * 更新设置
   */
  private async updateSetting(setting: string, value: boolean): Promise<void> {
    try {
      // TODO: 实现设置更新
      hilog.info(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, 
        `Setting updated: ${setting} = ${value}`);
    } catch (error) {
      hilog.error(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, 
        `Failed to update setting: ${error}`);
    }
  }

  /**
   * 关注用户
   */
  private async followUser(): Promise<void> {
    try {
      if (!this.userProfile) return;
      await this.communityService.followUser(this.userProfile.id);
    } catch (error) {
      hilog.error(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, 
        `Failed to follow user: ${error}`);
    }
  }

  /**
   * 发送私信
   */
  private sendMessage(): void {
    // TODO: 实现私信功能
    hilog.info(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, 'Send message');
  }

  /**
   * 分享资料
   */
  private shareProfile(): void {
    // TODO: 实现分享功能
    hilog.info(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, 'Share profile');
  }

  /**
   * 显示用户菜单
   */
  private showUserMenu(): void {
    // TODO: 显示用户操作菜单
    hilog.info(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, 'Show user menu');
  }

  /**
   * 拍照
   */
  private takePhoto(): void {
    // TODO: 实现拍照功能
    this.showAvatarDialog = false;
    hilog.info(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, 'Take photo');
  }

  /**
   * 从相册选择
   */
  private selectFromGallery(): void {
    // TODO: 实现相册选择功能
    this.showAvatarDialog = false;
    hilog.info(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, 'Select from gallery');
  }

  /**
   * 创建帖子
   */
  private createPost(): void {
    // TODO: 导航到发布页面
    hilog.info(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, 'Create post');
  }

  /**
   * 导航到帖子详情
   */
  private navigateToPost(postId: string): void {
    router.pushUrl({
      url: 'pages/social/PostDetailPage',
      params: { postId }
    });
  }

  /**
   * 修改密码
   */
  private changePassword(): void {
    // TODO: 实现修改密码功能
    hilog.info(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, 'Change password');
  }

  /**
   * 注销登录
   */
  private logout(): void {
    // TODO: 实现注销功能
    hilog.info(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, 'Logout');
  }

  /**
   * 删除账号
   */
  private deleteAccount(): void {
    // TODO: 实现账号删除功能
    hilog.info(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, 'Delete account');
  }

  /**
   * 格式化加入时间
   */
  private formatJoinDate(dateStr: string): string {
    try {
      const date = new Date(dateStr);
      return `${date.getFullYear()}年${date.getMonth() + 1}月`;
    } catch {
      return '';
    }
  }

  /**
   * 格式化时间
   */
  private formatTime(timestamp: string): string {
    try {
      const now = new Date();
      const time = new Date(timestamp);
      const diff = now.getTime() - time.getTime();
      
      const minutes = Math.floor(diff / (1000 * 60));
      const hours = Math.floor(diff / (1000 * 60 * 60));
      const days = Math.floor(diff / (1000 * 60 * 60 * 24));

      if (minutes < 1) return '刚刚';
      if (minutes < 60) return `${minutes}分钟前`;
      if (hours < 24) return `${hours}小时前`;
      if (days < 7) return `${days}天前`;
      
      return `${time.getMonth() + 1}月${time.getDate()}日`;
    } catch {
      return '';
    }
  }
}