/**
 * 社区页面
 * 展示社区动态、话题、活动等内容
 */

import { router } from '@kit.ArkUI';
import { hilog } from '@kit.PerformanceAnalysisKit';
import { 
  CommunityService,
  CommunityPost,
  CommunityTopic,
  CommunityEvent,
  UserProfile,
  PostType,
  Comment,
  Notification
} from '../../services/social/CommunityService';
import { LogConstants } from '../../common/constants/AppConstants';

@Entry
@Component
struct CommunityPage {
  @State private posts: CommunityPost[] = [];
  @State private topics: CommunityTopic[] = [];
  @State private events: CommunityEvent[] = [];
  @State private notifications: Notification[] = [];
  @State private currentUser: UserProfile | null = null;
  @State private selectedTab: number = 0;
  @State private isLoading: boolean = true;
  @State private refreshing: boolean = false;
  @State private showPostDialog: boolean = false;
  @State private newPostContent: string = '';
  @State private newPostTitle: string = '';

  private communityService = CommunityService.getInstance();

  // 标签页
  private tabs = [
    { id: 'home', name: '首页', icon: 'home' },
    { id: 'topics', name: '话题', icon: 'topic' },
    { id: 'events', name: '活动', icon: 'event' },
    { id: 'notifications', name: '消息', icon: 'notification' }
  ];

  aboutToAppear() {
    this.loadCommunityData();
  }

