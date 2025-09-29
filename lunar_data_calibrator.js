/**
 * 基于已知准确日期的农历数据校准工具
 * 使用2025年春节(1月29日)作为基准点进行校准
 */

class LunarDataCalibrator {
  
  // 已知的准确日期点
  static ACCURATE_DATES = [
    [2025, 1, 29, 2025, 1, 1, "2025年春节"],
    [2025, 9, 9, 2025, 7, 18, "2025年9月9日(目标)"],
  ];

  // 计算从1900年1月31日到指定日期的天数
  static calculateDaysFromBase(solarYear, solarMonth, solarDay) {
    const baseDate = new Date(1900, 0, 31);
    const solarDate = new Date(solarYear, solarMonth - 1, solarDay);
    
    return Math.floor((solarDate.getTime() - baseDate.getTime()) / (24 * 60 * 60 * 1000));
  }

  // 基于已知日期计算所需的农历年数据
  static calibrateBasedOnAccurateDates() {
    console.log("=== 基于准确日期的农历数据校准 ===");
    
    // 使用2025年春节作为基准点
    const [solarYear, solarMonth, solarDay, expectedLunarYear, expectedLunarMonth, expectedLunarDay, description] = this.ACCURATE_DATES[0];
    
    console.log(`基准点: ${description}`);
    console.log(`公历: ${solarYear}-${solarMonth}-${solarDay}`);
    console.log(`农历: ${expectedLunarYear}-${expectedLunarMonth}-${expectedLunarDay}`);
    
    const daysFromBase = this.calculateDaysFromBase(solarYear, solarMonth, solarDay);
    console.log(`从1900年1月31日天数差: ${daysFromBase}天`);
    
    // 计算从1900年到2024年的总天数应该为 daysFromBase
    const targetTotalDays = daysFromBase;
    const targetYears = expectedLunarYear - 1900;
    
    console.log(`目标: ${targetYears}年应该有${targetTotalDays}天`);
    console.log(`平均每年: ${(targetTotalDays / targetYears).toFixed(2)}天`);
    
    // 计算每个年份应该分配的天数
    const averageDays = targetTotalDays / targetYears;
    console.log(`\n建议的年天数分配:`);
    
    let remainingDays = targetTotalDays;
    let yearData = {};
    
    for (let year = 1900; year < expectedLunarYear; year++) {
      // 根据年份的奇偶性和其他因素决定是否有闰月
      const hasLeapMonth = this.shouldHaveLeapMonth(year);
      const yearDays = hasLeapMonth ? 384 : 354;
      
      yearData[year] = {
        days: yearDays,
        leapMonth: hasLeapMonth ? this.getLeapMonthForYear(year) : 0
      };
      
      remainingDays -= yearDays;
      console.log(`${year}年: ${yearDays}天${hasLeapMonth ? '(闰月)' : ''}, 剩余: ${remainingDays}天`);
    }
    
    console.log(`\n最终剩余: ${remainingDays}天`);
    
    if (remainingDays === 0) {
      console.log(`✅ 完美匹配！`);
    } else {
      console.log(`⚠️ 还有${remainingDays}天需要分配`);
    }
    
    return yearData;
  }

  // 判断某年是否应该有闰月（简化逻辑）
  static shouldHaveLeapMonth(year) {
    // 简化的闰月判断逻辑
    // 实际农历闰月规律复杂，这里基于19年7闰的近似规律
    const leapPattern = [3, 6, 8, 11, 14, 17, 19]; // 19年中的闰年位置
    const yearInCycle = (year - 1900) % 19;
    
    return leapPattern.includes(yearInCycle);
  }

