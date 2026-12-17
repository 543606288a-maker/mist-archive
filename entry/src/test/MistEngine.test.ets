import { describe, expect, it } from '@ohos/hypium';
import { CaseEngine } from '../main/ets/engine/CaseEngine';
import { GAME_CONTENT } from '../main/ets/data/GameContent';
import { EndingDef } from '../main/ets/model/ContentModels';
import { ActionError, GameState } from '../main/ets/model/GameState';
import { ActionResult, ChoiceView, DeductionResult, JudgeResult } from '../main/ets/model/GameViews';
import { SaveCodec } from '../main/ets/service/SaveCodec';

const FIXED_START: number = 1797504000000;

/** 可复现的时钟：每次读取前进 1 秒 */
function makeClock(): () => number {
  let tick: number = FIXED_START;
  return () => {
    tick += 1000;
    return tick;
  };
}

function makeEngine(): CaseEngine {
  return CaseEngine.newGame(GAME_CONTENT, makeClock());
}

function openAndChoose(engine: CaseEngine, eventId: string, choiceId: string): ActionResult {
  const opened: ActionResult = engine.openEvent(eventId);
  expect(opened.ok).assertTrue();
  const result: ActionResult = engine.choose(eventId, choiceId);
  expect(result.ok).assertTrue();
  return result;
}

/** 走完一条完整真相路线：收集 6 条线索并完成 3 条推理链 */
function solveTruthRoute(engine: CaseEngine): void {
  openAndChoose(engine, 'hall_intro', 'intro_ask');
  openAndChoose(engine, 'hall_box', 'box_check');
  openAndChoose(engine, 'hall_sign', 'sign_trace');
  openAndChoose(engine, 'hall_linwan', 'lin_trust');
  openAndChoose(engine, 'hall_prize', 'prize_note');
  expect(engine.switchScene('basement').ok).assertTrue();
  openAndChoose(engine, 'base_chen', 'chen_help');
  openAndChoose(engine, 'base_keycabinet', 'key_check');
  openAndChoose(engine, 'base_archive', 'archive_open');
  openAndChoose(engine, 'base_zhou', 'zhou_promise');
  openAndChoose(engine, 'zhou_truth', 'truth_promise');
  expect(engine.switchScene('belltower').ok).assertTrue();
  openAndChoose(engine, 'bell_entry', 'entry_window');
  const tapeOpen: ActionResult = engine.openEvent('bell_tape');
  expect(tapeOpen.ok).assertTrue();
  expect(engine.hasClue('clue_tape')).assertTrue();
  expect(engine.choose('bell_tape', 'tape_keep').ok).assertTrue();
  openAndChoose(engine, 'bell_log', 'log_copy');
  expect(engine.verifyDeduction('ded_fake', ['clue_box', 'clue_key']).passed).assertTrue();
  expect(engine.verifyDeduction('ded_witness', ['clue_sign', 'clue_tape']).passed).assertTrue();
  expect(engine.verifyDeduction('ded_motive', ['clue_photo', 'clue_gate']).passed).assertTrue();
}