  build() {
    Column() {
      // 标题栏
      this.buildHeader()
      
      // 标签栏
      this.buildTabBar()
      
      // 内容区域
      if (this.isLoading) {
        this.buildLoadingView()
      } else {
        this.buildTabContent()
      }
      
      // 发布按钮
      if (this.selectedTab === 0) {
        this.buildFloatingActionButton()
      }
    }
    .width('100%')
    .height('100%')
    .backgroundColor($r('app.color.background_light'))
    .overlay(this.showPostDialog ? this.buildPostDialog() : null, { align: Alignment.Center })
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

      Text('社区')
        .fontSize(20)
        .fontColor($r('app.color.text_primary'))
        .fontWeight(FontWeight.Medium)
        .layoutWeight(1)
        .textAlign(TextAlign.Center)
        .margin({ left: -44 })

      Button() {
        Image($r('app.media.ic_search'))
          .width('24vp')
          .height('24vp')
          .fillColor($r('app.color.text_primary'))
      }
      .type(ButtonType.Normal)
      .backgroundColor(Color.Transparent)
      .onClick(() => {
        this.showSearchPage();
      })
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
   * 构建标签栏
   */
  @Builder
  buildTabBar() {
    Row() {
      ForEach(this.tabs, (tab, index: number) => {
        Column({ space: 4 }) {
          Stack() {
            Image($r(`app.media.ic_${tab.icon}`))
              .width('20vp')
              .height('20vp')
              .fillColor(this.selectedTab === index ? $r('app.color.primary') : $r('app.color.text_secondary'))

            // 消息红点
            if (tab.id === 'notifications' && this.getUnreadCount() > 0) {
              Circle({ width: 8, height: 8 })
                .fill('#FF3030')
                .position({ x: 12, y: -2 })
            }
          }

          Text(tab.name)
            .fontSize(10)
            .fontColor(this.selectedTab === index ? $r('app.color.primary') : $r('app.color.text_secondary'))
            .fontWeight(this.selectedTab === index ? FontWeight.Medium : FontWeight.Normal)
        }
        .layoutWeight(1)
        .height('56vp')
        .justifyContent(FlexAlign.Center)
        .onClick(() => {
          this.selectedTab = index;
          if (index === 0) this.loadPosts();
          else if (index === 1) this.loadTopics();
          else if (index === 2) this.loadEvents();
          else if (index === 3) this.loadNotifications();
        })
      })
    }
    .width('100%')
    .backgroundColor(Color.White)
    .borderRadius({ bottomLeft: 0, bottomRight: 0 })
    .shadow({
      radius: 2,
      color: Color.Black,
      offsetX: 0,
      offsetY: 1
    })
  }

  /**
   * 构建标签内容
   */
  @Builder
  buildTabContent() {
    Column() {
      switch (this.selectedTab) {
        case 0:
          this.buildHomeTab();
          break;
        case 1:
          this.buildTopicsTab();
          break;
        case 2:
          this.buildEventsTab();
          break;
        case 3:
          this.buildNotificationsTab();
          break;
      }
    }
    .layoutWeight(1)
    .width('100%')
  }

  /**
   * 构建首页标签
   */
  @Builder
  buildHomeTab() {
    Refresh({ refreshing: this.refreshing }) {
      Scroll() {
        Column({ space: 8 }) {
          ForEach(this.posts, (post: CommunityPost) => {
            this.buildPostCard(post)
          })

          if (this.posts.length === 0) {
            this.buildEmptyState('暂无动态', '快来发布第一条动态吧！')
          }
        }
        .width('100%')
        .padding({ left: 16, right: 16, top: 8, bottom: 80 })
      }
      .layoutWeight(1)
      .scrollable(ScrollDirection.Vertical)
      .scrollBar(BarState.Auto)
    }
    .onRefreshing(() => {
      this.refreshPosts();
    })
  }

  /**
   * 构建话题标签
   */
  @Builder
  buildTopicsTab() {
    Scroll() {
      Column({ space: 12 }) {
        // 热门话题
        this.buildSectionHeader('热门话题', '发现更多有趣的话题')

        Grid() {
          ForEach(this.topics, (topic: CommunityTopic) => {
            GridItem() {
              this.buildTopicCard(topic)
            }
          })
        }
        .columnsTemplate('1fr 1fr')
        .rowsGap(12)
        .columnsGap(12)
        .width('100%')

        if (this.topics.length === 0) {
          this.buildEmptyState('暂无话题', '话题正在加载中...')
        }
      }
      .width('100%')
      .padding(16)
    }
    .layoutWeight(1)
    .scrollable(ScrollDirection.Vertical)
    .scrollBar(BarState.Auto)
  }

  /**
   * 构建活动标签
   */
  @Builder
  buildEventsTab() {
    Scroll() {
      Column({ space: 12 }) {
        this.buildSectionHeader('精彩活动', '参与社区活动，结识更多朋友')

        ForEach(this.events, (event: CommunityEvent) => {
          this.buildEventCard(event)
        })

        if (this.events.length === 0) {
          this.buildEmptyState('暂无活动', '活动正在筹备中...')
        }
      }
      .width('100%')
      .padding(16)
    }
    .layoutWeight(1)
    .scrollable(ScrollDirection.Vertical)
    .scrollBar(BarState.Auto)
  }

  /**
   * 构建通知标签
   */
  @Builder
  buildNotificationsTab() {
    Scroll() {
      Column({ space: 8 }) {
        ForEach(this.notifications, (notification: Notification) => {
          this.buildNotificationCard(notification)
        })

        if (this.notifications.length === 0) {
          this.buildEmptyState('暂无消息', '所有消息都已查看')
        }
      }
      .width('100%')
      .padding(16)
    }
    .layoutWeight(1)
    .scrollable(ScrollDirection.Vertical)
    .scrollBar(BarState.Auto)
  }

  /**
   * 构建帖子卡片
   */
  @Builder
  buildPostCard(post: CommunityPost) {
    Column({ space: 12 }) {
      // 用户信息
      Row({ space: 12 }) {
        if (post.author.avatar) {
          Image(post.author.avatar)
            .width('40vp')
            .height('40vp')
            .borderRadius(20)
        } else {
          Circle({ width: 40, height: 40 })
            .fill($r('app.color.primary'))
            .overlay(
              Text(post.author.displayName.charAt(0))
                .fontSize(16)
                .fontColor(Color.White)
                .fontWeight(FontWeight.Bold)
            )
        }

        Column({ space: 2 }) {
          Text(post.author.displayName)
            .fontSize(14)
            .fontColor($r('app.color.text_primary'))
            .fontWeight(FontWeight.Medium)

          Text(this.formatPostTime(post.createdAt))
            .fontSize(10)
            .fontColor($r('app.color.text_secondary'))
        }
        .alignItems(HorizontalAlign.Start)
        .layoutWeight(1)

        Button() {
          Image($r('app.media.ic_more'))
            .width('16vp')
            .height('16vp')
            .fillColor($r('app.color.text_secondary'))
        }
        .type(ButtonType.Normal)
        .backgroundColor(Color.Transparent)
        .onClick(() => {
          this.showPostMenu(post);
        })
      }
      .width('100%')
      .alignItems(VerticalAlign.Center)

      // 帖子标题
      if (post.title) {
        Text(post.title)
          .fontSize(16)
          .fontColor($r('app.color.text_primary'))
          .fontWeight(FontWeight.Medium)
          .width('100%')
          .maxLines(2)
          .textOverflow({ overflow: TextOverflow.Ellipsis })
      }

      // 帖子内容
      Text(post.content)
        .fontSize(14)
        .fontColor($r('app.color.text_primary'))
        .width('100%')
        .maxLines(5)
        .textOverflow({ overflow: TextOverflow.Ellipsis })
        .lineHeight(20)

      // 图片
      if (post.images && post.images.length > 0) {
        this.buildImageGrid(post.images)
      }

      // 标签
      if (post.tags.length > 0) {
        Scroll() {
          Row({ space: 8 }) {
            ForEach(post.tags, (tag: string) => {
              Text(`#${tag}`)
                .fontSize(10)
                .fontColor($r('app.color.primary'))
                .padding({ left: 8, right: 8, top: 4, bottom: 4 })
                .backgroundColor($r('app.color.primary_background'))
                .borderRadius(8)
            })
          }
          .padding({ right: 16 })
        }
        .scrollable(ScrollDirection.Horizontal)
        .scrollBar(BarState.Off)
        .width('100%')
      }

      // 操作栏
      Row({ space: 20 }) {
        this.buildActionButton(
          post.isLiked ? $r('app.media.ic_heart_filled') : $r('app.media.ic_heart'),
          post.likes.toString(),
          post.isLiked ? '#FF3030' : $r('app.color.text_secondary'),
          () => this.toggleLike(post)
        )

        this.buildActionButton(
          $r('app.media.ic_comment'),
          post.comments.toString(),
          $r('app.color.text_secondary'),
          () => this.showComments(post)
        )

        this.buildActionButton(
          $r('app.media.ic_share'),
          post.shares.toString(),
          $r('app.color.text_secondary'),
          () => this.sharePost(post)
        )

        Blank()

        Button() {
          Image(post.isSaved ? $r('app.media.ic_bookmark_filled') : $r('app.media.ic_bookmark'))
            .width('16vp')
            .height('16vp')
            .fillColor(post.isSaved ? $r('app.color.primary') : $r('app.color.text_secondary'))
        }
        .type(ButtonType.Normal)
        .backgroundColor(Color.Transparent)
        .onClick(() => {
          this.toggleSave(post);
        })
      }
      .width('100%')
    }
    .width('100%')
    .padding(16)
    .backgroundColor(Color.White)
    .borderRadius(12)
    .shadow({
      radius: 4,
      color: Color.Black,
      offsetX: 0,
      offsetY: 2
    })
  }

  /**
   * 构建话题卡片
   */
  @Builder
  buildTopicCard(topic: CommunityTopic) {
    Column({ space: 8 }) {
      // 话题图标
      Circle({ width: 40, height: 40 })
        .fill(topic.color)
        .overlay(
          Image($r(`app.media.ic_${topic.icon}`))
            .width('20vp')
            .height('20vp')
            .fillColor(Color.White)
        )

      Text(topic.name)
        .fontSize(14)
        .fontColor($r('app.color.text_primary'))
        .fontWeight(FontWeight.Medium)
        .maxLines(1)
        .textOverflow({ overflow: TextOverflow.Ellipsis })

      Text(`${topic.postCount}个帖子`)
        .fontSize(10)
        .fontColor($r('app.color.text_secondary'))

      Button(topic.isFollowing ? '已关注' : '关注')
        .type(ButtonType.Normal)
        .backgroundColor(topic.isFollowing ? $r('app.color.surface') : $r('app.color.primary'))
        .fontColor(topic.isFollowing ? $r('app.color.text_primary') : Color.White)
        .fontSize(10)
        .height('24vp')
        .width('100%')
        .onClick(() => {
          this.toggleFollowTopic(topic);
        })
    }
    .width('100%')
    .padding(12)
    .backgroundColor(Color.White)
    .borderRadius(12)
    .justifyContent(FlexAlign.Center)
    .alignItems(HorizontalAlign.Center)
    .shadow({
      radius: 4,
      color: Color.Black,
      offsetX: 0,
      offsetY: 2
    })
  }

  /**
   * 构建活动卡片
   */
  @Builder
  buildEventCard(event: CommunityEvent) {
    Column({ space: 12 }) {
      // 活动图片
      if (event.image) {
        Image(event.image)
          .width('100%')
          .height('120vp')
          .borderRadius(8)
          .objectFit(ImageFit.Cover)
      } else {
        Stack() {
          Rectangle()
            .width('100%')
            .height('120vp')
            .fill($r('app.color.surface'))
            .borderRadius(8)

          Image($r('app.media.ic_event'))
            .width('40vp')
            .height('40vp')
            .fillColor($r('app.color.text_secondary'))
        }
      }

      Column({ space: 8 }) {
        Text(event.title)
          .fontSize(16)
          .fontColor($r('app.color.text_primary'))
          .fontWeight(FontWeight.Medium)
          .maxLines(2)
          .textOverflow({ overflow: TextOverflow.Ellipsis })
          .width('100%')

        Text(event.description)
          .fontSize(12)
          .fontColor($r('app.color.text_secondary'))
          .maxLines(2)
          .textOverflow({ overflow: TextOverflow.Ellipsis })
          .width('100%')

        Row({ space: 8 }) {
          Image($r('app.media.ic_time'))
            .width('12vp')
            .height('12vp')
            .fillColor($r('app.color.text_secondary'))

          Text(this.formatEventTime(event.startTime))
            .fontSize(10)
            .fontColor($r('app.color.text_secondary'))
        }

        Row({ space: 8 }) {
          Image(event.isOnline ? $r('app.media.ic_online') : $r('app.media.ic_location'))
            .width('12vp')
            .height('12vp')
            .fillColor($r('app.color.text_secondary'))

          Text(event.isOnline ? '线上活动' : (event.location || '待定'))
            .fontSize(10)
            .fontColor($r('app.color.text_secondary'))
        }

        Row() {
          Text(`${event.participants.length}人参与`)
            .fontSize(10)
            .fontColor($r('app.color.text_secondary'))
            .layoutWeight(1)

          Button(event.isParticipating ? '已参加' : '参加')
            .type(ButtonType.Normal)
            .backgroundColor(event.isParticipating ? $r('app.color.surface') : $r('app.color.primary'))
            .fontColor(event.isParticipating ? $r('app.color.text_primary') : Color.White)
            .fontSize(10)
            .height('28vp')
            .width('60vp')
            .onClick(() => {
              this.toggleJoinEvent(event);
            })
        }
        .width('100%')
      }
      .alignItems(HorizontalAlign.Start)
    }
    .width('100%')
    .padding(16)
    .backgroundColor(Color.White)
    .borderRadius(12)
    .shadow({
      radius: 4,
      color: Color.Black,
      offsetX: 0,
      offsetY: 2
    })
  }

  /**
   * 构建通知卡片
   */
  @Builder
  buildNotificationCard(notification: Notification) {
    Row({ space: 12 }) {
      // 通知图标
      Circle({ width: 36, height: 36 })
        .fill(notification.isRead ? $r('app.color.surface') : $r('app.color.primary_background'))
        .overlay(
          Image($r(`app.media.ic_${notification.type}`))
            .width('18vp')
            .height('18vp')
            .fillColor(notification.isRead ? $r('app.color.text_secondary') : $r('app.color.primary'))
        )

      Column({ space: 4 }) {
        Text(notification.title)
          .fontSize(14)
          .fontColor($r('app.color.text_primary'))
          .fontWeight(notification.isRead ? FontWeight.Normal : FontWeight.Medium)
          .maxLines(1)
          .textOverflow({ overflow: TextOverflow.Ellipsis })
          .width('100%')

        Text(notification.content)
          .fontSize(12)
          .fontColor($r('app.color.text_secondary'))
          .maxLines(2)
          .textOverflow({ overflow: TextOverflow.Ellipsis })
          .width('100%')

        Text(this.formatNotificationTime(notification.createdAt))
          .fontSize(10)
          .fontColor($r('app.color.text_secondary'))
      }
      .alignItems(HorizontalAlign.Start)
      .layoutWeight(1)

      if (!notification.isRead) {
        Circle({ width: 8, height: 8 })
          .fill($r('app.color.primary'))
      }
    }
    .width('100%')
    .padding(12)
    .backgroundColor(notification.isRead ? Color.White : $r('app.color.primary_background'))
    .borderRadius(8)
    .onClick(() => {
      this.handleNotificationClick(notification);
    })
  }

  /**
   * 构建操作按钮
   */
  @Builder
  buildActionButton(
    icon: Resource, 
    text: string, 
    color: string | Resource, 
    action: () => void
  ) {
    Button() {
      Row({ space: 4 }) {
        Image(icon)
          .width('16vp')
          .height('16vp')
          .fillColor(color)

        Text(text)
          .fontSize(12)
          .fontColor(color)
      }
    }
    .type(ButtonType.Normal)
    .backgroundColor(Color.Transparent)
    .onClick(action)
  }

  /**
   * 构建图片网格
   */
  @Builder
  buildImageGrid(images: string[]) {
    if (images.length === 1) {
      Image(images[0])
        .width('100%')
        .height('200vp')
        .borderRadius(8)
        .objectFit(ImageFit.Cover)
    } else {
      Grid() {
        ForEach(images.slice(0, 9), (image: string, index: number) => {
          GridItem() {
            Stack() {
              Image(image)
                .width('100%')
                .height('80vp')
                .borderRadius(4)
                .objectFit(ImageFit.Cover)

              if (index === 8 && images.length > 9) {
                Rectangle()
                  .width('100%')
                  .height('80vp')
                  .fill('rgba(0,0,0,0.5)')
                  .borderRadius(4)
                  .overlay(
                    Text(`+${images.length - 9}`)
                      .fontSize(16)
                      .fontColor(Color.White)
                      .fontWeight(FontWeight.Bold)
                  )
              }
            }
          }
        })
      }
      .columnsTemplate('1fr 1fr 1fr')
      .rowsGap(4)
      .columnsGap(4)
      .width('100%')
    }
  }

  /**
   * 构建区域标题
   */
  @Builder
  buildSectionHeader(title: string, description?: string) {
    Column({ space: 4 }) {
      Text(title)
        .fontSize(18)
        .fontColor($r('app.color.text_primary'))
        .fontWeight(FontWeight.Medium)
        .width('100%')

      if (description) {
        Text(description)
          .fontSize(12)
          .fontColor($r('app.color.text_secondary'))
          .width('100%')
      }
    }
    .alignItems(HorizontalAlign.Start)
    .width('100%')
  }

  /**
   * 构建悬浮发布按钮
   */
  @Builder
  buildFloatingActionButton() {
    Button() {
      Image($r('app.media.ic_add'))
        .width('24vp')
        .height('24vp')
        .fillColor(Color.White)
    }
    .type(ButtonType.Circle)
    .backgroundColor($r('app.color.primary'))
    .width('56vp')
    .height('56vp')
    .position({ x: '85%', y: '85%' })
    .shadow({
      radius: 8,
      color: Color.Black,
      offsetX: 0,
      offsetY: 4
    })
    .onClick(() => {
      this.showPostDialog = true;
    })
  }

  /**
   * 构建发布对话框
   */
  @Builder
  buildPostDialog() {
    Column({ space: 20 }) {
      Text('发布动态')
        .fontSize(18)
        .fontColor($r('app.color.text_primary'))
        .fontWeight(FontWeight.Bold)

      Column({ space: 12 }) {
        TextInput({ placeholder: '标题（可选）', text: this.newPostTitle })
          .width('100%')
          .backgroundColor($r('app.color.surface'))
          .borderRadius(8)
          .onChange((value: string) => {
            this.newPostTitle = value;
          })

        TextArea({ placeholder: '分享你的生日故事...', text: this.newPostContent })
          .width('100%')
          .height('120vp')
          .backgroundColor($r('app.color.surface'))
          .borderRadius(8)
          .onChange((value: string) => {
            this.newPostContent = value;
          })

        Text(`${this.newPostContent.length}/500`)
          .fontSize(10)
          .fontColor($r('app.color.text_secondary'))
          .alignSelf(ItemAlign.End)
      }

      Row({ space: 12 }) {
        Button('取消')
          .type(ButtonType.Normal)
          .backgroundColor($r('app.color.surface'))
          .fontColor($r('app.color.text_primary'))
          .layoutWeight(1)
          .onClick(() => {
            this.showPostDialog = false;
            this.newPostContent = '';
            this.newPostTitle = '';
          })

        Button('发布')
          .type(ButtonType.Normal)
          .backgroundColor($r('app.color.primary'))
          .fontColor(Color.White)
          .layoutWeight(1)
          .enabled(this.newPostContent.trim().length > 0)
          .onClick(() => {
            this.publishPost();
          })
      }
      .width('100%')
    }
    .width('320vp')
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
   * 构建空状态
   */
  @Builder
  buildEmptyState(title: string, description: string) {
    Column({ space: 16 }) {
      Image($r('app.media.ic_empty'))
        .width('80vp')
        .height('80vp')
        .fillColor($r('app.color.text_secondary'))
        .opacity(0.5)

      Text(title)
        .fontSize(16)
        .fontColor($r('app.color.text_secondary'))
        .textAlign(TextAlign.Center)

      Text(description)
        .fontSize(12)
        .fontColor($r('app.color.text_secondary'))
        .textAlign(TextAlign.Center)
    }
    .width('100%')
    .height('200vp')
    .justifyContent(FlexAlign.Center)
    .alignItems(HorizontalAlign.Center)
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

  // 私有方法

  /**
   * 加载社区数据
   */
  private async loadCommunityData(): Promise<void> {
    try {
      this.isLoading = true;
      this.currentUser = this.communityService.getCurrentUser();
      
      // 并行加载各种数据
      await Promise.all([
        this.loadPosts(),
        this.loadTopics(),
        this.loadEvents(),
        this.loadNotifications()
      ]);

      this.isLoading = false;
    } catch (error) {
      this.isLoading = false;
      hilog.error(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, 
        `Failed to load community data: ${error}`);
    }
  }

  /**
   * 加载帖子
   */
  private async loadPosts(): Promise<void> {
    try {
      this.posts = await this.communityService.getCommunityPosts();
    } catch (error) {
      hilog.error(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, 
        `Failed to load posts: ${error}`);
    }
  }

  /**
   * 加载话题
   */
  private async loadTopics(): Promise<void> {
    try {
      this.topics = await this.communityService.getCommunityTopics();
    } catch (error) {
      hilog.error(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, 
        `Failed to load topics: ${error}`);
    }
  }

  /**
   * 加载活动
   */
  private async loadEvents(): Promise<void> {
    try {
      this.events = await this.communityService.getCommunityEvents();
    } catch (error) {
      hilog.error(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, 
        `Failed to load events: ${error}`);
    }
  }

  /**
   * 加载通知
   */
  private async loadNotifications(): Promise<void> {
    try {
      this.notifications = await this.communityService.getNotifications();
    } catch (error) {
      hilog.error(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, 
        `Failed to load notifications: ${error}`);
    }
  }

  /**
   * 刷新帖子
   */
  private async refreshPosts(): Promise<void> {
    try {
      this.refreshing = true;
      await this.loadPosts();
      this.refreshing = false;
    } catch (error) {
      this.refreshing = false;
      hilog.error(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, 
        `Failed to refresh posts: ${error}`);
    }
  }

  /**
   * 发布帖子
   */
  private async publishPost(): Promise<void> {
    try {
      if (!this.newPostContent.trim()) return;

      const postData = {
        authorId: this.currentUser?.id || '',
        type: PostType.TEXT,
        title: this.newPostTitle.trim() || undefined,
        content: this.newPostContent.trim(),
        tags: ['生日', '分享'],
        status: 'published' as any,
        metadata: {}
      };

      const post = await this.communityService.createPost(postData);
      if (post) {
        this.posts.unshift(post);
        this.showPostDialog = false;
        this.newPostContent = '';
        this.newPostTitle = '';
      }
    } catch (error) {
      hilog.error(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, 
        `Failed to publish post: ${error}`);
    }
  }

  /**
   * 切换点赞
   */
  private async toggleLike(post: CommunityPost): Promise<void> {
    try {
      if (post.isLiked) {
        await this.communityService.unlikePost(post.id);
        post.likes--;
      } else {
        await this.communityService.likePost(post.id);
        post.likes++;
      }
      post.isLiked = !post.isLiked;
    } catch (error) {
      hilog.error(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, 
        `Failed to toggle like: ${error}`);
    }
  }

  /**
   * 切换保存
   */
  private async toggleSave(post: CommunityPost): Promise<void> {
    try {
      await this.communityService.savePost(post.id);
      post.isSaved = !post.isSaved;
    } catch (error) {
      hilog.error(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, 
        `Failed to toggle save: ${error}`);
    }
  }

  /**
   * 切换关注话题
   */
  private async toggleFollowTopic(topic: CommunityTopic): Promise<void> {
    try {
      if (topic.isFollowing) {
        await this.communityService.unfollowTopic(topic.id);
        topic.followerCount--;
      } else {
        await this.communityService.followTopic(topic.id);
        topic.followerCount++;
      }
      topic.isFollowing = !topic.isFollowing;
    } catch (error) {
      hilog.error(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, 
        `Failed to toggle follow topic: ${error}`);
    }
  }

  /**
   * 切换参加活动
   */
  private async toggleJoinEvent(event: CommunityEvent): Promise<void> {
    try {
      await this.communityService.joinEvent(event.id);
      event.isParticipating = !event.isParticipating;
    } catch (error) {
      hilog.error(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, 
        `Failed to toggle join event: ${error}`);
    }
  }

  /**
   * 显示评论
   */
  private showComments(post: CommunityPost): void {
    router.pushUrl({
      url: 'pages/social/PostDetailPage',
      params: { postId: post.id }
    });
  }

  /**
   * 分享帖子
   */
  private async sharePost(post: CommunityPost): Promise<void> {
    try {
      await this.communityService.sharePost(post.id);
      post.shares++;
    } catch (error) {
      hilog.error(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, 
        `Failed to share post: ${error}`);
    }
  }

  /**
   * 显示帖子菜单
   */
  private showPostMenu(post: CommunityPost): void {
    // TODO: 显示帖子选项菜单
  }

  /**
   * 显示搜索页面
   */
  private showSearchPage(): void {
    router.pushUrl({ url: 'pages/social/SearchPage' });
  }

  /**
   * 处理通知点击
   */
  private async handleNotificationClick(notification: Notification): Promise<void> {
    try {
      if (!notification.isRead) {
        await this.communityService.markNotificationAsRead(notification.id);
        notification.isRead = true;
      }

      // 根据通知类型跳转到相应页面
      if (notification.actionUrl) {
        router.pushUrl({ url: notification.actionUrl });
      }
    } catch (error) {
      hilog.error(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, 
        `Failed to handle notification click: ${error}`);
    }
  }

  /**
   * 获取未读通知数量
   */
  private getUnreadCount(): number {
    return this.notifications.filter(n => !n.isRead).length;
  }

  /**
   * 格式化帖子时间
   */
  private formatPostTime(timestamp: string): string {
    try {
      const now = new Date();
      const postTime = new Date(timestamp);
      const diff = now.getTime() - postTime.getTime();
      
      const minutes = Math.floor(diff / (1000 * 60));
      const hours = Math.floor(diff / (1000 * 60 * 60));
      const days = Math.floor(diff / (1000 * 60 * 60 * 24));

      if (minutes < 1) return '刚刚';
      if (minutes < 60) return `${minutes}分钟前`;
      if (hours < 24) return `${hours}小时前`;
      if (days < 7) return `${days}天前`;
      
      return `${postTime.getMonth() + 1}月${postTime.getDate()}日`;
    } catch {
      return '';
    }
  }

  /**
   * 格式化活动时间
   */
  private formatEventTime(timestamp: string): string {
    try {
      const date = new Date(timestamp);
      return `${date.getMonth() + 1}月${date.getDate()}日 ${String(date.getHours()).padStart(2, '0')}:${String(date.getMinutes()).padStart(2, '0')}`;
    } catch {
      return '';
    }
  }

  /**
   * 格式化通知时间
   */
  private formatNotificationTime(timestamp: string): string {
    return this.formatPostTime(timestamp);
  }
}