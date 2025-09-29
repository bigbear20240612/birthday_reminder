/**
 * 改进的按钮组件
 * 支持多种变体、状态和交互效果
 */

import { DesignSystem } from '../../common/design/DesignSystem';

export interface ButtonProps {
  text: string;
  variant?: 'filled' | 'outlined' | 'text' | 'tonal';
  size?: 'small' | 'medium' | 'large';
  disabled?: boolean;
  loading?: boolean;
  icon?: string;
  iconPosition?: 'left' | 'right';
  fullWidth?: boolean;
  onClick?: () => void;
}

@Component
export struct EnhancedButton {
  private text: string = '';
  private variant: 'filled' | 'outlined' | 'text' | 'tonal' = 'filled';
  private size: 'small' | 'medium' | 'large' = 'medium';
  private disabled: boolean = false;
  private loading: boolean = false;
  private icon?: string;
  private iconPosition: 'left' | 'right' = 'left';
  private fullWidth: boolean = false;
  private onClickCallback?: () => void;

  @State private isPressed: boolean = false;
  @State private isHovered: boolean = false;
  @State private isFocused: boolean = false;

  build() {
    Button() {
      Row({ space: DesignSystem.SPACING.sm }) {
        if (this.loading) {
          this.buildLoadingIndicator()
        } else {
          if (this.icon && this.iconPosition === 'left') {
            this.buildIcon()
          }

          Text(this.text)
            .fontSize(this.getTextStyle().fontSize)
            .fontWeight(this.getTextStyle().fontWeight)
            .fontColor(this.getTextColor())
            .textAlign(TextAlign.Center)

          if (this.icon && this.iconPosition === 'right') {
            this.buildIcon()
          }
        }
      }
      .width(this.fullWidth ? '100%' : undefined)
      .height(this.getButtonHeight())
      .justifyContent(FlexAlign.Center)
    }
    .width(this.fullWidth ? '100%' : undefined)
    .height(this.getButtonHeight())
    .padding(this.getButtonPadding())
    .backgroundColor(this.getBackgroundColor())
    .borderRadius(this.getBorderRadius())
    .border(this.getBorder())
    .shadow(this.getShadow())
    .enabled(!this.disabled && !this.loading)
    .opacity(this.getOpacity())
    .scale(this.getScale())
    .animation({
      duration: DesignSystem.ANIMATIONS.duration.short,
      curve: DesignSystem.ANIMATIONS.curve.standard
    })
    .onTouch((event) => {
      if (this.disabled || this.loading) return;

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
      if (this.disabled || this.loading) return;
      this.isHovered = isHover;
    })
    .onFocus(() => {
      if (this.disabled || this.loading) return;
      this.isFocused = true;
    })
    .onBlur(() => {
      this.isFocused = false;
    })
  }

  @Builder
  private buildIcon() {
    Text(this.icon)
      .fontSize(this.getIconSize())
      .fontColor(this.getTextColor())
  }

  @Builder
  private buildLoadingIndicator() {
    LoadingProgress()
      .width(this.getIconSize())
      .height(this.getIconSize())
      .color(this.getTextColor())
  }

  private getButtonHeight(): number {
    const sizeMap = {
      small: DesignSystem.SIZES.button.small.height,
      medium: DesignSystem.SIZES.button.medium.height,
      large: DesignSystem.SIZES.button.large.height
    };
    return sizeMap[this.size];
  }

  private getButtonPadding(): Padding {
    const sizeMap = {
      small: DesignSystem.SIZES.button.small.paddingHorizontal,
      medium: DesignSystem.SIZES.button.medium.paddingHorizontal,
      large: DesignSystem.SIZES.button.large.paddingHorizontal
    };

    const horizontalPadding = sizeMap[this.size];
    return {
      left: horizontalPadding,
      right: horizontalPadding,
      top: 0,
      bottom: 0
    };
  }

