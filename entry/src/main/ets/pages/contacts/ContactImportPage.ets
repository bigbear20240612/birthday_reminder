/**
 * 联系人批量导入页面
 * 支持CSV、JSON和复制粘贴格式导入
 */

import { router } from '@kit.ArkUI';
import { hilog } from '@kit.PerformanceAnalysisKit';
import { LogConstants } from '../../common/constants/AppConstants';
import { ContactImportData, ContactImportResult, ImportError } from '../../common/types/ContactTypes';
import { ContactService } from '../../services/data/ContactService';
import { CsvParser, CsvParseResult } from '../../common/utils/CsvParser';
import { JsonParser, JsonParseResult } from '../../common/utils/JsonParser';

@Entry
@Component
struct ContactImportPage {
  @State currentTab: number = 0; // 0: CSV, 1: JSON, 2: 复制粘贴
  @State isProcessing: boolean = false;
  @State csvContent: string = '';
  @State jsonContent: string = '';
  @State pasteContent: string = '';
  
  // CSV相关状态
  @State csvParseResult: CsvParseResult | null = null;
  @State showCsvPreview: boolean = false;
  
  // JSON相关状态
  @State jsonParseResult: JsonParseResult | null = null;
  @State showJsonPreview: boolean = false;
  
  // 导入结果状态
  @State importResult: ContactImportResult | null = null;
  @State showImportResult: boolean = false;
  
  private contactService = ContactService.getInstance();

  aboutToAppear() {
    hilog.info(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, 'ContactImportPage loaded');
  }

  build() {
    Navigation() {
      Column({ space: 0 }) {
        // 标签页
        this.buildTabBar()
        
        // 内容区域
        if (this.showImportResult && this.importResult) {
          this.buildImportResult()
        } else {
          Scroll() {
            Column({ space: 24 }) {
              if (this.currentTab === 0) {
                this.buildCsvImportSection()
              } else if (this.currentTab === 1) {
                this.buildJsonImportSection()  
              } else {
                this.buildPasteImportSection()
              }
            }
            .width('100%')
            .padding(16)
          }
          .layoutWeight(1)
        }
      }
      .width('100%')
      .height('100%')
      .backgroundColor('#f5f5f5')
    }
    .title('批量导入联系人')
    .titleMode(NavigationTitleMode.Mini)
    .hideBackButton(false)
  }

  /**
   * 构建标签栏
   */
  @Builder
  buildTabBar() {
    Row() {
      this.buildTabItem('CSV格式', 0)
      this.buildTabItem('JSON格式', 1)
      this.buildTabItem('复制粘贴', 2)
    }
    .width('100%')
    .height('50vp')
    .backgroundColor('#ffffff')
    .border({ width: { bottom: 1 }, color: '#e5e5e5' })
  }

  @Builder
  buildTabItem(title: string, index: number) {
    Button(title)
      .type(ButtonType.Normal)
      .fontSize(16)
      .fontColor(this.currentTab === index ? '#4ECDC4' : '#666666')
      .backgroundColor('transparent')
      .border({
        width: { bottom: this.currentTab === index ? 2 : 0 },
        color: '#4ECDC4'
      })
      .borderRadius(0)
      .layoutWeight(1)
      .height('100%')
      .onClick(() => {
        this.currentTab = index;
        this.resetState();
      })
  }

  /**
   * 构建CSV导入区域
   */
  @Builder
  buildCsvImportSection() {
    Column({ space: 16 }) {
      // 说明和模板下载
      this.buildCsvInstructions()
      
      // CSV内容输入
      this.buildCsvInput()
      
      // 解析预览
      if (this.csvParseResult) {
        this.buildCsvPreview()
      }
      
      // 导入按钮
      this.buildImportButton('CSV')
    }
    .width('100%')
  }

  /**
   * 构建JSON导入区域
   */
  @Builder
  buildJsonImportSection() {
    Column({ space: 16 }) {
      // 说明
      this.buildJsonInstructions()
      
      // JSON内容输入
      this.buildJsonInput()
      
      // 解析预览
      if (this.showJsonPreview) {
        this.buildJsonPreview()
      }
      
      // 导入按钮
      this.buildImportButton('JSON')
    }
    .width('100%')
  }

