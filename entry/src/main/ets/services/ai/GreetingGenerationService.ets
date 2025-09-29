/**
 * 祝福语生成服务
 * 支持AI智能生成个性化祝福语，包含流式和非流式输出
 */

import { hilog } from '@kit.PerformanceAnalysisKit';
import { http } from '@kit.NetworkKit';
import {
  GreetingGenerateParams,
  AIGreetingRequest,
  AIGreetingResponse,
  GreetingStyle,
  GreetingOccasion,
  GreetingLanguage
} from '../../common/types/GreetingTypes';
import { Contact } from '../../common/types/ContactTypes';
import { RelationType, Gender } from '../../common/types/CommonTypes';
import { LogConstants } from '../../common/constants/AppConstants';
import { SimpleAIService, GenerationParams } from './SimpleAIService';

// 流式输出回调类型
export type StreamCallback = (chunk: string, isComplete: boolean) => void;

// 生成结果类型
interface GenerationResultType {
  main: string;
  alternatives: string[];
}

// 祝福语生成结果
export interface GreetingGenerationResult {
  success: boolean;
  content: string;
  alternatives: string[];
  confidence: number;
  processingTime: number;
  isStreaming?: boolean;
  error?: string;
}

// 联系人信息摘要
export interface ContactSummary {
  name: string;
  age?: number;
  gender: string;
  relation: string;
  occupation?: string;
  interests?: string[];
  personality?: string[];
  favoriteFoods?: string[];
  notes?: string;
}

/**
 * 祝福语生成服务
 */
export class GreetingGenerationService {
  private static instance: GreetingGenerationService;
  private aiService: SimpleAIService;

  private constructor() {
    this.aiService = SimpleAIService.getInstance();
  }

  static getInstance(): GreetingGenerationService {
    if (!GreetingGenerationService.instance) {
      GreetingGenerationService.instance = new GreetingGenerationService();
    }
    return GreetingGenerationService.instance;
  }

  /**
   * 生成个性化祝福语（非流式）
   */
  async generateGreeting(params: GreetingGenerateParams): Promise<GreetingGenerationResult> {
    const startTime = Date.now();

    try {
      hilog.info(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, `[GreetingGenerationService] Starting greeting generation for ${params.contact.name}`);

      // 转换参数格式给SimpleAIService
      const aiParams: GenerationParams = {
        contact: params.contact,
        style: params.style,
        occasion: params.occasion,
        customPrompt: params.customPrompt,
        includeAge: params.includeAge,
        includeRelation: params.includeRelation,
        includeEmoji: params.includeEmoji,
        greetingDescription: params.greetingDescription,
        targetWordCount: params.targetWordCount
      };

      hilog.info(LogConstants.DOMAIN_APP, LogConstants.TAG_APP,
        `[GreetingGenerationService] Calling SimpleAIService with params - greetingDescription: ${params.greetingDescription || 'none'}, targetWordCount: ${params.targetWordCount || 'default'}`);

      hilog.info(LogConstants.DOMAIN_APP, LogConstants.TAG_APP,
        `[GreetingGenerationService] Full params object: greetingDescription='${params.greetingDescription}', targetWordCount=${params.targetWordCount}, contact='${params.contact.name}', style='${params.style}', occasion='${params.occasion}'`);

      // 调用真实AI服务
      const generatedContent = await this.aiService.generateGreeting(aiParams);

      const processingTime = Date.now() - startTime;

      const result: GreetingGenerationResult = {
        success: true,
        content: generatedContent,
        alternatives: [], // SimpleAIService生成单个结果
        confidence: 0.95,
        processingTime,
        isStreaming: false
      };

      hilog.info(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, `[GreetingGenerationService] Greeting generation completed in ${processingTime}ms, length: ${generatedContent.length} chars`);
      return result;

    } catch (error) {
      hilog.error(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, `[GreetingGenerationService] Failed to generate greeting: ${error}`);

      return {
        success: false,
        content: '',
        alternatives: [],
        confidence: 0,
        processingTime: Date.now() - startTime,
        error: `生成失败：${error}`
      };
    }
  }

