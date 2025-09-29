/**
 * 代办事项服务 (简化版本)
 * 管理代办事项的增删改查和统计功能
 */

import { hilog } from '@kit.PerformanceAnalysisKit';
import { 
  Todo, 
  CreateTodoParams, 
  UpdateTodoParams, 
  TodoSearchParams, 
  TodoSearchResult, 
  TodoStatistics,
  CalendarDayTodos,
  TodoPriority,
  TodoStatus,
  TodoType,
  TodoOperationRecord,
  ChangeRecord,
  StatusStatistics,
  PriorityStatistics,
  TypeStatistics
} from '../../common/types/TodoTypes';
import { LogConstants } from '../../common/constants/AppConstants';

// 辅助类型定义
class TodoDateMap {
  private data: Map<string, Todo[]> = new Map();
  
  get(date: string): Todo[] {
    return this.data.get(date) || [];
  }
  
  set(date: string, todos: Todo[]): void {
    this.data.set(date, todos);
  }
  
  has(date: string): boolean {
    return this.data.has(date);
  }
}

export class TodoService {
  private static instance: TodoService;
  private todos: Todo[] = [];
  private operationRecords: TodoOperationRecord[] = [];

  private constructor() {
    this.initializeMockData();
  }

  static getInstance(): TodoService {
    if (!TodoService.instance) {
      TodoService.instance = new TodoService();
    }
    return TodoService.instance;
  }

  /**
   * 初始化模拟数据 (生产版本 - 清空测试数据)
   */
  private initializeMockData(): void {
    // 生产版本：清空所有测试数据，从空状态开始
    this.todos = [];

    hilog.info(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, 'Initialized TodoService with empty todo list for production');
  }

  /**
   * 复制代办事项
   */
  private copyTodo(todo: Todo): Todo {
    return {
      id: todo.id,
      title: todo.title,
      description: todo.description,
      date: todo.date,
      time: todo.time,
      type: todo.type,
      priority: todo.priority,
      status: todo.status,
      tags: todo.tags ? [...todo.tags] : undefined,
      isAllDay: todo.isAllDay,
      reminder: todo.reminder,
      reminderTime: todo.reminderTime,
      completedAt: todo.completedAt,
      createdAt: todo.createdAt,
      updatedAt: todo.updatedAt
    };
  }

  /**
   * 记录操作
   */
  private recordOperation(
    type: 'create' | 'update' | 'delete' | 'complete' | 'cancel',
    todoId: string,
    changes?: ChangeRecord,
    description?: string
  ): void {
    try {
      const record: TodoOperationRecord = {
        id: this.generateId(),
        type,
        todoId,
        changes,
        timestamp: new Date().toISOString(),
        description
      };

      this.operationRecords.unshift(record);
      
      // 只保留最近100条记录
      if (this.operationRecords.length > 100) {
        this.operationRecords = this.operationRecords.slice(0, 100);
      }

      hilog.info(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, `Recorded operation: ${type} for todo ${todoId}`);
    } catch (error) {
      hilog.error(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, `Failed to record operation: ${error}`);
    }
  }

  /**
   * 生成唯一ID
   */
  private generateId(): string {
    return `todo_${Date.now()}_${Math.random().toString(36).substring(2, 11)}`;
  }

  /**
   * 格式化日期为YYYY-MM-DD
   */
  private formatDate(date: Date): string {
    const year = date.getFullYear();
    const month = (date.getMonth() + 1).toString().padStart(2, '0');
    const day = date.getDate().toString().padStart(2, '0');
    return `${year}-${month}-${day}`;
  }

  /**
   * 添加天数
   */
  private addDays(date: Date, days: number): Date {
    const result = new Date(date);
    result.setDate(result.getDate() + days);
    return result;
  }