  /**
   * 构建复制粘贴导入区域
   */
  @Builder
  buildPasteImportSection() {
    Column({ space: 16 }) {
      // 说明
      this.buildPasteInstructions()
      
      // 粘贴内容输入
      this.buildPasteInput()
      
      // 导入按钮
      this.buildImportButton('粘贴')
    }
    .width('100%')
  }

  /**
   * 构建CSV说明和模板
   */
  @Builder
  buildCsvInstructions() {
    Column({ space: 12 }) {
      Text('CSV格式导入说明')
        .fontSize(18)
        .fontWeight(FontWeight.Bold)
        .fontColor('#333333')
        .alignSelf(ItemAlign.Start)
      
      Text('1. CSV文件需要包含表头行\n2. 必需字段：姓名\n3. 可选字段：关系、性别、电话、邮箱、生日等\n4. 支持中英文字段名')
        .fontSize(14)
        .fontColor('#666666')
        .lineHeight(20)
        .alignSelf(ItemAlign.Start)
      
      Row({ space: 12 }) {
        Button('下载CSV模板')
          .type(ButtonType.Normal)
          .fontSize(14)
          .fontColor('#4ECDC4')
          .backgroundColor('#f0fffe')
          .border({ width: 1, color: '#4ECDC4' })
          .borderRadius(8)
          .onClick(() => {
            this.downloadCsvTemplate();
          })
        
        Button('清空内容')
          .type(ButtonType.Normal)
          .fontSize(14)
          .fontColor('#ff6b6b')
          .backgroundColor('#fff0f0')
          .border({ width: 1, color: '#ff6b6b' })
          .borderRadius(8)
          .onClick(() => {
            this.csvContent = '';
            this.csvParseResult = null;
            this.showCsvPreview = false;
          })
      }
      .alignSelf(ItemAlign.Start)
    }
    .width('100%')
    .padding(16)
    .backgroundColor('#ffffff')
    .borderRadius(12)
  }

  /**
   * 构建CSV输入区域
   */
  @Builder
  buildCsvInput() {
    Column({ space: 12 }) {
      Text('粘贴CSV内容')
        .fontSize(16)
        .fontColor('#333333')
        .alignSelf(ItemAlign.Start)
      
      TextArea({ 
        placeholder: '请粘贴CSV内容，或从文件中复制粘贴...', 
        text: this.csvContent 
      })
        .fontSize(14)
        .height('200vp')
        .backgroundColor('#f8f9fa')
        .onChange((value: string) => {
          this.csvContent = value;
          if (value.trim()) {
            this.parseCsvContent();
          } else {
            this.csvParseResult = null;
            this.showCsvPreview = false;
          }
        })
      
      Row({ space: 12 }) {
        Button('解析预览')
          .type(ButtonType.Normal)
          .fontSize(14)
          .fontColor('#4ECDC4')
          .backgroundColor('#f0fffe')
          .border({ width: 1, color: '#4ECDC4' })
          .borderRadius(8)
          .enabled(this.csvContent.trim() !== '')
          .onClick(() => {
            this.parseCsvContent();
            this.showCsvPreview = true;
          })
        
        if (this.csvParseResult) {
          Text(`解析结果: ${this.csvParseResult.validRows}/${this.csvParseResult.totalRows} 行有效`)
            .fontSize(12)
            .fontColor(this.csvParseResult.errors.length > 0 ? '#ff6b6b' : '#28a745')
        }
      }
      .width('100%')
      .justifyContent(FlexAlign.SpaceBetween)
    }
    .width('100%')
    .padding(16)
    .backgroundColor('#ffffff')
    .borderRadius(12)
  }

