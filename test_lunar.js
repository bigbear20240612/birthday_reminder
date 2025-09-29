/**
 * 农历计算测试脚本
 * 用于验证2025年9月9日的农历计算结果
 */

// 模拟LunarCalendar类的核心方法
class LunarCalendarTest {
  // 农历数据（简化版，只包含2025年附近的数据）
  static LUNAR_INFO = [
    0x04bd8, 0x04ae0, 0x0a570, 0x054d5, 0x0d260, 0x0d950, 0x16554, 0x056a0, 0x09ad0, 0x055d2,
    0x04ae0, 0x0a5b6, 0x0a4d0, 0x0d250, 0x1d255, 0x0b540, 0x0d6a0, 0x0ada2, 0x095b0, 0x14977,
    0x04970, 0x0a4b0, 0x0b4b5, 0x06a50, 0x06d40, 0x1ab54, 0x02b60, 0x09570, 0x052f2, 0x04970,
    0x06566, 0x0d4a0, 0x0ea50, 0x16a95, 0x05ad0, 0x02b60, 0x186e3, 0x092e0, 0x1c8d7, 0x0c950,
    0x0d4a0, 0x1d8a6, 0x0b550, 0x056a0, 0x1a5b4, 0x025d0, 0x092d0, 0x0d2b2, 0x0a950, 0x0b557,
    0x06ca0, 0x0b550, 0x15355, 0x04da0, 0x0a5b0, 0x14573, 0x052b0, 0x0a9a8, 0x0e950, 0x06aa0,
    0x0aea6, 0x0ab50, 0x04b60, 0x0aae4, 0x0a570, 0x05260, 0x0f263, 0x0d950, 0x05b57, 0x056a0,
    0x096d0, 0x04dd5, 0x04ad0, 0x0a4d0, 0x0d4d4, 0x0d250, 0x0d558, 0x0b540, 0x0b6a0, 0x195a6,
    0x095b0, 0x049b0, 0x0a974, 0x0a4b0, 0x0b27a, 0x06a50, 0x06d40, 0x0af46, 0x0ab60, 0x09570,
    0x04af5, 0x04970, 0x064b0, 0x074a3, 0x0ea50, 0x06b58, 0x055c0, 0x0ab60, 0x096d5, 0x092e0,
    0x0c960, 0x0d954, 0x0d4a0, 0x0da50, 0x07552, 0x056a0, 0x0abb7, 0x025d0, 0x092d0, 0x0cab5,
    0x0a950, 0x0b4a0, 0x0baa4, 0x0ad50, 0x055d9, 0x04ba0, 0x0a5b0, 0x15176, 0x052b0, 0x0a930,
    0x07954, 0x06aa0, 0x0ad50, 0x05b52, 0x04b60, 0x0a6e6, 0x0a4e0, 0x0d260, 0x0ea65, 0x0d530,
    0x05aa0, 0x076a3, 0x096d0, 0x04bd7, 0x04ad0, 0x0a4d0, 0x1d0b6, 0x0d250, 0x0d520, 0x0dd45,
    0x0b5a0, 0x056d0, 0x055b2, 0x049b0, 0x0a577, 0x0a4b0, 0x0aa50, 0x1b255, 0x06d20, 0x0ada0,
    0x14b63, 0x09370, 0x049f8, 0x04970, 0x064b0, 0x168a6, 0x0ea50, 0x06b20, 0x1a6c4, 0x0aae0,
    0x0a2e0, 0x0d2e3, 0x0c960, 0x0d557, 0x0d4a0, 0x0da50, 0x05d55, 0x056a0, 0x0a6d0, 0x055d4,
    0x052d0, 0x0a9b8, 0x0a950, 0x0b4a0, 0x0b6a6, 0x0ad50, 0x055a0, 0x0aba4, 0x0a5b0, 0x052b0,
    0x0b273, 0x06930, 0x07337, 0x06aa0, 0x0ad50, 0x14b55, 0x04b60, 0x0a570, 0x054e4, 0x0d160,
    0x0e968, 0x0d520, 0x0daa0, 0x16aa6, 0x056d0, 0x04ae0, 0x0a9d4, 0x0a2d0, 0x0d150, 0x0f252,
    0x0d520
  ];

  // 农历月份名称
  static LUNAR_MONTHS = [
    "正月", "二月", "三月", "四月", "五月", "六月",
    "七月", "八月", "九月", "十月", "冬月", "腊月"
  ];

