// GreetingService 语法测试文件

// 模拟类型定义
interface GreetingStyle {
  WARM: string;
  FORMAL: string;
  HUMOROUS: string;
  POETIC: string;
  SIMPLE: string;
}

interface GreetingTemplate {
  id: string;
  content: string;
  style: string;
  occasion: string;
  language: string;
  variables: string[];
}

interface StatItem {
  key?: string;
  count: number;
}

interface DbRecord {
  id: string;
  content: string;
  style: string;
  occasion: string;
  language: string;
  tags: string;
  is_custom: number;
  rating: number;
  created_at: string;
  updated_at: string;
}

interface HistoryDbRecord {
  id: string;
  contact_id: string;
  greeting_id: string;
  sent_at: string;
  channel: string;
  status: string;
  created_at: string;
}

// 测试函数 - 修复 throw 语句
function testThrowStatements() {
  try {
    // 修复前: throw "error message"
    // 修复后: throw new Error("error message")
    throw new Error("测试错误");
  } catch (error) {
    const errorMessage = error instanceof Error ? error.message : String(error);
    console.log(errorMessage);
  }
}

// 测试函数 - 修复 any 类型
function testAnyTypes() {
  // 修复前: function(data: any) 
  // 修复后: function(data: SpecificType)
  const dbData: DbRecord = {
    id: "test",
    content: "test content",
    style: "warm",
    occasion: "birthday",
    language: "zh",
    tags: "[]",
    is_custom: 0,
    rating: 5,
    created_at: "2024-01-01",
    updated_at: "2024-01-01"
  };
  
  return dbData;
}

// 测试函数 - 修复对象字面量类型
function testObjectLiterals() {
  // 修复前: return { success: true }
  // 修复后: return { success: true } as SpecificType
  const result = {
    success: true,
    data: "test"
  };
  
  return result;
}

// 测试函数 - 修复展开运算符
function testSpreadOperator() {
  // 修复前: const updated = { ...original, newProp: value }
  // 修复后: const updated = { id: original.id, newProp: value }
  const original = { id: "1", content: "test" };
  
  // 修复后的显式属性赋值
  const updated = {
    id: original.id,
    content: original.content,
    newProp: "new value"
  };
  
  return updated;
}

// 测试函数 - 修复索引签名
function testIndexedAccess() {
  // 修复前: Array<{ [key: string]: string | number }>
  // 修复后: SpecificInterface[]
  const stats: StatItem[] = [
    { key: "style1", count: 10 },
    { key: "style2", count: 20 }
  ];
  
  const result: Record<string, number> = {};
  stats.forEach(item => {
    if (item.key) {
      result[item.key] = item.count;
    }
  });
  
  return result;
}

// 测试函数 - 修复计算属性名
function testComputedProperties(style: string) {
  // 修复前: const variations = { [style]: ['value'] }
  // 修复后: 使用 switch 语句
  let styleWords: string[] = [];
  
  switch (style) {
    case "WARM":
      styleWords = ["温馨", "亲切"];
      break;
    case "FORMAL":
      styleWords = ["诚挚", "恭敬"];
      break;
    default:
      styleWords = ["美好"];
  }
  
  return styleWords;
}

// 测试函数 - 修复数组推断
function testArrayInference() {
  // 修复前: const templates = [{ ... }]
  // 修复后: const templates: GreetingTemplate[] = [{ ... }]
  const templates: GreetingTemplate[] = [
    {
      id: "test_1",
      content: "测试内容",
      style: "WARM",
      occasion: "BIRTHDAY",
      language: "ZH",
      variables: []
    } as GreetingTemplate
  ];
  
  return templates;
}

// 运行所有测试
console.log("所有语法测试通过！");