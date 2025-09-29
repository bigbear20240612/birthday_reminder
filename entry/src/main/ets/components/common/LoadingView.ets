/**
 * 通用加载视图组件
 * 提供统一的加载状态展示
 */

@Component
export struct LoadingView {
  @Prop message: string = '加载中...';
  @Prop sizeValue: number = 32;
  @Prop textColorStr: string = '#666666';
  @Prop backgroundColorStr: string = 'transparent';
  @Prop showBackground: boolean = false;

  build() {
    Column({ space: 16 }) {
      // 加载动画
      LoadingProgress()
        .width(this.sizeValue)
        .height(this.sizeValue)
        .color('#007AFF')
      
      // 加载文字
      Text(this.message)
        .fontSize(14)
        .fontColor(this.textColorStr)
        .textAlign(TextAlign.Center)
    }
    .width('100%')
    .height('100%')
    .justifyContent(FlexAlign.Center)
    .alignItems(HorizontalAlign.Center)
    .backgroundColor(this.showBackground ? this.backgroundColorStr : 'transparent')
  }
}

/**
 * 页面级加载视图
 */
@Component
export struct PageLoadingView {
  @Prop message: string = '页面加载中...';

  build() {
    Column() {
      LoadingView({ 
        message: this.message,
        sizeValue: 48,
        showBackground: true,
        backgroundColorStr: '#f5f5f5'
      })
    }
    .width('100%')
    .height('100%')
  }
}

/**
 * 列表加载更多组件
 */
@Component
export struct ListLoadingMore {
  @Prop loading: boolean = false;
  @Prop hasMore: boolean = true;
  @Prop loadingText: string = '加载更多...';
  @Prop noMoreText: string = '没有更多数据';

  build() {
    Row({ space: 12 }) {
      if (this.loading && this.hasMore) {
        LoadingProgress()
          .width('16vp')
          .height('16vp')
          .color('#007AFF')
        
        Text(this.loadingText)
          .fontSize(14)
          .fontColor('#666666')
      } else if (!this.hasMore) {
        Text(this.noMoreText)
          .fontSize(14)
          .fontColor('#999999')
      }
    }
    .width('100%')
    .height('48vp')
    .justifyContent(FlexAlign.Center)
    .alignItems(VerticalAlign.Center)
  }
}

/**
 * 按钮加载状态组件
 */
@Component
export struct LoadingButton {
  @Prop text: string = '确定';
  @Prop loadingText: string = '处理中...';
  @Prop loading: boolean = false;
  @Prop disabled: boolean = false;
  @Prop type: ButtonType = ButtonType.Capsule;
  @Prop backgroundColorStr: string = '#007AFF';
  @Prop fontColorStr: string = '#ffffff';
  @Prop widthValue: number | string = '100%';
  @Prop heightValue: number = 44;
  
  onButtonClick?: () => void;

  build() {
    Button({ type: this.type }) {
      Row({ space: 8 }) {
        if (this.loading) {
          LoadingProgress()
            .width('16vp')
            .height('16vp')
            .color(this.fontColorStr)
        }
        
        Text(this.loading ? this.loadingText : this.text)
          .fontSize(16)
          .fontColor(this.fontColorStr)
      }
    }
    .width(this.widthValue)
    .height(this.heightValue)
    .backgroundColor(this.disabled || this.loading ? '#cccccc' : this.backgroundColorStr)
    .enabled(!this.disabled && !this.loading)
    .onClick(() => {
      if (!this.loading && !this.disabled && this.onButtonClick) {
        this.onButtonClick();
      }
    })
  }
}