  /**
   * 生成个性化祝福语（流式输出）
   */
  async generateGreetingStream(
    params: GreetingGenerateParams,
    onChunk: StreamCallback
  ): Promise<GreetingGenerationResult> {
    const startTime = Date.now();

    try {
      hilog.info(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, `Starting streaming greeting generation for ${params.contact.name}`);

      // 提取联系人信息
      const contactSummary = this.extractContactInfo(params.contact);

      // 构建生成prompt
      const prompt = this.buildPrompt(contactSummary, params);

      // 模拟流式AI生成
      const generatedContent = await this.simulateStreamingGeneration(prompt, params, onChunk);

      const processingTime = Date.now() - startTime;

      const result: GreetingGenerationResult = {
        success: true,
        content: generatedContent,
        alternatives: [],
        confidence: 0.95,
        processingTime,
        isStreaming: true
      };

      hilog.info(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, `Streaming greeting generation completed in ${processingTime}ms`);
      return result;

    } catch (error) {
      hilog.error(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, `Failed to generate streaming greeting: ${error}`);

      // 通知错误
      onChunk('', true);

      return {
        success: false,
        content: '',
        alternatives: [],
        confidence: 0,
        processingTime: Date.now() - startTime,
        isStreaming: true,
        error: `流式生成失败：${error}`
      };
    }
  }

  /**
   * 批量生成多个祝福语选项
   */
  async generateMultipleGreetings(
    params: GreetingGenerateParams,
    count: number = 3
  ): Promise<GreetingGenerationResult> {
    const startTime = Date.now();

    try {
      hilog.info(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, `Generating ${count} greeting options for ${params.contact.name}`);

      const contactSummary = this.extractContactInfo(params.contact);
      const prompt = this.buildPrompt(contactSummary, params);

      // 生成多个选项
      const generatedOptions = await this.simulateMultipleGeneration(prompt, params, count);

      const processingTime = Date.now() - startTime;

      const result: GreetingGenerationResult = {
        success: true,
        content: generatedOptions[0] || '',
        alternatives: generatedOptions.slice(1),
        confidence: 0.92,
        processingTime
      };

      hilog.info(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, `Multiple greeting generation completed in ${processingTime}ms`);
      return result;

    } catch (error) {
      hilog.error(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, `Failed to generate multiple greetings: ${error}`);

      return {
        success: false,
        content: '',
        alternatives: [],
        confidence: 0,
        processingTime: Date.now() - startTime,
        error: `批量生成失败：${error}`
      };
    }
  }

  /**
   * 提取联系人关键信息
   */
  private extractContactInfo(contact: Contact): ContactSummary {
    return {
      name: contact.name,
      age: contact.birthday?.age,
      gender: this.getGenderText(contact.gender),
      relation: this.getRelationText(contact.relation),
      occupation: contact.occupation,
      interests: contact.interests,
      personality: this.extractPersonalityTraits(contact.notes),
      favoriteFoods: contact.favoriteFoods,
      notes: contact.notes
    };
  }

  /**
   * 构建AI生成prompt
   */
  private buildPrompt(contactSummary: ContactSummary, params: GreetingGenerateParams): string {
    const occasion = params.occasion;
    const style = params.style;
    const language = params.language || 'zh_CN';

    let prompt = `请为以下联系人生成一条个性化的${this.getOccasionText(occasion)}祝福语：\n\n`;

    // 联系人基本信息
    prompt += `联系人信息：\n`;
    prompt += `- 姓名：${contactSummary.name}\n`;
    prompt += `- 关系：${contactSummary.relation}\n`;

    if (contactSummary.age) {
      prompt += `- 年龄：${contactSummary.age}岁\n`;
    }

    if (contactSummary.gender && contactSummary.gender !== '未知') {
      prompt += `- 性别：${contactSummary.gender}\n`;
    }

    if (contactSummary.occupation) {
      prompt += `- 职业：${contactSummary.occupation}\n`;
    }

    // 兴趣爱好
    if (contactSummary.interests && contactSummary.interests.length > 0) {
      prompt += `- 兴趣爱好：${contactSummary.interests.join('、')}\n`;
    }

    // 性格特点
    if (contactSummary.personality && contactSummary.personality.length > 0) {
      prompt += `- 性格特点：${contactSummary.personality.join('、')}\n`;
    }

    // 喜欢的食物
    if (contactSummary.favoriteFoods && contactSummary.favoriteFoods.length > 0) {
      prompt += `- 喜欢的食物：${contactSummary.favoriteFoods.join('、')}\n`;
    }

    // 备注信息
    if (contactSummary.notes) {
      prompt += `- 备注：${contactSummary.notes}\n`;
    }

    prompt += `\n生成要求：\n`;
    prompt += `- 风格：${this.getStyleText(style)}\n`;
    prompt += `- 场合：${this.getOccasionText(occasion)}\n`;
    prompt += `- 语言：${language === 'zh_CN' ? '中文' : '英文'}\n`;
    prompt += `- 长度：50-150字\n`;

    if (params.includeEmoji) {
      prompt += `- 包含适当的表情符号\n`;
    }

    if (params.customPrompt) {
      prompt += `- 特殊要求：${params.customPrompt}\n`;
    }

    prompt += `\n请生成温暖、真诚且个性化的祝福语，体现出对这个人的了解和关心。`;

    return prompt;
  }

