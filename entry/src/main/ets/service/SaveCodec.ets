import { GameContent } from '../model/ContentModels';
import { GameState, LogEntry } from '../model/GameState';

/**
 * 存档编解码：在 GameState 之外包一层信封，记录 schemaVersion 与 FNV-1a 校验和。
 * 任何损坏、版本不符或字段缺失都会抛出带 code 的 SaveDataError，由上层兜底。
 */

export const SAVE_SCHEMA_VERSION: number = 1;

export class SaveDataError extends Error {
  code: string;

  constructor(code: string, message: string) {
    super(message);
    this.code = code;
    this.name = 'SaveDataError';
  }
}

export interface SaveEnvelope {
  schemaVersion: number;
  savedAt: number;
  checksum: string;
  payload: string;
}

export class SaveCodec {
  /** 32 位 FNV-1a，纯函数、无平台依赖，便于本地单元测试 */
  static fnv1a(text: string): string {
    let hash: number = 0x811c9dc5;
    for (let i = 0; i < text.length; i++) {
      hash = hash ^ text.charCodeAt(i);
      // hash * 16777619，用移位加法避免 32 位溢出误差
      hash = (hash + ((hash << 1) + (hash << 4) + (hash << 7) + (hash << 8) + (hash << 24))) >>> 0;
    }
    return ('00000000' + hash.toString(16)).slice(-8);
  }

  static serialize(state: GameState): string {
    const payload: string = JSON.stringify(state);
    const envelope: SaveEnvelope = {
      schemaVersion: SAVE_SCHEMA_VERSION,
      savedAt: state.updatedAt,
      checksum: SaveCodec.fnv1a(payload),
      payload: payload
    };
    return JSON.stringify(envelope);
  }

  static deserialize(raw: string, content?: GameContent): GameState {
    if (raw.trim().length === 0) {
      throw new SaveDataError('EMPTY', '存档内容为空');
    }
    let envelope: SaveEnvelope;
    try {
      envelope = JSON.parse(raw) as SaveEnvelope;
    } catch (err) {
      throw new SaveDataError('MALFORMED', '存档格式损坏，无法解析');
    }
    if (envelope === null || typeof envelope !== 'object' || typeof envelope.payload !== 'string' ||
      typeof envelope.checksum !== 'string' || typeof envelope.schemaVersion !== 'number') {
      throw new SaveDataError('MALFORMED', '存档信封字段缺失');
    }
    if (envelope.schemaVersion !== SAVE_SCHEMA_VERSION) {
      throw new SaveDataError('VERSION', '存档版本不兼容：' + envelope.schemaVersion);
    }
    const actual: string = SaveCodec.fnv1a(envelope.payload);
    if (actual !== envelope.checksum) {
      throw new SaveDataError('CHECKSUM', '存档校验失败，数据可能被篡改或损坏');
    }
    let parsed: GameState;
    try {
      parsed = JSON.parse(envelope.payload) as GameState;
    } catch (err) {
      throw new SaveDataError('MALFORMED', '存档负载无法解析');
    }
    const state: GameState = SaveCodec.normalize(parsed);
    if (content !== undefined) {
      SaveCodec.validateAgainstContent(state, content);
    }
    return state;
  }

