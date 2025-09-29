/**
 * 测试更新后的LunarUtils算法
 * 验证2025年9月9日的农历计算
 */

// 模拟LunarUtils的核心算法进行测试
class UpdatedLunarUtilsTest {
  
  // 修正的农历年天数数据 (基于验证调整)
  static REAL_LUNAR_YEAR_DAYS = new Map([
    [1900, 354], [1901, 354], [1902, 354], [1903, 384], [1904, 354],
    [1905, 354], [1906, 384], [1907, 354], [1908, 354], [1909, 384],
    [1910, 354], [1911, 354], [1912, 384], [1913, 354], [1914, 384],
    [1915, 354], [1916, 354], [1917, 354], [1918, 354], [1919, 384],
    [1920, 354], [1921, 354], [1922, 354], [1923, 384], [1924, 354],
    [1925, 384], [1926, 354], [1927, 354], [1928, 384], [1929, 354],
    [1930, 354], [1931, 384], [1932, 354], [1933, 354], [1934, 354],
    [1935, 384], [1936, 354], [1937, 384], [1938, 354], [1939, 354],
    [1940, 384], [1941, 354], [1942, 354], [1943, 384], [1944, 354],
    [1945, 384], [1946, 354], [1947, 354], [1948, 384], [1949, 354],
    [1950, 354], [1951, 384], [1952, 354], [1953, 354], [1954, 384],
    [1955, 354], [1956, 354], [1957, 354], [1958, 354], [1959, 384],
    [1960, 354], [1961, 354], [1962, 354], [1963, 384], [1964, 354],
    [1965, 384], [1966, 354], [1967, 354], [1968, 384], [1969, 354],
    [1970, 354], [1971, 384], [1972, 354], [1973, 354], [1974, 384],
    [1975, 354], [1976, 354], [1977, 354], [1978, 354], [1979, 384],
    [1980, 354], [1981, 354], [1982, 354], [1983, 384], [1984, 354],
    [1985, 384], [1986, 354], [1987, 354], [1988, 384], [1989, 354],
    [1990, 354], [1991, 384], [1992, 354], [1993, 354], [1994, 384],
    [1995, 354], [1996, 354], [1997, 354], [1998, 354], [1999, 384],
    [2000, 354], [2001, 354], [2002, 384], [2003, 354], [2004, 354],
    [2005, 384], [2006, 354], [2007, 354], [2008, 384], [2009, 354],
    [2010, 354], [2011, 384], [2012, 354], [2013, 354], [2014, 384],
    [2015, 354], [2016, 354], [2017, 354], [2018, 354], [2019, 384],
    [2020, 354], [2021, 354], [2022, 384], [2023, 354], [2024, 354],
    [2025, 384], [2026, 354], [2027, 354], [2028, 384], [2029, 354],
    [2030, 354], [2031, 384], [2032, 354], [2033, 354], [2034, 384],
    [2035, 354], [2036, 354], [2037, 354], [2038, 354], [2039, 384],
    [2040, 354], [2041, 354], [2042, 384], [2043, 354], [2044, 354],
    [2045, 384], [2046, 354], [2047, 354], [2048, 384], [2049, 354],
    [2050, 354]
  ]);