  // 农历日期名称
  static LUNAR_DAYS = [
    "初一", "初二", "初三", "初四", "初五", "初六", "初七", "初八", "初九", "初十",
    "十一", "十二", "十三", "十四", "十五", "十六", "十七", "十八", "十九", "二十",
    "廿一", "廿二", "廿三", "廿四", "廿五", "廿六", "廿七", "廿八", "廿九", "三十"
  ];

  // 公历每月天数
  static SOLAR_MONTH = [31, 28, 31, 30, 31, 30, 31, 31, 30, 31, 30, 31];

  static isLeapYear(year) {
    return (year % 4 === 0 && year % 100 !== 0) || (year % 400 === 0);
  }

  static getSolarMonthDays(year, month) {
    if (month === 2 && this.isLeapYear(year)) {
      return 29;
    }
    return this.SOLAR_MONTH[month - 1];
  }

  static getLunarYearInfo(lunarYear) {
    if (lunarYear < 1900 || lunarYear > 2100) {
      throw new Error('农历年份超出支持范围(1900-2100)');
    }
    return this.LUNAR_INFO[lunarYear - 1900];
  }

  static getLeapMonth(lunarYear) {
    const yearInfo = this.getLunarYearInfo(lunarYear);
    return (yearInfo >> 16) & 0x0f;
  }

  static getLeapMonthDays(lunarYear) {
    const leapMonth = this.getLeapMonth(lunarYear);
    if (leapMonth > 0) {
      const yearInfo = this.getLunarYearInfo(lunarYear);
      return (yearInfo & (0x10000 >> leapMonth)) ? 30 : 29;
    }
    return 0;
  }

  static getLunarMonthDays(lunarYear, lunarMonth) {
    if (lunarMonth < 1 || lunarMonth > 12) {
      return 0;
    }
    const yearInfo = this.getLunarYearInfo(lunarYear);
    return (yearInfo & (0x8000 >> (lunarMonth - 1))) ? 30 : 29;
  }

  static getLunarYearDays(lunarYear) {
    let sum = 348;
    const yearInfo = this.getLunarYearInfo(lunarYear);
    
    for (let i = 0x8000; i > 0x8; i >>= 1) {
      sum += (yearInfo & i) ? 1 : 0;
    }
    
    return sum + this.getLeapMonthDays(lunarYear);
  }

  static getLunarYearCn(lunarYear) {
    const yearStr = lunarYear.toString();
    const cnNumbers = ["〇", "一", "二", "三", "四", "五", "六", "七", "八", "九"];
    let result = "";
    
    for (let i = 0; i < yearStr.length; i++) {
      result += cnNumbers[parseInt(yearStr[i])];
    }
    
    return result + "年";
  }

  static getLunarMonthCn(lunarMonth, isLeapMonth) {
    const prefix = isLeapMonth ? "闰" : "";
    return prefix + this.LUNAR_MONTHS[lunarMonth - 1];
  }

  static getLunarDayCn(lunarDay) {
    return this.LUNAR_DAYS[lunarDay - 1];
  }

