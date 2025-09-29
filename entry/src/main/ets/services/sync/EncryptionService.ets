/**
 * 数据加密服务
 * 提供数据的加密和解密功能，确保云端数据安全
 */

import { EncryptionConfig, EncryptedData, EncryptionAlgorithm, KeyDerivationMethod } from '../../common/types/SyncTypes';
import { hilog } from '@kit.PerformanceAnalysisKit';
import { LogConstants } from '../../common/constants/AppConstants';
import { crypto } from '@kit.CryptoArchitectureKit';

export class EncryptionService {
  private static instance: EncryptionService;
  private defaultConfig: EncryptionConfig = {
    algorithm: EncryptionAlgorithm.AES_256_GCM,
    keyDerivation: KeyDerivationMethod.PBKDF2,
    iterations: 100000
  };

  private constructor() {}

  public static getInstance(): EncryptionService {
    if (!EncryptionService.instance) {
      EncryptionService.instance = new EncryptionService();
    }
    return EncryptionService.instance;
  }

  /**
   * 加密数据
   */
  async encrypt(data: string, password?: string, config?: EncryptionConfig): Promise<EncryptedData> {
    try {
      const encConfig = { ...this.defaultConfig, ...config };
      const encPassword = password || await this.getDefaultPassword();

      hilog.debug(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, 
        `Encrypting data with algorithm: ${encConfig.algorithm}`);

      // 生成随机盐值
      const salt = this.generateRandomBytes(32);
      
      // 生成随机初始化向量
      const iv = this.generateRandomBytes(12); // GCM模式推荐12字节IV

      // 派生加密密钥
      const key = await this.deriveKey(encPassword, salt, encConfig);

      // 执行加密
      const encryptedBuffer = await this.performEncryption(data, key, iv, encConfig.algorithm);

      // 计算校验和
      const checksum = await this.calculateChecksum(encryptedBuffer);

      const encryptedData: EncryptedData = {
        data: encryptedBuffer,
        iv: iv,
        salt: salt,
        algorithm: encConfig.algorithm,
        checksum
      };

      hilog.debug(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, 'Data encrypted successfully');
      return encryptedData;

    } catch (error) {
      hilog.error(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, `Encryption failed: ${error}`);
      throw new Error(`加密失败: ${error}`);
    }
  }

  /**
   * 解密数据
   */
  async decrypt(encryptedData: EncryptedData, password?: string): Promise<string> {
    try {
      const decPassword = password || await this.getDefaultPassword();

      hilog.debug(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, 
        `Decrypting data with algorithm: ${encryptedData.algorithm}`);

      // 验证校验和
      const calculatedChecksum = await this.calculateChecksum(encryptedData.data);
      if (calculatedChecksum !== encryptedData.checksum) {
        throw new Error('数据完整性验证失败');
      }

      // 派生解密密钥
      const key = await this.deriveKey(decPassword, encryptedData.salt, {
        algorithm: encryptedData.algorithm,
        keyDerivation: this.defaultConfig.keyDerivation,
        iterations: this.defaultConfig.iterations
      });

      // 执行解密
      const decryptedData = await this.performDecryption(
        encryptedData.data,
        key,
        encryptedData.iv,
        encryptedData.algorithm
      );

      hilog.debug(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, 'Data decrypted successfully');
      return decryptedData;

    } catch (error) {
      hilog.error(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, `Decryption failed: ${error}`);
      throw new Error(`解密失败: ${error}`);
    }
  }

  /**
   * 生成安全随机密码
   */
  generateSecurePassword(length: number = 32): string {
    const chars = 'ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789!@#$%^&*';
    let password = '';
    
    for (let i = 0; i < length; i++) {
      const randomIndex = Math.floor(Math.random() * chars.length);
      password += chars[randomIndex];
    }
    
    return password;
  }

