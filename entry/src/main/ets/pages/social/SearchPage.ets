/**
 * 社区搜索页面
 * 提供内容搜索、用户搜索、话题搜索等功能
 */

import { router } from '@kit.ArkUI';
import { hilog } from '@kit.PerformanceAnalysisKit';
import { 
  CommunityService,
  CommunityPost,
  CommunityTopic,
  UserProfile
} from '../../services/social/CommunityService';
import { LogConstants } from '../../common/constants/AppConstants';

/**
 * 搜索类型枚举
 */
export enum SearchType {
  ALL = 'all',
  POSTS = 'posts',
  TOPICS = 'topics',
  USERS = 'users'
}

/**
 * 搜索结果接口
 */
export interface SearchResult {
  posts: CommunityPost[];
  topics: CommunityTopic[];
  users: UserProfile[];
  total: number;
}

@Entry
@Component
struct SearchPage {
  @State private searchQuery: string = '';
  @State private selectedType: SearchType = SearchType.ALL;
  @State private searchResults: SearchResult = {
    posts: [],
    topics: [],
    users: [],
    total: 0
  };
  @State private isSearching: boolean = false;
  @State private hasSearched: boolean = false;
  @State private recentSearches: string[] = [];
  @State private popularSearches: string[] = [];

  private communityService = CommunityService.getInstance();

  // 搜索类型选项
  private searchTypes = [
    { type: SearchType.ALL, label: '全部', icon: 'search' },
    { type: SearchType.POSTS, label: '帖子', icon: 'post' },
    { type: SearchType.TOPICS, label: '话题', icon: 'topic' },
    { type: SearchType.USERS, label: '用户', icon: 'user' }
  ];

  aboutToAppear() {
    this.loadSearchData();
  }

  build() {
    Column() {
      // 搜索栏
      this.buildSearchBar()
      
      // 搜索类型选择
      this.buildSearchTypes()
      
      // 内容区域
      if (!this.hasSearched) {
        this.buildSearchSuggestions()
      } else if (this.isSearching) {
        this.buildSearchingView()
      } else if (this.searchResults.total === 0) {
        this.buildEmptyResults()
      } else {
        this.buildSearchResults()
      }
    }
    .width('100%')
    .height('100%')
    .backgroundColor($r('app.color.background_light'))
  }

  /**
   * 构建搜索栏
   */
  @Builder
  buildSearchBar() {
    Row({ space: 12 }) {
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

      Row({ space: 8 }) {
        Image($r('app.media.ic_search'))
          .width('20vp')
          .height('20vp')
          .fillColor($r('app.color.text_secondary'))

        TextInput({ 
          placeholder: '搜索帖子、话题、用户...', 
          text: this.searchQuery 
        })
          .layoutWeight(1)
          .backgroundColor(Color.Transparent)
          .border({ width: 0 })
          .onChange((value: string) => {
            this.searchQuery = value;
          })
          .onSubmit(() => {
            this.performSearch();
          })

        if (this.searchQuery.length > 0) {
          Button() {
            Image($r('app.media.ic_close'))
              .width('16vp')
              .height('16vp')
              .fillColor($r('app.color.text_secondary'))
          }
          .type(ButtonType.Normal)
          .backgroundColor(Color.Transparent)
          .onClick(() => {
            this.searchQuery = '';
          })
        }
      }
      .layoutWeight(1)
      .height('40vp')
      .padding({ left: 12, right: 12 })
      .backgroundColor($r('app.color.surface'))
      .borderRadius(20)

      Button('搜索')
        .type(ButtonType.Normal)
        .backgroundColor($r('app.color.primary'))
        .fontColor(Color.White)
        .fontSize(14)
        .enabled(this.searchQuery.trim().length > 0)
        .onClick(() => {
          this.performSearch();
        })
    }
    .width('100%')
    .height('56vp')
    .padding({ left: 16, right: 16 })
    .alignItems(VerticalAlign.Center)
    .backgroundColor(Color.White)
  }

