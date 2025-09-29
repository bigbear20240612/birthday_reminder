/**
 * UI设计系统
 * 统一的设计规范和组件样式配置
 */

export class DesignSystem {
  // 颜色系统
  static readonly COLORS = {
    // 主题色
    primary: '#4ECDC4',
    primaryLight: '#7DD3C0',
    primaryDark: '#2BB0B0',

    // 辅助色
    secondary: '#FF6B6B',
    success: '#4CAF50',
    warning: '#FF9800',
    error: '#F44336',
    info: '#2196F3',

    // 中性色
    background: '#FAFAFA',
    surface: '#FFFFFF',
    surfaceVariant: '#F5F5F5',
    outline: '#E0E0E0',
    outlineVariant: '#F0F0F0',

    // 文字色
    onSurface: '#1C1B1F',
    onSurfaceVariant: '#49454F',
    onBackground: '#1C1B1F',

    // 状态色
    disabled: '#E0E0E0',
    disabledText: '#9E9E9E'
  };

  // 阴影系统
  static readonly SHADOWS = {
    elevation1: {
      radius: 2,
      color: 'rgba(0, 0, 0, 0.08)',
      offsetX: 0,
      offsetY: 1
    },
    elevation2: {
      radius: 4,
      color: 'rgba(0, 0, 0, 0.12)',
      offsetX: 0,
      offsetY: 2
    },
    elevation3: {
      radius: 8,
      color: 'rgba(0, 0, 0, 0.16)',
      offsetX: 0,
      offsetY: 4
    },
    elevation4: {
      radius: 12,
      color: 'rgba(0, 0, 0, 0.20)',
      offsetX: 0,
      offsetY: 6
    },
    primary: {
      radius: 8,
      color: 'rgba(78, 205, 196, 0.3)',
      offsetX: 0,
      offsetY: 4
    }
  };

  // 圆角系统
  static readonly RADIUS = {
    small: 4,
    medium: 8,
    large: 12,
    xlarge: 16,
    xxlarge: 24,
    round: 50
  };

  // 间距系统
  static readonly SPACING = {
    xs: 4,
    sm: 8,
    md: 12,
    lg: 16,
    xl: 20,
    xxl: 24,
    xxxl: 32
  };

  // 字体系统
  static readonly TYPOGRAPHY = {
    displayLarge: {
      fontSize: 57,
      fontWeight: 400,
      lineHeight: 64
    },
    displayMedium: {
      fontSize: 45,
      fontWeight: 400,
      lineHeight: 52
    },
    displaySmall: {
      fontSize: 36,
      fontWeight: 400,
      lineHeight: 44
    },
    headlineLarge: {
      fontSize: 32,
      fontWeight: 400,
      lineHeight: 40
    },
    headlineMedium: {
      fontSize: 28,
      fontWeight: 400,
      lineHeight: 36
    },
    headlineSmall: {
      fontSize: 24,
      fontWeight: 400,
      lineHeight: 32
    },
    titleLarge: {
      fontSize: 22,
      fontWeight: 500,
      lineHeight: 28
    },
    titleMedium: {
      fontSize: 16,
      fontWeight: 500,
      lineHeight: 24
    },
    titleSmall: {
      fontSize: 14,
      fontWeight: 500,
      lineHeight: 20
    },
    bodyLarge: {
      fontSize: 16,
      fontWeight: 400,
      lineHeight: 24
    },
    bodyMedium: {
      fontSize: 14,
      fontWeight: 400,
      lineHeight: 20
    },
    bodySmall: {
      fontSize: 12,
      fontWeight: 400,
      lineHeight: 16
    },
    labelLarge: {
      fontSize: 14,
      fontWeight: 500,
      lineHeight: 20
    },
    labelMedium: {
      fontSize: 12,
      fontWeight: 500,
      lineHeight: 16
    },
    labelSmall: {
      fontSize: 11,
      fontWeight: 500,
      lineHeight: 16
    }
  };

  // 动画系统
  static readonly ANIMATIONS = {
    duration: {
      short: 200,
      medium: 300,
      long: 500
    },
    curve: {
      standard: 'cubic-bezier(0.2, 0.0, 0, 1.0)',
      decelerated: 'cubic-bezier(0.0, 0.0, 0.2, 1.0)',
      accelerated: 'cubic-bezier(0.4, 0.0, 1.0, 1.0)'
    }
  };

  // 组件尺寸
  static readonly SIZES = {
    button: {
      small: { height: 32, paddingHorizontal: 12 },
      medium: { height: 40, paddingHorizontal: 16 },
      large: { height: 48, paddingHorizontal: 20 }
    },
    input: {
      small: { height: 32, paddingHorizontal: 12 },
      medium: { height: 40, paddingHorizontal: 16 },
      large: { height: 48, paddingHorizontal: 16 }
    },
    card: {
      small: { minHeight: 80, padding: 12 },
      medium: { minHeight: 120, padding: 16 },
      large: { minHeight: 160, padding: 20 }
    }
  };

  // 获取带透明度的颜色
  static withOpacity(color: string, opacity: number): string {
    // 简单的透明度处理，实际项目中可以使用更复杂的颜色处理库
    const alpha = Math.round(opacity * 255).toString(16).padStart(2, '0');
    return `${color}${alpha}`;
  }

  // 获取状态颜色
  static getStateColor(state: 'default' | 'hover' | 'pressed' | 'focused' | 'disabled', baseColor: string): string {
    switch (state) {
      case 'hover':
        return this.withOpacity(baseColor, 0.08);
      case 'pressed':
        return this.withOpacity(baseColor, 0.12);
      case 'focused':
        return this.withOpacity(baseColor, 0.12);
      case 'disabled':
        return this.COLORS.disabled;
      default:
        return baseColor;
    }
  }

  // 响应式尺寸
  static getResponsiveSize(baseSize: number, screenWidth: number): number {
    if (screenWidth < 360) {
      return baseSize * 0.9;
    } else if (screenWidth > 600) {
      return baseSize * 1.1;
    }
    return baseSize;
  }

  // 辅助功能支持
  static readonly ACCESSIBILITY = {
    minTouchTarget: 48,
    minContrastRatio: 4.5,
    animationDuration: {
      reducedMotion: 0,
      normal: 300
    }
  };
}