  static normalize(parsed: GameState): GameState {
    if (parsed === null || typeof parsed !== 'object') {
      throw new SaveDataError('INVALID_STATE', '存档负载不是有效对象');
    }
    const requiredArrays: string[] = ['unlockedScenes', 'visitedEvents', 'clues', 'flags', 'deductions'];
    if (!Array.isArray(parsed.unlockedScenes) || !Array.isArray(parsed.visitedEvents) ||
      !Array.isArray(parsed.clues) || !Array.isArray(parsed.flags) || !Array.isArray(parsed.deductions)) {
      throw new SaveDataError('INVALID_STATE', '存档必要字段缺失：' + requiredArrays.join('/'));
    }
    if (typeof parsed.currentSceneId !== 'string' || typeof parsed.endingId !== 'string' ||
      typeof parsed.alertLevel !== 'number' || typeof parsed.startedAt !== 'number' ||
      typeof parsed.updatedAt !== 'number') {
      throw new SaveDataError('INVALID_STATE', '存档基础字段类型错误');
    }
    const state: GameState = new GameState();
    state.schemaVersion = SAVE_SCHEMA_VERSION;
    state.startedAt = parsed.startedAt;
    state.updatedAt = parsed.updatedAt;
    state.currentSceneId = parsed.currentSceneId;
    state.unlockedScenes = parsed.unlockedScenes.slice();
    state.visitedEvents = parsed.visitedEvents.slice();
    state.clues = parsed.clues.slice();
    state.flags = parsed.flags.slice();
    state.deductions = parsed.deductions.slice();
    state.deductionAttempts = typeof parsed.deductionAttempts === 'number' ? parsed.deductionAttempts : 0;
    state.deductionFailures = typeof parsed.deductionFailures === 'number' ? parsed.deductionFailures : 0;
    state.failedDeductionIds = Array.isArray(parsed.failedDeductionIds) ? parsed.failedDeductionIds.slice() : [];
    state.blockedEvents = Array.isArray(parsed.blockedEvents) ? parsed.blockedEvents.slice() : [];
    state.alertLevel = parsed.alertLevel;
    state.endingId = parsed.endingId;
    state.endingReason = typeof parsed.endingReason === 'string' ? parsed.endingReason : '';
    state.activeEventId = typeof parsed.activeEventId === 'string' ? parsed.activeEventId : '';
    state.log = [];
    if (Array.isArray(parsed.log)) {
      for (const item of parsed.log) {
        const entry: LogEntry = new LogEntry(
          typeof item.time === 'number' ? item.time : 0,
          typeof item.kind === 'string' ? item.kind : 'info',
          typeof item.text === 'string' ? item.text : ''
        );
        state.log.push(entry);
      }
    }
    return state;
  }

  static validateAgainstContent(state: GameState, content: GameContent): void {
    const sceneIds: string[] = content.scenes.map((s) => s.id);
    if (!sceneIds.includes(state.currentSceneId)) {
      throw new SaveDataError('INVALID_STATE', '存档中的当前场景不存在：' + state.currentSceneId);
    }
    for (const id of state.unlockedScenes) {
      if (!sceneIds.includes(id)) {
        throw new SaveDataError('INVALID_STATE', '存档包含未知场景：' + id);
      }
    }
    const eventIds: string[] = content.events.map((e) => e.id);
    const deductionIds: string[] = content.deductions.map((d) => d.id);
    for (const id of state.visitedEvents) {
      if (!eventIds.includes(id)) {
        throw new SaveDataError('INVALID_STATE', '存档包含未知事件节点：' + id);
      }
    }
    if (state.activeEventId !== '' && !eventIds.includes(state.activeEventId)) {
      throw new SaveDataError('INVALID_STATE', '存档中的进行中事件不存在：' + state.activeEventId);
    }
    for (const id of state.blockedEvents) {
      if (!eventIds.includes(id)) {
        throw new SaveDataError('INVALID_STATE', '存档包含未知的已破坏事件：' + id);
      }
    }
    for (const id of state.failedDeductionIds) {
      if (!deductionIds.includes(id)) {
        throw new SaveDataError('INVALID_STATE', '存档包含未知的失败推理记录：' + id);
      }
    }
    const clueIds: string[] = content.clues.map((c) => c.id);
    for (const id of state.clues) {
      if (!clueIds.includes(id)) {
        throw new SaveDataError('INVALID_STATE', '存档包含未知线索：' + id);
      }
    }
    for (const id of state.deductions) {
      if (!deductionIds.includes(id)) {
        throw new SaveDataError('INVALID_STATE', '存档包含未知推理结论：' + id);
      }
    }
    if (state.endingId !== '' && !content.endings.some((e) => e.id === state.endingId)) {
      throw new SaveDataError('INVALID_STATE', '存档包含未知结局：' + state.endingId);
    }
    if (state.alertLevel < 0 || state.alertLevel > 3) {
      throw new SaveDataError('INVALID_STATE', '存档中的警觉值越界：' + state.alertLevel);
    }
  }

  /** 深拷贝，保证界面拿到的是快照而不是引擎内部可变对象 */
  static cloneState(state: GameState): GameState {
    return SaveCodec.normalize(JSON.parse(JSON.stringify(state)) as GameState);
  }
}