  /**
   * 构建搜索类型选择
   */
  @Builder
  buildSearchTypes() {
    if (this.hasSearched) {
      Scroll() {
        Row({ space: 0 }) {
          ForEach(this.searchTypes, (type) => {
            Column({ space: 4 }) {
              Row({ space: 4 }) {
                Image($r(`app.media.ic_${type.icon}`))
                  .width('16vp')
                  .height('16vp')
                  .fillColor(this.selectedType === type.type ? $r('app.color.primary') : $r('app.color.text_secondary'))

                Text(type.label)
                  .fontSize(12)
                  .fontColor(this.selectedType === type.type ? $r('app.color.primary') : $r('app.color.text_secondary'))
                  .fontWeight(this.selectedType === type.type ? FontWeight.Medium : FontWeight.Normal)

                Text(this.getTypeCount(type.type).toString())
                  .fontSize(10)
                  .fontColor(this.selectedType === type.type ? $r('app.color.primary') : $r('app.color.text_secondary'))
                  .padding({ left: 4, right: 4, top: 2, bottom: 2 })
                  .backgroundColor(this.selectedType === type.type ? $r('app.color.primary_background') : $r('app.color.surface'))
                  .borderRadius(8)
              }

              if (this.selectedType === type.type) {
                Divider()
                  .width('40vp')
                  .height('2vp')
                  .color($r('app.color.primary'))
              }
            }
            .width('80vp')
            .height('50vp')
            .justifyContent(FlexAlign.Center)
            .onClick(() => {
              this.selectedType = type.type;
            })
          })
        }
        .padding({ left: 8, right: 8 })
      }
      .scrollable(ScrollDirection.Horizontal)
      .scrollBar(BarState.Off)
      .width('100%')
      .backgroundColor(Color.White)
      .margin({ top: 1 })
    }
  }

  /**
   * 构建搜索建议
   */
  @Builder
  buildSearchSuggestions() {
    Scroll() {
      Column({ space: 24 }) {
        // 最近搜索
        if (this.recentSearches.length > 0) {
          Column({ space: 12 }) {
            Row() {
              Text('最近搜索')
                .fontSize(16)
                .fontColor($r('app.color.text_primary'))
                .fontWeight(FontWeight.Medium)

              Blank()

              Button() {
                Image($r('app.media.ic_delete'))
                  .width('16vp')
                  .height('16vp')
                  .fillColor($r('app.color.text_secondary'))
              }
              .type(ButtonType.Normal)
              .backgroundColor(Color.Transparent)
              .onClick(() => {
                this.clearRecentSearches();
              })
            }
            .width('100%')

            Flex({ wrap: FlexWrap.Wrap }) {
              ForEach(this.recentSearches, (search: string) => {
                Text(search)
                  .fontSize(12)
                  .fontColor($r('app.color.text_primary'))
                  .padding({ left: 12, right: 12, top: 6, bottom: 6 })
                  .backgroundColor($r('app.color.surface'))
                  .borderRadius(16)
                  .margin({ right: 8, bottom: 8 })
                  .onClick(() => {
                    this.searchQuery = search;
                    this.performSearch();
                  })
              })
            }
            .width('100%')
          }
          .width('100%')
          .alignItems(HorizontalAlign.Start)
        }

        // 热门搜索
        Column({ space: 12 }) {
          Text('热门搜索')
            .fontSize(16)
            .fontColor($r('app.color.text_primary'))
            .fontWeight(FontWeight.Medium)
            .width('100%')

          Flex({ wrap: FlexWrap.Wrap }) {
            ForEach(this.popularSearches, (search: string, index: number) => {
              Row({ space: 4 }) {
                Text(`${index + 1}`)
                  .fontSize(10)
                  .fontColor(index < 3 ? Color.White : $r('app.color.text_secondary'))
                  .width('16vp')
                  .height('16vp')
                  .textAlign(TextAlign.Center)
                  .backgroundColor(index < 3 ? $r('app.color.primary') : $r('app.color.surface'))
                  .borderRadius(8)

                Text(search)
                  .fontSize(12)
                  .fontColor($r('app.color.text_primary'))
              }
              .padding({ left: 8, right: 12, top: 6, bottom: 6 })
              .backgroundColor($r('app.color.surface'))
              .borderRadius(16)
              .margin({ right: 8, bottom: 8 })
              .onClick(() => {
                this.searchQuery = search;
                this.performSearch();
              })
            })
          }
          .width('100%')
        }
        .width('100%')
        .alignItems(HorizontalAlign.Start)

        // 搜索提示
        Column({ space: 8 }) {
          Text('搜索提示')
            .fontSize(16)
            .fontColor($r('app.color.text_primary'))
            .fontWeight(FontWeight.Medium)
            .width('100%')

          Column({ space: 8 }) {
            this.buildSearchTip('使用 #标签 搜索相关话题')
            this.buildSearchTip('使用 @用户名 搜索特定用户')
            this.buildSearchTip('搜索生日祝福、节日庆祝等内容')
          }
          .width('100%')
        }
        .width('100%')
        .alignItems(HorizontalAlign.Start)
      }
      .width('100%')
      .padding(16)
    }
    .layoutWeight(1)
    .scrollable(ScrollDirection.Vertical)
    .scrollBar(BarState.Auto)
  }

