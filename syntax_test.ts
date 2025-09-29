// 简化的LunarService语法测试
interface InternalLunarHoliday {
  name: string;
  month: number;
  day: number;
  description: string;
}

interface LunarYearInfo {
  year: number;
  yearName: string;
  zodiac: string;
  ganzhi: string;
  isLeapYear: boolean;
  leapMonth: number;
}

export interface LunarDate {
  year: number;
  month: number;
  day: number;
  leapMonth: boolean;
  yearName: string;
  monthName: string;
  dayName: string;
  zodiac: string;
  ganzhi: string;
}

// 测试数组类型推断
const LUNAR_HOLIDAYS: InternalLunarHoliday[] = [
  { name: '春节', month: 1, day: 1, description: '农历新年，中华民族最重要的传统节日' },
  { name: '元宵节', month: 1, day: 15, description: '正月十五元宵节，赏花灯、吃汤圆' }
];

// 测试对象字面量类型
const testLunarDate: LunarDate = {
  year: 2024,
  month: 1,
  day: 1,
  leapMonth: false,
  yearName: '甲辰年',
  monthName: '正月',
  dayName: '初一',
  zodiac: '龙',
  ganzhi: '甲辰'
};

// 测试函数参数类型
function formatLunarDate(year: number, month: number, day: number, isLeapMonth: boolean = false): string {
  return `${year}-${month}-${day}`;
}

// 测试返回对象字面量
function getYearInfo(year: number): LunarYearInfo {
  return {
    year,
    yearName: '测试年',
    zodiac: '龙',
    ganzhi: '甲辰',
    isLeapYear: false,
    leapMonth: 0
  };
}

console.log('语法测试通过');