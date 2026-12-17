import { describe, expect, it } from '@ohos/hypium';
import { CaseEngine } from '../main/ets/engine/CaseEngine';
import { GAME_CONTENT } from '../main/ets/data/GameContent';
import { GameState } from '../main/ets/model/GameState';
import { LoadResult } from '../main/ets/model/GameViews';
import { SaveCodec, SaveDataError, SaveEnvelope } from '../main/ets/service/SaveCodec';
import { SaveRepository } from '../main/ets/service/SaveRepository';
import { MemorySaveStore } from '../main/ets/service/SaveStore';

function catchCode(action: () => void): string {
  try {
    action();
    return 'NO_ERROR';
  } catch (err) {
    if (err instanceof SaveDataError) {
      return err.code;
    }
    return 'OTHER_ERROR';
  }
}

function sampleState(): GameState {
  let tick: number = 1797504000000;
  const engine: CaseEngine = CaseEngine.newGame(GAME_CONTENT, () => {
    tick += 1000;
    return tick;
  });
  engine.openEvent('hall_intro');
  engine.choose('hall_intro', 'intro_ask');
  engine.openEvent('hall_box');
  engine.choose('hall_box', 'box_check');
  engine.openEvent('hall_sign');
  engine.choose('hall_sign', 'sign_trace');
  return engine.getState();
}