  /**
   * 构建搜索提示项
   */
  @Builder
  buildSearchTip(tip: string) {
    Row({ space: 8 }) {
      Image($r('app.media.ic_lightbulb'))
        .width('16vp')
        .height('16vp')
        .fillColor($r('app.color.warning'))

      Text(tip)
        .fontSize(12)
        .fontColor($r('app.color.text_secondary'))
        .layoutWeight(1)
    }
    .width('100%')
  }

  /**
   * 构建搜索中视图
   */
  @Builder
  buildSearchingView() {
    Column({ space: 16 }) {
      LoadingProgress()
        .width('40vp')
        .height('40vp')
        .color($r('app.color.primary'))

      Text('搜索中...')
        .fontSize(14)
        .fontColor($r('app.color.text_secondary'))
    }
    .layoutWeight(1)
    .width('100%')
    .justifyContent(FlexAlign.Center)
    .alignItems(HorizontalAlign.Center)
  }

  /**
   * 构建空结果
   */
  @Builder
  buildEmptyResults() {
    Column({ space: 16 }) {
      Image($r('app.media.ic_search_empty'))
        .width('80vp')
        .height('80vp')
        .fillColor($r('app.color.text_secondary'))
        .opacity(0.5)

      Text('未找到相关结果')
        .fontSize(16)
        .fontColor($r('app.color.text_secondary'))

      Text('尝试使用不同的关键词或检查拼写')
        .fontSize(12)
        .fontColor($r('app.color.text_secondary'))
        .textAlign(TextAlign.Center)

      Button('重新搜索')
        .type(ButtonType.Normal)
        .backgroundColor($r('app.color.primary'))
        .fontColor(Color.White)
        .onClick(() => {
          this.hasSearched = false;
          this.searchQuery = '';
        })
    }
    .layoutWeight(1)
    .width('100%')
    .justifyContent(FlexAlign.Center)
    .alignItems(HorizontalAlign.Center)
    .padding(40)
  }

  /**
   * 构建搜索结果
   */
  @Builder
  buildSearchResults() {
    Scroll() {
      Column({ space: 16 }) {
        // 结果统计
        Text(`找到 ${this.searchResults.total} 个相关结果`)
          .fontSize(14)
          .fontColor($r('app.color.text_secondary'))
          .width('100%')
          .padding({ left: 16, right: 16 })

        switch (this.selectedType) {
          case SearchType.ALL:
            this.buildAllResults();
            break;
          case SearchType.POSTS:
            this.buildPostResults();
            break;
          case SearchType.TOPICS:
            this.buildTopicResults();
            break;
          case SearchType.USERS:
            this.buildUserResults();
            break;
        }
      }
      .width('100%')
    }
    .layoutWeight(1)
    .scrollable(ScrollDirection.Vertical)
    .scrollBar(BarState.Auto)
  }