  /**
   * 构建CSV预览
   */
  @Builder
  buildCsvPreview() {
    if (this.csvParseResult && this.showCsvPreview) {

    Column({ space: 12 }) {
      Row() {
        Text('解析预览')
          .fontSize(16)
          .fontColor('#333333')
          .layoutWeight(1)
        
        Button(this.showCsvPreview ? '收起' : '展开')
          .type(ButtonType.Normal)
          .fontSize(12)
          .fontColor('#007AFF')
          .backgroundColor('transparent')
          .onClick(() => {
            this.showCsvPreview = !this.showCsvPreview;
          })
      }
      .width('100%')
      
      if (this.csvParseResult.errors.length > 0) {
        Column({ space: 8 }) {
          Text('错误信息:')
            .fontSize(14)
            .fontColor('#ff6b6b')
            .alignSelf(ItemAlign.Start)
          
          ForEach(this.csvParseResult.errors.slice(0, 5), (error: string) => {
            Text(`• ${error}`)
              .fontSize(12)
              .fontColor('#ff6b6b')
              .alignSelf(ItemAlign.Start)
          })
        }
        .width('100%')
        .padding(12)
        .backgroundColor('#fff5f5')
        .borderRadius(8)
      }
      
      if (this.csvParseResult.data.length > 0) {
        Column({ space: 8 }) {
          Text(`预览前5条数据 (共${this.csvParseResult.validRows}条):`)
            .fontSize(14)
            .fontColor('#333333')
            .alignSelf(ItemAlign.Start)
          
          ForEach(this.csvParseResult.data.slice(0, 5), (contact: ContactImportData, index: number) => {
            Row({ space: 12 }) {
              Text(`${index + 1}.`)
                .fontSize(12)
                .fontColor('#999999')
                .width('20vp')
              
              Column({ space: 4 }) {
                Text(contact.name)
                  .fontSize(14)
                  .fontColor('#333333')
                  .alignSelf(ItemAlign.Start)
                
                Row({ space: 8 }) {
                  if (contact.relation) {
                    Text(contact.relation)
                      .fontSize(12)
                      .fontColor('#666666')
                  }
                  if (contact.phone) {
                    Text(contact.phone)
                      .fontSize(12)
                      .fontColor('#666666')
                  }
                  if (contact.birthday) {
                    Text(contact.birthday)
                      .fontSize(12)
                      .fontColor('#666666')
                  }
                }
                .alignSelf(ItemAlign.Start)
              }
              .layoutWeight(1)
              .alignItems(HorizontalAlign.Start)
            }
            .width('100%')
            .padding(8)
            .backgroundColor('#f8f9fa')
            .borderRadius(8)
          })
        }
      }
    }
    .width('100%')
    .padding(16)
    .backgroundColor('#ffffff')
    .borderRadius(12)
    }
  }

  /**
   * 构建JSON说明
   */
  @Builder
  buildJsonInstructions() {
    Column({ space: 12 }) {
      Text('JSON格式导入说明')
        .fontSize(18)
        .fontWeight(FontWeight.Bold)
        .fontColor('#333333')
        .alignSelf(ItemAlign.Start)
      
      Text('JSON格式应为联系人对象数组，每个对象包含联系人信息。')
        .fontSize(14)
        .fontColor('#666666')
        .alignSelf(ItemAlign.Start)
      
      Text('示例格式:')
        .fontSize(14)
        .fontColor('#333333')
        .alignSelf(ItemAlign.Start)
      
      Text('[\n  {\n    "name": "张三",\n    "relation": "朋友",\n    "phone": "13800138000",\n    "birthday": "1990-05-15"\n  }\n]')
        .fontSize(12)
        .fontColor('#666666')
        .fontFamily('monospace')
        .padding(12)
        .backgroundColor('#f8f9fa')
        .borderRadius(8)
        .alignSelf(ItemAlign.Start)

      Button('下载JSON模板')
        .type(ButtonType.Normal)
        .fontSize(14)
        .fontColor('#4ECDC4')
        .backgroundColor('#f0fffe')
        .border({ width: 1, color: '#4ECDC4' })
        .borderRadius(8)
        .alignSelf(ItemAlign.Start)
        .onClick(() => {
          this.downloadJsonTemplate();
        })
    }
    .width('100%')
    .padding(16)
    .backgroundColor('#ffffff')
    .borderRadius(12)
  }

  /**
   * 构建JSON输入区域
   */
  @Builder
  buildJsonInput() {
    Column({ space: 12 }) {
      Text('粘贴JSON内容')
        .fontSize(16)
        .fontColor('#333333')
        .alignSelf(ItemAlign.Start)
      
      TextArea({ 
        placeholder: '请粘贴JSON格式的联系人数据...', 
        text: this.jsonContent 
      })
        .fontSize(14)
        .height('200vp')
        .backgroundColor('#f8f9fa')
        .onChange((value: string) => {
          this.jsonContent = value;
          if (value.trim()) {
            this.parseJsonContent();
          } else {
            this.jsonParseResult = null;
            this.showJsonPreview = false;
          }
        })
      
      Row({ space: 12 }) {
        Button('解析预览')
          .type(ButtonType.Normal)
          .fontSize(14)
          .fontColor('#4ECDC4')
          .backgroundColor('#f0fffe')
          .border({ width: 1, color: '#4ECDC4' })
          .borderRadius(8)
          .enabled(this.jsonContent.trim() !== '')
          .onClick(() => {
            this.parseJsonContent();
            this.showJsonPreview = true;
          })
        
        if (this.jsonParseResult) {
          Text(this.jsonParseResult.errors.length > 0 ? 
               `解析错误: ${this.jsonParseResult.errors.length}个` : 
               `解析成功: ${this.jsonParseResult.validRecords}条`)
            .fontSize(12)
            .fontColor(this.jsonParseResult.errors.length > 0 ? '#ff6b6b' : '#28a745')
        }
      }
      .width('100%')
      .justifyContent(FlexAlign.SpaceBetween)
    }
    .width('100%')
    .padding(16)
    .backgroundColor('#ffffff')
    .borderRadius(12)
  }

