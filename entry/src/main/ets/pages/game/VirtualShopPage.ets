/**
 * 虚拟商店页面
 * 展示商店商品、购买道具、管理虚拟货币等功能
 */

import { router } from '@kit.ArkUI';
import { hilog } from '@kit.PerformanceAnalysisKit';
import { 
  VirtualEconomyService,
  CurrencyType,
  ItemType,
  ItemRarity,
  VirtualItem,
  ShopCategory,
  VirtualShop,
  UserWallet,
  SpecialOffer,
  DailyReward
} from '../../services/game/VirtualEconomyService';
import { LogConstants } from '../../common/constants/AppConstants';

@Entry
@Component
struct VirtualShopPage {
  @State private shop: VirtualShop | null = null;
  @State private wallet: UserWallet | null = null;
  @State private selectedCategory: string = 'featured';
  @State private isLoading: boolean = true;
  @State private showPurchaseDialog: boolean = false;
  @State private selectedItem: VirtualItem | null = null;
  @State private showDailyReward: boolean = false;
  @State private dailyReward: DailyReward | null = null;

  private economyService = VirtualEconomyService.getInstance();

  // 标签页选项
  private tabs = [
    { id: 'featured', name: '推荐', icon: 'star' },
    { id: 'themes', name: '主题', icon: 'theme' },
    { id: 'greetings', name: '祝福', icon: 'greeting' },
    { id: 'ar_assets', name: 'AR素材', icon: 'ar' },
    { id: 'boosters', name: '道具', icon: 'boost' },
    { id: 'daily', name: '每日', icon: 'calendar' }
  ];

  aboutToAppear() {
    this.loadShopData();
  }

