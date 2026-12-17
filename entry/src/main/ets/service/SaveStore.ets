/**
 * 存档存取抽象：业务层只依赖 SaveStore，不关心底层是 Preferences 还是内存。
 */
export interface SaveStore {
  loadRaw(): Promise<string>;

  saveRaw(value: string): Promise<void>;

  remove(): Promise<void>;
}

/** 内存实现：用于单元测试与 Preferences 初始化失败时的降级兜底 */
export class MemorySaveStore implements SaveStore {
  private value: string = '';

  async loadRaw(): Promise<string> {
    return this.value;
  }

  async saveRaw(value: string): Promise<void> {
    this.value = value;
  }

  async remove(): Promise<void> {
    this.value = '';
  }

  /** 测试辅助：直接注入损坏数据 */
  injectRaw(value: string): void {
    this.value = value;
  }

  peek(): string {
    return this.value;
  }
}