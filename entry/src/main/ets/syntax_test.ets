/**
 * 简单的语法测试文件
 * 用于验证ArkTS语法是否正确
 */

// 测试导入
import { TodoService } from './services/todo/TodoService';
import { LLMService } from './services/llm/LLMService';
import { LunarService } from './services/lunar/LunarService';
import { OnlineLunarService } from './services/lunar/OnlineLunarService';

// 测试实例创建
const todoService = TodoService.getInstance();
const llmService = LLMService.getInstance();
const lunarService = LunarService.getInstance();
const onlineLunarService = OnlineLunarService.getInstance();

console.log('所有服务实例创建成功');
console.log('语法测试通过');