  /**
   * 创建代办事项
   */
  async createTodo(params: CreateTodoParams): Promise<Todo> {
    try {
      const now = new Date().toISOString();
      
      const todo: Todo = {
        id: this.generateId(),
        title: params.title.trim(),
        description: params.description?.trim(),
        date: params.date,
        time: params.time,
        type: params.type || TodoType.PERSONAL,
        priority: params.priority || TodoPriority.MEDIUM,
        status: TodoStatus.PENDING,
        tags: params.tags || [],
        isAllDay: params.isAllDay || false,
        reminder: params.reminder || false,
        reminderTime: params.reminderTime,
        createdAt: now,
        updatedAt: now
      };

      // 验证日期
      if (!this.validateDate(todo.date)) {
        throw new Error('Invalid date format');
      }

      this.todos.push(todo);
      
      this.recordOperation('create', todo.id, undefined, `创建代办事项: ${todo.title}`);

      hilog.info(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, `Created todo: ${todo.id}`);
      return todo;
    } catch (error) {
      hilog.error(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, `Failed to create todo: ${error}`);
      throw new Error('Failed to create todo');
    }
  }

  /**
   * 更新代办事项
   */
  async updateTodo(params: UpdateTodoParams): Promise<Todo | null> {
    try {
      const index = this.todos.findIndex(todo => todo.id === params.id);
      if (index === -1) {
        return null;
      }

      const oldTodo = this.copyTodo(this.todos[index]);
      const changes: ChangeRecord = {} as ChangeRecord;

      // 更新字段
      if (params.title !== undefined && params.title !== oldTodo.title) {
        this.todos[index].title = params.title;
        changes.title = { old: oldTodo.title, new: params.title };
      }
      if (params.description !== undefined && params.description !== oldTodo.description) {
        this.todos[index].description = params.description;
        changes.description = { old: oldTodo.description, new: params.description };
      }
      if (params.date !== undefined && params.date !== oldTodo.date) {
        this.todos[index].date = params.date;
        changes.date = { old: oldTodo.date, new: params.date };
      }
      if (params.time !== undefined && params.time !== oldTodo.time) {
        this.todos[index].time = params.time;
        changes.time = { old: oldTodo.time, new: params.time };
      }
      if (params.type !== undefined && params.type !== oldTodo.type) {
        this.todos[index].type = params.type;
        changes.type = { old: oldTodo.type, new: params.type };
      }
      if (params.priority !== undefined && params.priority !== oldTodo.priority) {
        this.todos[index].priority = params.priority;
        changes.priority = { old: oldTodo.priority, new: params.priority };
      }
      if (params.status !== undefined && params.status !== oldTodo.status) {
        this.todos[index].status = params.status;
        changes.status = { old: oldTodo.status, new: params.status };
      }
      if (params.tags !== undefined && JSON.stringify(params.tags) !== JSON.stringify(oldTodo.tags)) {
        this.todos[index].tags = params.tags;
        changes.tags = { old: oldTodo.tags, new: params.tags };
      }
      if (params.isAllDay !== undefined && params.isAllDay !== oldTodo.isAllDay) {
        this.todos[index].isAllDay = params.isAllDay;
        changes.isAllDay = { old: oldTodo.isAllDay, new: params.isAllDay };
      }
      if (params.reminder !== undefined && params.reminder !== oldTodo.reminder) {
        this.todos[index].reminder = params.reminder;
        changes.reminder = { old: oldTodo.reminder, new: params.reminder };
      }
      if (params.reminderTime !== undefined && params.reminderTime !== oldTodo.reminderTime) {
        this.todos[index].reminderTime = params.reminderTime;
        changes.reminderTime = { old: oldTodo.reminderTime, new: params.reminderTime };
      }

      // 更新修改时间
      this.todos[index].updatedAt = new Date().toISOString();

      this.recordOperation('update', params.id, changes, `更新代办事项: ${this.todos[index].title}`);

      hilog.info(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, `Updated todo: ${params.id}`);
      return this.todos[index];
    } catch (error) {
      hilog.error(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, `Failed to update todo: ${error}`);
      throw new Error('Failed to update todo');
    }
  }

