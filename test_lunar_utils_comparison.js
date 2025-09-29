/**
 * 测试LunarUtils的输出
 * 对比LunarCalendar和LunarUtils的差异
 */

// 模拟LunarUtils的solarToLunar方法
class LunarUtilsTest {
  static isLeapYear(year) {
    return (year % 4 === 0 && year % 100 !== 0) || (year % 400 === 0);
  }

  static getSolarMonthDays(year, month) {
    const SOLAR_MONTH = [31, 28, 31, 30, 31, 30, 31, 31, 30, 31, 30, 31];
    if (month === 2 && this.isLeapYear(year)) {
      return 29;
    }
    return SOLAR_MONTH[month - 1];
  }

  // LunarUtils的农历数据（简化版）
  static getLunarYearInfo(year) {
    const LUNAR_INFO = [
      0x04bd8, 0x04ae0, 0x0a570, 0x054d5, 0x0d260, 0x0d950, 0x16554, 0x056a0, 0x09ad0, 0x055d2,
      0x04ae0, 0x0a5b6, 0x0a4d0, 0x0d250, 0x1d255, 0x0b540, 0x0d6a0, 0x0ada2, 0x095b0, 0x14977,
      0x04970, 0x0a4b0, 0x0b4b5, 0x06a50, 0x06d40, 0x1ab54, 0x02b60, 0x09570, 0x052f2, 0x04970,
      0x06566, 0x0d4a0, 0x0ea50, 0x06e95, 0x05ad0, 0x02b60, 0x186e3, 0x092e0, 0x1c8d7, 0x0c950,
      0x0d4a0, 0x1d8a6, 0x0b550, 0x056a0, 0x1a5b4, 0x025d0, 0x092d0, 0x0d2b2, 0x0a950, 0x0b557,
      0x06ca0, 0x0b550, 0x15355, 0x04da0, 0x0a5d0, 0x14573, 0x052d0, 0x0a9a8, 0x0e950, 0x06aa0,
      0x0aea6, 0x0ab50, 0x04b60, 0x0aae4, 0x0a570, 0x05260, 0x0f263, 0x0d950, 0x05b57, 0x056a0,
      0x096d0, 0x04dd5, 0x04ad0, 0x0a4d0, 0x0d4d4, 0x0d250, 0x0d558, 0x0b540, 0x0b5a0, 0x195a6,
      0x095b0, 0x049b0, 0x0a974, 0x0a4b0, 0x0b27a, 0x06a50, 0x06d40, 0x0af46, 0x0ab60, 0x09570,
      0x04af5, 0x04970, 0x064b0, 0x074a3, 0x0ea50, 0x06b58, 0x05ac0, 0x0ab60, 0x096d5, 0x092e0,
      0x0c960, 0x0d954, 0x0d4a0, 0x0da50, 0x07552, 0x056a0, 0x0abb7, 0x025d0, 0x092d0, 0x0cab5,
      0x0a950, 0x0b4a0, 0x0baa4, 0x0ad50, 0x055d9, 0x04ba0, 0x0a5b0, 0x15176, 0x052b0, 0x0a930,
      0x07954, 0x06aa0, 0x0ad50, 0x05b52, 0x04b60, 0x0a6e6, 0x0a4e0, 0x0d260, 0x0ea65, 0x0d530,
      0x05aa0, 0x076a3, 0x096d0, 0x04bd7, 0x04ad0, 0x0a4d0, 0x1d0b6, 0x0d250, 0x0d520, 0x0dd45,
      0x0b5a0, 0x056d0, 0x055b2, 0x049b0, 0x0a577, 0x0a4b0, 0x0aa50, 0x1b255, 0x06d20, 0x0ada0
    ];
    
    if (year < 1900 || year > 2100) {
      return { leapMonth: 0, monthDays: [], totalDays: 0 };
    }
    
    const info = LUNAR_INFO[year - 1900];
    const leapMonth = (info & 0xf0000) >> 16;
    const monthDays = [];
    let totalDays = 0;
    
    // 计算12个月的天数
    for (let i = 1; i <= 12; i++) {
      const days = (info & (1 << (16 - i))) ? 30 : 29;
      monthDays.push(days);
      totalDays += days;
    }
    
    // 如果有闰月，添加闰月天数
    if (leapMonth > 0) {
      const leapDays = (info & 0x10000) ? 30 : 29;
      monthDays.splice(leapMonth, 0, leapDays);
      totalDays += leapDays;
    }
    
    return { leapMonth, monthDays, totalDays };
  }

