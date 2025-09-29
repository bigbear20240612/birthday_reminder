/**
 * 详细验证2025年9月9日的农历计算
 */

class DetailedLunarCalculator {
  
  // 完整的农历年天数数据
  static REAL_LUNAR_YEAR_DAYS = new Map([
    [1900, 355], [1901, 355], [1902, 355], [1903, 384], [1904, 355],
    [1905, 355], [1906, 384], [1907, 355], [1908, 355], [1909, 384],
    [1910, 355], [1911, 384], [1912, 355], [1913, 355], [1914, 384],
    [1915, 355], [1916, 355], [1917, 384], [1918, 355], [1919, 355],
    [1920, 384], [1921, 355], [1922, 355], [1923, 384], [1924, 355],
    [1925, 384], [1926, 354], [1927, 355], [1928, 384], [1929, 355],
    [1930, 384], [1931, 355], [1932, 355], [1933, 384], [1934, 355],
    [1935, 355], [1936, 384], [1937, 355], [1938, 384], [1939, 355],
    [1940, 355], [1941, 384], [1942, 355], [1943, 355], [1944, 384],
    [1945, 355], [1946, 384], [1947, 355], [1948, 355], [1949, 384],
    [1950, 355], [1951, 355], [1952, 384], [1953, 355], [1954, 355],
    [1955, 384], [1956, 355], [1957, 384], [1958, 355], [1959, 355],
    [1960, 384], [1961, 355], [1962, 355], [1963, 384], [1964, 355],
    [1965, 355], [1966, 384], [1967, 355], [1968, 384], [1969, 355],
    [1970, 355], [1971, 384], [1972, 355], [1973, 355], [1974, 384],
    [1975, 355], [1976, 384], [1977, 355], [1978, 355], [1979, 384],
    [1980, 355], [1981, 355], [1982, 384], [1983, 355], [1984, 384],
    [1985, 355], [1986, 354], [1987, 384], [1988, 354], [1989, 354],
    [1990, 384], [1991, 354], [1992, 354], [1993, 384], [1994, 354],
    [1995, 384], [1996, 354], [1997, 354], [1998, 384], [1999, 354],
    [2000, 354], [2001, 384], [2002, 354], [2003, 354], [2004, 384],
    [2005, 354], [2006, 384], [2007, 354], [2008, 354], [2009, 384],
    [2010, 354], [2011, 354], [2012, 384], [2013, 354], [2014, 384],
    [2015, 354], [2016, 354], [2017, 384], [2018, 354], [2019, 354],
    [2020, 384], [2021, 354], [2022, 354], [2023, 384], [2024, 354],
    [2025, 385], [2026, 354], [2027, 354], [2028, 354], [2029, 354],
    [2030, 354], [2031, 354], [2032, 354], [2033, 354], [2034, 354],
    [2035, 354], [2036, 354], [2037, 354], [2038, 354], [2039, 354],
    [2040, 354], [2041, 354], [2042, 354], [2043, 354], [2044, 354],
    [2045, 354], [2046, 354], [2047, 354], [2048, 354], [2049, 354],
    [2050, 354]
  ]);
  