  /**
   * 删除代办事项
   */
  async deleteTodo(id: string): Promise<boolean> {
    try {
      const index = this.todos.findIndex(todo => todo.id === id);
      if (index === -1) {
        return false;
      }

      const deletedTodo = this.todos[index];
      this.todos.splice(index, 1);
      
      this.recordOperation('delete', id, undefined, `删除代办事项: ${deletedTodo.title}`);

      hilog.info(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, `Deleted todo: ${id}`);
      return true;
    } catch (error) {
      hilog.error(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, `Failed to delete todo: ${error}`);
      throw new Error('Failed to delete todo');
    }
  }

  /**
   * 完成代办事项
   */
  async completeTodo(id: string): Promise<Todo | null> {
    const todo = await this.updateTodo({
      id,
      status: TodoStatus.COMPLETED
    });

    if (todo) {
      this.recordOperation('complete', id, undefined, `完成代办事项: ${todo.title}`);
    }

    return todo;
  }

  /**
   * 取消代办事项
   */
  async cancelTodo(id: string): Promise<Todo | null> {
    const todo = await this.updateTodo({
      id,
      status: TodoStatus.CANCELLED
    });

    if (todo) {
      this.recordOperation('cancel', id, undefined, `取消代办事项: ${todo.title}`);
    }

    return todo;
  }

  /**
   * 获取代办事项
   */
  async getTodo(id: string): Promise<Todo | null> {
    return this.todos.find(todo => todo.id === id) || null;
  }

  /**
   * 搜索代办事项
   */
  async searchTodos(params: TodoSearchParams): Promise<TodoSearchResult> {
    try {
      let filteredTodos = this.todos.slice();

      // 关键词搜索
      if (params.keyword) {
        const keyword = params.keyword.toLowerCase();
        filteredTodos = filteredTodos.filter(todo => 
          todo.title.toLowerCase().includes(keyword) ||
          (todo.description && todo.description.toLowerCase().includes(keyword)) ||
          (todo.tags && todo.tags.some(tag => tag.toLowerCase().includes(keyword)))
        );
      }

      // 日期过滤
      if (params.date) {
        filteredTodos = filteredTodos.filter(todo => todo.date === params.date);
      }

      if (params.startDate && params.endDate) {
        filteredTodos = filteredTodos.filter(todo => 
          todo.date >= params.startDate! && todo.date <= params.endDate!
        );
      }

      // 类型过滤
      if (params.type) {
        filteredTodos = filteredTodos.filter(todo => todo.type === params.type);
      }

      // 优先级过滤
      if (params.priority) {
        filteredTodos = filteredTodos.filter(todo => todo.priority === params.priority);
      }

      // 状态过滤
      if (params.status) {
        filteredTodos = filteredTodos.filter(todo => todo.status === params.status);
      }

      // 标签过滤
      if (params.tags && params.tags.length > 0) {
        filteredTodos = filteredTodos.filter(todo => 
          todo.tags && params.tags!.some(tag => todo.tags!.includes(tag))
        );
      }

      // 全天过滤
      if (params.isAllDay !== undefined) {
        filteredTodos = filteredTodos.filter(todo => todo.isAllDay === params.isAllDay);
      }

      // 提醒过滤
      if (params.hasReminder !== undefined) {
        filteredTodos = filteredTodos.filter(todo => todo.reminder === params.hasReminder);
      }

      // 排序
      const sortBy = params.sortBy || 'date';
      const sortOrder = params.sortOrder || 'asc';
      
      filteredTodos.sort((a, b) => {
        let valueA: string | number;
        let valueB: string | number;
        
        switch (sortBy) {
          case 'date':
            valueA = a.date + (a.time || '');
            valueB = b.date + (b.time || '');
            break;
          case 'priority':
            // 使用switch语句避免indexed signatures
            const getPriorityValue = (priority: TodoPriority): number => {
              switch (priority) {
                case TodoPriority.URGENT: return 4;
                case TodoPriority.HIGH: return 3;
                case TodoPriority.MEDIUM: return 2;
                case TodoPriority.LOW: return 1;
                default: return 0;
              }
            };
            valueA = getPriorityValue(a.priority);
            valueB = getPriorityValue(b.priority);
            break;
          case 'createdAt':
            valueA = a.createdAt;
            valueB = b.createdAt;
            break;
          case 'title':
            valueA = a.title;
            valueB = b.title;
            break;
          default:
            valueA = a.date;
            valueB = b.date;
        }

        if (sortOrder === 'asc') {
          return valueA < valueB ? -1 : valueA > valueB ? 1 : 0;
        } else {
          return valueA > valueB ? -1 : valueA < valueB ? 1 : 0;
        }
      });

      // 分页
      const page = params.page || 1;
      const pageSize = params.pageSize || 20;
      const startIndex = (page - 1) * pageSize;
      const endIndex = startIndex + pageSize;
      
      const paginatedTodos = filteredTodos.slice(startIndex, endIndex);

      return {
        todos: paginatedTodos,
        total: filteredTodos.length,
        page,
        pageSize,
        totalPages: Math.ceil(filteredTodos.length / pageSize)
      };
    } catch (error) {
      hilog.error(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, `Failed to search todos: ${error}`);
      return {
        todos: [],
        total: 0,
        page: 1,
        pageSize: 20,
        totalPages: 0
      };
    }
  }