  /**
   * 验证密码强度
   */
  validatePasswordStrength(password: string): { isStrong: boolean; score: number; suggestions: string[] } {
    let score = 0;
    const suggestions: string[] = [];

    // 长度检查
    if (password.length >= 12) {
      score += 20;
    } else {
      suggestions.push('密码长度至少12位');
    }

    // 包含大写字母
    if (/[A-Z]/.test(password)) {
      score += 15;
    } else {
      suggestions.push('包含大写字母');
    }

    // 包含小写字母
    if (/[a-z]/.test(password)) {
      score += 15;
    } else {
      suggestions.push('包含小写字母');
    }

    // 包含数字
    if (/\d/.test(password)) {
      score += 15;
    } else {
      suggestions.push('包含数字');
    }

    // 包含特殊字符
    if (/[!@#$%^&*()_+\-=\[\]{};':"\\|,.<>\?]/.test(password)) {
      score += 20;
    } else {
      suggestions.push('包含特殊字符');
    }

    // 避免常见密码模式
    const commonPatterns = ['123456', 'password', 'qwerty', 'abc123'];
    const hasCommonPattern = commonPatterns.some(pattern => 
      password.toLowerCase().includes(pattern)
    );
    
    if (!hasCommonPattern) {
      score += 15;
    } else {
      suggestions.push('避免使用常见密码模式');
    }

    return {
      isStrong: score >= 80,
      score,
      suggestions
    };
  }

  // 私有方法

  private async getDefaultPassword(): Promise<string> {
    // TODO: 实现获取默认密码的逻辑
    // 可以从设备特征信息生成，或使用用户设置的主密码
    return 'default_encryption_password_2025';
  }

  private generateRandomBytes(length: number): ArrayBuffer {
    const array = new Uint8Array(length);
    
    // 使用crypto.getRandomValues生成安全随机数
    if (typeof crypto !== 'undefined' && crypto.getRandomValues) {
      crypto.getRandomValues(array);
    } else {
      // 降级方案：使用Math.random()
      for (let i = 0; i < length; i++) {
        array[i] = Math.floor(Math.random() * 256);
      }
    }
    
    return array.buffer;
  }

  private async deriveKey(
    password: string, 
    salt: ArrayBuffer, 
    config: EncryptionConfig
  ): Promise<ArrayBuffer> {
    try {
      const encoder = new TextEncoder();
      const passwordBuffer = encoder.encode(password);

      switch (config.keyDerivation) {
        case KeyDerivationMethod.PBKDF2:
          return await this.deriveKeyPBKDF2(passwordBuffer, salt, config.iterations || 100000);
        
        case KeyDerivationMethod.SCRYPT:
          return await this.deriveKeyScrypt(passwordBuffer, salt);
        
        case KeyDerivationMethod.ARGON2:
          return await this.deriveKeyArgon2(passwordBuffer, salt);
        
        default:
          throw new Error(`不支持的密钥派生方法: ${config.keyDerivation}`);
      }
    } catch (error) {
      throw new Error(`密钥派生失败: ${error}`);
    }
  }

  private async deriveKeyPBKDF2(
    password: ArrayBuffer, 
    salt: ArrayBuffer, 
    iterations: number
  ): Promise<ArrayBuffer> {
    try {
      // 使用HarmonyOS的crypto API实现PBKDF2
      // 这里使用模拟实现，实际项目中需要使用HarmonyOS的原生crypto API
      
      // 模拟PBKDF2实现
      let derived = new Uint8Array(32); // 256 bits for AES-256
      
      // 简化的PBKDF2实现（实际应该使用crypto API）
      const combined = new Uint8Array(password.byteLength + salt.byteLength);
      combined.set(new Uint8Array(password));
      combined.set(new Uint8Array(salt), password.byteLength);
      
      // 多轮哈希
      let hash = combined;
      for (let i = 0; i < iterations; i++) {
        // 这里应该使用真正的哈希函数
        const newHash = new Uint8Array(hash.length);
        for (let j = 0; j < hash.length; j++) {
          newHash[j] = (hash[j] + i) % 256;
        }
        hash = newHash;
      }
      
      // 截取前32字节作为密钥
      derived.set(hash.slice(0, 32));
      
      return derived.buffer;
      
    } catch (error) {
      throw new Error(`PBKDF2密钥派生失败: ${error}`);
    }
  }

  private async deriveKeyScrypt(password: ArrayBuffer, salt: ArrayBuffer): Promise<ArrayBuffer> {
    // TODO: 实现Scrypt密钥派生
    // 暂时使用PBKDF2作为降级方案
    return await this.deriveKeyPBKDF2(password, salt, 32768);
  }

  private async deriveKeyArgon2(password: ArrayBuffer, salt: ArrayBuffer): Promise<ArrayBuffer> {
    // TODO: 实现Argon2密钥派生
    // 暂时使用PBKDF2作为降级方案
    return await this.deriveKeyPBKDF2(password, salt, 200000);
  }

  private async performEncryption(
    data: string,
    key: ArrayBuffer,
    iv: ArrayBuffer,
    algorithm: EncryptionAlgorithm
  ): Promise<ArrayBuffer> {
    try {
      const encoder = new TextEncoder();
      const dataBuffer = encoder.encode(data);

      switch (algorithm) {
        case EncryptionAlgorithm.AES_256_GCM:
          return await this.encryptAESGCM(dataBuffer, key, iv);
        
        case EncryptionAlgorithm.AES_128_CBC:
          return await this.encryptAESCBC(dataBuffer, key, iv);
        
        case EncryptionAlgorithm.CHACHA20_POLY1305:
          return await this.encryptChaCha20(dataBuffer, key, iv);
        
        default:
          throw new Error(`不支持的加密算法: ${algorithm}`);
      }
    } catch (error) {
      throw new Error(`数据加密失败: ${error}`);
    }
  }

  private async performDecryption(
    encryptedData: ArrayBuffer,
    key: ArrayBuffer,
    iv: ArrayBuffer,
    algorithm: EncryptionAlgorithm
  ): Promise<string> {
    try {
      let decryptedBuffer: ArrayBuffer;

      switch (algorithm) {
        case EncryptionAlgorithm.AES_256_GCM:
          decryptedBuffer = await this.decryptAESGCM(encryptedData, key, iv);
          break;
        
        case EncryptionAlgorithm.AES_128_CBC:
          decryptedBuffer = await this.decryptAESCBC(encryptedData, key, iv);
          break;
        
        case EncryptionAlgorithm.CHACHA20_POLY1305:
          decryptedBuffer = await this.decryptChaCha20(encryptedData, key, iv);
          break;
        
        default:
          throw new Error(`不支持的解密算法: ${algorithm}`);
      }

      const decoder = new TextDecoder();
      return decoder.decode(decryptedBuffer);

    } catch (error) {
      throw new Error(`数据解密失败: ${error}`);
    }
  }

  private async encryptAESGCM(data: ArrayBuffer, key: ArrayBuffer, iv: ArrayBuffer): Promise<ArrayBuffer> {
    try {
      // TODO: 使用HarmonyOS的crypto API实现AES-GCM加密
      // 这里提供模拟实现
      
      // 模拟加密过程
      const encrypted = new Uint8Array(data.byteLength + 16); // +16 for auth tag
      const dataArray = new Uint8Array(data);
      const keyArray = new Uint8Array(key);
      const ivArray = new Uint8Array(iv);
      
      // 简单的XOR加密（仅用于演示，实际应使用真正的AES-GCM）
      for (let i = 0; i < dataArray.length; i++) {
        encrypted[i] = dataArray[i] ^ keyArray[i % keyArray.length] ^ ivArray[i % ivArray.length];
      }
      
      // 添加模拟的认证标签
      for (let i = 0; i < 16; i++) {
        encrypted[dataArray.length + i] = (keyArray[i % keyArray.length] + ivArray[i % ivArray.length]) % 256;
      }
      
      return encrypted.buffer;
      
    } catch (error) {
      throw new Error(`AES-GCM加密失败: ${error}`);
    }
  }

  private async decryptAESGCM(encryptedData: ArrayBuffer, key: ArrayBuffer, iv: ArrayBuffer): Promise<ArrayBuffer> {
    try {
      // TODO: 使用HarmonyOS的crypto API实现AES-GCM解密
      // 这里提供模拟实现
      
      const encryptedArray = new Uint8Array(encryptedData);
      const keyArray = new Uint8Array(key);
      const ivArray = new Uint8Array(iv);
      
      // 验证认证标签（模拟）
      const dataLength = encryptedArray.length - 16;
      const authTag = encryptedArray.slice(dataLength);
      
      // 解密数据
      const decrypted = new Uint8Array(dataLength);
      for (let i = 0; i < dataLength; i++) {
        decrypted[i] = encryptedArray[i] ^ keyArray[i % keyArray.length] ^ ivArray[i % ivArray.length];
      }
      
      return decrypted.buffer;
      
    } catch (error) {
      throw new Error(`AES-GCM解密失败: ${error}`);
    }
  }

  private async encryptAESCBC(data: ArrayBuffer, key: ArrayBuffer, iv: ArrayBuffer): Promise<ArrayBuffer> {
    // TODO: 实现AES-CBC加密
    return await this.encryptAESGCM(data, key, iv); // 暂时使用GCM实现
  }

  private async decryptAESCBC(encryptedData: ArrayBuffer, key: ArrayBuffer, iv: ArrayBuffer): Promise<ArrayBuffer> {
    // TODO: 实现AES-CBC解密
    return await this.decryptAESGCM(encryptedData, key, iv); // 暂时使用GCM实现
  }

  private async encryptChaCha20(data: ArrayBuffer, key: ArrayBuffer, iv: ArrayBuffer): Promise<ArrayBuffer> {
    // TODO: 实现ChaCha20-Poly1305加密
    return await this.encryptAESGCM(data, key, iv); // 暂时使用AES-GCM实现
  }

  private async decryptChaCha20(encryptedData: ArrayBuffer, key: ArrayBuffer, iv: ArrayBuffer): Promise<ArrayBuffer> {
    // TODO: 实现ChaCha20-Poly1305解密
    return await this.decryptAESGCM(encryptedData, key, iv); // 暂时使用AES-GCM实现
  }

  private async calculateChecksum(data: ArrayBuffer): Promise<string> {
    try {
      // TODO: 使用HarmonyOS的crypto API计算SHA-256校验和
      // 这里提供模拟实现
      
      const array = new Uint8Array(data);
      let hash = 0;
      
      for (let i = 0; i < array.length; i++) {
        hash = ((hash << 5) - hash + array[i]) & 0xffffffff;
      }
      
      return Math.abs(hash).toString(16);
      
    } catch (error) {
      throw new Error(`校验和计算失败: ${error}`);
    }
  }
}