  /**
   * 构建全部结果
   */
  @Builder
  buildAllResults() {
    Column({ space: 16 }) {
      // 帖子结果
      if (this.searchResults.posts.length > 0) {
        this.buildResultSection('帖子', this.searchResults.posts.length, () => {
          this.selectedType = SearchType.POSTS;
        });

        ForEach(this.searchResults.posts.slice(0, 3), (post: CommunityPost) => {
          this.buildPostItem(post)
        })
      }

      // 话题结果
      if (this.searchResults.topics.length > 0) {
        this.buildResultSection('话题', this.searchResults.topics.length, () => {
          this.selectedType = SearchType.TOPICS;
        });

        ForEach(this.searchResults.topics.slice(0, 3), (topic: CommunityTopic) => {
          this.buildTopicItem(topic)
        })
      }

      // 用户结果
      if (this.searchResults.users.length > 0) {
        this.buildResultSection('用户', this.searchResults.users.length, () => {
          this.selectedType = SearchType.USERS;
        });

        ForEach(this.searchResults.users.slice(0, 3), (user: UserProfile) => {
          this.buildUserItem(user)
        })
      }
    }
    .width('100%')
  }

  /**
   * 构建帖子结果
   */
  @Builder
  buildPostResults() {
    Column({ space: 8 }) {
      ForEach(this.searchResults.posts, (post: CommunityPost) => {
        this.buildPostItem(post)
      })
    }
    .width('100%')
    .padding({ left: 16, right: 16 })
  }

  /**
   * 构建话题结果
   */
  @Builder
  buildTopicResults() {
    Column({ space: 8 }) {
      ForEach(this.searchResults.topics, (topic: CommunityTopic) => {
        this.buildTopicItem(topic)
      })
    }
    .width('100%')
    .padding({ left: 16, right: 16 })
  }

  /**
   * 构建用户结果
   */
  @Builder
  buildUserResults() {
    Column({ space: 8 }) {
      ForEach(this.searchResults.users, (user: UserProfile) => {
        this.buildUserItem(user)
      })
    }
    .width('100%')
    .padding({ left: 16, right: 16 })
  }

  /**
   * 构建结果区域标题
   */
  @Builder
  buildResultSection(title: string, count: number, onViewAll?: () => void) {
    Row() {
      Text(`${title} (${count})`)
        .fontSize(16)
        .fontColor($r('app.color.text_primary'))
        .fontWeight(FontWeight.Medium)

      Blank()

      if (onViewAll && count > 3) {
        Button('查看全部')
          .type(ButtonType.Normal)
          .backgroundColor(Color.Transparent)
          .fontColor($r('app.color.primary'))
          .fontSize(12)
          .onClick(onViewAll)
      }
    }
    .width('100%')
    .padding({ left: 16, right: 16 })
  }