export default function persistenceTest() {
  describe('MistPersistenceTest', () => {
    it('存储_Case01_存档序列化与反序列化往返一致', 0, () => {
      const state: GameState = sampleState();
      const raw: string = SaveCodec.serialize(state);
      const restored: GameState = SaveCodec.deserialize(raw, GAME_CONTENT);
      expect(restored.clues.length === 2).assertTrue();
      expect(restored.clues.includes('clue_box')).assertTrue();
      expect(restored.clues.includes('clue_sign')).assertTrue();
      expect(restored.flags.includes('asked_last_seen')).assertTrue();
      expect(restored.unlockedScenes.length === 3).assertTrue();
      expect(restored.visitedEvents.length === 3).assertTrue();
      expect(restored.currentSceneId === 'hall').assertTrue();
      expect(restored.updatedAt === state.updatedAt).assertTrue();
      expect(JSON.stringify(restored) === JSON.stringify(state)).assertTrue();
    });

    it('存储_Case02_写入仓库后可恢复完整进度', 0, async (done: Function) => {
      const store: MemorySaveStore = new MemorySaveStore();
      const repo: SaveRepository = SaveRepository.getInstance();
      repo.bind(store);
      const state: GameState = sampleState();
      const saved: boolean = await repo.save(state);
      expect(saved).assertTrue();
      expect(store.peek().length > 0).assertTrue();
      const loaded: LoadResult = await repo.load(GAME_CONTENT);
      expect(loaded.status === 'ok').assertTrue();
      expect(loaded.state !== null).assertTrue();
      if (loaded.state !== null) {
        expect(loaded.state.clues.length === 2).assertTrue();
        expect(loaded.state.flags.includes('asked_last_seen')).assertTrue();
        // 恢复后的引擎可以继续调查
        const engine: CaseEngine = CaseEngine.fromState(loaded.state, GAME_CONTENT);
        expect(engine.openEvent('hall_box').ok).assertTrue();
        expect(engine.getState().activeEventId === 'hall_box').assertTrue();
      }
      done();
    });

    it('存储_Case03_空仓库读取返回empty', 0, async (done: Function) => {
      const repo: SaveRepository = SaveRepository.getInstance();
      repo.bind(new MemorySaveStore());
      const loaded: LoadResult = await repo.load(GAME_CONTENT);
      expect(loaded.status === 'empty').assertTrue();
      expect(loaded.state === null).assertTrue();
      done();
    });

    it('存储_Case04_空字符串与损坏JSON抛出对应错误', 0, () => {
      expect(catchCode(() => {
        SaveCodec.deserialize('', GAME_CONTENT);
      }) === 'EMPTY').assertTrue();
      expect(catchCode(() => {
        SaveCodec.deserialize('   ', GAME_CONTENT);
      }) === 'EMPTY').assertTrue();
      expect(catchCode(() => {
        SaveCodec.deserialize('not-a-json', GAME_CONTENT);
      }) === 'MALFORMED').assertTrue();
      expect(catchCode(() => {
        SaveCodec.deserialize('{"schemaVersion":1}', GAME_CONTENT);
      }) === 'MALFORMED').assertTrue();
    });

    it('存储_Case05_篡改载荷触发校验失败', 0, () => {
      const raw: string = SaveCodec.serialize(sampleState());
      const envelope: SaveEnvelope = JSON.parse(raw) as SaveEnvelope;
      expect(envelope.payload.includes('"clue_sign"')).assertTrue();
      // 篡改负载内容但保留旧校验和
      envelope.payload = envelope.payload.replace('"clue_sign"', '"clue_tape"');
      const tampered: string = JSON.stringify(envelope);
      expect(catchCode(() => {
        SaveCodec.deserialize(tampered, GAME_CONTENT);
      }) === 'CHECKSUM').assertTrue();
    });

    it('存储_Case06_存档版本不兼容被拒绝', 0, () => {
      const raw: string = SaveCodec.serialize(sampleState());
      const envelope: SaveEnvelope = JSON.parse(raw) as SaveEnvelope;
      envelope.schemaVersion = 99;
      const futureRaw: string = JSON.stringify(envelope);
      expect(catchCode(() => {
        SaveCodec.deserialize(futureRaw, GAME_CONTENT);
      }) === 'VERSION').assertTrue();
    });

    it('存储_Case07_未知线索ID触发内容校验失败', 0, () => {
      const state: GameState = sampleState();
      state.clues.push('clue_unknown_999');
      const raw: string = SaveCodec.serialize(state);
      expect(catchCode(() => {
        SaveCodec.deserialize(raw, GAME_CONTENT);
      }) === 'INVALID_STATE').assertTrue();
      // 不传入内容包时仅做结构校验，可以读出该状态
      const loose: GameState = SaveCodec.deserialize(raw);
      expect(loose.clues.includes('clue_unknown_999')).assertTrue();
    });

    it('存储_Case08_仓库读到损坏存档返回corrupted且不抛出', 0, async (done: Function) => {
      const store: MemorySaveStore = new MemorySaveStore();
      store.injectRaw('{"schemaVersion":1,"checksum":"deadbeef","payload":"{}"}');
      const repo: SaveRepository = SaveRepository.getInstance();
      repo.bind(store);
      const loaded: LoadResult = await repo.load(GAME_CONTENT);
      expect(loaded.status === 'corrupted').assertTrue();
      expect(loaded.state === null).assertTrue();
      expect(loaded.message.length > 0).assertTrue();
      done();
    });

    it('存储_Case09_清档后仓库恢复为空', 0, async (done: Function) => {
      const repo: SaveRepository = SaveRepository.getInstance();
      repo.bind(new MemorySaveStore());
      expect(await repo.save(sampleState())).assertTrue();
      expect((await repo.load(GAME_CONTENT)).status === 'ok').assertTrue();
      await repo.clear();
      const afterClear: LoadResult = await repo.load(GAME_CONTENT);
      expect(afterClear.status === 'empty').assertTrue();
      done();
    });

    it('存储_Case10_旧存档缺少新增字段时自动补默认值', 0, () => {
      const state: GameState = new GameState();
      state.startedAt = 1797504000000;
      state.updatedAt = 1797504001000;
      const raw: string = SaveCodec.serialize(state);
      const envelope: SaveEnvelope = JSON.parse(raw) as SaveEnvelope;
      // 模拟旧版本存档：没有 failedDeductionIds 与 blockedEvents 字段
      const legacyPayload: string = envelope.payload
        .replace(',"failedDeductionIds":[]', '')
        .replace(',"blockedEvents":[]', '');
      expect(legacyPayload.includes('failedDeductionIds')).assertFalse();
      envelope.payload = legacyPayload;
      envelope.checksum = SaveCodec.fnv1a(legacyPayload);
      const legacyRaw: string = JSON.stringify(envelope);
      const restored: GameState = SaveCodec.deserialize(legacyRaw, GAME_CONTENT);
      expect(restored.failedDeductionIds.length === 0).assertTrue();
      expect(restored.blockedEvents.length === 0).assertTrue();
      expect(restored.deductionFailures === 0).assertTrue();
      expect(restored.currentSceneId === 'hall').assertTrue();
    });
  });
}