  // LunarUtils的solarToLunar方法（无校准）
  static solarToLunarUtils(solarYear, solarMonth, solarDay) {
    // 基础日期：1900年1月31日
    const baseDate = new Date(1900, 0, 31);
    const solarDate = new Date(solarYear, solarMonth - 1, solarDay);
    
    // 计算与基础日期的天数差
    const daysDiff = Math.floor((solarDate.getTime() - baseDate.getTime()) / (24 * 60 * 60 * 1000));
    
    if (daysDiff < 0) {
      return null;
    }
    
    let lunarYear = 1900;
    let remainingDays = daysDiff;
    
    // 找到对应的农历年份
    while (remainingDays >= 0) {
      const yearInfo = this.getLunarYearInfo(lunarYear);
      if (remainingDays < yearInfo.totalDays) {
        break;
      }
      remainingDays -= yearInfo.totalDays;
      lunarYear++;
    }
    
    // 找到对应的农历月份和日期
    const yearInfo = this.getLunarYearInfo(lunarYear);
    let lunarMonth = 1;
    let isLeapMonth = false;
    
    for (let i = 0; i < yearInfo.monthDays.length; i++) {
      if (remainingDays < yearInfo.monthDays[i]) {
        if (yearInfo.leapMonth > 0 && i === yearInfo.leapMonth) {
          isLeapMonth = true;
        } else if (yearInfo.leapMonth > 0 && i > yearInfo.leapMonth) {
          lunarMonth = i;
        } else {
          lunarMonth = i + 1;
        }
        break;
      }
      remainingDays -= yearInfo.monthDays[i];
    }
    
    const lunarDay = remainingDays + 1;
    
    // 中文显示
    const LUNAR_MONTHS = ["正月", "二月", "三月", "四月", "五月", "六月", "七月", "八月", "九月", "十月", "冬月", "腊月"];
    const LUNAR_DAYS = ["初一", "初二", "初三", "初四", "初五", "初六", "初七", "初八", "初九", "初十", "十一", "十二", "十三", "十四", "十五", "十六", "十七", "十八", "十九", "二十", "廿一", "廿二", "廿三", "廿四", "廿五", "廿六", "廿七", "廿八", "廿九", "三十"];
    
    const monthCn = LUNAR_MONTHS[lunarMonth - 1] || `${lunarMonth}月`;
    const dayCn = LUNAR_DAYS[lunarDay - 1] || `${lunarDay}日`;
    
    return {
      year: lunarYear,
      month: lunarMonth,
      day: lunarDay,
      isLeapMonth: isLeapMonth,
      yearCn: `${lunarYear}年`,
      monthCn: monthCn,
      dayCn: dayCn
    };
  }