  /**
   * 模拟AI生成（实际项目中替换为真实AI API调用）
   */
  private async simulateAIGeneration(prompt: string, params: GreetingGenerateParams): Promise<GenerationResultType> {
    // 模拟网络延迟
    await this.delay(1000 + Math.random() * 2000);

    const contact = params.contact;
    const style = params.style;
    const occasion = params.occasion;
    const templates = this.getGreetingTemplates(style, occasion);

    // 根据联系人信息个性化模板
    const personalizedGreetings = templates.map(template =>
      this.personalizeTemplate(template, contact)
    );

    const result: GenerationResultType = {
      main: personalizedGreetings[0],
      alternatives: personalizedGreetings.slice(1, 3)
    };

    return result;
  }

  /**
   * 模拟流式生成
   */
  private async simulateStreamingGeneration(
    prompt: string,
    params: GreetingGenerateParams,
    onChunk: StreamCallback
  ): Promise<string> {
    const contact = params.contact;
    const style = params.style;
    const occasion = params.occasion;
    const template = this.getGreetingTemplates(style, occasion)[0];
    const fullContent = this.personalizeTemplate(template, contact);

    // 模拟逐字流式输出
    const chunks = fullContent.split('');
    let currentContent = '';

    for (let i = 0; i < chunks.length; i++) {
      currentContent += chunks[i];

      // 模拟网络延迟
      await this.delay(50 + Math.random() * 100);

      // 发送chunk
      onChunk(chunks[i], false);
    }

    // 发送完成信号
    onChunk('', true);

    return fullContent;
  }

  /**
   * 模拟批量生成
   */
  private async simulateMultipleGeneration(
    prompt: string,
    params: GreetingGenerateParams,
    count: number
  ): Promise<string[]> {
    await this.delay(1500 + Math.random() * 1000);

    const contact = params.contact;
    const style = params.style;
    const occasion = params.occasion;
    const templates = this.getGreetingTemplates(style, occasion);

    const results: string[] = [];
    for (let i = 0; i < Math.min(count, templates.length); i++) {
      results.push(this.personalizeTemplate(templates[i], contact));
    }

    return results;
  }

  /**
   * 获取祝福语模板
   */
  private getGreetingTemplates(style: GreetingStyle, occasion: GreetingOccasion): string[] {
    const templates: Record<string, Record<string, string[]>> = {
      [GreetingStyle.WARM]: {
        [GreetingOccasion.BIRTHDAY]: [
          '亲爱的{name}，在这个特别的日子里，愿你被爱包围，被幸福环绕！{age_wish}希望你的每一个梦想都能实现，每一天都充满欢声笑语。{emoji}',
          '最温暖的生日祝福送给{relation_name}！{age_text}愿这新的一岁带给你更多的智慧、健康和快乐。{hobby_wish}{emoji}',
          '{name}，生日快乐！感谢你一直以来的{relation_quality}，愿你的人生如{hobby_metaphor}般精彩纷呈！{emoji}'
        ],
        [GreetingOccasion.HOLIDAY]: [
          '节日快乐，{name}！愿这个美好的节日为你带来温馨与快乐，{hobby_wish}祝你节日愉快！{emoji}',
          '在这个特殊的节日里，想念我们的{relation_name}。愿节日的喜悦与温暖常伴你左右！{emoji}',
          '{name}，节日的钟声为你而响！愿你在这个节日里收获满满的幸福和美好回忆。{emoji}'
        ]
      },
      [GreetingStyle.HUMOROUS]: {
        [GreetingOccasion.BIRTHDAY]: [
          '哈哈，{name}又老了一岁！{age_joke}不过别担心，{hobby_joke}生日快乐，希望你永远保持这份{personality_trait}！{emoji}',
          '听说今天有人过生日？{name}，{age_humor}愿你的烦恼像{food_humor}一样消失得无影无踪！{emoji}',
          '{relation_name}，{birthday_humor}虽然{age_text}，但你的{hobby}技能还是那么厉害！生日快乐！{emoji}'
        ]
      },
      [GreetingStyle.FORMAL]: {
        [GreetingOccasion.BIRTHDAY]: [
          '尊敬的{name}，在您的生辰之际，谨致以最诚挚的祝福。{age_formal}愿您身体健康，工作顺利，万事如意！{emoji}',
          '值此{name}生辰之际，恭祝您生日快乐！{career_wish}愿您的人生道路越走越宽广。{emoji}',
          '祝贺{name}生日快乐！{age_formal}愿您在新的一年里事业有成，身体健康，家庭幸福！{emoji}'
        ]
      },
      [GreetingStyle.POETIC]: {
        [GreetingOccasion.BIRTHDAY]: [
          '岁月如歌，今日为{name}而奏响。{age_poetic}愿时光温柔以待，愿{hobby_poetic}如诗如画。生辰快乐！{emoji}',
          '春花秋月何时了，{name}生辰知多少。{age_verse}愿君如{nature_metaphor}，岁岁年年皆安好。{emoji}',
          '{name}，如{season_metaphor}般美好的你，在这个特别的日子里，愿所有美好都与你同在。{emoji}'
        ]
      }
    };

    const styleTemplates = templates[style] || templates[GreetingStyle.WARM];
    const occasionTemplates = styleTemplates[occasion] || styleTemplates[GreetingOccasion.BIRTHDAY];

    return occasionTemplates || [
      '亲爱的{name}，在这个特别的日子里，送上我最真挚的祝福！愿你永远快乐幸福！{emoji}'
    ];
  }