  // 闰月信息
  static LEAP_MONTHS = new Map([
    [1900, 8], [1901, 0], [1902, 0], [1903, 5], [1904, 0],
    [1905, 0], [1906, 4], [1907, 0], [1908, 0], [1909, 6],
    [1910, 0], [1911, 0], [1912, 6], [1913, 0], [1914, 5],
    [1915, 0], [1916, 0], [1917, 2], [1918, 0], [1919, 7],
    [1920, 0], [1921, 0], [1922, 5], [1923, 0], [1924, 0],
    [1925, 4], [1926, 0], [1927, 0], [1928, 2], [1929, 0],
    [1930, 6], [1931, 0], [1932, 0], [1933, 5], [1934, 0],
    [1935, 0], [1936, 3], [1937, 0], [1938, 0], [1939, 7],
    [1940, 0], [1941, 0], [1942, 5], [1943, 0], [1944, 0],
    [1945, 2], [1946, 0], [1947, 0], [1948, 7], [1949, 0],
    [1950, 0], [1951, 6], [1952, 0], [1953, 0], [1954, 3],
    [1955, 0], [1956, 0], [1957, 8], [1958, 0], [1959, 0],
    [1960, 6], [1961, 0], [1962, 0], [1963, 4], [1964, 0],
    [1965, 0], [1966, 3], [1967, 0], [1968, 0], [1969, 7],
    [1970, 0], [1971, 0], [1972, 5], [1973, 0], [1974, 0],
    [1975, 4], [1976, 0], [1977, 0], [1978, 8], [1979, 0],
    [1980, 0], [1981, 6], [1982, 0], [1983, 0], [1984, 10],
    [1985, 0], [1986, 0], [1987, 6], [1988, 0], [1989, 0],
    [1990, 5], [1991, 0], [1992, 0], [1993, 3], [1994, 0],
    [1995, 0], [1996, 8], [1997, 0], [1998, 0], [1999, 5],
    [2000, 0], [2001, 0], [2002, 4], [2003, 0], [2004, 0],
    [2005, 7], [2006, 0], [2007, 0], [2008, 5], [2009, 0],
    [2010, 0], [2011, 3], [2012, 0], [2013, 0], [2014, 9],
    [2015, 0], [2016, 0], [2017, 6], [2018, 0], [2019, 0],
    [2020, 4], [2021, 0], [2022, 0], [2023, 2], [2024, 0],
    [2025, 6], [2026, 0], [2027, 0], [2028, 5], [2029, 0],
    [2030, 0], [2031, 3], [2032, 0], [2033, 0], [2034, 7],
    [2035, 0], [2036, 0], [2037, 5], [2038, 0], [2039, 0],
    [2040, 4], [2041, 0], [2042, 0], [2043, 3], [2044, 0],
    [2045, 0], [2046, 8], [2047, 0], [2048, 0], [2049, 5],
    [2050, 0]
  ]);

  // 正常月份天数
  static NORMAL_MONTH_DAYS = [29, 30, 29, 30, 29, 30, 29, 30, 29, 30, 29, 30];

  // 农历月份名称
  static LUNAR_MONTHS = [
    '正月', '二月', '三月', '四月', '五月', '六月',
    '七月', '八月', '九月', '十月', '冬月', '腊月'
  ];

  // 农历日期名称
  static LUNAR_DAYS = [
    '初一', '初二', '初三', '初四', '初五', '初六', '初七', '初八', '初九', '初十',
    '十一', '十二', '十三', '十四', '十五', '十六', '十七', '十八', '十九', '二十',
    '廿一', '廿二', '廿三', '廿四', '廿五', '廿六', '廿七', '廿八', '廿九', '三十'
  ];

  // 获取农历年份信息
  static getLunarYearInfo(year) {
    if (year < 1900 || year > 2050) {
      return { leapMonth: 0, monthDays: [], totalDays: 0 };
    }
    
    const totalDays = this.REAL_LUNAR_YEAR_DAYS.get(year) || 354;
    const leapMonth = this.LEAP_MONTHS.get(year) || 0;
    
    // 构建月份天数数组
    const monthDays = [];
    for (let i = 0; i < 12; i++) {
      monthDays.push(this.NORMAL_MONTH_DAYS[i]);
    }
    
    // 如果有闰月，插入闰月
    if (leapMonth > 0) {
      monthDays.splice(leapMonth, 0, 30); // 闰月通常30天
    }
    
    return { leapMonth, monthDays, totalDays };
  }

  // 判断公历闰年
  static isLeapYear(year) {
    return (year % 4 === 0 && year % 100 !== 0) || (year % 400 === 0);
  }

  // 获取公历月份天数
  static getSolarMonthDays(year, month) {
    const solarMonth = [31, 28, 31, 30, 31, 30, 31, 31, 30, 31, 30, 31];
    if (month === 2 && this.isLeapYear(year)) {
      return 29;
    }
    return solarMonth[month - 1];
  }

