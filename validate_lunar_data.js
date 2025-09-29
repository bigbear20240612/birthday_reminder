/**
 * 验证2025年农历数据的准确性
 * 使用已知的准确日期点进行验证
 */

class LunarDataValidator {
  
  // 已知的准确日期点
  static ACCURATE_DATES = [
    // [公历年, 公历月, 公历日, 农历年, 农历月, 农历日, 说明]
    [2025, 1, 29, 2025, 1, 1, "2025年春节"],
    [2025, 2, 28, 2025, 2, 1, "2025年二月初一"],
    [2025, 3, 29, 2025, 3, 1, "2025年三月初一"],
    [2025, 4, 28, 2025, 4, 1, "2025年四月初一"],
    [2025, 5, 27, 2025, 5, 1, "2025年五月初一"],
    [2025, 6, 25, 2025, 6, 1, "2025年六月初一"],
    [2025, 7, 25, 2025, 7, 1, "2025年七月初一"],
    [2025, 8, 23, 2025, 8, 1, "2025年八月初一"],
    [2025, 9, 22, 2025, 9, 1, "2025年九月初一"],
    [2025, 10, 22, 2025, 10, 1, "2025年十月初一"],
    [2025, 11, 20, 2025, 11, 1, "2025年冬月初一"],
    [2025, 12, 20, 2025, 12, 1, "2025年腊月初一"],
    
    // 目标日期
    [2025, 9, 9, 2025, 7, 18, "2025年9月9日(目标)"],
  ];

  // 当前使用的农历年数据
  static CURRENT_LUNAR_DATA = {
    2023: { days: 354, leapMonth: 0 },
    2024: { days: 354, leapMonth: 0 },
    2025: { days: 385, leapMonth: 6 }, // 闰六月
    2026: { days: 354, leapMonth: 0 },
  };

  // 验证单个日期
  static validateDate(solarYear, solarMonth, solarDay, expectedLunarYear, expectedLunarMonth, expectedLunarDay, description) {
    console.log(`\n验证: ${description}`);
    console.log(`公历: ${solarYear}-${solarMonth}-${solarDay}`);
    console.log(`期望农历: ${expectedLunarYear}-${expectedLunarMonth}-${expectedLunarDay}`);
    
    // 计算与1900年1月31日的天数差
    const baseDate = new Date(1900, 0, 31);
    const solarDate = new Date(solarYear, solarMonth - 1, solarDay);
    
    let daysDiff = Math.floor((solarDate.getTime() - baseDate.getTime()) / (24 * 60 * 60 * 1000));
    
    console.log(`天数差: ${daysDiff}天`);
    
    // 计算农历年份
    let lunarYear = 1900;
    let remainingDays = daysDiff;
    
    while (remainingDays >= this.CURRENT_LUNAR_DATA[lunarYear]?.days || 354) {
      const yearDays = this.CURRENT_LUNAR_DATA[lunarYear]?.days || 354;
      if (remainingDays < yearDays) break;
      
      remainingDays -= yearDays;
      lunarYear++;
      
      if (lunarYear > 2030) break; // 防止无限循环
    }
    
    console.log(`计算农历年: ${lunarYear}年`);
    
    // 验证年份
    if (lunarYear !== expectedLunarYear) {
      console.log(`❌ 年份错误: 期望${expectedLunarYear}年，计算${lunarYear}年`);
      return false;
    }
    
    // 简化的月份计算（基于每月30天）
    const lunarMonth = Math.floor(remainingDays / 30) + 1;
    const lunarDay = (remainingDays % 30) + 1;
    
    console.log(`计算农历月日: ${lunarMonth}月${lunarDay}日`);
    
    // 验证月份和日期
    const monthDiff = Math.abs(lunarMonth - expectedLunarMonth);
    const dayDiff = Math.abs(lunarDay - expectedLunarDay);
    
    if (monthDiff <= 1 && dayDiff <= 2) {
      console.log(`✅ 基本正确 (误差: ${monthDiff}月${dayDiff}天)`);
      return true;
    } else {
      console.log(`❌ 误差较大: 月份差${monthDiff}，日期差${dayDiff}`);
      return false;
    }
  }