  /**
   * 获取日历日期的代办事项
   */
  async getCalendarDayTodos(date: string): Promise<CalendarDayTodos> {
    try {
      const dayTodos = this.todos.filter(todo => todo.date === date);
      
      return {
        date,
        todos: dayTodos,
        total: dayTodos.length,
        completedCount: dayTodos.filter(todo => todo.status === TodoStatus.COMPLETED).length,
        hasHighPriority: dayTodos.some(todo => todo.priority === TodoPriority.HIGH || todo.priority === TodoPriority.URGENT),
        hasReminder: dayTodos.some(todo => todo.reminder)
      };
    } catch (error) {
      hilog.error(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, `Failed to get calendar day todos: ${error}`);
      return {
        date,
        todos: [],
        total: 0,
        completedCount: 0,
        hasHighPriority: false,
        hasReminder: false
      };
    }
  }

  /**
   * 获取日期范围内的代办事项
   */
  async getTodosByDateRange(startDate: string, endDate: string): Promise<CalendarDayTodos[]> {
    try {
      const rangeTodos = this.todos.filter(todo => 
        todo.date >= startDate && todo.date <= endDate
      );

      // 按日期分组
      const groupedByDate = new TodoDateMap();
      rangeTodos.forEach(todo => {
        if (!groupedByDate.has(todo.date)) {
          groupedByDate.set(todo.date, []);
        }
        const todos = groupedByDate.get(todo.date);
        todos.push(todo);
        groupedByDate.set(todo.date, todos);
      });

      // 生成日期范围内的每一天
      const result: CalendarDayTodos[] = [];
      const start = new Date(startDate);
      const end = new Date(endDate);
      
      for (let d = new Date(start); d <= end; d.setDate(d.getDate() + 1)) {
        const dateStr = this.formatDate(d);
        const dayTodos = groupedByDate.get(dateStr);
        
        result.push({
          date: dateStr,
          todos: dayTodos,
          total: dayTodos.length,
          completedCount: dayTodos.filter(todo => todo.status === TodoStatus.COMPLETED).length,
          hasHighPriority: dayTodos.some(todo => todo.priority === TodoPriority.HIGH || todo.priority === TodoPriority.URGENT),
          hasReminder: dayTodos.some(todo => todo.reminder)
        });
      }

      return result;
    } catch (error) {
      hilog.error(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, `Failed to get todos by date range: ${error}`);
      return [];
    }
  }