  build() {
    Column() {
      // 标题栏
      this.buildHeader()
      
      // 货币状态栏
      this.buildCurrencyBar()
      
      // 标签栏
      this.buildTabBar()
      
      // 内容区域
      if (this.isLoading) {
        this.buildLoadingView()
      } else {
        this.buildContent()
      }
    }
    .width('100%')
    .height('100%')
    .backgroundColor($r('app.color.background_light'))
    .overlay(this.showPurchaseDialog ? this.buildPurchaseDialog() : null, { align: Alignment.Center })
    .overlay(this.showDailyReward ? this.buildDailyRewardDialog() : null, { align: Alignment.Center })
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

      Text('虚拟商店')
        .fontSize(20)
        .fontColor($r('app.color.text_primary'))
        .fontWeight(FontWeight.Medium)
        .layoutWeight(1)
        .textAlign(TextAlign.Center)
        .margin({ left: -44 })

      Button() {
        Image($r('app.media.ic_refresh'))
          .width('24vp')
          .height('24vp')
          .fillColor($r('app.color.text_primary'))
      }
      .type(ButtonType.Normal)
      .backgroundColor(Color.Transparent)
      .onClick(() => {
        this.refreshShop();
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
   * 构建货币状态栏
   */
  @Builder
  buildCurrencyBar() {
    Row({ space: 16 }) {
      // 银币
      this.buildCurrencyItem(
        CurrencyType.SILVER_COIN,
        this.wallet?.balances.get(CurrencyType.SILVER_COIN) || 0,
        '#C0C0C0',
        'ic_silver_coin'
      )
      
      // 金币
      this.buildCurrencyItem(
        CurrencyType.GOLD_COIN,
        this.wallet?.balances.get(CurrencyType.GOLD_COIN) || 0,
        '#FFD700',
        'ic_gold_coin'
      )
      
      // 钻石
      this.buildCurrencyItem(
        CurrencyType.DIAMOND,
        this.wallet?.balances.get(CurrencyType.DIAMOND) || 0,
        '#40E0D0',
        'ic_diamond'
      )

      Blank()

      // 充值按钮
      Button() {
        Row({ space: 4 }) {
          Image($r('app.media.ic_add'))
            .width('16vp')
            .height('16vp')
            .fillColor(Color.White)

          Text('充值')
            .fontSize(12)
            .fontColor(Color.White)
        }
      }
      .type(ButtonType.Normal)
      .backgroundColor($r('app.color.primary'))
      .height('32vp')
      .onClick(() => {
        this.showRechargeOptions();
      })
    }
    .width('100%')
    .padding(16)
    .backgroundColor(Color.White)
    .margin({ top: 1 })
  }

  /**
   * 构建货币项
   */
  @Builder
  buildCurrencyItem(type: CurrencyType, amount: number, color: string, icon: string) {
    Row({ space: 4 }) {
      Image($r(`app.media.${icon}`))
        .width('16vp')
        .height('16vp')
        .fillColor(color)

      Text(amount.toString())
        .fontSize(14)
        .fontColor($r('app.color.text_primary'))
        .fontWeight(FontWeight.Medium)
    }
  }

  /**
   * 构建标签栏
   */
  @Builder
  buildTabBar() {
    Scroll() {
      Row({ space: 0 }) {
        ForEach(this.tabs, (tab) => {
          Column({ space: 4 }) {
            Image($r(`app.media.ic_${tab.icon}`))
              .width('20vp')
              .height('20vp')
              .fillColor(this.selectedCategory === tab.id ? $r('app.color.primary') : $r('app.color.text_secondary'))

            Text(tab.name)
              .fontSize(10)
              .fontColor(this.selectedCategory === tab.id ? $r('app.color.primary') : $r('app.color.text_secondary'))
              .fontWeight(this.selectedCategory === tab.id ? FontWeight.Medium : FontWeight.Normal)

            if (this.selectedCategory === tab.id) {
              Divider()
                .width('20vp')
                .height('2vp')
                .color($r('app.color.primary'))
            }
          }
          .width('60vp')
          .height('60vp')
          .justifyContent(FlexAlign.Center)
          .onClick(() => {
            this.selectedCategory = tab.id;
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

  /**
   * 构建内容
   */
  @Builder
  buildContent() {
    Scroll() {
      Column({ space: 16 }) {
        switch (this.selectedCategory) {
          case 'featured':
            this.buildFeaturedSection();
            break;
          case 'daily':
            this.buildDailySection();
            break;
          default:
            this.buildCategorySection(this.selectedCategory);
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
   * 构建推荐区域
   */
  @Builder
  buildFeaturedSection() {
    Column({ space: 16 }) {
      // 精选商品
      if (this.shop?.featuredItems && this.shop.featuredItems.length > 0) {
        this.buildSectionHeader('精选商品', '为你精心挑选')
        Grid() {
          ForEach(this.shop.featuredItems, (item: VirtualItem) => {
            GridItem() {
              this.buildItemCard(item, false)
            }
          })
        }
        .columnsTemplate('1fr 1fr')
        .rowsGap(12)
        .columnsGap(12)
        .width('100%')
      }

      // 每日特价
      if (this.shop?.dailyDeals && this.shop.dailyDeals.length > 0) {
        this.buildSectionHeader('每日特价', '限时优惠，错过不再')
        Scroll() {
          Row({ space: 12 }) {
            ForEach(this.shop.dailyDeals, (item: VirtualItem) => {
              this.buildItemCard(item, true, true)
            })
          }
          .padding({ left: 0, right: 16 })
        }
        .scrollable(ScrollDirection.Horizontal)
        .scrollBar(BarState.Off)
        .width('100%')
      }

      // 特殊优惠
      if (this.shop?.specialOffers && this.shop.specialOffers.length > 0) {
        this.buildSectionHeader('特殊优惠', '限量发售')
        ForEach(this.shop.specialOffers, (offer: SpecialOffer) => {
          this.buildSpecialOfferCard(offer)
        })
      }
    }
    .width('100%')
  }

  /**
   * 构建每日区域
   */
  @Builder
  buildDailySection() {
    Column({ space: 16 }) {
      // 每日签到奖励
      this.buildDailyRewardCard()

      // 积分兑换
      this.buildPointsExchangeCard()

      // 每日特价商品
      if (this.shop?.dailyDeals && this.shop.dailyDeals.length > 0) {
        this.buildSectionHeader('今日特价', '每日更新')
        Grid() {
          ForEach(this.shop.dailyDeals, (item: VirtualItem) => {
            GridItem() {
              this.buildItemCard(item, false, true)
            }
          })
        }
        .columnsTemplate('1fr 1fr')
        .rowsGap(12)
        .columnsGap(12)
        .width('100%')
      }
    }
    .width('100%')
  }

  /**
   * 构建分类区域
   */
  @Builder
  buildCategorySection(categoryId: string) {
    const category = this.shop?.categories.find(c => c.id === categoryId);
    
    if (!category || !category.items || category.items.length === 0) {
      this.buildEmptyState('暂无商品');
      return;
    }

    Column({ space: 16 }) {
      this.buildSectionHeader(category.name, category.description)
      
      Grid() {
        ForEach(category.items, (item: VirtualItem) => {
          GridItem() {
            this.buildItemCard(item, false)
          }
        })
      }
      .columnsTemplate('1fr 1fr')
      .rowsGap(12)
      .columnsGap(12)
      .width('100%')
    }
    .width('100%')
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
   * 构建商品卡片
   */
  @Builder
  buildItemCard(item: VirtualItem, isHorizontal: boolean = false, isSpecial: boolean = false) {
    const isOwned = this.wallet?.items.some(i => i.id === item.id && i.isOwned) || false;

    Column({ space: 8 }) {
      // 商品图片
      Stack() {
        Image($r(`app.media.${item.icon}`))
          .width(isHorizontal ? 60 : '100%')
          .height(isHorizontal ? 60 : 80)
          .borderRadius(8)
          .objectFit(ImageFit.Cover)

        // 稀有度标识
        if (item.rarity !== ItemRarity.COMMON) {
          Text(this.getRarityText(item.rarity))
            .fontSize(8)
            .fontColor(Color.White)
            .padding({ left: 4, right: 4, top: 2, bottom: 2 })
            .backgroundColor(this.getRarityColor(item.rarity))
            .borderRadius(4)
            .position({ x: 4, y: 4 })
        }

        // 特价标识
        if (isSpecial) {
          Text('特价')
            .fontSize(8)
            .fontColor(Color.White)
            .padding({ left: 4, right: 4, top: 2, bottom: 2 })
            .backgroundColor('#FF5722')
            .borderRadius(4)
            .position({ x: 4, y: isHorizontal ? 20 : 24 })
        }

        // 已拥有标识
        if (isOwned) {
          Circle({ width: 20, height: 20 })
            .fill('#4CAF50')
            .position({ x: isHorizontal ? 40 : '80%', y: isHorizontal ? 4 : 4 })
            .overlay(
              Image($r('app.media.ic_check'))
                .width('12vp')
                .height('12vp')
                .fillColor(Color.White)
            )
        }
      }
      .width(isHorizontal ? 60 : '100%')

      // 商品信息
      Column({ space: 4 }) {
        Text(item.name)
          .fontSize(12)
          .fontColor($r('app.color.text_primary'))
          .fontWeight(FontWeight.Medium)
          .maxLines(1)
          .textOverflow({ overflow: TextOverflow.Ellipsis })
          .width('100%')

        Text(item.description)
          .fontSize(10)
          .fontColor($r('app.color.text_secondary'))
          .maxLines(2)
          .textOverflow({ overflow: TextOverflow.Ellipsis })
          .width('100%')

        // 价格
        this.buildPriceRow(item, isSpecial)

        // 购买按钮
        if (!isOwned) {
          Button(this.canAfford(item) ? '购买' : '余额不足')
            .type(ButtonType.Normal)
            .backgroundColor(this.canAfford(item) ? $r('app.color.primary') : $r('app.color.surface'))
            .fontColor(this.canAfford(item) ? Color.White : $r('app.color.text_secondary'))
            .fontSize(10)
            .height('28vp')
            .width('100%')
            .enabled(this.canAfford(item))
            .onClick(() => {
              this.showPurchaseConfirm(item);
            })
        } else {
          Button('已拥有')
            .type(ButtonType.Normal)
            .backgroundColor($r('app.color.success_light'))
            .fontColor($r('app.color.success'))
            .fontSize(10)
            .height('28vp')
            .width('100%')
            .enabled(false)
        }
      }
      .alignItems(HorizontalAlign.Start)
      .layoutWeight(1)
      .width('100%')
    }
    .width(isHorizontal ? 140 : '100%')
    .padding(12)
    .backgroundColor(Color.White)
    .borderRadius(12)
    .shadow({
      radius: 4,
      color: Color.Black,
      offsetX: 0,
      offsetY: 2
    })
    .alignItems(HorizontalAlign.Start)
  }

  /**
   * 构建价格行
   */
  @Builder
  buildPriceRow(item: VirtualItem, isSpecial: boolean) {
    Row({ space: 4 }) {
      ForEach(Array.from(item.price.entries()), ([currencyType, price]) => {
        Row({ space: 2 }) {
          Image($r(`app.media.ic_${this.getCurrencyIcon(currencyType)}`))
            .width('12vp')
            .height('12vp')
            .fillColor(this.getCurrencyColor(currencyType))

          Text(price.toString())
            .fontSize(10)
            .fontColor($r('app.color.text_primary'))
            .fontWeight(FontWeight.Medium)
            .decoration({ type: isSpecial ? TextDecorationType.LineThrough : TextDecorationType.None })

          if (isSpecial) {
            Text(`${Math.floor(price * 0.8)}`)
              .fontSize(10)
              .fontColor('#FF5722')
              .fontWeight(FontWeight.Bold)
          }
        }
      })

      Blank()
    }
    .width('100%')
  }

  /**
   * 构建每日奖励卡片
   */
  @Builder
  buildDailyRewardCard() {
    const today = new Date().toDateString();
    const canClaim = this.wallet?.lastDailyRewardClaim !== today;

    Column({ space: 12 }) {
      Row() {
        Image($r('app.media.ic_gift'))
          .width('24vp')
          .height('24vp')
          .fillColor($r('app.color.primary'))

        Text('每日签到奖励')
          .fontSize(16)
          .fontColor($r('app.color.text_primary'))
          .fontWeight(FontWeight.Medium)
          .layoutWeight(1)

        if (canClaim) {
          Text('可领取')
            .fontSize(10)
            .fontColor($r('app.color.success'))
            .padding({ left: 8, right: 8, top: 4, bottom: 4 })
            .backgroundColor($r('app.color.success_light'))
            .borderRadius(8)
        }
      }
      .width('100%')

      Text('每日签到可获得银币奖励，连续签到奖励翻倍！')
        .fontSize(12)
        .fontColor($r('app.color.text_secondary'))
        .width('100%')

      Button(canClaim ? '立即签到' : '今日已签到')
        .type(ButtonType.Normal)
        .backgroundColor(canClaim ? $r('app.color.primary') : $r('app.color.surface'))
        .fontColor(canClaim ? Color.White : $r('app.color.text_secondary'))
        .fontSize(14)
        .height('40vp')
        .width('100%')
        .enabled(canClaim)
        .onClick(() => {
          this.claimDailyReward();
        })
    }
    .width('100%')
    .padding(16)
    .backgroundColor(Color.White)
    .borderRadius(12)
    .alignItems(HorizontalAlign.Start)
  }

  /**
   * 构建积分兑换卡片
   */
  @Builder
  buildPointsExchangeCard() {
    Column({ space: 12 }) {
      Row() {
        Image($r('app.media.ic_exchange'))
          .width('24vp')
          .height('24vp')
          .fillColor($r('app.color.primary'))

        Text('积分兑换')
          .fontSize(16)
          .fontColor($r('app.color.text_primary'))
          .fontWeight(FontWeight.Medium)
          .layoutWeight(1)
      }
      .width('100%')

      Text('2积分 = 1银币')
        .fontSize(12)
        .fontColor($r('app.color.text_secondary'))
        .width('100%')

      Row({ space: 12 }) {
        Button('兑换100银币')
          .type(ButtonType.Normal)
          .backgroundColor($r('app.color.primary'))
          .fontColor(Color.White)
          .fontSize(12)
          .layoutWeight(1)
          .onClick(() => {
            this.exchangePoints(200, CurrencyType.SILVER_COIN);
          })

        Button('兑换10金币')
          .type(ButtonType.Normal)
          .backgroundColor('#FFD700')
          .fontColor(Color.White)
          .fontSize(12)
          .layoutWeight(1)
          .onClick(() => {
            this.exchangePoints(2000, CurrencyType.GOLD_COIN);
          })
      }
      .width('100%')
    }
    .width('100%')
    .padding(16)
    .backgroundColor(Color.White)
    .borderRadius(12)
    .alignItems(HorizontalAlign.Start)
  }

  /**
   * 构建特殊优惠卡片
   */
  @Builder
  buildSpecialOfferCard(offer: SpecialOffer) {
    Column({ space: 12 }) {
      Row() {
        Text(offer.title)
          .fontSize(16)
          .fontColor($r('app.color.text_primary'))
          .fontWeight(FontWeight.Bold)
          .layoutWeight(1)

        Text(`-${offer.discountPercentage}%`)
          .fontSize(14)
          .fontColor(Color.White)
          .fontWeight(FontWeight.Bold)
          .padding({ left: 8, right: 8, top: 4, bottom: 4 })
          .backgroundColor('#FF5722')
          .borderRadius(8)
      }
      .width('100%')

      Text(offer.description)
        .fontSize(12)
        .fontColor($r('app.color.text_secondary'))
        .width('100%')

      Row() {
        Text('限量:')
          .fontSize(10)
          .fontColor($r('app.color.text_secondary'))

        Text(`${offer.purchaseCount}/${offer.maxPurchases}`)
          .fontSize(10)
          .fontColor($r('app.color.primary'))
          .fontWeight(FontWeight.Medium)

        Blank()

        Text(`剩余: ${this.getTimeRemaining(offer.endTime)}`)
          .fontSize(10)
          .fontColor($r('app.color.error'))
      }
      .width('100%')

      Button('立即购买')
        .type(ButtonType.Normal)
        .backgroundColor($r('app.color.primary'))
        .fontColor(Color.White)
        .fontSize(14)
        .height('40vp')
        .width('100%')
        .enabled(offer.purchaseCount < offer.maxPurchases)
    }
    .width('100%')
    .padding(16)
    .backgroundColor('#FFF3E0')
    .borderRadius(12)
    .borderWidth(2)
    .borderColor('#FF9800')
    .alignItems(HorizontalAlign.Start)
  }

  /**
   * 构建购买确认对话框
   */
  @Builder
  buildPurchaseDialog() {
    if (!this.selectedItem) return;

    Column({ space: 20 }) {
      Text('确认购买')
        .fontSize(18)
        .fontColor($r('app.color.text_primary'))
        .fontWeight(FontWeight.Bold)

      Column({ space: 12 }) {
        Image($r(`app.media.${this.selectedItem.icon}`))
          .width('60vp')
          .height('60vp')
          .borderRadius(8)

        Text(this.selectedItem.name)
          .fontSize(16)
          .fontColor($r('app.color.text_primary'))
          .fontWeight(FontWeight.Medium)

        Text(this.selectedItem.description)
          .fontSize(12)
          .fontColor($r('app.color.text_secondary'))
          .textAlign(TextAlign.Center)

        // 价格显示
        Column({ space: 4 }) {
          Text('价格:')
            .fontSize(12)
            .fontColor($r('app.color.text_secondary'))

          ForEach(Array.from(this.selectedItem.price.entries()), ([currencyType, price]) => {
            Row({ space: 4 }) {
              Image($r(`app.media.ic_${this.getCurrencyIcon(currencyType)}`))
                .width('16vp')
                .height('16vp')
                .fillColor(this.getCurrencyColor(currencyType))

              Text(`${price}`)
                .fontSize(14)
                .fontColor($r('app.color.text_primary'))
                .fontWeight(FontWeight.Bold)
            }
            .justifyContent(FlexAlign.Center)
          })
        }
        .alignItems(HorizontalAlign.Center)
      }
      .alignItems(HorizontalAlign.Center)

      Row({ space: 12 }) {
        Button('取消')
          .type(ButtonType.Normal)
          .backgroundColor($r('app.color.surface'))
          .fontColor($r('app.color.text_primary'))
          .layoutWeight(1)
          .onClick(() => {
            this.showPurchaseDialog = false;
            this.selectedItem = null;
          })

        Button('确认购买')
          .type(ButtonType.Normal)
          .backgroundColor($r('app.color.primary'))
          .fontColor(Color.White)
          .layoutWeight(1)
          .onClick(() => {
            this.purchaseItem();
          })
      }
      .width('100%')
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
   * 构建每日奖励对话框
   */
  @Builder
  buildDailyRewardDialog() {
    if (!this.dailyReward) return;

    Column({ space: 20 }) {
      Text('签到成功！')
        .fontSize(18)
        .fontColor($r('app.color.text_primary'))
        .fontWeight(FontWeight.Bold)

      Column({ space: 12 }) {
        Image($r('app.media.ic_gift'))
          .width('80vp')
          .height('80vp')
          .fillColor($r('app.color.primary'))

        Text(`第${this.dailyReward.day}天`)
          .fontSize(16)
          .fontColor($r('app.color.text_primary'))
          .fontWeight(FontWeight.Medium)

        Row({ space: 4 }) {
          Image($r('app.media.ic_silver_coin'))
            .width('24vp')
            .height('24vp')
            .fillColor('#C0C0C0')

          Text(`+${this.dailyReward.amount * (this.dailyReward.bonusMultiplier || 1)}`)
            .fontSize(20)
            .fontColor($r('app.color.primary'))
            .fontWeight(FontWeight.Bold)
        }
        .justifyContent(FlexAlign.Center)

        if (this.dailyReward.bonusMultiplier && this.dailyReward.bonusMultiplier > 1) {
          Text(`双倍奖励！`)
            .fontSize(12)
            .fontColor($r('app.color.success'))
            .fontWeight(FontWeight.Bold)
        }
      }
      .alignItems(HorizontalAlign.Center)

      Button('太棒了！')
        .type(ButtonType.Normal)
        .backgroundColor($r('app.color.primary'))
        .fontColor(Color.White)
        .width('100%')
        .onClick(() => {
          this.showDailyReward = false;
          this.dailyReward = null;
        })
    }
    .width('260vp')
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
  buildEmptyState(message: string) {
    Column({ space: 16 }) {
      Image($r('app.media.ic_empty'))
        .width('80vp')
        .height('80vp')
        .fillColor($r('app.color.text_secondary'))
        .opacity(0.5)

      Text(message)
        .fontSize(14)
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
   * 加载商店数据
   */
  private async loadShopData(): Promise<void> {
    try {
      this.isLoading = true;
      this.shop = this.economyService.getShop();
      this.wallet = this.economyService.getUserWallet();
      this.isLoading = false;
    } catch (error) {
      this.isLoading = false;
      hilog.error(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, 
        `Failed to load shop data: ${error}`);
    }
  }

  /**
   * 刷新商店
   */
  private async refreshShop(): Promise<void> {
    try {
      await this.economyService.refreshShop();
      await this.loadShopData();
      hilog.info(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, 'Shop refreshed');
    } catch (error) {
      hilog.error(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, 
        `Failed to refresh shop: ${error}`);
    }
  }

  /**
   * 显示购买确认
   */
  private showPurchaseConfirm(item: VirtualItem): void {
    this.selectedItem = item;
    this.showPurchaseDialog = true;
  }

  /**
   * 购买商品
   */
  private async purchaseItem(): Promise<void> {
    try {
      if (!this.selectedItem) return;

      const success = await this.economyService.purchaseItem(this.selectedItem.id);
      if (success) {
        // 重新加载数据
        await this.loadShopData();
        hilog.info(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, 
          `Item purchased: ${this.selectedItem.name}`);
      }

      this.showPurchaseDialog = false;
      this.selectedItem = null;
    } catch (error) {
      hilog.error(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, 
        `Failed to purchase item: ${error}`);
    }
  }

  /**
   * 领取每日奖励
   */
  private async claimDailyReward(): Promise<void> {
    try {
      const reward = await this.economyService.claimDailyReward();
      if (reward) {
        this.dailyReward = reward;
        this.showDailyReward = true;
        await this.loadShopData();
      }
    } catch (error) {
      hilog.error(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, 
        `Failed to claim daily reward: ${error}`);
    }
  }

  /**
   * 积分兑换
   */
  private async exchangePoints(points: number, currency: CurrencyType): Promise<void> {
    try {
      const success = await this.economyService.convertPointsToCurrency(points, currency);
      if (success) {
        await this.loadShopData();
        hilog.info(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, 
          `Points exchanged: ${points} -> ${currency}`);
      }
    } catch (error) {
      hilog.error(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, 
        `Failed to exchange points: ${error}`);
    }
  }

  /**
   * 检查是否能够购买
   */
  private canAfford(item: VirtualItem): boolean {
    if (!this.wallet) return false;

    for (const [currencyType, price] of item.price.entries()) {
      const balance = this.wallet.balances.get(currencyType) || 0;
      if (balance < price) {
        return false;
      }
    }

    return true;
  }

  /**
   * 显示充值选项
   */
  private showRechargeOptions(): void {
    // TODO: 实现充值界面
    hilog.info(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, 'Show recharge options');
  }

  /**
   * 获取稀有度文本
   */
  private getRarityText(rarity: ItemRarity): string {
    switch (rarity) {
      case ItemRarity.UNCOMMON:
        return '罕见';
      case ItemRarity.RARE:
        return '稀有';
      case ItemRarity.EPIC:
        return '史诗';
      case ItemRarity.LEGENDARY:
        return '传说';
      case ItemRarity.MYTHICAL:
        return '神话';
      default:
        return '';
    }
  }

  /**
   * 获取稀有度颜色
   */
  private getRarityColor(rarity: ItemRarity): string {
    switch (rarity) {
      case ItemRarity.UNCOMMON:
        return '#4CAF50';
      case ItemRarity.RARE:
        return '#2196F3';
      case ItemRarity.EPIC:
        return '#9C27B0';
      case ItemRarity.LEGENDARY:
        return '#FF9800';
      case ItemRarity.MYTHICAL:
        return '#F44336';
      default:
        return '#9E9E9E';
    }
  }

  /**
   * 获取货币图标
   */
  private getCurrencyIcon(currencyType: CurrencyType): string {
    switch (currencyType) {
      case CurrencyType.SILVER_COIN:
        return 'silver_coin';
      case CurrencyType.GOLD_COIN:
        return 'gold_coin';
      case CurrencyType.DIAMOND:
        return 'diamond';
      case CurrencyType.ENERGY:
        return 'energy';
      default:
        return 'coin';
    }
  }

  /**
   * 获取货币颜色
   */
  private getCurrencyColor(currencyType: CurrencyType): string {
    switch (currencyType) {
      case CurrencyType.SILVER_COIN:
        return '#C0C0C0';
      case CurrencyType.GOLD_COIN:
        return '#FFD700';
      case CurrencyType.DIAMOND:
        return '#40E0D0';
      case CurrencyType.ENERGY:
        return '#4CAF50';
      default:
        return '#9E9E9E';
    }
  }

  /**
   * 获取剩余时间
   */
  private getTimeRemaining(endTime: string): string {
    const now = new Date().getTime();
    const end = new Date(endTime).getTime();
    const diff = end - now;

    if (diff <= 0) {
      return '已结束';
    }

    const hours = Math.floor(diff / (1000 * 60 * 60));
    const minutes = Math.floor((diff % (1000 * 60 * 60)) / (1000 * 60));

    return `${hours}小时${minutes}分钟`;
  }
}