  /**
   * 构建帖子项
   */
  @Builder
  buildPostItem(post: CommunityPost) {
    Column({ space: 8 }) {
      Row({ space: 8 }) {
        Circle({ width: 32, height: 32 })
          .fill($r('app.color.primary'))
          .overlay(
            Text(post.author.displayName.charAt(0))
              .fontSize(12)
              .fontColor(Color.White)
              .fontWeight(FontWeight.Bold)
          )

        Column({ space: 2 }) {
          Text(post.author.displayName)
            .fontSize(12)
            .fontColor($r('app.color.text_primary'))
            .fontWeight(FontWeight.Medium)

          Text(this.formatTime(post.createdAt))
            .fontSize(10)
            .fontColor($r('app.color.text_secondary'))
        }
        .alignItems(HorizontalAlign.Start)
        .layoutWeight(1)
      }
      .width('100%')

      if (post.title) {
        Text(post.title)
          .fontSize(14)
          .fontColor($r('app.color.text_primary'))
          .fontWeight(FontWeight.Medium)
          .maxLines(1)
          .textOverflow({ overflow: TextOverflow.Ellipsis })
          .width('100%')
      }

      Text(this.highlightSearchText(post.content, this.searchQuery))
        .fontSize(12)
        .fontColor($r('app.color.text_secondary'))
        .maxLines(2)
        .textOverflow({ overflow: TextOverflow.Ellipsis })
        .width('100%')

      Row({ space: 16 }) {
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
    .padding(12)
    .backgroundColor(Color.White)
    .borderRadius(8)
    .alignItems(HorizontalAlign.Start)
    .onClick(() => {
      this.navigateToPost(post.id);
    })
  }

  /**
   * 构建话题项
   */
  @Builder
  buildTopicItem(topic: CommunityTopic) {
    Row({ space: 12 }) {
      Circle({ width: 40, height: 40 })
        .fill(topic.color)
        .overlay(
          Image($r(`app.media.ic_${topic.icon}`))
            .width('20vp')
            .height('20vp')
            .fillColor(Color.White)
        )

      Column({ space: 4 }) {
        Text(this.highlightSearchText(topic.name, this.searchQuery))
          .fontSize(14)
          .fontColor($r('app.color.text_primary'))
          .fontWeight(FontWeight.Medium)
          .width('100%')

        Text(topic.description)
          .fontSize(12)
          .fontColor($r('app.color.text_secondary'))
          .maxLines(1)
          .textOverflow({ overflow: TextOverflow.Ellipsis })
          .width('100%')

        Text(`${topic.postCount} 帖子 · ${topic.followerCount} 关注`)
          .fontSize(10)
          .fontColor($r('app.color.text_secondary'))
      }
      .alignItems(HorizontalAlign.Start)
      .layoutWeight(1)

      Button(topic.isFollowing ? '已关注' : '关注')
        .type(ButtonType.Normal)
        .backgroundColor(topic.isFollowing ? $r('app.color.surface') : $r('app.color.primary'))
        .fontColor(topic.isFollowing ? $r('app.color.text_primary') : Color.White)
        .fontSize(10)
        .height('28vp')
        .onClick(() => {
          this.toggleFollowTopic(topic);
        })
    }
    .width('100%')
    .padding(12)
    .backgroundColor(Color.White)
    .borderRadius(8)
    .alignItems(VerticalAlign.Center)
    .onClick(() => {
      this.navigateToTopic(topic.id);
    })
  }

  /**
   * 构建用户项
   */
  @Builder
  buildUserItem(user: UserProfile) {
    Row({ space: 12 }) {
      if (user.avatar) {
        Image(user.avatar)
          .width('40vp')
          .height('40vp')
          .borderRadius(20)
      } else {
        Circle({ width: 40, height: 40 })
          .fill($r('app.color.primary'))
          .overlay(
            Text(user.displayName.charAt(0))
              .fontSize(16)
              .fontColor(Color.White)
              .fontWeight(FontWeight.Bold)
          )
      }

      Column({ space: 4 }) {
        Row({ space: 4 }) {
          Text(this.highlightSearchText(user.displayName, this.searchQuery))
            .fontSize(14)
            .fontColor($r('app.color.text_primary'))
            .fontWeight(FontWeight.Medium)

          if (user.isVerified) {
            Image($r('app.media.ic_verified'))
              .width('16vp')
              .height('16vp')
              .fillColor($r('app.color.primary'))
          }
        }

        if (user.bio) {
          Text(user.bio)
            .fontSize(12)
            .fontColor($r('app.color.text_secondary'))
            .maxLines(1)
            .textOverflow({ overflow: TextOverflow.Ellipsis })
            .width('100%')
        }

        Text(`${user.statistics.totalPosts} 帖子 · ${user.statistics.totalFollowers} 关注者`)
          .fontSize(10)
          .fontColor($r('app.color.text_secondary'))
      }
      .alignItems(HorizontalAlign.Start)
      .layoutWeight(1)

      Button('关注')
        .type(ButtonType.Normal)
        .backgroundColor($r('app.color.primary'))
        .fontColor(Color.White)
        .fontSize(10)
        .height('28vp')
        .onClick(() => {
          this.followUser(user.id);
        })
    }
    .width('100%')
    .padding(12)
    .backgroundColor(Color.White)
    .borderRadius(8)
    .alignItems(VerticalAlign.Center)
    .onClick(() => {
      this.navigateToUser(user.id);
    })
  }

  // 私有方法

  /**
   * 加载搜索数据
   */
  private async loadSearchData(): Promise<void> {
    try {
      // 加载最近搜索记录
      this.recentSearches = ['生日祝福', '蛋糕制作', '朋友聚会'];
      
      // 加载热门搜索
      this.popularSearches = [
        '生日祝福', 
        '生日蛋糕', 
        '生日派对', 
        '儿童生日', 
        '成人礼', 
        '周年庆典',
        '节日庆祝',
        '家庭聚会'
      ];
    } catch (error) {
      hilog.error(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, 
        `Failed to load search data: ${error}`);
    }
  }

  /**
   * 执行搜索
   */
  private async performSearch(): Promise<void> {
    try {
      if (!this.searchQuery.trim()) return;

      this.isSearching = true;
      this.hasSearched = true;

      // 添加到最近搜索
      this.addToRecentSearches(this.searchQuery.trim());

      // TODO: 调用真实的搜索API
      // 这里使用模拟数据
      await this.mockSearch();

      this.isSearching = false;
    } catch (error) {
      this.isSearching = false;
      hilog.error(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, 
        `Failed to perform search: ${error}`);
    }
  }

  /**
   * 模拟搜索
   */
  private async mockSearch(): Promise<void> {
    // 模拟搜索延迟
    await new Promise(resolve => setTimeout(resolve, 1000));

    const posts = await this.communityService.getCommunityPosts();
    const topics = await this.communityService.getCommunityTopics();

    // 模拟搜索结果过滤
    const filteredPosts = posts.filter(post => 
      post.title?.toLowerCase().includes(this.searchQuery.toLowerCase()) ||
      post.content.toLowerCase().includes(this.searchQuery.toLowerCase()) ||
      post.tags.some(tag => tag.toLowerCase().includes(this.searchQuery.toLowerCase()))
    );

    const filteredTopics = topics.filter(topic =>
      topic.name.toLowerCase().includes(this.searchQuery.toLowerCase()) ||
      topic.description.toLowerCase().includes(this.searchQuery.toLowerCase())
    );

    const filteredUsers = []; // 模拟空用户结果

    this.searchResults = {
      posts: filteredPosts,
      topics: filteredTopics,
      users: filteredUsers,
      total: filteredPosts.length + filteredTopics.length + filteredUsers.length
    };
  }

  /**
   * 获取类型数量
   */
  private getTypeCount(type: SearchType): number {
    switch (type) {
      case SearchType.ALL:
        return this.searchResults.total;
      case SearchType.POSTS:
        return this.searchResults.posts.length;
      case SearchType.TOPICS:
        return this.searchResults.topics.length;
      case SearchType.USERS:
        return this.searchResults.users.length;
      default:
        return 0;
    }
  }

  /**
   * 添加到最近搜索
   */
  private addToRecentSearches(query: string): void {
    // 移除重复项
    this.recentSearches = this.recentSearches.filter(item => item !== query);
    
    // 添加到开头
    this.recentSearches.unshift(query);
    
    // 限制数量
    if (this.recentSearches.length > 10) {
      this.recentSearches = this.recentSearches.slice(0, 10);
    }
  }

  /**
   * 清除最近搜索
   */
  private clearRecentSearches(): void {
    this.recentSearches = [];
  }

  /**
   * 高亮搜索文本
   */
  private highlightSearchText(text: string, query: string): string {
    if (!query.trim()) return text;
    
    // TODO: 实现高亮显示逻辑
    // 这里简单返回原文本
    return text;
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
   * 关注用户
   */
  private async followUser(userId: string): Promise<void> {
    try {
      await this.communityService.followUser(userId);
    } catch (error) {
      hilog.error(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, 
        `Failed to follow user: ${error}`);
    }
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
   * 导航到话题页面
   */
  private navigateToTopic(topicId: string): void {
    // TODO: 实现话题页面导航
    hilog.info(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, `Navigate to topic: ${topicId}`);
  }

  /**
   * 导航到用户页面
   */
  private navigateToUser(userId: string): void {
    // TODO: 实现用户页面导航
    hilog.info(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, `Navigate to user: ${userId}`);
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