  /**
   * 构建JSON预览
   */
  @Builder
  buildJsonPreview() {
    if (this.showJsonPreview && this.jsonParseResult) {

    Column({ space: 12 }) {
      Text('JSON解析预览')
        .fontSize(16)
        .fontColor('#333333')
        .alignSelf(ItemAlign.Start)
      
      if (this.jsonParseResult.errors.length > 0) {
        Column({ space: 8 }) {
          Text('错误信息:')
            .fontSize(14)
            .fontColor('#ff6b6b')
            .alignSelf(ItemAlign.Start)
          
          ForEach(this.jsonParseResult.errors, (error: string) => {
            Text(`• ${error}`)
              .fontSize(12)
              .fontColor('#ff6b6b')
              .alignSelf(ItemAlign.Start)
          })
        }
        .width('100%')
        .padding(12)
        .backgroundColor('#fff5f5')
        .borderRadius(8)
      }
      
      if (this.jsonParseResult.warnings.length > 0) {
        Column({ space: 8 }) {
          Text('警告信息:')
            .fontSize(14)
            .fontColor('#f39c12')
            .alignSelf(ItemAlign.Start)
          
          ForEach(this.jsonParseResult.warnings, (warning: string) => {
            Text(`• ${warning}`)
              .fontSize(12)
              .fontColor('#f39c12')
              .alignSelf(ItemAlign.Start)
          })
        }
        .width('100%')
        .padding(12)
        .backgroundColor('#fffbf0')
        .borderRadius(8)
      }
      
      if (this.jsonParseResult.data.length > 0) {
        Column({ space: 8 }) {
          Text(`预览前3条数据 (共${this.jsonParseResult.validRecords}条):`)
            .fontSize(14)
            .fontColor('#333333')
            .alignSelf(ItemAlign.Start)
          
          ForEach(this.jsonParseResult.data.slice(0, 3), (contact: ContactImportData, index: number) => {
            Column({ space: 8 }) {
              Text(`${index + 1}. ${contact.name}`)
                .fontSize(14)
                .fontColor('#333333')
                .alignSelf(ItemAlign.Start)
              
              Text(JSON.stringify(contact, null, 2))
                .fontSize(11)
                .fontColor('#666666')
                .fontFamily('monospace')
                .maxLines(5)
                .textOverflow({ overflow: TextOverflow.Ellipsis })
                .alignSelf(ItemAlign.Start)
            }
            .width('100%')
            .padding(12)
            .backgroundColor('#f8f9fa')
            .borderRadius(8)
            .alignItems(HorizontalAlign.Start)
          })
        }
      }
    }
    .width('100%')
    .padding(16)
    .backgroundColor('#ffffff')
    .borderRadius(12)
    }
  }

  /**
   * 构建复制粘贴说明
   */
  @Builder
  buildPasteInstructions() {
    Column({ space: 12 }) {
      Text('复制粘贴格式导入')
        .fontSize(18)
        .fontWeight(FontWeight.Bold)
        .fontColor('#333333')
        .alignSelf(ItemAlign.Start)
      
      Text('支持以下格式的复制粘贴：\n1. 表格数据（制表符分隔）\n2. 简单文本（每行一个联系人）\n3. 微信导出格式')
        .fontSize(14)
        .fontColor('#666666')
        .lineHeight(20)
        .alignSelf(ItemAlign.Start)
      
      Text('示例格式:')
        .fontSize(14)
        .fontColor('#333333')
        .alignSelf(ItemAlign.Start)
      
      Text('张三\t朋友\t13800138000\t1990-05-15\n李四\t同事\t13900139000\t1985-10-20')
        .fontSize(12)
        .fontColor('#666666')
        .fontFamily('monospace')
        .padding(12)
        .backgroundColor('#f8f9fa')
        .borderRadius(8)
        .alignSelf(ItemAlign.Start)
    }
    .width('100%')
    .padding(16)
    .backgroundColor('#ffffff')
    .borderRadius(12)
  }

