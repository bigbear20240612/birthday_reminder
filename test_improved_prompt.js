// 测试改进后的prompt策略
const https = require('https');

const apiKey = '038135b3e23e4c0cb88f0ccd4befe7e5.HVgaTCspjkmb1bUd';
const url = 'https://open.bigmodel.cn/api/paas/v4/chat/completions';

// 使用改进后的prompt格式
const prompt = `我正在为我的联系人生成生日祝福语。

联系人信息：
- 姓名：李明
- 关系：大学同学
- 年龄：25岁
- 性别：男性

用户描述的情感和内容：
大学校友

请根据以上描述，转换为真实、富有情感的祝福语内容。

【重要：字数要求】请严格按照以下结构写满200字：
- 第一部分（约60字）：回忆和描述你们的关系
- 第二部分（约80字）：生日祝福的具体内容
- 第三部分（约60字）：对未来的美好祝愿

请确保内容丰富详细，每个部分都要充分展开，总字数必须达到200字左右（不少于180字）。

生成要求：
1. 风格：温馨祝福
2. 场合：生日庆祝
3. 语言：中文
4. 长度：200字
5. 包含适当的表情符号
6. 在祝福语中体现年龄信息
7. 体现你们的关系
8. 真诚、个性化、有温度
9. 将用户描述的情感转换为感人的祝福语表达
10. 每次生成都要有不同的表达方式和角度
11. 避免重复常见的祝福语句式
12. 创意方向：从温暖的回忆开始
13. 语言风格：请使用流畅自然的表达
14. 多样性要求：请确保这次生成的内容与之前完全不同，采用全新的词汇、句式和表达角度

⚠️ 重要提醒：请务必写满200字，内容要详细充实，不要过于简洁！
请直接输出祝福语内容，不需要其他说明文字。`;

const requestData = JSON.stringify({
  model: 'glm-4-flash',
  messages: [
    {
      role: 'user',
      content: prompt
    }
  ],
  max_tokens: 800,
  temperature: 0.8
});

const options = {
  method: 'POST',
  headers: {
    'Authorization': `Bearer ${apiKey}`,
    'Content-Type': 'application/json',
    'Content-Length': Buffer.byteLength(requestData)
  }
};

console.log('Testing improved prompt strategy for 200 characters...');

const req = https.request(url, options, (res) => {
  let data = '';
  res.on('data', (chunk) => {
    data += chunk;
  });

  res.on('end', () => {
    try {
      const response = JSON.parse(data);
      if (response.choices && response.choices[0] && response.choices[0].message) {
        const content = response.choices[0].message.content;
        console.log('Generated Content:');
        console.log('='.repeat(60));
        console.log(content);
        console.log('='.repeat(60));
        console.log('Content Length:', content.length + ' characters');
        console.log('Completion Tokens:', response.usage.completion_tokens);

        // 字数分析
        if (content.length >= 180 && content.length <= 220) {
          console.log('✅ 优秀！字数达到要求 (180-220字)');
        } else if (content.length >= 160) {
          console.log('⚠️ 基本达标，但仍可改进 (160+字)');
        } else if (content.length >= 140) {
          console.log('🔄 有所改善，但未达预期 (140+字)');
        } else {
          console.log('❌ 字数仍然不足 (<140字)');
        }

        // 改善程度评估
        const previousLength = 128; // 之前的测试结果
        const improvement = content.length - previousLength;
        console.log(`📈 改善情况: ${improvement > 0 ? '+' : ''}${improvement}字 (相比之前的${previousLength}字)`);
      }
    } catch (e) {
      console.log('Failed to parse JSON response:', data);
    }
  });
});

req.on('error', (error) => {
  console.error('Request Error:', error);
});

req.write(requestData);
req.end();