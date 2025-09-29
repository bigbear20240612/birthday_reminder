/**
 * 农历数据校准工具
 * 通过已知准确日期来校准农历算法
 */

class LunarCalibrationTool {
  // 农历数据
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

  // 已知准确的农历日期（用于校准）
  static KNOWN_DATES = [
    // [公历年, 公历月, 公历日, 农历年, 农历月, 农历日, 说明]
    [1900, 1, 31, 1900, 1, 1, "1900年正月初一"],
    [1901, 2, 19, 1901, 1, 1, "1901年春节"],
    [1921, 2, 8, 1921, 1, 1, "1921年春节"],
    [1941, 1, 27, 1941, 1, 1, "1941年春节"],
    [1961, 2, 15, 1961, 1, 1, "1961年春节"],
    [1981, 2, 5, 1981, 1, 1, "1981年春节"],
    [2001, 1, 24, 2001, 1, 1, "2001年春节"],
    [2021, 2, 12, 2021, 1, 1, "2021年春节"],
    [2024, 2, 10, 2024, 1, 1, "2024年春节"],
    [2025, 1, 29, 2025, 1, 1, "2025年春节"],
    [2025, 9, 9, 2025, 7, 18, "2025年七月十八"], // 用户指定的关键日期
    [2000, 2, 5, 2000, 1, 1, "2000年春节"],
    [1990, 1, 27, 1990, 1, 1, "1990年春节"],
    [1980, 2, 16, 1980, 1, 1, "1980年春节"],
    [1970, 2, 6, 1970, 1, 1, "1970年春节"],
    [1960, 1, 28, 1960, 1, 1, "1960年春节"],
    [1950, 2, 17, 1950, 1, 1, "1950年春节"],
    [1940, 2, 8, 1940, 1, 1, "1940年春节"],
    [1930, 1, 30, 1930, 1, 1, "1930年春节"],
    [1920, 2, 20, 1920, 1, 1, "1920年春节"],
    [1910, 2, 10, 1910, 1, 1, "1910年春节"],
  ];

  static SOLAR_MONTH = [31, 28, 31, 30, 31, 30, 31, 31, 30, 31, 30, 31];
  static LUNAR_MONTHS = ["正月", "二月", "三月", "四月", "五月", "六月", "七月", "八月", "九月", "十月", "冬月", "腊月"];
  static LUNAR_DAYS = ["初一", "初二", "初三", "初四", "初五", "初六", "初七", "初八", "初九", "初十", "十一", "十二", "十三", "十四", "十五", "十六", "十七", "十八", "十九", "二十", "廿一", "廿二", "廿三", "廿四", "廿五", "廿六", "廿七", "廿八", "廿九", "三十"];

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

  // 当前算法（基于1900年1月31日为基准）
  static currentSolarToLunar(solarYear, solarMonth, solarDay) {
    let totalDays = 0;
    
    for (let year = 1900; year < solarYear; year++) {
      totalDays += this.isLeapYear(year) ? 366 : 365;
    }
    
    for (let month = 1; month < solarMonth; month++) {
      totalDays += this.getSolarMonthDays(solarYear, month);
    }
    
    totalDays += solarDay - 31;

    let lunarYear = 1900;
    let remainingDays = totalDays;
    
    while (remainingDays >= this.getLunarYearDays(lunarYear)) {
      remainingDays -= this.getLunarYearDays(lunarYear);
      lunarYear++;
    }

    let lunarMonth = 1;
    let isLeapMonth = false;
    const leapMonth = this.getLeapMonth(lunarYear);
    
    while (remainingDays > 0) {
      let monthDays = 0;
      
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
      
      monthDays = this.getLunarMonthDays(lunarYear, lunarMonth);
      if (remainingDays < monthDays) {
        break;
      }
      remainingDays -= monthDays;
      lunarMonth++;
      
      if (isLeapMonth && lunarMonth > leapMonth) {
        isLeapMonth = false;
      }
    }
    
    const lunarDay = remainingDays + 1;
    
    return {
      year: lunarYear,
      month: lunarMonth,
      day: lunarDay,
      isLeapMonth: isLeapMonth
    };
  }

