import { GameContent } from '../model/ContentModels';
import { GameState } from '../model/GameState';
import { LoadResult } from '../model/GameViews';
import { SaveCodec, SaveDataError } from './SaveCodec';
import { MemorySaveStore, SaveStore } from './SaveStore';

/**
 * 存档仓库（单例）：对引擎与页面提供 load / save / clear 三个高层接口。
 * 任何损坏或异常都不会抛到界面层，而是转成 status 供页面提示并兜底。
 */
export class SaveRepository {
  private static instance: SaveRepository | null = null;
  private store: SaveStore = new MemorySaveStore();
  private bound: boolean = false;

  static getInstance(): SaveRepository {
    if (SaveRepository.instance === null) {
      SaveRepository.instance = new SaveRepository();
    }
    return SaveRepository.instance;
  }

  bind(store: SaveStore): void {
    this.store = store;
    this.bound = true;
  }

  bindMemory(): void {
    this.store = new MemorySaveStore();
    this.bound = true;
  }

  isBound(): boolean {
    return this.bound;
  }

  async load(content?: GameContent): Promise<LoadResult> {
    const result: LoadResult = new LoadResult();
    let raw: string = '';
    try {
      raw = await this.store.loadRaw();
    } catch (err) {
      result.status = 'corrupted';
      result.message = '读取存档失败：' + SaveRepository.describe(err);
      return result;
    }
    if (raw.trim().length === 0) {
      result.status = 'empty';
      result.message = '暂无存档';
      return result;
    }
    try {
      result.state = SaveCodec.deserialize(raw, content);
      result.status = 'ok';
      result.message = '已恢复上次调查进度';
    } catch (err) {
      result.status = 'corrupted';
      result.state = null;
      result.message = err instanceof SaveDataError ? err.message : '存档无法读取：' + SaveRepository.describe(err);
    }
    return result;
  }

  async save(state: GameState): Promise<boolean> {
    try {
      await this.store.saveRaw(SaveCodec.serialize(state));
      return true;
    } catch (err) {
      return false;
    }
  }

  async clear(): Promise<void> {
    try {
      await this.store.remove();
    } catch (err) {
      // 清档失败不阻断重开流程：内存中的新游戏仍会覆盖旧存档
    }
  }

  private static describe(err: Object): string {
    if (err instanceof Error) {
      return err.message;
    }
    return '未知错误';
  }
}