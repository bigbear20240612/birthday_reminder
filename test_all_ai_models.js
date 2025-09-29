// 测试所有AI模型的API连接状态
const https = require('https');

// 定义所有AI模型的配置
const aiModels = [
  {
    name: '智谱AI (glm-4-flash)',
    url: 'https://open.bigmodel.cn/api/paas/v4/chat/completions',
    apiKey: '038135b3e23e4c0cb88f0ccd4befe7e5.HVgaTCspjkmb1bUd',
    model: 'glm-4-flash',
    needsCompletion: false // 智谱AI使用完整URL
  },
  {
    name: 'DeepSeek (deepseek-chat)',
    url: 'https://api.deepseek.com/v1/chat/completions',
    apiKey: 'sk-6b012dff56c7477890de2d62935b8173',
    model: 'deepseek-chat',
    needsCompletion: false
  },
  {
    name: 'OpenAI (gpt-3.5-turbo)',
    url: 'https://api.openai.com/v1/chat/completions',
    apiKey: 'sk-test-key-placeholder',
    model: 'gpt-3.5-turbo',
    needsCompletion: false
  },
  {
    name: 'Kimi (moonshot-v1-8k)',
    url: 'https://api.moonshot.cn/v1/chat/completions',
    apiKey: 'sk-test-key-placeholder',
    model: 'moonshot-v1-8k',
    needsCompletion: false
  }
];

// 测试单个AI模型
async function testAIModel(model) {
  return new Promise((resolve) => {
    const requestData = JSON.stringify({
      model: model.model,
      messages: [
        {
          role: 'user',
          content: '你好，这是一个API连接测试。请简单回应"连接成功"。'
        }
      ],
      max_tokens: 50,
      temperature: 0.7
    });

    const options = {
      method: 'POST',
      headers: {
        'Authorization': `Bearer ${model.apiKey}`,
        'Content-Type': 'application/json',
        'Content-Length': Buffer.byteLength(requestData)
      },
      timeout: 10000 // 10秒超时
    };

    console.log(`\n🔍 测试 ${model.name}...`);
    console.log(`   URL: ${model.url}`);

    const req = https.request(model.url, options, (res) => {
      let data = '';
      res.on('data', (chunk) => {
        data += chunk;
      });

      res.on('end', () => {
        try {
          const response = JSON.parse(data);

          if (res.statusCode === 200) {
            if (response.choices && response.choices[0] && response.choices[0].message) {
              const content = response.choices[0].message.content;
              console.log(`   ✅ 成功: ${model.name}`);
              console.log(`   📝 响应: ${content.substring(0, 50)}...`);
              resolve({ model: model.name, status: 'success', response: content });
            } else {
              console.log(`   ⚠️ 响应格式异常: ${model.name}`);
              resolve({ model: model.name, status: 'format_error', error: 'Unexpected response format' });
            }
          } else {
            console.log(`   ❌ HTTP错误: ${model.name} - ${res.statusCode}`);
            console.log(`   💬 错误信息: ${JSON.stringify(response, null, 2)}`);
            resolve({ model: model.name, status: 'http_error', error: response });
          }
        } catch (e) {
          console.log(`   ❌ JSON解析错误: ${model.name}`);
          console.log(`   📄 原始响应: ${data.substring(0, 200)}...`);
          resolve({ model: model.name, status: 'parse_error', error: e.message });
        }
      });
    });

    req.on('error', (error) => {
      console.log(`   ❌ 网络错误: ${model.name}`);
      console.log(`   🔗 错误详情: ${error.message}`);
      resolve({ model: model.name, status: 'network_error', error: error.message });
    });

    req.on('timeout', () => {
      req.destroy();
      console.log(`   ⏰ 请求超时: ${model.name}`);
      resolve({ model: model.name, status: 'timeout', error: 'Request timeout' });
    });

    req.write(requestData);
    req.end();
  });
}

// 主测试函数
async function testAllModels() {
  console.log('🚀 开始测试所有AI模型的API连接状态...\n');
  console.log('=' * 60);

  const results = [];

  for (const model of aiModels) {
    const result = await testAIModel(model);
    results.push(result);

    // 每个测试之间稍作延迟
    await new Promise(resolve => setTimeout(resolve, 1000));
  }

  // 输出测试总结
  console.log('\n' + '=' * 60);
  console.log('📊 测试结果总结:');
  console.log('=' * 60);

  const successful = results.filter(r => r.status === 'success');
  const failed = results.filter(r => r.status !== 'success');

  console.log(`✅ 成功: ${successful.length}/${results.length} 个模型`);
  console.log(`❌ 失败: ${failed.length}/${results.length} 个模型`);

  if (successful.length > 0) {
    console.log('\n✅ 可用的模型:');
    successful.forEach(r => console.log(`   - ${r.model}`));
  }

  if (failed.length > 0) {
    console.log('\n❌ 不可用的模型:');
    failed.forEach(r => {
      console.log(`   - ${r.model}: ${r.status}`);
      if (r.error && typeof r.error === 'string') {
        console.log(`     原因: ${r.error}`);
      }
    });
  }

  console.log('\n🔧 修复建议:');
  if (failed.some(r => r.status === 'http_error')) {
    console.log('   - 检查API密钥是否正确和有效');
    console.log('   - 确认账户余额是否充足');
  }
  if (failed.some(r => r.status === 'network_error')) {
    console.log('   - 检查网络连接');
    console.log('   - 确认API端点URL是否正确');
  }
  if (failed.some(r => r.status === 'timeout')) {
    console.log('   - 检查网络稳定性');
    console.log('   - 可能需要增加超时时间');
  }

  return results;
}

// 运行测试
testAllModels().catch(console.error);