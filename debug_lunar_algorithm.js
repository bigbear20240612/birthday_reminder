/**
 * 农历算法调试工具
 * 分析2025年9月9日的计算过程
 */

class LunarAlgorithmDebugger {
  
  static debug2025_9_9() {
    console.log("=== 调试2025年9月9日农历计算 ===");
    console.log("期望结果: 2025年七月十八");
    console.log("实际显示: 2026年四月十四");
    
    // 逐步计算
    const solarYear = 2025;
    const solarMonth = 9;
    const solarDay = 9;
    
    console.log(`\n输入: ${solarYear}年${solarMonth}月${solarDay}日`);
    
    // 1. 计算与1900年1月31日的天数差
    let totalDays = 0;
    
    // 计算基准年份到目标年份的天数
    for (let year = 1900; year < solarYear; year++) {
      const isLeap = this.isLeapYear(year);
      const days = isLeap ? 366 : 365;
      totalDays += days;
      console.log(`${year}年${isLeap ? '闰年' : '平年'}: ${days}天, 累计: ${totalDays}天`);
    }
    
    // 计算当年内基准月份到目标月份的天数
    for (let month = 1; month < solarMonth; month++) {
      const days = this.getSolarMonthDays(solarYear, month);
      totalDays += days;
      console.log(`${solarYear}年${month}月: ${days}天, 累计: ${totalDays}天`);
    }
    
    // 计算当月天数差
    totalDays += solarDay - 31;
    console.log(`${solarYear}年${solarMonth}月1-31日: ${solarDay - 31}天, 最终累计: ${totalDays}天`);
    
    console.log(`\n总天数差: ${totalDays}天`);
    
    // 2. 从1900年开始累加农历年天数
    let lunarYear = 1900;
    let remainingDays = totalDays;
    
    console.log(`\n--- 农历年累加过程 ---`);
    while (remainingDays >= this.getLunarYearDays(lunarYear)) {
      const yearDays = this.getLunarYearDays(lunarYear);
      console.log(`${lunarYear}年有${yearDays}天，剩余${remainingDays}天`);
      remainingDays -= yearDays;
      lunarYear++;
    }
    
    console.log(`最终农历年: ${lunarYear}年，剩余天数: ${remainingDays}天`);
    
    // 3. 计算农历月
    let lunarMonth = 1;
    let isLeapMonth = false;
    const leapMonth = this.getLeapMonth(lunarYear);
    
    console.log(`\n--- 农历月计算过程 ---`);
    console.log(`${lunarYear}年闰月: ${leapMonth > 0 ? leapMonth + '月' : '无'}`);
    
    while (remainingDays > 0) {
      let monthDays = 0;
      
      // 检查是否为闰月
      if (lunarMonth === leapMonth && !isLeapMonth) {
        monthDays = this.getLeapMonthDays(lunarYear);
        console.log(`闰${lunarMonth}月有${monthDays}天，剩余${remainingDays}天`);
        if (remainingDays < monthDays) {
          isLeapMonth = true;
          break;
        }
        remainingDays -= monthDays;
        isLeapMonth = true;
        continue;
      }
      
      // 正常月份
      monthDays = this.getLunarMonthDays(lunarYear, lunarMonth);
      console.log(`${lunarMonth}月有${monthDays}天，剩余${remainingDays}天`);
      if (remainingDays < monthDays) {
        break;
      }
      remainingDays -= monthDays;
      lunarMonth++;
      
      // 重置闰月标志
      if (isLeapMonth && lunarMonth > leapMonth) {
        isLeapMonth = false;
      }
    }
    
    const lunarDay = remainingDays + 1;
    
    console.log(`\n--- 最终结果 ---`);
    console.log(`农历: ${lunarYear}年${lunarMonth}月${lunarDay}日`);
    console.log(`闰月: ${isLeapMonth ? '是' : '否'}`);
    
    // 验证数据
    console.log(`\n--- 数据验证 ---`);
    console.log(`2025年总天数: ${this.getLunarYearDays(2025)}`);
    console.log(`2025年闰月: ${this.getLeapMonth(2025)}`);
    console.log(`2026年总天数: ${this.getLunarYearDays(2026)}`);
    console.log(`2026年闰月: ${this.getLeapMonth(2026)}`);
    
    return {
      lunarYear,
      lunarMonth,
      lunarDay,
      isLeapMonth,
      totalDays,
      remainingDays
    };
  }
  
  static isLeapYear(year) {
    return (year % 4 === 0 && year % 100 !== 0) || (year % 400 === 0);
  }
  
  static getSolarMonthDays(year, month) {
    const solarMonth = [31, 28, 31, 30, 31, 30, 31, 31, 30, 31, 30, 31];
    if (month === 2 && this.isLeapYear(year)) {
      return 29;
    }
    return solarMonth[month - 1];
  }
  
  static getLunarYearDays(lunarYear) {
    // 简化版本，直接返回关键年份的数据
    const yearDays = {
      2025: 385, // 有闰六月
      2026: 354,
      2024: 355,
      2023: 354
    };
    return yearDays[lunarYear] || 354;
  }
  
  static getLeapMonth(lunarYear) {
    // 简化版本，直接返回关键年份的闰月
    const leapMonths = {
      2025: 6, // 闰六月
      2026: 0,
      2024: 0,
      2023: 0
    };
    return leapMonths[lunarYear] || 0;
  }
  
  static getLeapMonthDays(lunarYear) {
    const leapMonth = this.getLeapMonth(lunarYear);
    if (leapMonth > 0) {
      return 30; // 闰月通常30天
    }
    return 0;
  }
  
  static getLunarMonthDays(lunarYear, lunarMonth) {
    if (lunarMonth < 1 || lunarMonth > 12) {
      return 0;
    }
    // 简化版本，假设每月30天
    return 30;
  }
}

// 运行调试
LunarAlgorithmDebugger.debug2025_9_9();