  // 分析偏差
  static analyzeDeviations() {
    console.log("=== 农历算法偏差分析 ===");
    
    let totalDeviation = 0;
    let positiveDeviations = 0;
    let negativeDeviations = 0;
    let maxPositiveDeviation = 0;
    let maxNegativeDeviation = 0;
    
    const deviations = [];
    
    this.KNOWN_DATES.forEach(([solarYear, solarMonth, solarDay, expectedLunarYear, expectedLunarMonth, expectedLunarDay, description]) => {
      const calculated = this.currentSolarToLunar(solarYear, solarMonth, solarDay);
      
      // 计算偏差（天数）
      const expectedDays = (expectedLunarYear - 1900) * 354 + (expectedLunarMonth - 1) * 30 + expectedLunarDay;
      const calculatedDays = (calculated.year - 1900) * 354 + (calculated.month - 1) * 30 + calculated.day;
      const deviation = calculatedDays - expectedDays;
      
      deviations.push({
        description,
        solarDate: `${solarYear}-${solarMonth}-${solarDay}`,
        expected: `${expectedLunarYear}-${expectedLunarMonth}-${expectedLunarDay}`,
        calculated: `${calculated.year}-${calculated.month}-${calculated.day}`,
        deviation: deviation
      });
      
      totalDeviation += Math.abs(deviation);
      if (deviation > 0) {
        positiveDeviations++;
        maxPositiveDeviation = Math.max(maxPositiveDeviation, deviation);
      } else if (deviation < 0) {
        negativeDeviations++;
        maxNegativeDeviation = Math.min(maxNegativeDeviation, deviation);
      }
      
      console.log(`${description}:`);
      console.log(`  公历: ${solarYear}年${solarMonth}月${solarDay}日`);
      console.log(`  期望: ${expectedLunarYear}年${expectedLunarMonth}月${expectedLunarDay}日`);
      console.log(`  计算: ${calculated.year}年${calculated.month}月${calculated.day}日`);
      console.log(`  偏差: ${deviation}天`);
      console.log('');
    });
    
    console.log("=== 偏差统计 ===");
    console.log(`总偏差: ${totalDeviation}天`);
    console.log(`平均偏差: ${(totalDeviation / this.KNOWN_DATES.length).toFixed(2)}天`);
    console.log(`正偏差次数: ${positiveDeviations}`);
    console.log(`负偏差次数: ${negativeDeviations}`);
    console.log(`最大正偏差: ${maxPositiveDeviation}天`);
    console.log(`最大负偏差: ${maxNegativeDeviation}天`);
    
    // 分析偏差规律
    console.log("\n=== 偏差规律分析 ===");
    const recentDeviations = deviations.slice(-5); // 最近5个日期
    const avgRecentDeviation = recentDeviations.reduce((sum, d) => sum + d.deviation, 0) / recentDeviations.length;
    console.log(`最近5个日期平均偏差: ${avgRecentDeviation.toFixed(2)}天`);
    
    // 检查是否有线性偏移
    const sortedDeviations = deviations.sort((a, b) => a.solarDate.localeCompare(b.solarDate));
    const earlyAvg = sortedDeviations.slice(0, 5).reduce((sum, d) => sum + d.deviation, 0) / 5;
    const lateAvg = sortedDeviations.slice(-5).reduce((sum, d) => sum + d.deviation, 0) / 5;
    console.log(`早期5个日期平均偏差: ${earlyAvg.toFixed(2)}天`);
    console.log(`晚期5个日期平均偏差: ${lateAvg.toFixed(2)}天`);
    console.log(`偏差变化趋势: ${(lateAvg - earlyAvg).toFixed(2)}天`);
    
    return {
      totalDeviation,
      averageDeviation: totalDeviation / this.KNOWN_DATES.length,
      recentAverageDeviation: avgRecentDeviation,
      trend: lateAvg - earlyAvg
    };
  }

  // 测试不同基准
  static testDifferentBases() {
    console.log("=== 测试不同基准日期 ===");
    
    // 测试几个可能的基准
    const testBases = [
      { year: 1900, month: 1, day: 31, description: "当前基准(1900-1-31)" },
      { year: 1900, month: 2, day: 1, description: "后推1天(1900-2-1)" },
      { year: 1899, month: 12, day: 31, description: "前推1天(1899-12-31)" },
      { year: 1900, month: 1, day: 30, description: "前推1天(1900-1-30)" },
      { year: 1900, month: 2, day: 10, description: "后推10天(1900-2-10)" },
    ];
    
    // 以2025年春节为测试目标
    const targetDate = [2025, 1, 29, 2025, 1, 1, "2025年春节"];
    
    testBases.forEach(base => {
      // 模拟不同基准的计算
      const deviation = this.testBaseOffset(base.year, base.month, base.day, targetDate);
      console.log(`${base.description}: 偏差${deviation}天`);
    });
  }

  static testBaseOffset(baseYear, baseMonth, baseDay, targetDate) {
    const [solarYear, solarMonth, solarDay, expectedLunarYear, expectedLunarMonth, expectedLunarDay] = targetDate;
    
    // 计算从新基准到目标日期的天数
    let totalDays = 0;
    
    for (let year = baseYear; year < solarYear; year++) {
      totalDays += this.isLeapYear(year) ? 366 : 365;
    }
    
    for (let month = baseMonth; month < solarMonth; month++) {
      totalDays += this.getSolarMonthDays(solarYear, month);
    }
    
    totalDays += solarDay - baseDay;
    
    // 模拟农历累加（从baseYear开始）
    let lunarYear = baseYear;
    let remainingDays = totalDays;
    
    while (remainingDays >= this.getLunarYearDays(lunarYear)) {
      remainingDays -= this.getLunarYearDays(lunarYear);
      lunarYear++;
    }
    
    // 计算偏差
    const expectedDays = (expectedLunarYear - baseYear) * 354 + (expectedLunarMonth - 1) * 30 + expectedLunarDay;
    const calculatedDays = (lunarYear - baseYear) * 354 + remainingDays;
    
    return calculatedDays - expectedDays;
  }
}

// 运行校准分析
LunarCalibrationTool.analyzeDeviations();
console.log('\n');
LunarCalibrationTool.testDifferentBases();