export default function engineTest() {
  describe('MistEngineTest', () => {
    it('引擎_Case01_完整真相路线进入结局一', 0, () => {
      const engine: CaseEngine = makeEngine();
      expect(engine.getProgress().stage === 0).assertTrue();
      solveTruthRoute(engine);
      expect(engine.getState().clues.length === 6).assertTrue();
      expect(engine.getState().deductions.length === 3).assertTrue();
      expect(engine.getProgress().stage === 4).assertTrue();
      expect(engine.getProgress().percent === 88).assertTrue();
      const judged: JudgeResult = engine.judge({
        suspectId: 'shen',
        motiveId: 'repair',
        evidenceClueIds: ['clue_box', 'clue_tape']
      });
      expect(judged.ok).assertTrue();
      expect(judged.endingId === 'ending_truth').assertTrue();
      expect(engine.getProgress().stage === 5).assertTrue();
      expect(engine.getProgress().percent === 100).assertTrue();
      expect(engine.getEnding() !== null).assertTrue();
      const ending: EndingDef | null = engine.getEnding();
      if (ending !== null) {
        expect(ending.title === '雾散见真章').assertTrue();
      }
      // 结案后不再接受新的行动
      expect(engine.openEvent('hall_box').code === ActionError.GAME_ENDED).assertTrue();
      expect(engine.switchScene('hall').code === ActionError.GAME_ENDED).assertTrue();
    });

    it('引擎_Case02_指认错误对象进入结局二', 0, () => {
      const engine: CaseEngine = makeEngine();
      solveTruthRoute(engine);
      const judged: JudgeResult = engine.judge({
        suspectId: 'lin',
        motiveId: 'repair',
        evidenceClueIds: ['clue_box', 'clue_tape']
      });
      expect(judged.ok).assertTrue();
      expect(judged.endingId === 'ending_mist').assertTrue();
      expect(judged.endingReason).assertContain('指认的对象');
      const ending: EndingDef | null = engine.getEnding();
      if (ending !== null) {
        expect(ending.title === '雾锁钟楼').assertTrue();
      }
    });

    it('引擎_Case03_找对人与性质但物证不足进入结局二', 0, () => {
      const engine: CaseEngine = makeEngine();
      solveTruthRoute(engine);
      const judged: JudgeResult = engine.judge({
        suspectId: 'shen',
        motiveId: 'repair',
        evidenceClueIds: ['clue_box']
      });
      expect(judged.endingId === 'ending_mist').assertTrue();
      expect(judged.endingReason).assertContain('关键物证');
    });

    it('引擎_Case04_方向正确但推理链未闭合进入结局二', 0, () => {
      const engine: CaseEngine = makeEngine();
      openAndChoose(engine, 'hall_intro', 'intro_ask');
      openAndChoose(engine, 'hall_box', 'box_check');
      openAndChoose(engine, 'hall_sign', 'sign_trace');
      openAndChoose(engine, 'hall_linwan', 'lin_trust');
      engine.switchScene('basement');
      openAndChoose(engine, 'base_chen', 'chen_help');
      openAndChoose(engine, 'base_keycabinet', 'key_check');
      expect(engine.getState().clues.length === 4).assertTrue();
      // 没有完成任何推理链就仓促结案
      const judged: JudgeResult = engine.judge({
        suspectId: 'shen',
        motiveId: 'repair',
        evidenceClueIds: ['clue_box']
      });
      expect(judged.endingId === 'ending_mist').assertTrue();
      expect(judged.endingReason).assertContain('推理链');
    });

    it('引擎_Case05_三条推理链必须按顺序验证', 0, () => {
      const engine: CaseEngine = makeEngine();
      openAndChoose(engine, 'hall_intro', 'intro_ask');
      openAndChoose(engine, 'hall_box', 'box_check');
      openAndChoose(engine, 'hall_sign', 'sign_trace');
      openAndChoose(engine, 'hall_linwan', 'lin_trust');
      engine.switchScene('basement');
      openAndChoose(engine, 'base_chen', 'chen_help');
      openAndChoose(engine, 'base_keycabinet', 'key_check');
      // 跳过第一条推理链，直接提交第二条
      const early: DeductionResult = engine.verifyDeduction('ded_witness', ['clue_sign', 'clue_key']);
      expect(early.ok).assertFalse();
      expect(early.code === ActionError.DEDUCTION_ORDER).assertTrue();
      expect(engine.getState().deductionAttempts === 0).assertTrue();
      // 先完成第一条后，第二条推理链被解锁（仍缺少磁带时验证不会通过，但不再是顺序错误）
      expect(engine.verifyDeduction('ded_fake', ['clue_key', 'clue_box']).passed).assertTrue();
      const unlockedViews = engine.getDeductionViews();
      expect(unlockedViews.length === 3).assertTrue();
      expect(unlockedViews[1].unlocked).assertTrue();
      expect(unlockedViews[2].unlocked).assertFalse();
      const second: DeductionResult = engine.verifyDeduction('ded_witness', ['clue_sign', 'clue_key']);
      expect(second.ok).assertFalse();
      expect(second.code === ActionError.DEDUCTION_FAILED).assertTrue();
      expect(engine.getState().deductions.length === 1).assertTrue();
    });

    it('引擎_Case06_线索不足三条时禁止终局判断', 0, () => {
      const engine: CaseEngine = makeEngine();
      openAndChoose(engine, 'hall_intro', 'intro_ask');
      openAndChoose(engine, 'hall_box', 'box_check');
      openAndChoose(engine, 'hall_sign', 'sign_trace');
      expect(engine.getState().clues.length === 2).assertTrue();
      expect(engine.canJudge()).assertFalse();
      const judged: JudgeResult = engine.judge({
        suspectId: 'shen',
        motiveId: 'repair',
        evidenceClueIds: ['clue_box']
      });
      expect(judged.ok).assertFalse();
      expect(judged.code === ActionError.JUDGE_NOT_READY).assertTrue();
      expect(engine.getState().endingId === '').assertTrue();
      // 第三条线索到手后满足最低门槛
      openAndChoose(engine, 'hall_linwan', 'lin_trust');
      engine.switchScene('basement');
      openAndChoose(engine, 'base_chen', 'chen_help');
      expect(engine.canJudge()).assertTrue();
    });

    it('引擎_Case07_非法事件与非法选项不改变状态', 0, () => {
      const engine: CaseEngine = makeEngine();
      openAndChoose(engine, 'hall_intro', 'intro_ask');
      const before = engine.getState();
      const badEvent: ActionResult = engine.openEvent('not_exist_event');
      expect(badEvent.ok).assertFalse();
      expect(badEvent.code === ActionError.INVALID_EVENT).assertTrue();
      const badChoice: ActionResult = engine.choose('hall_intro', 'not_exist_choice');
      expect(badChoice.ok).assertFalse();
      expect(badChoice.code === ActionError.INVALID_CHOICE).assertTrue();
      const badScene: ActionResult = engine.switchScene('moon_base');
      expect(badScene.code === ActionError.INVALID_SCENE).assertTrue();
      const after = engine.getState();
      expect(after.clues.length === before.clues.length).assertTrue();
      expect(after.flags.length === before.flags.length).assertTrue();
      expect(after.visitedEvents.length === before.visitedEvents.length).assertTrue();
      expect(after.currentSceneId === before.currentSceneId).assertTrue();
    });

    it('引擎_Case08_未满足条件的事件与未解锁场景被拦截', 0, () => {
      const engine: CaseEngine = makeEngine();
      // 尚未接受委托：地下室与钟楼未解锁，地下室的档案箱也无法进入
      expect(engine.switchScene('basement').code === ActionError.SCENE_LOCKED).assertTrue();
      expect(engine.switchScene('belltower').code === ActionError.SCENE_LOCKED).assertTrue();
      const earlyArchive: ActionResult = engine.openEvent('base_archive');
      expect(earlyArchive.ok).assertFalse();
      expect(earlyArchive.code === ActionError.SCENE_LOCKED).assertTrue();
      openAndChoose(engine, 'hall_intro', 'intro_ask');
      // 进入地下室后：未获得钥匙柜条件的档案箱、无周启配合的录音机均被锁定
      engine.switchScene('basement');
      const cabinet: ActionResult = engine.openEvent('base_keycabinet');
      expect(cabinet.ok).assertFalse();
      expect(cabinet.code === ActionError.LOCKED).assertTrue();
      expect(cabinet.message).assertContain('钥匙柜');
      const archive: ActionResult = engine.openEvent('base_archive');
      expect(archive.code === ActionError.LOCKED).assertTrue();
      expect(archive.message).assertContain('A-03');
      engine.switchScene('belltower');
      expect(engine.openEvent('bell_tape').code === ActionError.LOCKED).assertTrue();
      // 条件不满足的隐藏选项无法被强行选择
      engine.switchScene('basement');
      const threaten: ActionResult = engine.choose('base_zhou', 'zhou_threaten');
      expect(threaten.ok).assertFalse();
      expect(threaten.code === ActionError.INVALID_CHOICE).assertTrue();
      // 先进入周启事件后，未持有签到簿时威胁选项同样不可选
      expect(engine.openEvent('base_zhou').ok).assertTrue();
      const threaten2: ActionResult = engine.choose('base_zhou', 'zhou_threaten');
      expect(threaten2.code === ActionError.INVALID_CHOICE).assertTrue();
      expect(engine.getState().deductionAttempts === 0).assertTrue();
    });

    it('引擎_Case09_空选择与未持有线索不计入推理尝试', 0, () => {
      const engine: CaseEngine = makeEngine();
      openAndChoose(engine, 'hall_intro', 'intro_ask');
      openAndChoose(engine, 'hall_box', 'box_check');
      openAndChoose(engine, 'hall_sign', 'sign_trace');
      openAndChoose(engine, 'hall_linwan', 'lin_trust');
      engine.switchScene('basement');
      openAndChoose(engine, 'base_chen', 'chen_help');
      openAndChoose(engine, 'base_keycabinet', 'key_check');
      const empty: DeductionResult = engine.verifyDeduction('ded_fake', []);
      expect(empty.ok).assertFalse();
      expect(empty.code === ActionError.EMPTY_SELECTION).assertTrue();
      const notHeld: DeductionResult = engine.verifyDeduction('ded_fake', ['clue_box', 'clue_tape']);
      expect(notHeld.ok).assertFalse();
      expect(notHeld.code === ActionError.CLUE_NOT_HELD).assertTrue();
      const unknown: DeductionResult = engine.verifyDeduction('no_such_deduction', ['clue_box']);
      expect(unknown.code === ActionError.INVALID_DEDUCTION).assertTrue();
      // 这些非法提交都不应计入尝试次数
      expect(engine.getState().deductionAttempts === 0).assertTrue();
      expect(engine.getState().deductionFailures === 0).assertTrue();
    });

    it('引擎_Case10_错误推理组合失败并记录次数与失败列表', 0, () => {
      const engine: CaseEngine = makeEngine();
      openAndChoose(engine, 'hall_intro', 'intro_ask');
      openAndChoose(engine, 'hall_box', 'box_check');
      openAndChoose(engine, 'hall_sign', 'sign_trace');
      openAndChoose(engine, 'hall_linwan', 'lin_trust');
      engine.switchScene('basement');
      openAndChoose(engine, 'base_chen', 'chen_help');
      openAndChoose(engine, 'base_keycabinet', 'key_check');
      // 选入无关线索：clue_gate 与“展柜伪造”无关
      const wrong: DeductionResult = engine.verifyDeduction('ded_fake', ['clue_box', 'clue_gate']);
      expect(wrong.ok).assertFalse();
      expect(wrong.passed).assertFalse();
      expect(wrong.code === ActionError.DEDUCTION_FAILED).assertTrue();
      expect(wrong.message).assertContain('无关');
      let state = engine.getState();
      expect(state.deductionAttempts === 1).assertTrue();
      expect(state.deductionFailures === 1).assertTrue();
      expect(state.failedDeductionIds.includes('ded_fake')).assertTrue();
      expect(state.deductions.length === 0).assertTrue();
      // 只选一条：缺少证据
      const missing: DeductionResult = engine.verifyDeduction('ded_fake', ['clue_box']);
      expect(missing.code === ActionError.DEDUCTION_FAILED).assertTrue();
      expect(missing.message).assertContain('不足以');
      // 再次提交正确组合：通过并移出失败列表，尝试次数累计为 3
      const right: DeductionResult = engine.verifyDeduction('ded_fake', ['clue_box', 'clue_key']);
      expect(right.ok).assertTrue();
      expect(right.passed).assertTrue();
      expect(right.gainedFlag === 'verified_ded_fake').assertTrue();
      state = engine.getState();
      expect(state.deductionAttempts === 3).assertTrue();
      expect(state.deductionFailures === 2).assertTrue();
      expect(state.failedDeductionIds.includes('ded_fake')).assertFalse();
      expect(state.deductions.includes('ded_fake')).assertTrue();
    });

    it('引擎_Case11_已调查事件不可重复选择且不重复计数', 0, () => {
      const engine: CaseEngine = makeEngine();
      openAndChoose(engine, 'hall_intro', 'intro_ask');
      openAndChoose(engine, 'hall_box', 'box_check');
      const again: ActionResult = engine.openEvent('hall_box');
      expect(again.ok).assertTrue();
      expect(again.eventView !== null).assertTrue();
      if (again.eventView !== null) {
        expect(again.eventView.isRepeat).assertTrue();
        expect(again.eventView.choices.length === 0).assertTrue();
      }
      const repeatChoose: ActionResult = engine.choose('hall_box', 'box_check');
      expect(repeatChoose.ok).assertFalse();
      expect(repeatChoose.code === ActionError.ALREADY_DONE).assertTrue();
      expect(engine.getState().clues.length === 1).assertTrue();
      // “先记下位置”这类未完成选项不标记已调查，可以再次进入
      expect(engine.openEvent('hall_sign').ok).assertTrue();
      const later: ActionResult = engine.choose('hall_sign', 'sign_wait');
      expect(later.ok).assertTrue();
      expect(engine.getState().visitedEvents.includes('hall_sign')).assertFalse();
      expect(engine.getState().clues.includes('clue_sign')).assertFalse();
      const retry: ActionResult = engine.openEvent('hall_sign');
      expect(retry.ok).assertTrue();
      if (retry.eventView !== null) {
        expect(retry.eventView.isRepeat).assertFalse();
        expect(retry.eventView.choices.length >= 2).assertTrue();
      }
    });

    it('引擎_Case12_终局判断参数非法被拒绝', 0, () => {
      const engine: CaseEngine = makeEngine();
      openAndChoose(engine, 'hall_intro', 'intro_ask');
      openAndChoose(engine, 'hall_box', 'box_check');
      openAndChoose(engine, 'hall_sign', 'sign_trace');
      openAndChoose(engine, 'hall_linwan', 'lin_trust');
      engine.switchScene('basement');
      openAndChoose(engine, 'base_chen', 'chen_help');
      expect(engine.getState().clues.length === 3).assertTrue();
      // 未选择对象与性质
      const emptyJudge: JudgeResult = engine.judge({ suspectId: '', motiveId: '', evidenceClueIds: [] });
      expect(emptyJudge.ok).assertFalse();
      expect(emptyJudge.code === ActionError.INVALID_JUDGMENT).assertTrue();
      // 提交未持有的线索
      const fakeEvidence: JudgeResult = engine.judge({
        suspectId: 'shen',
        motiveId: 'repair',
        evidenceClueIds: ['clue_tape']
      });
      expect(fakeEvidence.code === ActionError.INVALID_JUDGMENT).assertTrue();
      // 超过两份物证
      const tooMany: JudgeResult = engine.judge({
        suspectId: 'shen',
        motiveId: 'repair',
        evidenceClueIds: ['clue_box', 'clue_sign', 'clue_key']
      });
      expect(tooMany.code === ActionError.INVALID_JUDGMENT).assertTrue();
      expect(engine.getState().endingId === '').assertTrue();
      expect(engine.getState().clues.length === 3).assertTrue();
    });

    it('引擎_Case13_周启敌对后可通过林晚调解重新获得磁带', 0, () => {
      const engine: CaseEngine = makeEngine();
      openAndChoose(engine, 'hall_intro', 'intro_ask');
      openAndChoose(engine, 'hall_sign', 'sign_trace');
      openAndChoose(engine, 'hall_linwan', 'lin_trust');
      engine.switchScene('basement');
      openAndChoose(engine, 'base_zhou', 'zhou_threaten');
      let state = engine.getState();
      expect(state.flags.includes('zhou_hostile')).assertTrue();
      expect(state.flags.includes('zhou_ally')).assertFalse();
      expect(state.alertLevel === 1).assertTrue();
      // 未调解前录音机仍被锁定
      openAndChoose(engine, 'base_chen', 'chen_help');
      openAndChoose(engine, 'base_keycabinet', 'key_check');
      openAndChoose(engine, 'base_archive', 'archive_open');
      engine.switchScene('belltower');
      expect(engine.openEvent('bell_tape').code === ActionError.LOCKED).assertTrue();
      // 回到地下室请林晚出面调解（base_zhou 为可重复访问事件）
      engine.switchScene('basement');
      const zhouAgain: ActionResult = engine.openEvent('base_zhou');
      expect(zhouAgain.ok).assertTrue();
      expect(zhouAgain.eventView !== null).assertTrue();
      if (zhouAgain.eventView !== null) {
        expect(zhouAgain.eventView.isRepeat).assertTrue();
        expect(zhouAgain.eventView.choices.some((c: ChoiceView) => c.id === 'zhou_mediate')).assertTrue();
      }
      expect(engine.choose('base_zhou', 'zhou_mediate').ok).assertTrue();
      state = engine.getState();
      expect(state.flags.includes('zhou_ally')).assertTrue();
      expect(state.flags.includes('zhou_hostile')).assertFalse();
      // 调解后钟楼录音机可以打开并自动获得磁带
      engine.switchScene('belltower');
      expect(engine.openEvent('bell_tape').ok).assertTrue();
      expect(engine.hasClue('clue_tape')).assertTrue();
    });

    it('引擎_Case14_打草惊蛇导致磁带被毁只能进入结局二', 0, () => {
      const engine: CaseEngine = makeEngine();
      openAndChoose(engine, 'hall_intro', 'intro_ask');
      openAndChoose(engine, 'hall_box', 'box_check');
      openAndChoose(engine, 'hall_sign', 'sign_trace');
      // 质疑林晚 +1（打草惊蛇），再试探沈砚 +1 → 警觉值达到 2
      openAndChoose(engine, 'hall_linwan', 'lin_accuse');
      openAndChoose(engine, 'hall_prize', 'prize_note');
      openAndChoose(engine, 'hall_shen', 'shen_probe');
      expect(engine.getState().alertLevel === 2).assertTrue();
      engine.switchScene('basement');
      openAndChoose(engine, 'base_chen', 'chen_help');
      openAndChoose(engine, 'base_keycabinet', 'key_check');
      openAndChoose(engine, 'base_archive', 'archive_open');
      openAndChoose(engine, 'base_zhou', 'zhou_promise');
      openAndChoose(engine, 'zhou_truth', 'truth_promise');
      // 钟楼：录音机已被砸毁
      engine.switchScene('belltower');
      const blocked: ActionResult = engine.openEvent('bell_tape');
      expect(blocked.ok).assertTrue();
      expect(blocked.eventView !== null).assertTrue();
      if (blocked.eventView !== null) {
        expect(blocked.eventView.blocked).assertTrue();
        expect(blocked.eventView.blockedText).assertContain('砸塌');
      }
      expect(engine.hasClue('clue_tape')).assertFalse();
      const forced: ActionResult = engine.choose('bell_tape', 'tape_keep');
      expect(forced.ok).assertFalse();
      expect(forced.code === ActionError.LOCKED).assertTrue();
      // 缺磁带 → 第二条推理链无法完成 → 只能进入遗憾结局
      expect(engine.verifyDeduction('ded_fake', ['clue_box', 'clue_key']).passed).assertTrue();
      const witness: DeductionResult = engine.verifyDeduction('ded_witness', ['clue_sign', 'clue_tape']);
      expect(witness.ok).assertFalse();
      expect(witness.code === ActionError.CLUE_NOT_HELD).assertTrue();
      const judged: JudgeResult = engine.judge({
        suspectId: 'shen',
        motiveId: 'repair',
        evidenceClueIds: ['clue_box']
      });
      expect(judged.endingId === 'ending_mist').assertTrue();
    });

    it('引擎_Case15_中途退出后可恢复进行中的事件并继续', 0, () => {
      const engine: CaseEngine = makeEngine();
      openAndChoose(engine, 'hall_intro', 'intro_ask');
      expect(engine.openEvent('hall_box').ok).assertTrue();
      // 模拟进程被杀：只保留序列化后的存档
      const raw: string = SaveCodec.serialize(engine.getState());
      const restoredState: GameState = SaveCodec.deserialize(raw, GAME_CONTENT);
      expect(restoredState.activeEventId === 'hall_box').assertTrue();
      const restored: CaseEngine = CaseEngine.fromState(restoredState, GAME_CONTENT, makeClock());
      const resumed: ActionResult = restored.resumeActiveEvent();
      expect(resumed.ok).assertTrue();
      expect(resumed.eventView !== null).assertTrue();
      if (resumed.eventView !== null) {
        expect(resumed.eventView.eventId === 'hall_box').assertTrue();
        expect(resumed.eventView.choices.length === 2).assertTrue();
      }
      const chosen: ActionResult = restored.choose('hall_box', 'box_check');
      expect(chosen.ok).assertTrue();
      expect(chosen.gainedClueId === 'clue_box').assertTrue();
      expect(restored.getState().clues.includes('clue_box')).assertTrue();
      // 主动关闭弹层后，进行中的事件被清空
      expect(restored.openEvent('hall_sign').ok).assertTrue();
      restored.closeActiveEvent();
      expect(restored.getState().activeEventId === '').assertTrue();
      expect(restored.resumeActiveEvent().ok).assertFalse();
    });
  });
}