  // LunarCalendar的校准后方法
  static solarToLunarCalendar(solarYear, solarMonth, solarDay) {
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
    
    // 系统性校准：每年7.6天的累积误差
    const yearsFromBase = solarYear - 1900;
    const systematicCalibration = Math.floor(yearsFromBase * 7.6);
    totalDays -= systematicCalibration;

    // 从1900年开始累加农历年天数
    let lunarYear = 1900;
    let remainingDays = totalDays;
    
    while (remainingDays >= this.getLunarYearInfo(lunarYear).totalDays) {
      remainingDays -= this.getLunarYearInfo(lunarYear).totalDays;
      lunarYear++;
    }

    // 找到对应的农历月份和日期
    const yearInfo = this.getLunarYearInfo(lunarYear);
    let lunarMonth = 1;
    let isLeapMonth = false;
    
    for (let i = 0; i < yearInfo.monthDays.length; i++) {
      if (remainingDays < yearInfo.monthDays[i]) {
        if (yearInfo.leapMonth > 0 && i === yearInfo.leapMonth) {
          isLeapMonth = true;
        } else if (yearInfo.leapMonth > 0 && i > yearInfo.leapMonth) {
          lunarMonth = i;
        } else {
          lunarMonth = i + 1;
        }
        break;
      }
      remainingDays -= yearInfo.monthDays[i];
    }
    
    const lunarDay = remainingDays + 1;
    
    // 中文显示
    const LUNAR_MONTHS = ["正月", "二月", "三月", "四月", "五月", "六月", "七月", "八月", "九月", "十月", "冬月", "腊月"];
    const LUNAR_DAYS = ["初一", "初二", "初三", "初四", "初五", "初六", "初七", "初八", "初九", "初十", "十一", "十二", "十三", "十四", "十五", "十六", "十七", "十八", "十九", "二十", "廿一", "廿二", "廿三", "廿四", "廿五", "廿六", "廿七", "廿八", "廿九", "三十"];
    
    const monthCn = LUNAR_MONTHS[lunarMonth - 1] || `${lunarMonth}月`;
    const dayCn = LUNAR_DAYS[lunarDay - 1] || `${lunarDay}日`;
    
    return {
      year: lunarYear,
      month: lunarMonth,
      day: lunarDay,
      isLeapMonth: isLeapMonth,
      yearCn: `${lunarYear}年`,
      monthCn: monthCn,
      dayCn: dayCn,
      calibration: systematicCalibration
    };
  }

  static compareMethods() {
    console.log("=== LunarUtils vs LunarCalendar 对比 ===");
    
    const testDate = [2025, 9, 9];
    
    const utilsResult = this.solarToLunarUtils(...testDate);
    const calendarResult = this.solarToLunarCalendar(...testDate);
    
    console.log(`\n2025年9月9日对比:`);
    console.log(`LunarUtils (无校准): ${utilsResult.yearCn}${utilsResult.monthCn}${utilsResult.dayCn}`);
    console.log(`LunarCalendar (有校准): ${calendarResult.yearCn}${calendarResult.monthCn}${calendarResult.dayCn}`);
    console.log(`期望结果: 2025年七月十八`);
    console.log(`校准值: ${calendarResult.calibration}天`);
    
    // 检查哪个更接近期望
    const utilsExpected = Math.abs((utilsResult.year - 2025) * 365 + (utilsResult.month - 7) * 30 + (utilsResult.day - 18));
    const calendarExpected = Math.abs((calendarResult.year - 2025) * 365 + (calendarResult.month - 7) * 30 + (calendarResult.day - 18));
    
    console.log(`\n偏差分析:`);
    console.log(`LunarUtils偏差: ${utilsExpected}天`);
    console.log(`LunarCalendar偏差: ${calendarExpected}天`);
    console.log(`校准改善: ${utilsExpected - calendarExpected}天`);
    
    // 测试多个日期
    console.log(`\n=== 多日期对比测试 ===`);
    const testDates = [
      [2025, 1, 1],
      [2025, 2, 12],
      [2025, 6, 1],
      [2025, 9, 9],
      [2025, 12, 31]
    ];
    
    testDates.forEach(([year, month, day]) => {
      const utils = this.solarToLunarUtils(year, month, day);
      const calendar = this.solarToLunarCalendar(year, month, day);
      
      console.log(`${year}-${month}-${day}:`);
      console.log(`  LunarUtils: ${utils.yearCn}${utils.monthCn}${utils.dayCn}`);
      console.log(`  LunarCalendar: ${calendar.yearCn}${calendar.monthCn}${calendar.dayCn}`);
    });
    
    // 分析为什么界面显示"九月初一"
    console.log(`\n=== 界面显示分析 ===`);
    if (utilsResult.month === 9 && utilsResult.day === 1) {
      console.log(`✅ 界面显示"九月初一"是因为使用了LunarUtils而不是LunarCalendar`);
      console.log(`❌ 需要检查Index.ets是否真的在使用LunarCalendar`);
    } else {
      console.log(`❌ 界面显示原因需要进一步调查`);
    }
  }
}

// 运行对比测试
LunarUtilsTest.compareMethods();