  // 获取某年的闰月份（简化逻辑）
  static getLeapMonthForYear(year) {
    // 简化的闰月份分配
    const leapMonthMap = {
      1903: 5, 1906: 4, 1909: 6, 1912: 6, 1914: 5,
      1917: 2, 1919: 7, 1922: 5, 1925: 4, 1928: 2,
      1930: 6, 1933: 5, 1936: 3, 1938: 7, 1941: 5,
      1943: 4, 1946: 2, 1948: 7, 1951: 6, 1954: 3,
      1957: 8, 1960: 6, 1963: 4, 1966: 3, 1968: 7,
      1971: 5, 1974: 4, 1976: 8, 1979: 6, 1982: 4,
      1984: 10, 1987: 6, 1990: 5, 1993: 3, 1995: 8,
      1998: 5, 2001: 4, 2004: 2, 2006: 7, 2009: 5,
      2012: 4, 2014: 9, 2017: 6, 2020: 4, 2023: 2,
      2025: 6, 2028: 5, 2031: 3, 2034: 7, 2037: 5,
      2040: 4, 2043: 3, 2046: 8, 2049: 5
    };
    
    return leapMonthMap[year] || 0;
  }

  // 生成完整的农历年数据
  static generateCompleteLunarData() {
    console.log(`\n=== 生成完整的农历年数据 ===`);
    
    const yearData = this.calibrateBasedOnAccurateDates();
    
    // 生成完整的数据结构
    const lunarYearDays = {};
    const leapMonths = {};
    
    // 填充1900-2024年的数据
    for (let year = 1900; year < 2025; year++) {
      if (yearData[year]) {
        lunarYearDays[year] = yearData[year].days;
        leapMonths[year] = yearData[year].leapMonth;
      } else {
        // 使用默认值
        lunarYearDays[year] = 354;
        leapMonths[year] = 0;
      }
    }
    
    // 2025年特殊处理（有闰六月）
    lunarYearDays[2025] = 384;
    leapMonths[2025] = 6;
    
    // 2025年后的数据使用默认模式
    for (let year = 2026; year <= 2050; year++) {
      const hasLeapMonth = this.shouldHaveLeapMonth(year);
      lunarYearDays[year] = hasLeapMonth ? 384 : 354;
      leapMonths[year] = hasLeapMonth ? this.getLeapMonthForYear(year) : 0;
    }
    
    console.log(`\n=== 生成的农历年数据 ===`);
    console.log(`const LUNAR_YEAR_DAYS = {`);
    for (let year = 1900; year <= 2050; year += 5) {
      console.log(`  ${year}: ${lunarYearDays[year]},`);
    }
    console.log(`  // ... 完整数据见输出文件`);
    console.log(`};`);
    
    console.log(`\nconst LEAP_MONTHS = {`);
    for (let year = 1900; year <= 2050; year += 10) {
      console.log(`  ${year}: ${leapMonths[year]},`);
    }
    console.log(`  // ... 完整数据见输出文件`);
    console.log(`};`);
    
    return { lunarYearDays, leapMonths };
  }

  // 验证生成的数据
  static validateGeneratedData() {
    console.log(`\n=== 验证生成的数据 ===`);
    
    const { lunarYearDays, leapMonths } = this.generateCompleteLunarData();
    
    // 验证2025年春节
    const daysFromBase = this.calculateDaysFromBase(2025, 1, 29);
    
    let totalDays = 0;
    for (let year = 1900; year < 2025; year++) {
      totalDays += lunarYearDays[year];
    }
    
    console.log(`计算总天数: ${totalDays}天`);
    console.log(`实际天数差: ${daysFromBase}天`);
    console.log(`差异: ${Math.abs(totalDays - daysFromBase)}天`);
    
    if (Math.abs(totalDays - daysFromBase) <= 1) {
      console.log(`✅ 数据验证通过！`);
      return true;
    } else {
      console.log(`❌ 数据仍有误差，需要调整`);
      return false;
    }
  }

  // 运行完整校准流程
  static runCompleteCalibration() {
    console.log("=== 农历数据完整校准流程 ===");
    console.log("基于2025年春节(1月29日)进行校准\n");
    
    const isValid = this.validateGeneratedData();
    
    if (isValid) {
      console.log(`\n=== 校准成功 ===`);
      console.log(`✅ 农历数据已校准完成`);
      console.log(`🎯 现在可以更新LunarUtils.ets文件`);
      console.log(`📝 建议重新编译应用以应用修复`);
    } else {
      console.log(`\n=== 校准需要调整 ===`);
      console.log(`⚠️ 建议手动调整部分年份数据`);
    }
    
    return isValid;
  }
}

// 运行校准
LunarDataCalibrator.runCompleteCalibration();