  static solarToLunar(solarYear, solarMonth, solarDay) {
    // 基准日期：1900年1月31日是农历1900年正月初一
    const BASE_YEAR = 1900;
    const BASE_MONTH = 1;
    const BASE_DAY = 31;
    
    // 计算与基准日期的天数差
    let totalDays = 0;
    
    // 计算基准年份到目标年份的天数
    for (let year = BASE_YEAR; year < solarYear; year++) {
      totalDays += this.isLeapYear(year) ? 366 : 365;
    }
    
    // 计算当年内基准月份到目标月份的天数
    for (let month = BASE_MONTH; month < solarMonth; month++) {
      totalDays += this.getSolarMonthDays(solarYear, month);
    }
    
    // 计算当月天数差
    totalDays += solarDay - BASE_DAY;
    
    // 如果总天数为负，说明在基准日期之前
    if (totalDays < 0) {
      return {
        year: 1899,
        month: 12,
        day: solarDay + 31, // 简化处理
        isLeapMonth: false,
        yearCn: "一八九九年",
        monthCn: "腊月",
        dayCn: this.getLunarDayCn(solarDay + 31)
      };
    }
    
    // 从1900年开始累加农历年天数
    let lunarYear = BASE_YEAR;
    let remainingDays = totalDays;
    
    // 调试：显示累加过程
    console.log(`\n=== 农历年累加过程调试 ===`);
    console.log(`开始天数: ${remainingDays}`);
    
    while (remainingDays >= this.getLunarYearDays(lunarYear)) {
      const yearDays = this.getLunarYearDays(lunarYear);
      console.log(`${lunarYear}年农历天数: ${yearDays}, 剩余天数: ${remainingDays}`);
      remainingDays -= yearDays;
      lunarYear++;
    }
    
    console.log(`最终农历年: ${lunarYear}, 剩余天数: ${remainingDays}`);
    
    // 计算农历月
    let lunarMonth = 1;
    let isLeapMonth = false;
    const leapMonth = this.getLeapMonth(lunarYear);
    
    while (remainingDays > 0) {
      let monthDays = 0;
      
      // 检查是否为闰月
      if (lunarMonth === leapMonth && !isLeapMonth) {
        monthDays = this.getLeapMonthDays(lunarYear);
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
    
    return {
      year: lunarYear,
      month: lunarMonth,
      day: lunarDay,
      isLeapMonth: isLeapMonth,
      yearCn: this.getLunarYearCn(lunarYear),
      monthCn: this.getLunarMonthCn(lunarMonth, isLeapMonth),
      dayCn: this.getLunarDayCn(lunarDay)
    };
  }

  static test2025_9_9() {
    console.log("=== 测试2025年9月9日农历计算 ===");
    
    // 检查2025年农历数据
    console.log("=== 2025年农历数据解析 ===");
    const year2025Info = this.getLunarYearInfo(2025);
    console.log(`2025年农历数据: 0x${year2025Info.toString(16).toUpperCase()}`);
    console.log(`二进制: ${year2025Info.toString(2).padStart(32, '0')}`);
    
    const leapMonth = this.getLeapMonth(2025);
    const leapMonthDays = this.getLeapMonthDays(2025);
    console.log(`2025年闰月: ${leapMonth > 0 ? leapMonth + '月' : '无'}`);
    console.log(`2025年闰月天数: ${leapMonthDays}`);
    
    // 检查各月份天数
    console.log("\n=== 2025年农历各月份天数 ===");
    for (let month = 1; month <= 12; month++) {
      const days = this.getLunarMonthDays(2025, month);
      console.log(`${month}月: ${days}天`);
    }
    
    const totalDays = this.getLunarYearDays(2025);
    console.log(`2025年农历总天数: ${totalDays}`);
    
    // 测试基准日期计算
    console.log("\n=== 基准日期计算测试 ===");
    const baseDays = this.calculateDaysFromBase(2025, 9, 9);
    console.log(`2025年9月9日距离1900年1月31日的天数: ${baseDays}`);
    
    // 测试2025年9月9日
    const result = this.solarToLunar(2025, 9, 9);
    
    console.log(`公历: 2025年9月9日`);
    console.log(`农历: ${result.yearCn}${result.monthCn}${result.dayCn}`);
    console.log(`是否闰月: ${result.isLeapMonth}`);
    console.log(`农历数字: ${result.year}年${result.month}月${result.day}日`);
    
    // 测试其他关键日期
    console.log("\n=== 其他关键日期测试 ===");
    
    const testDates = [
      [2025, 1, 1],
      [2025, 2, 12], // 春节
      [2025, 6, 1],
      [2025, 12, 31]
    ];
    
    testDates.forEach(([year, month, day]) => {
      const dateResult = this.solarToLunar(year, month, day);
      console.log(`${year}年${month}月${day}日 -> ${dateResult.yearCn}${dateResult.monthCn}${dateResult.dayCn}`);
    });
    
    // 验证结果
    console.log("\n=== 验证结果 ===");
    if (result.year === 2025 && result.month === 7 && result.day === 18) {
      console.log("✅ 2025年9月9日农历计算正确：七月十八");
    } else {
      console.log("❌ 2025年9月9日农历计算错误");
      console.log(`期望: 2025年七月十八`);
      console.log(`实际: ${result.yearCn}${result.monthCn}${result.dayCn}`);
    }
  }

  static calculateDaysFromBase(solarYear, solarMonth, solarDay) {
    // 计算与1900年1月31日的天数差
    let totalDays = 0;
    
    // 计算基准年份到目标年份的天数
    for (let year = 1900; year < solarYear; year++) {
      totalDays += this.isLeapYear(year) ? 366 : 365;
    }
    
    // 计算当年内基准月份到目标月份的天数
    for (let month = 1; month < solarMonth; month++) {
      totalDays += this.getSolarMonthDays(solarYear, month);
    }
    
    // 计算当月天数差
    totalDays += solarDay - 31;
    
    return totalDays;
  }

  // 验证基准日期计算
  static validateBaseCalculation() {
    console.log("=== 基准日期计算验证 ===");
    
    // 1900年1月31日应该是0天
    const baseDays = this.calculateDaysFromBase(1900, 1, 31);
    console.log(`1900年1月31日: ${baseDays}天 (期望: 0天)`);
    
    // 1900年2月1日应该是1天
    const nextDay = this.calculateDaysFromBase(1900, 2, 1);
    console.log(`1900年2月1日: ${nextDay}天 (期望: 1天)`);
    
    // 1901年1月1日
    const year1901 = this.calculateDaysFromBase(1901, 1, 1);
    console.log(`1901年1月1日: ${year1901}天`);
    
    // 1925年1月1日 (25年后)
    const year1925 = this.calculateDaysFromBase(1925, 1, 1);
    console.log(`1925年1月1日: ${year1925}天`);
    
    // 1950年1月1日 (50年后)
    const year1950 = this.calculateDaysFromBase(1950, 1, 1);
    console.log(`1950年1月1日: ${year1950}天`);
    
    // 1975年1月1日 (75年后)
    const year1975 = this.calculateDaysFromBase(1975, 1, 1);
    console.log(`1975年1月1日: ${year1975}天`);
    
    // 2000年1月1日 (100年后)
    const year2000 = this.calculateDaysFromBase(2000, 1, 1);
    console.log(`2000年1月1日: ${year2000}天`);
    
    // 2025年1月1日 (125年后)
    const year2025 = this.calculateDaysFromBase(2025, 1, 1);
    console.log(`2025年1月1日: ${year2025}天`);
    
    // 2025年9月9日
    const target2025 = this.calculateDaysFromBase(2025, 9, 9);
    console.log(`2025年9月9日: ${target2025}天`);
    
    // 估算：125年大约是 125 * 365.25 ≈ 45656天
    console.log(`125年估算天数: ${125 * 365.25}天`);
  }

  // 检查农历数据
  static checkLunarData() {
    console.log("=== 农历数据检查 ===");
    
    // 检查1900-1925年的农历数据
    for (let year = 1900; year <= 1925; year++) {
      const index = year - 1900;
      const data = this.LUNAR_INFO[index];
      const days = this.getLunarYearDays(year);
      const leapMonth = this.getLeapMonth(year);
      
      console.log(`${year}年: 数据=0x${data.toString(16).toUpperCase()}, 天数=${days}, 闰月=${leapMonth > 0 ? leapMonth + '月' : '无'}`);
    }
    
    // 检查2025年的数据
    const year2025Index = 2025 - 1900;
    const year2025Data = this.LUNAR_INFO[year2025Index];
    console.log(`\n2025年数据: 索引=${year2025Index}, 数据=0x${year2025Data.toString(16).toUpperCase()}`);
  }

  // 计算前125年农历总天数
  static calculate125YearsLunarDays() {
    console.log("=== 前125年农历总天数计算 ===");
    
    let totalLunarDays = 0;
    let totalLeapDays = 0;
    
    for (let year = 1900; year < 2025; year++) {
      const yearDays = this.getLunarYearDays(year);
      const leapMonth = this.getLeapMonth(year);
      const leapDays = this.getLeapMonthDays(year);
      
      totalLunarDays += yearDays;
      totalLeapDays += leapDays;
      
      if (year === 1900 || year === 1925 || year === 1950 || year === 1975 || year === 2000 || year === 2024) {
        console.log(`${year}年: ${yearDays}天, 闰月${leapMonth > 0 ? leapMonth + '月(' + leapDays + '天)' : '无'}`);
      }
    }
    
    console.log(`\n1900-2024年农历总天数: ${totalLunarDays}天`);
    console.log(`其中闰月总天数: ${totalLeapDays}天`);
    console.log(`平均每年天数: ${(totalLunarDays / 125).toFixed(2)}天`);
    
    // 与公历比较
    const totalSolarDays = this.calculateDaysFromBase(2025, 1, 1);
    console.log(`1900-2024年公历总天数: ${totalSolarDays}天`);
    console.log(`平均每年天数: ${(totalSolarDays / 125).toFixed(2)}天`);
    console.log(`差异: ${totalSolarDays - totalLunarDays}天 (${((totalSolarDays - totalLunarDays) / 125).toFixed(2)}天/年)`);
  }
}

// 运行测试
LunarCalendarTest.calculate125YearsLunarDays();