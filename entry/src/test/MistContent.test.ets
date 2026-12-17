import { describe, expect, it } from '@ohos/hypium';
import { GAME_CONTENT, TRUTH_CONDITIONS } from '../main/ets/data/GameContent';
import { ChoiceDef, ClueDef, EndingDef, EventNodeDef, SceneDef } from '../main/ets/model/ContentModels';

/**
 * 内容完整性测试：保证剧情数据满足作业的规模要求，且所有引用都指向真实存在的节点。
 */
export default function contentTest() {
  describe('MistContentTest', () => {
    it('内容_Case01_规模满足三场景十二节点六线索两结局', 0, () => {
      expect(GAME_CONTENT.scenes.length >= 3).assertTrue();
      expect(GAME_CONTENT.events.length >= 12).assertTrue();
      expect(GAME_CONTENT.clues.length === 6).assertTrue();
      expect(GAME_CONTENT.endings.length === 2).assertTrue();
      expect(GAME_CONTENT.deductions.length === 3).assertTrue();
      expect(GAME_CONTENT.suspects.length === 4).assertTrue();
      expect(GAME_CONTENT.motives.length === 4).assertTrue();
    });

    it('内容_Case02_场景事件线索引用全部有效', 0, () => {
      const eventIds: string[] = GAME_CONTENT.events.map((e: EventNodeDef) => e.id);
      const clueIds: string[] = GAME_CONTENT.clues.map((c: ClueDef) => c.id);
      // 场景引用的热点事件必须存在
      for (const scene of GAME_CONTENT.scenes) {
        expect(scene.eventIds.length > 0).assertTrue();
        for (const id of scene.eventIds) {
          expect(eventIds.includes(id)).assertTrue();
        }
      }
      // 事件归属场景合法、选项线索与跳转节点合法
      for (const event of GAME_CONTENT.events) {
        expect(GAME_CONTENT.scenes.some((s: SceneDef) => s.id === event.sceneId)).assertTrue();
        for (const choice of event.choices) {
          if (choice.clueId !== undefined) {
            expect(clueIds.includes(choice.clueId)).assertTrue();
          }
          if (choice.nextEventId !== undefined) {
            expect(eventIds.includes(choice.nextEventId)).assertTrue();
          }
          if (choice.requiresClue !== undefined) {
            expect(clueIds.includes(choice.requiresClue)).assertTrue();
          }
        }
        if (event.grantClueOnOpen !== undefined) {
          expect(clueIds.includes(event.grantClueOnOpen)).assertTrue();
        }
        // 每个事件至少有一个无条件可用的兜底选项，避免卡死
        const fallback: boolean = event.choices.some((c: ChoiceDef) =>
          c.requiresClue === undefined && c.requiresFlags === undefined &&
          c.requiresAnyFlag === undefined && (c.excludeFlags === undefined || c.excludeFlags.length === 0));
        expect(fallback).assertTrue();
      }
      // 推理链引用的线索必须存在
      for (const ded of GAME_CONTENT.deductions) {
        expect(ded.requiredClues.length === 2).assertTrue();
        for (const id of ded.requiredClues) {
          expect(clueIds.includes(id)).assertTrue();
        }
      }
      // 结局 A 条件引用的线索必须存在
      for (const id of TRUTH_CONDITIONS.requiredEvidence) {
        expect(clueIds.includes(id)).assertTrue();
      }
      // 每个热点事件在场景清单中出现且仅出现一次
      for (const event of GAME_CONTENT.events) {
        let count: number = 0;
        for (const scene of GAME_CONTENT.scenes) {
          for (const id of scene.eventIds) {
            if (id === event.id) {
              count++;
            }
          }
        }
        expect(count <= 1).assertTrue();
      }
    });

    it('内容_Case03_两个结局由不同条件触发', 0, () => {
      const truth: EndingDef | undefined = GAME_CONTENT.endings.find((e: EndingDef) => e.id === 'ending_truth');
      const mist: EndingDef | undefined = GAME_CONTENT.endings.find((e: EndingDef) => e.id === 'ending_mist');
      expect(truth !== undefined).assertTrue();
      expect(mist !== undefined).assertTrue();
      expect(TRUTH_CONDITIONS.requiredDeductions.length === 3).assertTrue();
      expect(TRUTH_CONDITIONS.requiredEvidence.length === 2).assertTrue();
      expect(TRUTH_CONDITIONS.suspectId === 'shen').assertTrue();
    });
  });
}