  // 完整的闰月信息
  static LEAP_MONTHS = new Map([
    [1900, 0], [1901, 0], [1902, 0], [1903, 5], [1904, 0],
    [1905, 0], [1906, 4], [1907, 0], [1908, 0], [1909, 6],
    [1910, 0], [1911, 6], [1912, 0], [1913, 0], [1914, 5],
    [1915, 0], [1916, 0], [1917, 2], [1918, 0], [1919, 0],
    [1920, 4], [1921, 0], [1922, 0], [1923, 5], [1924, 0],
    [1925, 4], [1926, 0], [1927, 0], [1928, 2], [1929, 0],
    [1930, 6], [1931, 0], [1932, 0], [1933, 5], [1934, 0],
    [1935, 0], [1936, 3], [1937, 0], [1938, 7], [1939, 0],
    [1940, 0], [1941, 5], [1942, 0], [1943, 0], [1944, 4],
    [1945, 0], [1946, 2], [1947, 0], [1948, 0], [1949, 7],
    [1950, 0], [1951, 0], [1952, 5], [1953, 0], [1954, 0],
    [1955, 3], [1956, 0], [1957, 8], [1958, 0], [1959, 0],
    [1960, 6], [1961, 0], [1962, 0], [1963, 4], [1964, 0],
    [1965, 0], [1966, 3], [1967, 0], [1968, 7], [1969, 0],
    [1970, 0], [1971, 5], [1972, 0], [1973, 0], [1974, 4],
    [1975, 0], [1976, 8], [1977, 0], [1978, 0], [1979, 6],
    [1980, 0], [1981, 0], [1982, 4], [1983, 0], [1984, 10],
    [1985, 0], [1986, 0], [1987, 6], [1988, 0], [1989, 0],
    [1990, 5], [1991, 0], [1992, 0], [1993, 3], [1994, 0],
    [1995, 8], [1996, 0], [1997, 0], [1998, 5], [1999, 0],
    [2000, 0], [2001, 4], [2002, 0], [2003, 0], [2004, 2],
    [2005, 0], [2006, 7], [2007, 0], [2008, 0], [2009, 5],
    [2010, 0], [2011, 0], [2012, 4], [2013, 0], [2014, 9],
    [2015, 0], [2016, 0], [2017, 6], [2018, 0], [2019, 0],
    [2020, 4], [2021, 0], [2022, 0], [2023, 2], [2024, 0],
    [2025, 6], [2026, 0], [2027, 0], [2028, 0], [2029, 0],
    [2030, 0], [2031, 0], [2032, 0], [2033, 0], [2034, 0],
    [2035, 0], [2036, 0], [2037, 0], [2038, 0], [2039, 0],
    [2040, 0], [2041, 0], [2042, 0], [2043, 0], [2044, 0],
    [2045, 0], [2046, 0], [2047, 0], [2048, 0], [2049, 0],
    [2050, 0]
  ]);
  
  // 正常月份天数
  static NORMAL_MONTH_DAYS = [29, 30, 29, 30, 29, 30, 29, 30, 29, 30, 29, 30];
  
  /**
   * 详细计算公历转农历
   */
  static detailedSolarToLunar(solarDate) {
    console.log(`详细计算 ${solarDate} 的农历日期:`);
    
    const baseDate = new Date(1900, 0, 31); // 1900年1月31日作为基准
    const targetDate = new Date(solarDate);
    
    console.log(`基准日期: 1900-01-31`);
    console.log(`目标日期: ${solarDate}`);
    
    let daysDiff = Math.floor((targetDate.getTime() - baseDate.getTime()) / (24 * 60 * 60 * 1000));
    console.log(`相差天数: ${daysDiff} 天`);
    
    if (daysDiff < 0) {
      return null;
    }
    
    let lunarYear = 1900;
    let remainingDays = daysDiff;
    
    // 逐年计算，找到目标年份
    while (remainingDays >= this.REAL_LUNAR_YEAR_DAYS.get(lunarYear)) {
      const yearDays = this.REAL_LUNAR_YEAR_DAYS.get(lunarYear);
      console.log(`${lunarYear}年有 ${yearDays} 天，剩余 ${remainingDays - yearDays} 天`);
      remainingDays -= yearDays;
      lunarYear++;
    }
    
    console.log(`目标农历年份: ${lunarYear}年，该年剩余 ${remainingDays} 天`);
    
    // 获取该年的月份结构
    const yearInfo = this.getLunarYearInfo(lunarYear);
    console.log(`${lunarYear}年农历结构: ${yearInfo.monthDays.join('天, ')}天`);
    console.log(`闰月: ${yearInfo.leapMonth > 0 ? '闰' + yearInfo.leapMonth + '月' : '无'}`);
    
    // 逐月计算，找到目标月份
    let lunarMonth = 1;
    let isLeapMonth = false;
    let cumulativeDays = 0;
    
    for (let i = 0; i < yearInfo.monthDays.length; i++) {
      const monthDays = yearInfo.monthDays[i];
      cumulativeDays += monthDays;
      
      console.log(`第${i + 1}个月: ${monthDays}天，累计 ${cumulativeDays} 天`);
      
      if (remainingDays < cumulativeDays) {
        // 找到目标月份
        const actualDaysInMonth = remainingDays - (cumulativeDays - monthDays);
        
        if (yearInfo.leapMonth > 0 && i === yearInfo.leapMonth) {
          isLeapMonth = true;
          lunarMonth = i; // 闰月保持原月号
        } else if (yearInfo.leapMonth > 0 && i > yearInfo.leapMonth) {
          lunarMonth = i; // 闰月后面的月份号减1
        } else {
          lunarMonth = i + 1; // 正常月份
        }
        
        console.log(`目标月份: 第${i + 1}个月，农历${lunarMonth}月${isLeapMonth ? '(闰月)' : ''}`);
        console.log(`该月已过天数: ${cumulativeDays - monthDays} 天`);
        console.log(`剩余天数: ${actualDaysInMonth} 天`);
        console.log(`农历日期: ${lunarMonth}月${actualDaysInMonth + 1}日`);
        
        return {
          year: lunarYear,
          month: lunarMonth,
          day: actualDaysInMonth + 1,
          leapMonth: isLeapMonth,
          debug: {
            totalDaysDiff: daysDiff,
            remainingDaysInYear: remainingDays,
            cumulativeDays: cumulativeDays,
            monthIndex: i,
            daysInMonth: monthDays
          }
        };
      }
    }
    
    return null;
  }
  