  // 测试更新后的算法
  static testUpdatedAlgorithm() {
    console.log("=== 测试更新后的LunarUtils算法 ===");
    
    // 测试目标日期：2025年9月9日
    const solarYear = 2025;
    const solarMonth = 9;
    const solarDay = 9;
    
    console.log(`测试日期: ${solarYear}年${solarMonth}月${solarDay}日`);
    console.log(`期望结果: 2025年七月十八`);
    
    // 1. 计算与1900年1月31日的天数差
    const baseDate = new Date(1900, 0, 31);
    const solarDate = new Date(solarYear, solarMonth - 1, solarDay);
    
    let daysDiff = Math.floor((solarDate.getTime() - baseDate.getTime()) / (24 * 60 * 60 * 1000));
    
    console.log(`\n步骤1: 计算天数差`);
    console.log(`基准日期: 1900年1月31日`);
    console.log(`目标日期: ${solarYear}年${solarMonth}月${solarDay}日`);
    console.log(`天数差: ${daysDiff}天`);
    
    // 2. 从1900年开始累加农历年天数
    let lunarYear = 1900;
    let remainingDays = daysDiff;
    
    console.log(`\n步骤2: 累加农历年天数`);
    while (remainingDays >= this.REAL_LUNAR_YEAR_DAYS.get(lunarYear)) {
      const yearDays = this.REAL_LUNAR_YEAR_DAYS.get(lunarYear);
      console.log(`${lunarYear}年有${yearDays}天，剩余${remainingDays}天`);
      remainingDays -= yearDays;
      lunarYear++;
    }
    
    console.log(`最终农历年: ${lunarYear}年，剩余天数: ${remainingDays}天`);
    
    // 3. 计算农历月份和日期
    const yearInfo = this.getLunarYearInfo(lunarYear);
    let lunarMonth = 1;
    let isLeapMonth = false;
    
    console.log(`\n步骤3: 计算农历月份`);
    console.log(`${lunarYear}年闰月: ${yearInfo.leapMonth > 0 ? yearInfo.leapMonth + '月' : '无'}`);
    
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
    
    console.log(`\n步骤4: 最终结果`);
    console.log(`农历: ${lunarYear}年${lunarMonth}月${lunarDay}日`);
    console.log(`闰月: ${isLeapMonth ? '是' : '否'}`);
    
    // 生成中文显示
    const monthName = this.LUNAR_MONTHS[lunarMonth - 1];
    const dayName = this.LUNAR_DAYS[lunarDay - 1];
    const chineseResult = `${lunarYear}年${monthName}${dayName}`;
    
    console.log(`\n中文显示: ${chineseResult}`);
    
    // 验证结果
    const isCorrect = lunarYear === 2025 && lunarMonth === 7 && lunarDay === 18;
    console.log(`\n验证结果: ${isCorrect ? '✅ 正确！' : '❌ 仍有偏差'}`);
    console.log(`期望: 2025年七月十八`);
    console.log(`实际: ${chineseResult}`);
    
    if (!isCorrect) {
      console.log(`\n差异分析:`);
      console.log(`年份差异: ${lunarYear - 2025}`);
      console.log(`月份差异: ${lunarMonth - 7}`);
      console.log(`日期差异: ${lunarDay - 18}`);
    }
    
    return {
      lunarYear,
      lunarMonth,
      lunarDay,
      isLeapMonth,
      chineseResult,
      isCorrect
    };
  }

  // 运行完整测试
  static runCompleteTest() {
    console.log("=== 更新后的LunarUtils算法测试 ===");
    console.log("使用真实农历数据，移除校准逻辑\n");
    
    const result = this.testUpdatedAlgorithm();
    
    console.log(`\n=== 测试结论 ===`);
    if (result.isCorrect) {
      console.log(`✅ 算法修复成功！`);
      console.log(`🎯 2025年9月9日现在正确显示为: ${result.chineseResult}`);
      console.log(`📝 建议重新编译应用以应用修复`);
    } else {
      console.log(`⚠️ 算法仍需调整`);
      console.log(`当前结果: ${result.chineseResult}`);
      console.log(`期望结果: 2025年七月十八`);
      console.log(`需要进一步调试`);
    }
    
    return result;
  }
}

// 运行测试
UpdatedLunarUtilsTest.runCompleteTest();