  /**
   * 获取代办事项统计
   */
  async getTodoStatistics(): Promise<TodoStatistics> {
    try {
      const today = this.formatDate(new Date());
      const thisWeekStart = this.formatDate(this.addDays(new Date(), -new Date().getDay()));
      const thisMonthStart = this.formatDate(new Date(new Date().getFullYear(), new Date().getMonth(), 1));

      const byStatus: StatusStatistics = {
        pending: 0,
        in_progress: 0,
        completed: 0,
        cancelled: 0
      };

      const byPriority: PriorityStatistics = {
        low: 0,
        medium: 0,
        high: 0,
        urgent: 0
      };

      const byType: TypeStatistics = {
        personal: 0,
        work: 0,
        birthday: 0,
        holiday: 0,
        anniversary: 0,
        other: 0
      };

      let todayCount = 0;
      let thisWeekCount = 0;
      let thisMonthCount = 0;
      let overdueCount = 0;

      this.todos.forEach(todo => {
        // 统计状态
        switch (todo.status) {
          case TodoStatus.PENDING:
            byStatus.pending++;
            break;
          case TodoStatus.IN_PROGRESS:
            byStatus.in_progress++;
            break;
          case TodoStatus.COMPLETED:
            byStatus.completed++;
            break;
          case TodoStatus.CANCELLED:
            byStatus.cancelled++;
            break;
        }
        
        // 统计优先级
        switch (todo.priority) {
          case TodoPriority.LOW:
            byPriority.low++;
            break;
          case TodoPriority.MEDIUM:
            byPriority.medium++;
            break;
          case TodoPriority.HIGH:
            byPriority.high++;
            break;
          case TodoPriority.URGENT:
            byPriority.urgent++;
            break;
        }
        
        // 统计类型
        switch (todo.type) {
          case TodoType.PERSONAL:
            byType.personal++;
            break;
          case TodoType.WORK:
            byType.work++;
            break;
          case TodoType.BIRTHDAY:
            byType.birthday++;
            break;
          case TodoType.HOLIDAY:
            byType.holiday++;
            break;
          case TodoType.ANNIVERSARY:
            byType.anniversary++;
            break;
          case TodoType.OTHER:
            byType.other++;
            break;
        }

        // 统计今天
        if (todo.date === today) {
          todayCount++;
        }

        // 统计本周
        if (todo.date >= thisWeekStart) {
          thisWeekCount++;
        }

        // 统计本月
        if (todo.date >= thisMonthStart) {
          thisMonthCount++;
        }

        // 统计过期（未完成且日期已过）
        if (todo.status !== TodoStatus.COMPLETED && todo.status !== TodoStatus.CANCELLED && todo.date < today) {
          overdueCount++;
        }
      });

      return {
        total: this.todos.length,
        byStatus,
        byPriority,
        byType,
        todayCount,
        thisWeekCount,
        thisMonthCount,
        overdueCount
      };
    } catch (error) {
      hilog.error(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, `Failed to get todo statistics: ${error}`);
      return {
        total: 0,
        byStatus: { pending: 0, in_progress: 0, completed: 0, cancelled: 0 } as StatusStatistics,
        byPriority: { low: 0, medium: 0, high: 0, urgent: 0 } as PriorityStatistics,
        byType: { personal: 0, work: 0, birthday: 0, holiday: 0, anniversary: 0, other: 0 } as TypeStatistics,
        todayCount: 0,
        thisWeekCount: 0,
        thisMonthCount: 0,
        overdueCount: 0
      };
    }
  }

  /**
   * 获取操作记录
   */
  async getOperationRecords(limit: number = 50): Promise<TodoOperationRecord[]> {
    return this.operationRecords.slice(0, limit);
  }

  /**
   * 清除所有数据
   */
  async clearAllData(): Promise<void> {
    try {
      this.todos = [];
      this.operationRecords = [];
      hilog.info(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, 'All todo data cleared');
    } catch (error) {
      hilog.error(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, `Failed to clear todo data: ${error}`);
      throw new Error('Failed to clear todo data');
    }
  }

  /**
   * 验证日期格式
   */
  private validateDate(dateString: string): boolean {
    const regex = /^\d{4}-\d{2}-\d{2}$/;
    if (!regex.test(dateString)) {
      return false;
    }
    
    const date = new Date(dateString);
    return !isNaN(date.getTime());
  }
}