  /**
   * 个性化模板
   */
  private personalizeTemplate(template: string, contact: Contact): string {
    let result = template;

    // 基本信息替换
    result = result.replace(/{name}/g, contact.name);
    result = result.replace(/{relation_name}/g, this.getRelationName(contact));

    // 年龄相关
    if (contact.birthday?.age) {
      const age = contact.birthday.age;
      result = result.replace(/{age_text}/g, `${age}岁`);
      result = result.replace(/{age_wish}/g, this.getAgeWish(age));
      result = result.replace(/{age_joke}/g, this.getAgeJoke(age));
      result = result.replace(/{age_humor}/g, this.getAgeHumor(age));
      result = result.replace(/{age_formal}/g, this.getAgeFormal(age));
      result = result.replace(/{age_poetic}/g, this.getAgePoetic(age));
      result = result.replace(/{age_verse}/g, this.getAgeVerse(age));
    } else {
      result = result.replace(/{age_\w+}/g, '');
    }

    // 兴趣爱好相关
    if (contact.interests && contact.interests.length > 0) {
      const hobby = contact.interests[0];
      result = result.replace(/{hobby}/g, hobby);
      result = result.replace(/{hobby_wish}/g, this.getHobbyWish(hobby));
      result = result.replace(/{hobby_joke}/g, this.getHobbyJoke(hobby));
      result = result.replace(/{hobby_metaphor}/g, this.getHobbyMetaphor(hobby));
      result = result.replace(/{hobby_poetic}/g, this.getHobbyPoetic(hobby));
    } else {
      result = result.replace(/{hobby[^}]*}/g, '');
    }

    // 职业相关
    if (contact.occupation) {
      result = result.replace(/{career_wish}/g, this.getCareerWish(contact.occupation));
    } else {
      result = result.replace(/{career_wish}/g, '');
    }

    // 性格特点
    if (contact.notes) {
      const personality = this.extractPersonalityTraits(contact.notes);
      if (personality.length > 0) {
        result = result.replace(/{personality_trait}/g, personality[0]);
      }
    }
    result = result.replace(/{personality_trait}/g, '活力');

    // 关系特质
    result = result.replace(/{relation_quality}/g, this.getRelationQuality(contact.relation));

    // 食物幽默
    if (contact.favoriteFoods && contact.favoriteFoods.length > 0) {
      result = result.replace(/{food_humor}/g, contact.favoriteFoods[0]);
    } else {
      result = result.replace(/{food_humor}/g, '烦恼');
    }

    // 诗意表达
    result = result.replace(/{nature_metaphor}/g, this.getNatureMetaphor());
    result = result.replace(/{season_metaphor}/g, this.getSeasonMetaphor());

    // 生日幽默
    result = result.replace(/{birthday_humor}/g, this.getBirthdayHumor());

    // 表情符号
    result = result.replace(/{emoji}/g, '🎉✨');