  /**
   * 构建粘贴输入区域
   */
  @Builder
  buildPasteInput() {
    Column({ space: 12 }) {
      Text('粘贴内容')
        .fontSize(16)
        .fontColor('#333333')
        .alignSelf(ItemAlign.Start)
      
      TextArea({ 
        placeholder: '请粘贴联系人数据（支持表格、文本等格式）...', 
        text: this.pasteContent 
      })
        .fontSize(14)
        .height('200vp')
        .backgroundColor('#f8f9fa')
        .onChange((value: string) => {
          this.pasteContent = value;
        })
    }
    .width('100%')
    .padding(16)
    .backgroundColor('#ffffff')
    .borderRadius(12)
  }

  /**
   * 构建导入按钮
   */
  @Builder
  buildImportButton(type: string) {
    Button() {
      Row({ space: 8 }) {
        if (this.isProcessing) {
          LoadingProgress()
            .width('16vp')
            .height('16vp')
            .color('#ffffff')
        }
        
        Text(this.isProcessing ? '导入中...' : `开始${type}导入`)
          .fontSize(16)
          .fontColor('#ffffff')
      }
    }
    .width('100%')
    .height('50vp')
    .backgroundColor(this.canImport(type) ? '#4ECDC4' : '#cccccc')
    .borderRadius(12)
    .enabled(this.canImport(type) && !this.isProcessing)
    .onClick(() => {
      this.performImport(type);
    })
  }

  /**
   * 构建导入结果页面
   */
  @Builder
  buildImportResult() {
    if (this.importResult) {

    Column({ space: 24 }) {
      // 结果概览
      Column({ space: 16 }) {
        Text('导入结果')
          .fontSize(24)
          .fontWeight(FontWeight.Bold)
          .fontColor('#333333')
        
        Row({ space: 20 }) {
          this.buildResultCard('总数', this.importResult.total, '#007AFF')
          this.buildResultCard('成功', this.importResult.successful, '#28a745')
          this.buildResultCard('失败', this.importResult.failed, '#dc3545')
        }
        .width('100%')
        .justifyContent(FlexAlign.SpaceEvenly)
      }
      
      // 错误详情
      if (this.importResult.errors.length > 0) {
        Column({ space: 12 }) {
          Text(`错误详情 (${this.importResult.errors.length}个)`)
            .fontSize(18)
            .fontColor('#dc3545')
            .alignSelf(ItemAlign.Start)
          
          Scroll() {
            Column({ space: 8 }) {
              ForEach(this.importResult.errors, (error: ImportError) => {
                Text(`行${error.row}: ${error.error}`)
                  .fontSize(14)
                  .fontColor('#dc3545')
                  .alignSelf(ItemAlign.Start)
              })
            }
            .width('100%')
            .alignItems(HorizontalAlign.Start)
          }
          .height('200vp')
          .width('100%')
        }
        .width('100%')
        .padding(16)
        .backgroundColor('#fff5f5')
        .borderRadius(12)
      }
      
      // 操作按钮
      Row({ space: 12 }) {
        Button('重新导入')
          .type(ButtonType.Normal)
          .fontSize(16)
          .fontColor('#4ECDC4')
          .backgroundColor('#f0fffe')
          .border({ width: 1, color: '#4ECDC4' })
          .borderRadius(8)
          .layoutWeight(1)
          .onClick(() => {
            this.resetImportResult();
          })
        
        Button('完成')
          .fontSize(16)
          .fontColor('#ffffff')
          .backgroundColor('#4ECDC4')
          .borderRadius(8)
          .layoutWeight(1)
          .onClick(() => {
            hilog.info(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, 'Import completed, navigating to ContactsPage...');
            router.replaceUrl({
              url: 'pages/ContactsPage'
            });
          })
      }
      .width('100%')
    }
    .width('100%')
    .padding(16)
    .justifyContent(FlexAlign.Center)
    .height('100%')
    }
  }

