/**
 * 改进的卡片组件
 * 统一的卡片样式和交互效果
 */

import { DesignSystem } from '../../common/design/DesignSystem';

export interface CardProps {
  padding?: 'small' | 'medium' | 'large';
  elevation?: 1 | 2 | 3 | 4;
  variant?: 'filled' | 'outlined' | 'elevated';
  interactive?: boolean;
  disabled?: boolean;
  backgroundColor?: string;
  borderRadius?: 'small' | 'medium' | 'large' | 'xlarge';
}

@Component
export struct EnhancedCard {
  @Builder content: () => void = this.defaultContent;

  private padding: 'small' | 'medium' | 'large' = 'medium';
  private elevation: 1 | 2 | 3 | 4 = 2;
  private variant: 'filled' | 'outlined' | 'elevated' = 'filled';
  private interactive: boolean = false;
  private disabled: boolean = false;
  private backgroundColor: string = DesignSystem.COLORS.surface;
  private borderRadius: 'small' | 'medium' | 'large' | 'xlarge' = 'large';
  private onClickCallback?: () => void;

  @State private isPressed: boolean = false;
  @State private isHovered: boolean = false;

  build() {
    Column() {
      this.content()
    }
    .width('100%')
    .padding(this.getPadding())
    .backgroundColor(this.getBackgroundColor())
    .borderRadius(this.getBorderRadius())
    .border(this.getBorder())
    .shadow(this.getShadow())
    .scale(this.getScale())
    .opacity(this.disabled ? 0.6 : 1.0)
    .animation({
      duration: DesignSystem.ANIMATIONS.duration.short,
      curve: DesignSystem.ANIMATIONS.curve.standard
    })
    .onTouch((event) => {
      if (!this.interactive || this.disabled) return;

      if (event.type === TouchType.Down) {
        this.isPressed = true;
      } else if (event.type === TouchType.Up || event.type === TouchType.Cancel) {
        this.isPressed = false;
        if (event.type === TouchType.Up && this.onClickCallback) {
          this.onClickCallback();
        }
      }
    })
    .onHover((isHover) => {
      if (!this.interactive || this.disabled) return;
      this.isHovered = isHover;
    })
  }

  @Builder
  private defaultContent() {
    Text('Card Content')
      .fontSize(DesignSystem.TYPOGRAPHY.bodyMedium.fontSize)
      .fontColor(DesignSystem.COLORS.onSurface)
  }

  private getPadding(): Padding {
    const paddingMap = {
      small: DesignSystem.SIZES.card.small.padding,
      medium: DesignSystem.SIZES.card.medium.padding,
      large: DesignSystem.SIZES.card.large.padding
    };

    const value = paddingMap[this.padding];
    return {
      left: value,
      right: value,
      top: value,
      bottom: value
    };
  }

  private getBackgroundColor(): string {
    if (this.disabled) {
      return DesignSystem.COLORS.disabled;
    }

    if (this.interactive) {
      if (this.isPressed) {
        return DesignSystem.getStateColor('pressed', this.backgroundColor);
      } else if (this.isHovered) {
        return DesignSystem.getStateColor('hover', this.backgroundColor);
      }
    }

    return this.backgroundColor;
  }

  private getBorderRadius(): number {
    const radiusMap = {
      small: DesignSystem.RADIUS.small,
      medium: DesignSystem.RADIUS.medium,
      large: DesignSystem.RADIUS.large,
      xlarge: DesignSystem.RADIUS.xlarge
    };
    return radiusMap[this.borderRadius];
  }

  private getBorder(): BorderOptions | undefined {
    if (this.variant === 'outlined') {
      return {
        width: 1,
        color: DesignSystem.COLORS.outline,
        style: BorderStyle.Solid
      };
    }
    return undefined;
  }

  private getShadow(): ShadowOptions | undefined {
    if (this.variant === 'outlined') {
      return undefined;
    }

    const shadowMap = {
      1: DesignSystem.SHADOWS.elevation1,
      2: DesignSystem.SHADOWS.elevation2,
      3: DesignSystem.SHADOWS.elevation3,
      4: DesignSystem.SHADOWS.elevation4
    };

    const shadow = shadowMap[this.elevation];

    if (this.interactive && this.isHovered && !this.isPressed) {
      // 悬浮时增强阴影
      return {
        radius: shadow.radius + 2,
        color: shadow.color,
        offsetX: shadow.offsetX,
        offsetY: shadow.offsetY + 1
      };
    }

    return shadow;
  }

  private getScale(): ScaleOptions {
    if (this.interactive && this.isPressed) {
      return { x: 0.98, y: 0.98 };
    }
    return { x: 1.0, y: 1.0 };
  }

  // 链式调用方法
  padding(value: 'small' | 'medium' | 'large'): EnhancedCard {
    this.padding = value;
    return this;
  }

  elevation(value: 1 | 2 | 3 | 4): EnhancedCard {
    this.elevation = value;
    return this;
  }

  variant(value: 'filled' | 'outlined' | 'elevated'): EnhancedCard {
    this.variant = value;
    return this;
  }

  interactive(value: boolean): EnhancedCard {
    this.interactive = value;
    return this;
  }

  disabled(value: boolean): EnhancedCard {
    this.disabled = value;
    return this;
  }

  backgroundColor(value: string): EnhancedCard {
    this.backgroundColor = value;
    return this;
  }

  borderRadius(value: 'small' | 'medium' | 'large' | 'xlarge'): EnhancedCard {
    this.borderRadius = value;
    return this;
  }

  onClick(callback: () => void): EnhancedCard {
    this.onClickCallback = callback;
    return this;
  }
}