    // 清理未替换的占位符
    result = result.replace(/{[^}]*}/g, '');

    // 清理多余空格
    result = result.replace(/\s+/g, ' ').trim();

    return result;
  }

  /**
   * 辅助方法 - 获取性别文本
   */
  private getGenderText(gender: Gender): string {
    switch (gender) {
      case Gender.MALE: return '男';
      case Gender.FEMALE: return '女';
      default: return '未知';
    }
  }

  /**
   * 辅助方法 - 获取关系文本
   */
  private getRelationText(relation: RelationType): string {
    switch (relation) {
      case RelationType.FAMILY: return '家人';
      case RelationType.FRIEND: return '朋友';
      case RelationType.COLLEAGUE: return '同事';
      default: return '朋友';
    }
  }

  /**
   * 辅助方法 - 获取场合文本
   */
  private getOccasionText(occasion: GreetingOccasion): string {
    switch (occasion) {
      case GreetingOccasion.BIRTHDAY: return '生日';
      case GreetingOccasion.HOLIDAY: return '节日';
      case GreetingOccasion.NEW_YEAR: return '新年';
      case GreetingOccasion.SPRING_FESTIVAL: return '春节';
      default: return '生日';
    }
  }

  /**
   * 辅助方法 - 获取风格文本
   */
  private getStyleText(style: GreetingStyle): string {
    switch (style) {
      case GreetingStyle.WARM: return '温馨';
      case GreetingStyle.HUMOROUS: return '幽默';
      case GreetingStyle.FORMAL: return '正式';
      case GreetingStyle.POETIC: return '诗意';
      default: return '温馨';
    }
  }

  /**
   * 从备注中提取性格特点
   */
  private extractPersonalityTraits(notes?: string): string[] {
    if (!notes) return [];

    const traits = ['开朗', '幽默', '认真', '细心', '热情', '温柔', '坚强', '乐观'];
    return traits.filter(trait => notes.includes(trait));
  }

  // 以下是各种个性化替换的辅助方法
  private getRelationName(contact: Contact): string {
    const prefix = this.getRelationText(contact.relation);
    return `${prefix}${contact.name}`;
  }

  private getAgeWish(age: number): string {
    if (age < 18) return '愿你健康成长，学业进步！';
    if (age < 30) return '愿你青春永驻，前程似锦！';
    if (age < 50) return '愿你事业有成，家庭幸福！';
    return '愿你身体健康，福如东海！';
  }

  private getAgeJoke(age: number): string {
    if (age < 25) return '虽然又老了一岁，但还是个小年轻！';
    if (age < 40) return '这个年纪正是人生的黄金时期呢！';
    return '经验值又增加了，智慧+1！';
  }

  private getAgeHumor(age: number): string {
    return `${age}岁的你依然那么有活力，`;
  }

  private getAgeFormal(age: number): string {
    return `值此您${age}岁华诞之际，`;
  }

  private getAgePoetic(age: number): string {
    return `${age}载春秋如歌，`;
  }

  private getAgeVerse(age: number): string {
    return `${age}年华似水流，`;
  }

  private getHobbyWish(hobby: string): string {
    return `愿你在${hobby}的道路上越走越远！`;
  }

  private getHobbyJoke(hobby: string): string {
    return `继续保持你的${hobby}爱好，`;
  }

  private getHobbyMetaphor(hobby: string): string {
    const metaphors: Record<string, string> = {
      '音乐': '美妙的乐章',
      '绘画': '绚烂的画卷',
      '运动': '精彩的比赛',
      '阅读': '智慧的海洋',
      '旅行': '奇妙的旅程'
    };
    return metaphors[hobby] || '精彩的人生';
  }

  private getHobbyPoetic(hobby: string): string {
    return `${hobby}如诗如画`;
  }

  private getCareerWish(occupation: string): string {
    return `愿您在${occupation}领域再创佳绩！`;
  }

  private getRelationQuality(relation: RelationType): string {
    switch (relation) {
      case RelationType.FAMILY: return '亲情与陪伴';
      case RelationType.FRIEND: return '友谊与支持';
      case RelationType.COLLEAGUE: return '合作与帮助';
      default: return '陪伴与关怀';
    }
  }

  private getNatureMetaphor(): string {
    const metaphors = ['春花', '夏荷', '秋月', '冬梅', '山川', '星辰'];
    return metaphors[Math.floor(Math.random() * metaphors.length)];
  }

  private getSeasonMetaphor(): string {
    const metaphors = ['春日暖阳', '夏日清风', '秋日金桂', '冬日雪花'];
    return metaphors[Math.floor(Math.random() * metaphors.length)];
  }

  private getBirthdayHumor(): string {
    const humors = [
      '听说今天有人要收礼物？',
      '又到了每年一度的许愿日！',
      '生日蛋糕已经准备好了吗？',
      '今天是你的专属节日！'
    ];
    return humors[Math.floor(Math.random() * humors.length)];
  }

  private delay(ms: number): Promise<void> {
    return new Promise(resolve => setTimeout(resolve, ms));
  }
}