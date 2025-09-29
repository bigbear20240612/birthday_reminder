/**
 * 测试农历生日转换和日历页面功能
 */

// 引入LunarCalendar来测试转换
const LunarCalendar = require('./entry/src/main/ets/common/utils/LunarCalendar.ets');

console.log('=== 测试农历生日转换功能 ===');
console.log('今天是2025年9月19日');

// 测试农历七月二十八转公历
console.log('\n1. 测试农历七月二十八转公历（2025年）:');
try {
    const result2025 = LunarCalendar.lunarToSolar(2025, 7, 28, false);
    if (result2025) {
        console.log(`   农历2025年七月二十八 = 公历${result2025.year}年${result2025.month}月${result2025.day}日`);

        // 检查是否是9月19日
        if (result2025.year === 2025 && result2025.month === 9 && result2025.day === 19) {
            console.log('   ✅ 农历七月二十八正确对应今天（9月19日）');
        } else {
            console.log(`   ❌ 农历七月二十八不是今天，实际是${result2025.month}月${result2025.day}日`);
        }
    } else {
        console.log('   ❌ 农历转公历失败');
    }
} catch (error) {
    console.log(`   ❌ 转换错误: ${error}`);
}

console.log('\n2. 测试农历七月二十八转公历（2024年）:');
try {
    const result2024 = LunarCalendar.lunarToSolar(2024, 7, 28, false);
    if (result2024) {
        console.log(`   农历2024年七月二十八 = 公历${result2024.year}年${result2024.month}月${result2024.day}日`);
    } else {
        console.log('   ❌ 农历转公历失败');
    }
} catch (error) {
    console.log(`   ❌ 转换错误: ${error}`);
}

console.log('\n3. 验证今天的公历转农历:');
try {
    const todayLunar = LunarCalendar.solarToLunar(2025, 9, 19);
    if (todayLunar) {
        console.log(`   公历2025年9月19日 = 农历${todayLunar.year}年${todayLunar.month}月${todayLunar.day}日`);

        if (todayLunar.month === 7 && todayLunar.day === 28) {
            console.log('   ✅ 今天确实是农历七月二十八');
        } else {
            console.log(`   ❌ 今天不是农历七月二十八，实际是农历${todayLunar.month}月${todayLunar.day}日`);
        }
    } else {
        console.log('   ❌ 公历转农历失败');
    }
} catch (error) {
    console.log(`   ❌ 转换错误: ${error}`);
}

console.log('\n=== 测试完成 ===');