  @Builder
  buildResultCard(title: string, count: number, color: string) {
    Column({ space: 8 }) {
      Text(count.toString())
        .fontSize(32)
        .fontWeight(FontWeight.Bold)
        .fontColor(color)
      
      Text(title)
        .fontSize(14)
        .fontColor('#666666')
    }
    .padding(16)
    .backgroundColor('#ffffff')
    .borderRadius(12)
    .border({ width: 1, color: color })
  }

  // 私有方法

  /**
   * 下载CSV模板
   */
  private downloadCsvTemplate() {
    const template = CsvParser.generateCsvTemplate();
    this.csvContent = template;
    hilog.info(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, 'CSV template generated');
  }

  /**
   * 解析CSV内容
   */
  private parseCsvContent() {
    if (!this.csvContent.trim()) {
      this.csvParseResult = null;
      return;
    }

    this.csvParseResult = CsvParser.parseCsvContent(this.csvContent);
    hilog.info(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, 
      `CSV parsed: ${this.csvParseResult.validRows}/${this.csvParseResult.totalRows} valid`);
  }

  /**
   * 下载JSON模板
   */
  private downloadJsonTemplate() {
    const template = JsonParser.generateJsonTemplate();
    this.jsonContent = template;
    hilog.info(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, 'JSON template generated');
  }

  /**
   * 解析JSON内容
   */
  private parseJsonContent() {
    if (!this.jsonContent.trim()) {
      this.jsonParseResult = null;
      return;
    }

    this.jsonParseResult = JsonParser.parseJsonContent(this.jsonContent);
    hilog.info(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, 
      `JSON parsed: ${this.jsonParseResult.validRecords}/${this.jsonParseResult.totalRecords} valid, ${this.jsonParseResult.errors.length} errors`);
  }

  /**
   * 检查是否可以导入
   */
  private canImport(type: string): boolean {
    switch (type) {
      case 'CSV':
        return this.csvParseResult !== null && this.csvParseResult.validRows > 0;
      case 'JSON':
        return this.jsonParseResult !== null && this.jsonParseResult.validRecords > 0 && this.jsonParseResult.errors.length === 0;
      case '粘贴':
        return this.pasteContent.trim() !== '';
      default:
        return false;
    }
  }

  /**
   * 执行导入
   */
  private async performImport(type: string) {
    try {
      this.isProcessing = true;
      
      let importData: ContactImportData[] = [];
      
      switch (type) {
        case 'CSV':
          importData = this.csvParseResult?.data || [];
          break;
        case 'JSON':
          importData = this.jsonParseResult?.data || [];
          break;
        case '粘贴':
          importData = this.parsePasteContent(this.pasteContent);
          break;
      }

      if (importData.length === 0) {
        hilog.warn(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, 'No data to import');
        return;
      }

      const result = await this.contactService.importContacts(importData);
      this.importResult = {
        total: result.total,
        successful: result.successful, 
        failed: result.failed,
        errors: [],
        warnings: []
      };
      this.showImportResult = true;
      
      hilog.info(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, 
        `Import completed: ${result.successful}/${result.total} successful`);

    } catch (error) {
      hilog.error(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, `Import failed: ${error}`);
      // TODO: 显示错误提示
    } finally {
      this.isProcessing = false;
    }
  }

  /**
   * 解析粘贴内容
   */
  private parsePasteContent(content: string): ContactImportData[] {
    const lines = content.split('\n').filter(line => line.trim());
    const contacts: ContactImportData[] = [];
    
    for (const line of lines) {
      // 尝试按制表符分割
      let parts = line.split('\t');
      if (parts.length === 1) {
        // 尝试按空格分割
        parts = line.split(/\s+/);
      }
      
      if (parts.length >= 1 && parts[0].trim()) {
        const contact: ContactImportData = {
          name: parts[0].trim(),
          relation: parts[1]?.trim() || '',
          phone: parts[2]?.trim() || '',
          birthday: parts[3]?.trim() || ''
        };
        contacts.push(contact);
      }
    }
    
    return contacts;
  }

  /**
   * 重置状态
   */
  private resetState() {
    this.csvParseResult = null;
    this.showCsvPreview = false;
    this.jsonParseResult = null;
    this.showJsonPreview = false;
    this.resetImportResult();
  }

  /**
   * 重置导入结果
   */
  private resetImportResult() {
    this.importResult = null;
    this.showImportResult = false;
    this.isProcessing = false;
  }
}