  // 验证2025年总天数
  static validate2025TotalDays() {
    console.log(`\n=== 验证2025年总天数 ===`);
    
    // 基于已知的2025年春节和2026年春节
    const spring2025 = new Date(2025, 0, 29); // 2025年1月29日
    const spring2026 = new Date(2026, 2, 17); // 2026年2月17日(预估)
    
    const daysBetween = Math.floor((spring2026.getTime() - spring2025.getTime()) / (24 * 60 * 60 * 1000));
    
    console.log(`2025年春节: ${spring2025.toLocaleDateString()}`);
    console.log(`2026年春节: ${spring2026.toLocaleDateString()}`);
    console.log(`间隔天数: ${daysBetween}天`);
    
    // 如果间隔384天，说明2025年有闰月
    // 如果间隔354天，说明2025年无闰月
    
    if (daysBetween >= 380) {
      console.log(`✅ 2025年有闰月，总天数约为${daysBetween}天`);
    } else if (daysBetween >= 350) {
      console.log(`✅ 2025年无闰月，总天数约为${daysBetween}天`);
    } else {
      console.log(`⚠️ 数据异常，间隔天数过少`);
    }
    
    return daysBetween;
  }

  // 计算从1900年到指定年份的总天数
  static calculateTotalDaysFrom1900(targetYear) {
    console.log(`\n=== 计算从1900年到${targetYear}年的总天数 ===`);
    
    let totalDays = 0;
    for (let year = 1900; year < targetYear; year++) {
      const yearData = this.CURRENT_LUNAR_DATA[year];
      if (yearData) {
        totalDays += yearData.days;
        console.log(`${year}年: ${yearData.days}天，累计: ${totalDays}天`);
      } else {
        // 使用默认值
        const defaultDays = 354;
        totalDays += defaultDays;
        console.log(`${year}年: ${defaultDays}天(默认)，累计: ${totalDays}天`);
      }
    }
    
    console.log(`总天数: ${totalDays}天`);
    
    // 计算对应的公历日期
    const baseDate = new Date(1900, 0, 31);
    const targetDate = new Date(baseDate.getTime() + totalDays * 24 * 60 * 60 * 1000);
    
    console.log(`对应公历日期: ${targetDate.getFullYear()}年${targetDate.getMonth() + 1}月${targetDate.getDate()}日`);
    
    return { totalDays, targetDate };
  }

  // 运行完整验证
  static runCompleteValidation() {
    console.log("=== 2025年农历数据验证 ===");
    
    // 验证2025年总天数
    const days2025 = this.validate2025TotalDays();
    
    // 计算从1900年到2025年的总天数
    const totalFrom1900 = this.calculateTotalDaysFrom1900(2025);
    
    // 验证关键日期
    console.log(`\n=== 验证关键日期 ===`);
    let correctCount = 0;
    let totalCount = 0;
    
    this.ACCURATE_DATES.forEach(([solarYear, solarMonth, solarDay, expectedLunarYear, expectedLunarMonth, expectedLunarDay, description]) => {
      if (solarYear === 2025) {
        const isCorrect = this.validateDate(solarYear, solarMonth, solarDay, expectedLunarYear, expectedLunarMonth, expectedLunarDay, description);
        if (isCorrect) correctCount++;
        totalCount++;
      }
    });
    
    console.log(`\n=== 验证结果 ===`);
    console.log(`2025年日期验证: ${correctCount}/${totalCount} 正确`);
    
    if (correctCount === totalCount) {
      console.log(`✅ 2025年农历数据验证通过`);
    } else {
      console.log(`⚠️ 2025年农历数据需要调整`);
    }
    
    return {
      days2025,
      totalFrom1900,
      validationRate: correctCount / totalCount
    };
  }
}

// 运行验证
LunarDataValidator.runCompleteValidation();