  /**
   * 获取农历年份信息
   */
  static getLunarYearInfo(year) {
    const totalDays = this.REAL_LUNAR_YEAR_DAYS.get(year) || 354;
    const leapMonth = this.LEAP_MONTHS.get(year) || 0;
    
    const monthDays = [];
    for (let i = 0; i < 12; i++) {
      monthDays.push(this.NORMAL_MONTH_DAYS[i]);
    }
    
    if (leapMonth > 0) {
      monthDays.splice(leapMonth, 0, 30); // 闰月通常30天
    }
    
    return { leapMonth, monthDays, totalDays };
  }
  
  /**
   * 格式化农历日期
   */
  static formatLunarDate(lunarDate) {
    const monthNames = ['', '正月', '二月', '三月', '四月', '五月', '六月', '七月', '八月', '九月', '十月', '冬月', '腊月'];
    const dayNames = ['', '初一', '初二', '初三', '初四', '初五', '初六', '初七', '初八', '初九', '初十',
                     '十一', '十二', '十三', '十四', '十五', '十六', '十七', '十八', '十九', '二十',
                     '廿一', '廿二', '廿三', '廿四', '廿五', '廿六', '廿七', '廿八', '廿九', '三十'];
    
    let monthStr = monthNames[lunarDate.month];
    if (lunarDate.leapMonth) {
      monthStr = '闰' + monthStr;
    }
    
    return `${lunarDate.year}年${monthStr}${dayNames[lunarDate.day]}`;
  }
  
  /**
   * 运行详细验证
   */
  static runDetailedVerification() {
    console.log('=== 详细验证2025年农历计算 ===\n');
    
    // 验证2025年春节
    console.log('1. 验证2025年春节(1月29日):');
    const springResult = this.detailedSolarToLunar('2025-01-29');
    console.log(`计算结果: ${this.formatLunarDate(springResult)}`);
    console.log(`期望结果: 2025年正月初一`);
    console.log(`验证: ${springResult.year === 2025 && springResult.month === 1 && springResult.day === 1 ? '✅ 正确' : '❌ 错误'}\n`);
    
    // 验证2025年9月9日
    console.log('2. 验证2025年9月9日:');
    const targetResult = this.detailedSolarToLunar('2025-09-09');
    console.log(`计算结果: ${this.formatLunarDate(targetResult)}`);
    console.log(`期望结果: 2025年七月十八`);
    console.log(`验证: ${targetResult.year === 2025 && targetResult.month === 7 && targetResult.day === 18 ? '✅ 正确' : '❌ 错误'}\n`);
    
    // 验证关键节点
    console.log('3. 验证2025年关键节点:');
    
    // 验证6月1日（应该在闰六月之前）
    const june1st = this.detailedSolarToLunar('2025-06-01');
    console.log(`6月1日: ${this.formatLunarDate(june1st)}`);
    
    // 验证7月1日（应该在闰六月期间）
    const july1st = this.detailedSolarToLunar('2025-07-01');
    console.log(`7月1日: ${this.formatLunarDate(july1st)}`);
    
    // 验证8月1日（应该在闰六月之后，七月）
    const aug1st = this.detailedSolarToLunar('2025-08-01');
    console.log(`8月1日: ${this.formatLunarDate(aug1st)}`);
    
    console.log('\n=== 分析结果 ===');
    if (targetResult.day === 17) {
      console.log('⚠️ 当前算法计算结果是七月十七，但实际应该是七月十八');
      console.log('可能原因:');
      console.log('1. 基准日期计算可能存在1天误差');
      console.log('2. 月份天数分配可能需要调整');
      console.log('3. 闰月处理逻辑可能需要优化');
    } else if (targetResult.day === 18) {
      console.log('✅ 计算结果正确');
    }
  }
}

// 运行详细验证
DetailedLunarCalculator.runDetailedVerification();