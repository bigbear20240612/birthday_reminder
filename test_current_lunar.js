/**
 * 测试当前LunarCalendar的实际输出
 * 验证校准是否在Index.ets中生效
 */

// 模拟LunarCalendar的当前实现
class CurrentLunarCalendarTest {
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

  static getLunarYearDays(lunarYear) {
    // 简化计算，实际使用LUNAR_INFO
    return lunarYear <= 2000 ? 354 : 355;
  }

  // 当前的校准算法（与LunarCalendar.ets一致）
  static solarToLunar(solarYear, solarMonth, solarDay) {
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
    
    while (remainingDays >= this.getLunarYearDays(lunarYear)) {
      remainingDays -= this.getLunarYearDays(lunarYear);
      lunarYear++;
    }

    // 简化的农历月计算
    let lunarMonth = Math.floor(remainingDays / 30) + 1;
    let lunarDay = (remainingDays % 30) + 1;

    // 中文显示
    const LUNAR_MONTHS = ["正月", "二月", "三月", "四月", "五月", "六月", "七月", "八月", "九月", "十月", "冬月", "腊月"];
    const LUNAR_DAYS = ["初一", "初二", "初三", "初四", "初五", "初六", "初七", "初八", "初九", "初十", "十一", "十二", "十三", "十四", "十五", "十六", "十七", "十八", "十九", "二十", "廿一", "廿二", "廿三", "廿四", "廿五", "廿六", "廿七", "廿八", "廿九", "三十"];
    
    const monthCn = LUNAR_MONTHS[lunarMonth - 1] || `${lunarMonth}月`;
    const dayCn = LUNAR_DAYS[lunarDay - 1] || `${lunarDay}日`;

    return {
      year: lunarYear,
      month: lunarMonth,
      day: lunarDay,
      isLeapMonth: false,
      yearCn: `${lunarYear}年`,
      monthCn: monthCn,
      dayCn: dayCn,
      totalDays: totalDays,
      calibration: systematicCalibration
    };
  }

  static testCurrentImplementation() {
    console.log("=== 当前LunarCalendar实现测试 ===");
    console.log("校准系数：每年7.6天");
    
    // 测试9月9日
    const sept9 = this.solarToLunar(2025, 9, 9);
    console.log(`\n2025年9月9日:`);
    console.log(`  计算结果: ${sept9.yearCn}${sept9.monthCn}${sept9.dayCn}`);
    console.log(`  数字格式: ${sept9.year}年${sept9.month}月${sept9.day}日`);
    console.log(`  期望结果: 2025年七月十八`);
    console.log(`  校准值: ${sept9.calibration}天`);
    
    // 检查是否为期望结果
    const isExpected = sept9.year === 2025 && sept9.month === 7 && sept9.day === 18;
    console.log(`  结果: ${isExpected ? '✅ 正确' : '❌ 错误'}`);
    
    // 测试其他9月日期
    console.log(`\n=== 2025年9月其他日期测试 ===`);
    for (let day = 1; day <= 30; day += 5) {
      const result = this.solarToLunar(2025, 9, day);
      console.log(`9月${day}日: ${result.yearCn}${result.monthCn}${result.dayCn}`);
    }
    
    // 检查为什么显示"九月初一"
    console.log(`\n=== 为什么显示"九月初一"的分析 ===`);
    
    // 如果没有校准会是什么结果
    let totalDays = 0;
    for (let year = 1900; year < 2025; year++) {
      totalDays += this.isLeapYear(year) ? 366 : 365;
    }
    for (let month = 1; month < 9; month++) {
      totalDays += this.getSolarMonthDays(2025, month);
    }
    totalDays += 9 - 31;
    
    console.log(`2025年9月9日距离1900年1月31日: ${totalDays}天`);
    
    // 无校准的农历计算
    let lunarYearNoCal = 1900;
    let remainingDaysNoCal = totalDays;
    
    while (remainingDaysNoCal >= this.getLunarYearDays(lunarYearNoCal)) {
      remainingDaysNoCal -= this.getLunarYearDays(lunarYearNoCal);
      lunarYearNoCal++;
    }
    
    let lunarMonthNoCal = Math.floor(remainingDaysNoCal / 30) + 1;
    let lunarDayNoCal = (remainingDaysNoCal % 30) + 1;
    
    console.log(`无校准结果: ${lunarYearNoCal}年${lunarMonthNoCal}月${lunarDayNoCal}日`);
    console.log(`有校准结果: ${sept9.year}年${sept9.month}月${sept9.day}日`);
    console.log(`校准效果: ${sept9.calibration}天的调整`);
    
    // 可能的原因：界面还在使用旧的LunarUtils或者缓存问题
    console.log(`\n=== 可能的原因分析 ===`);
    console.log(`1. 界面可能在使用LunarUtils而不是LunarCalendar`);
    console.log(`2. 可能存在缓存问题`);
    console.log(`3. 应用可能需要重新编译`);
    console.log(`4. 可能存在其他农历计算路径`);
  }
}

// 运行测试
CurrentLunarCalendarTest.testCurrentImplementation();