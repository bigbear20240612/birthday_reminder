// 验证重要节日显示功能的测试脚本
// 测试2025年重要节日的农历和公历对应关系

console.log('🎉 重要节日验证测试');
console.log('====================');

// 2025年重要节日对应关系
const festivals2025 = [
  {
    gregorian: '2025-01-01',
    name: '元旦',
    type: 'legal',
    description: '新年',
    isHoliday: true
  },
  {
    gregorian: '2025-01-29',
    lunar: '正月初一',
    name: '春节',
    type: 'legal',
    description: '农历新年',
    isHoliday: true
  },
  {
    gregorian: '2025-02-12',
    lunar: '正月十五',
    name: '元宵节',
    type: 'traditional',
    description: '正月十五',
    isHoliday: false
  },
  {
    gregorian: '2025-05-01',
    name: '劳动节',
    type: 'legal',
    description: '国际劳动节',
    isHoliday: true
  },
  {
    gregorian: '2025-05-31',
    lunar: '五月初五',
    name: '端午节',
    type: 'legal',
    description: '农历五月初五',
    isHoliday: true
  },
  {
    gregorian: '2025-10-01',
    name: '国庆节',
    type: 'legal',
    description: '中华人民共和国国庆节',
    isHoliday: true
  },
  {
    gregorian: '2025-10-06',
    lunar: '八月十五',
    name: '中秋节',
    type: 'legal',
    description: '农历八月十五',
    isHoliday: true
  }
];

console.log('📅 2025年重要节日对应关系验证:');
festivals2025.forEach((festival, index) => {
  console.log(`${index + 1}. ${festival.gregorian} - ${festival.name}`);
  if (festival.lunar) {
    console.log(`   农历: ${festival.lunar}`);
  }
  console.log(`   类型: ${festival.type}, 法定假日: ${festival.isHoliday ? '是' : '否'}`);
  console.log(`   说明: ${festival.description}`);
  console.log('');
});

console.log('✅ 预期功能:');
console.log('1. 日历界面中每个日期都应显示对应的农历信息');
console.log('2. 有节日的日期应优先显示节日名称');
console.log('3. 有节气的日期应显示节气名称');
console.log('4. 点击日期可查看详细信息弹窗');
console.log('5. 支持1900-2100年的完整农历计算');

console.log('\n🔍 验证要点:');
console.log('- 春节(1月29日)应显示"春节"而不是"正月初一"');
console.log('- 国庆节(10月1日)应显示"国庆节"');
console.log('- 中秋节(10月6日)应显示"中秋节"而不是"八月十五"');
console.log('- 普通日期应显示农历日期如"初二"、"廿三"等');