  private getTextStyle(): { fontSize: number; fontWeight: number } {
    const styleMap = {
      small: DesignSystem.TYPOGRAPHY.labelMedium,
      medium: DesignSystem.TYPOGRAPHY.labelLarge,
      large: DesignSystem.TYPOGRAPHY.titleMedium
    };
    return styleMap[this.size];
  }

  private getIconSize(): number {
    const sizeMap = {
      small: 16,
      medium: 18,
      large: 20
    };
    return sizeMap[this.size];
  }

  private getBorderRadius(): number {
    const radiusMap = {
      small: DesignSystem.RADIUS.small,
      medium: DesignSystem.RADIUS.medium,
      large: DesignSystem.RADIUS.large
    };
    return radiusMap[this.size];
  }

  private getBackgroundColor(): string {
    if (this.disabled) {
      return DesignSystem.COLORS.disabled;
    }

    let baseColor: string;
    switch (this.variant) {
      case 'filled':
        baseColor = DesignSystem.COLORS.primary;
        break;
      case 'tonal':
        baseColor = DesignSystem.withOpacity(DesignSystem.COLORS.primary, 0.12);
        break;
      case 'outlined':
      case 'text':
        baseColor = 'transparent';
        break;
      default:
        baseColor = DesignSystem.COLORS.primary;
    }

    if (this.isPressed) {
      return DesignSystem.getStateColor('pressed', baseColor);
    } else if (this.isHovered || this.isFocused) {
      return DesignSystem.getStateColor('hover', baseColor);
    }

    return baseColor;
  }

  private getTextColor(): string {
    if (this.disabled) {
      return DesignSystem.COLORS.disabledText;
    }

    switch (this.variant) {
      case 'filled':
        return DesignSystem.COLORS.surface;
      case 'outlined':
      case 'text':
      case 'tonal':
        return DesignSystem.COLORS.primary;
      default:
        return DesignSystem.COLORS.surface;
    }
  }

  private getBorder(): BorderOptions | undefined {
    if (this.variant === 'outlined') {
      return {
        width: 1,
        color: this.disabled ? DesignSystem.COLORS.disabled : DesignSystem.COLORS.primary,
        style: BorderStyle.Solid
      };
    }
    return undefined;
  }

  private getShadow(): ShadowOptions | undefined {
    if (this.variant === 'text' || this.variant === 'outlined') {
      return undefined;
    }

    if (this.disabled) {
      return undefined;
    }

    if (this.isHovered && !this.isPressed) {
      return DesignSystem.SHADOWS.elevation3;
    }

    return DesignSystem.SHADOWS.elevation2;
  }

  private getOpacity(): number {
    if (this.disabled) {
      return 0.6;
    }
    return 1.0;
  }

  private getScale(): ScaleOptions {
    if (this.isPressed) {
      return { x: 0.96, y: 0.96 };
    }
    return { x: 1.0, y: 1.0 };
  }

  // 链式调用方法
  text(value: string): EnhancedButton {
    this.text = value;
    return this;
  }

  variant(value: 'filled' | 'outlined' | 'text' | 'tonal'): EnhancedButton {
    this.variant = value;
    return this;
  }

  size(value: 'small' | 'medium' | 'large'): EnhancedButton {
    this.size = value;
    return this;
  }

  disabled(value: boolean): EnhancedButton {
    this.disabled = value;
    return this;
  }

  loading(value: boolean): EnhancedButton {
    this.loading = value;
    return this;
  }

  icon(value: string): EnhancedButton {
    this.icon = value;
    return this;
  }

  iconPosition(value: 'left' | 'right'): EnhancedButton {
    this.iconPosition = value;
    return this;
  }

  fullWidth(value: boolean): EnhancedButton {
    this.fullWidth = value;
    return this;
  }

  onClick(callback: () => void): EnhancedButton {
    this.onClickCallback = callback;
    return this;
  }
}