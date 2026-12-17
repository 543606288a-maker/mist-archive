import { GAME_CONTENT, TRUTH_CONDITIONS } from '../data/GameContent';
import {
  ChoiceDef,
  ClueDef,
  DeductionDef,
  EndingDef,
  EventNodeDef,
  GameContent,
  SceneDef,
  SuspectDef,
  MotiveDef
} from '../model/ContentModels';
import { ActionError, GameState, LogEntry, ProgressInfo } from '../model/GameState';
import {
  ActionResult,
  ChoiceView,
  ClueView,
  DeductionResult,
  DeductionView,
  EventCardView,
  EventView,
  FinalJudgment,
  JudgeResult,
  SceneView
} from '../model/GameViews';
import { SaveCodec } from '../service/SaveCodec';

const MAX_LOG_ENTRIES: number = 40;
const MAX_ALERT: number = 3;
const MAX_EVIDENCE: number = 2;
const STAGE_NAMES: string[] = ['尚未开始', '接受委托', '现场搜证', '推理验证', '终局判断', '已结案'];

/**
 * 《迷雾档案》核心规则引擎。
 * 不依赖任何 UI / 系统能力，只接收内容包与状态，输入玩家动作、输出新状态与结果，
 * 因此可以在本地单元测试中直接实例化并驱动完整流程。
 */
export class CaseEngine {
  private content: GameContent;
  private state: GameState;
  private now: () => number;

  constructor(content: GameContent, state: GameState, now?: () => number) {
    this.content = content;
    this.state = state;
    this.now = now === undefined ? () => Date.now() : now;
  }

  static newGame(content: GameContent, now?: () => number): CaseEngine {
    const clock: () => number = now === undefined ? () => Date.now() : now;
    const state: GameState = new GameState();
    const t: number = clock();
    state.startedAt = t;
    state.updatedAt = t;
    state.currentSceneId = 'hall';
    state.unlockedScenes = ['hall'];
    state.log = [new LogEntry(t, 'system', '深夜，你来到校史馆序厅。沈砚老师正等你接手这桩委托。')];
    return new CaseEngine(content, state, clock);
  }

  static fromState(state: GameState, content?: GameContent, now?: () => number): CaseEngine {
    const pack: GameContent = content === undefined ? GAME_CONTENT : content;
    return new CaseEngine(pack, state, now);
  }

  getState(): GameState {
    return SaveCodec.cloneState(this.state);
  }

  getContent(): GameContent {
    return this.content;
  }

  // ------------------------------------------------------------------ 查询

  private nowMs(): number {
    return this.now();
  }

  private touch(): void {
    this.state.updatedAt = this.nowMs();
  }

  hasFlag(flag: string): boolean {
    return this.state.flags.includes(flag);
  }

  hasClue(clueId: string): boolean {
    return this.state.clues.includes(clueId);
  }

  isEnded(): boolean {
    return this.state.endingId !== '';
  }

  findScene(sceneId: string): SceneDef | undefined {
    return this.content.scenes.find((s: SceneDef) => s.id === sceneId);
  }

  findEvent(eventId: string): EventNodeDef | undefined {
    return this.content.events.find((e: EventNodeDef) => e.id === eventId);
  }

  findClue(clueId: string): ClueDef | undefined {
    return this.content.clues.find((c: ClueDef) => c.id === clueId);
  }

  findDeduction(deductionId: string): DeductionDef | undefined {
    return this.content.deductions.find((d: DeductionDef) => d.id === deductionId);
  }

  findEnding(endingId: string): EndingDef | undefined {
    return this.content.endings.find((e: EndingDef) => e.id === endingId);
  }

  /** 事件是否已满足解锁条件（场景权限、前置线索/标记） */
  isEventUnlocked(def: EventNodeDef): boolean {
    if (!this.state.unlockedScenes.includes(def.sceneId)) {
      return false;
    }
    if (def.requiresFlags !== undefined && def.requiresFlags.length > 0) {
      for (const flag of def.requiresFlags) {
        if (!this.hasFlag(flag)) {
          return false;
        }
      }
    }
    if (def.requiresAnyFlag !== undefined && def.requiresAnyFlag.length > 0) {
      let any: boolean = false;
      for (const flag of def.requiresAnyFlag) {
        if (this.hasFlag(flag)) {
          any = true;
          break;
        }
      }
      if (!any) {
        return false;
      }
    }
    if (def.requiresClue !== undefined && !this.hasClue(def.requiresClue)) {
      return false;
    }
    if (def.requiresCluesAny !== undefined && def.requiresCluesAny.length > 0) {
      let any: boolean = false;
      for (const clueId of def.requiresCluesAny) {
        if (this.hasClue(clueId)) {
          any = true;
          break;
        }
      }
      if (!any) {
        return false;
      }
    }
    return true;
  }

  private isChoiceAvailable(choice: ChoiceDef): boolean {
    if (choice.requiresClue !== undefined && !this.hasClue(choice.requiresClue)) {
      return false;
    }
    if (choice.requiresFlags !== undefined) {
      for (const flag of choice.requiresFlags) {
        if (!this.hasFlag(flag)) {
          return false;
        }
      }
    }
    if (choice.requiresAnyFlag !== undefined && choice.requiresAnyFlag.length > 0) {
      let any: boolean = false;
      for (const flag of choice.requiresAnyFlag) {
        if (this.hasFlag(flag)) {
          any = true;
          break;
        }
      }
      if (!any) {
        return false;
      }
    }
    if (choice.excludeFlags !== undefined) {
      for (const flag of choice.excludeFlags) {
        if (this.hasFlag(flag)) {
          return false;
        }
      }
    }
    return true;
  }

  private pushLog(kind: string, text: string): void {
    this.state.log.push(new LogEntry(this.nowMs(), kind, text));
    while (this.state.log.length > MAX_LOG_ENTRIES) {
      this.state.log.shift();
    }
  }

  private addClue(clueId: string): boolean {
    if (clueId === '' || this.state.clues.includes(clueId)) {
      return false;
    }
    if (this.findClue(clueId) === undefined) {
      return false;
    }
    this.state.clues.push(clueId);
    const clue: ClueDef | undefined = this.findClue(clueId);
    if (clue !== undefined) {
      this.pushLog('clue', '获得线索《' + clue.name + '》');
    }
    return true;
  }

  private addFlag(flag: string): boolean {
    if (flag === '' || this.state.flags.includes(flag)) {
      return false;
    }
    this.state.flags.push(flag);
    return true;
  }

  private removeFlag(flag: string): void {
    const index: number = this.state.flags.indexOf(flag);
    if (index >= 0) {
      this.state.flags.splice(index, 1);
    }
  }

  private unlockScene(sceneId: string): boolean {
    if (this.state.unlockedScenes.includes(sceneId)) {
      return false;
    }
    const scene: SceneDef | undefined = this.findScene(sceneId);
    if (scene === undefined) {
      return false;
    }
    this.state.unlockedScenes.push(sceneId);
    this.pushLog('scene', '新场景解锁：' + scene.name);
    return true;
  }

  private markVisited(eventId: string): void {
    if (!this.state.visitedEvents.includes(eventId)) {
      this.state.visitedEvents.push(eventId);
    }
  }

  // ------------------------------------------------------------------ 进度与提示

  getProgress(): ProgressInfo {
    const info: ProgressInfo = new ProgressInfo();
    const accepted: boolean = this.state.visitedEvents.includes('hall_intro') ||
      this.state.flags.includes('asked_last_seen') || this.state.clues.length > 0;
    info.totalClues = this.content.clues.length;
    info.clueCount = this.state.clues.length;
    info.totalDeductions = this.content.deductions.length;
    info.deductionCount = this.state.deductions.length;

    if (this.isEnded()) {
      info.stage = 5;
      info.percent = 100;
      info.hint = '调查已结案，可查看结局或重新开始。';
    } else if (info.deductionCount >= info.totalDeductions) {
      info.stage = 4;
      info.percent = 88;
      info.hint = '线索链已经闭合，去「终局」作出最终判断吧。';
    } else if (info.deductionCount > 0) {
      info.stage = 3;
      info.percent = 70 + info.deductionCount * 5;
      info.hint = '推理验证进行中（' + info.deductionCount + '/' + info.totalDeductions + '），补全证据链。';
    } else if (info.clueCount >= 3) {
      info.stage = 3;
      info.percent = 70;
      info.hint = '线索已有眉目，去「线索板」尝试验证推理链。';
    } else if (accepted) {
      info.stage = 2;
      info.percent = 15 + info.clueCount * 15;
      info.hint = '继续搜证：序厅、旧图书馆地下室与钟楼都藏着线索（' + info.clueCount + '/' + info.totalClues + '）。';
    } else {
      info.stage = 0;
      info.stageName = STAGE_NAMES[0];
      info.percent = 0;
      info.hint = '前往校史馆序厅，与沈砚老师交谈，接受委托。';
      return info;
    }
    info.stageName = STAGE_NAMES[info.stage];
    return info;
  }

  /** 关键状态提示：展示玩家当前处境与关系变化 */
  getKeyStatus(): string[] {
    const status: string[] = [];
    if (this.hasFlag('lin_trust')) {
      status.push('林晚信任你');
    }
    if (this.hasFlag('lin_hostile')) {
      status.push('林晚心存芥蒂');
    }
    if (this.hasFlag('zhou_ally')) {
      status.push('周启愿意作证');
    } else if (this.hasFlag('zhou_hostile')) {
      status.push('周启拒绝合作');
    }
    if (this.hasFlag('schedule_seen')) {
      status.push('周启行踪有据');
    }
    if (this.hasFlag('humidity_hint')) {
      status.push('留意到湿度超标');
    }
    if (this.hasFlag('saw_side_door')) {
      status.push('掌握侧门视野');
    }
    if (this.state.alertLevel >= 2) {
      status.push('沈砚高度戒备：证据可能被销毁');
    } else if (this.state.alertLevel === 1) {
      status.push('沈砚略有察觉');
    }
    if (status.length === 0) {
      status.push('身份：校报记者 · 独立调查');
    }
    return status;
  }

  getSceneViews(): SceneView[] {
    return this.content.scenes.map((scene: SceneDef) => {
      const view: SceneView = new SceneView();
      view.id = scene.id;
      view.name = scene.name;
      view.subtitle = scene.subtitle;
      view.description = scene.description;
      view.accent = scene.accent;
      view.icon = scene.icon;
      view.unlocked = this.state.unlockedScenes.includes(scene.id);
      view.current = this.state.currentSceneId === scene.id;
      view.newCount = 0;
      if (view.unlocked) {
        for (const eventId of scene.eventIds) {
          const def: EventNodeDef | undefined = this.findEvent(eventId);
          if (def !== undefined && this.isEventUnlocked(def) && !this.state.visitedEvents.includes(eventId)) {
            view.newCount++;
          }
        }
      }
      return view;
    });
  }

  getEventCards(sceneId: string): EventCardView[] {
    const scene: SceneDef | undefined = this.findScene(sceneId);
    if (scene === undefined) {
      return [];
    }
    const cards: EventCardView[] = [];
    for (const eventId of scene.eventIds) {
      const def: EventNodeDef | undefined = this.findEvent(eventId);
      if (def === undefined) {
        continue;
      }
      const card: EventCardView = new EventCardView();
      card.eventId = def.id;
      card.title = def.hotspotTitle;
      card.subtitle = def.hotspotSubtitle;
      card.icon = def.icon;
      card.type = def.type;
      card.unlocked = this.isEventUnlocked(def);
      card.visited = this.state.visitedEvents.includes(def.id);
      card.isNew = card.unlocked && !card.visited;
      if (!card.unlocked) {
        card.badge = '未解锁';
      } else if (card.visited) {
        card.badge = '已调查';
      } else {
        card.badge = '待调查';
      }
      cards.push(card);
    }
    return cards;
  }

  getClueViews(): ClueView[] {
    return this.content.clues.map((clue: ClueDef) => this.toClueView(clue, this.hasClue(clue.id)));
  }

  private toClueView(clue: ClueDef, unlocked: boolean): ClueView {
    const view: ClueView = new ClueView();
    view.id = clue.id;
    view.icon = clue.icon;
    view.tag = clue.tag;
    view.unlocked = unlocked;
    if (unlocked) {
      view.name = clue.name;
      view.source = clue.source;
      view.summary = clue.summary;
      view.detail = clue.detail;
    } else {
      view.name = '？？？';
      view.source = '尚未发现的线索';
      view.summary = '继续调查现场，或许能找到它。';
      view.detail = '';
    }
    return view;
  }

  getDeductionViews(): DeductionView[] {
    const pool: ClueView[] = this.content.clues
      .filter((c: ClueDef) => this.hasClue(c.id))
      .map((c: ClueDef) => this.toClueView(c, true));
    return this.content.deductions.map((def: DeductionDef) => {
      const view: DeductionView = new DeductionView();
      view.id = def.id;
      view.order = def.order;
      view.title = def.title;
      view.question = def.question;
      view.passed = this.state.deductions.includes(def.id);
      let orderOk: boolean = true;
      for (const pre of def.requiresDeductions) {
        if (!this.state.deductions.includes(pre)) {
          orderOk = false;
          break;
        }
      }
      view.unlocked = orderOk;
      view.attempted = this.state.failedDeductionIds.includes(def.id);
      view.lockedHint = orderOk ? '' : '先完成前一条推理链。';
      view.successText = def.successText;
      view.cluePool = pool;
      return view;
    });
  }

  // ------------------------------------------------------------------ 场景与事件

  switchScene(sceneId: string): ActionResult {
    const result: ActionResult = new ActionResult();
    if (this.isEnded()) {
      result.ok = false;
      result.code = ActionError.GAME_ENDED;
      result.message = '调查已经结案，请重新开始后再行动。';
      return result;
    }
    const scene: SceneDef | undefined = this.findScene(sceneId);
    if (scene === undefined) {
      result.ok = false;
      result.code = ActionError.INVALID_SCENE;
      result.message = '未知场景：' + sceneId;
      return result;
    }
    if (!this.state.unlockedScenes.includes(sceneId)) {
      result.ok = false;
      result.code = ActionError.SCENE_LOCKED;
      result.message = '场景尚未解锁：' + scene.name;
      return result;
    }
    this.state.currentSceneId = sceneId;
    this.state.activeEventId = '';
    this.touch();
    result.ok = true;
    result.message = '来到 ' + scene.name;
    return result;
  }

  private buildEventView(def: EventNodeDef, isRepeat: boolean, choices: ChoiceView[]): EventView {
    const view: EventView = new EventView();
    view.eventId = def.id;
    view.sceneId = def.sceneId;
    view.title = def.hotspotTitle;
    view.speaker = def.speaker;
    view.type = def.type;
    view.isRepeat = isRepeat;
    if (isRepeat && def.repeatParagraphs !== undefined && def.repeatParagraphs.length > 0) {
      view.paragraphs = def.repeatParagraphs.slice();
    } else {
      view.paragraphs = def.paragraphs.slice();
    }
    view.choices = choices;
    return view;
  }

  openEvent(eventId: string): ActionResult {
    const result: ActionResult = new ActionResult();
    if (this.isEnded()) {
      result.ok = false;
      result.code = ActionError.GAME_ENDED;
      result.message = '调查已经结案，请重新开始后再行动。';
      return result;
    }
    const def: EventNodeDef | undefined = this.findEvent(eventId);
    if (def === undefined) {
      result.ok = false;
      result.code = ActionError.INVALID_EVENT;
      result.message = '未知事件节点：' + eventId;
      return result;
    }
    if (!this.state.unlockedScenes.includes(def.sceneId)) {
      result.ok = false;
      result.code = ActionError.SCENE_LOCKED;
      result.message = '该场景尚未解锁。';
      return result;
    }
    if (!this.isEventUnlocked(def)) {
      result.ok = false;
      result.code = ActionError.LOCKED;
      result.message = def.lockedText !== undefined ? def.lockedText : '这里现在还无法调查。';
      return result;
    }
    // 打草惊蛇值过高：证据被抢先破坏
    if (def.maxAlert !== undefined && this.state.alertLevel > def.maxAlert) {
      const blockedView: EventView = new EventView();
      blockedView.eventId = def.id;
      blockedView.sceneId = def.sceneId;
      blockedView.title = def.hotspotTitle;
      blockedView.type = def.type;
      blockedView.blocked = true;
      blockedView.blockedText = def.alertBlockedText !== undefined ? def.alertBlockedText : '这里已经被人抢先破坏。';
      blockedView.paragraphs = [blockedView.blockedText];
      result.ok = true;
      result.code = ActionError.OK;
      result.eventView = blockedView;
      result.message = '现场已被破坏';
      if (!this.state.visitedEvents.includes(def.id) && !this.state.blockedEvents.includes(def.id)) {
        this.state.blockedEvents.push(def.id);
        this.pushLog('warn', '你慢了一步：' + blockedView.blockedText);
        this.touch();
      }
      return result;
    }

    const isRepeat: boolean = this.state.visitedEvents.includes(def.id);
    const choices: ChoiceView[] = [];
    if (!isRepeat || def.repeatable === true) {
      for (const choice of def.choices) {
        if (!this.isChoiceAvailable(choice)) {
          continue;
        }
        const cv: ChoiceView = new ChoiceView();
        cv.id = choice.id;
        cv.text = choice.text;
        if (choice.requiresClue !== undefined) {
          const clue: ClueDef | undefined = this.findClue(choice.requiresClue);
          cv.badge = clue !== undefined ? '出示：' + clue.name : '需出示线索';
        }
        choices.push(cv);
      }
    }

    // 首次进入：应用事件级自动效果
    if (!isRepeat) {
      if (def.grantClueOnOpen !== undefined) {
        this.addClue(def.grantClueOnOpen);
      }
      if (def.grantFlagsOnOpen !== undefined) {
        for (const flag of def.grantFlagsOnOpen) {
          this.addFlag(flag);
        }
      }
      if (def.unlockScenesOnOpen !== undefined) {
        for (const sceneId of def.unlockScenesOnOpen) {
          this.unlockScene(sceneId);
        }
      }
    }

    this.state.activeEventId = def.id;
    this.touch();
    result.ok = true;
    result.code = ActionError.OK;
    result.eventView = this.buildEventView(def, isRepeat, choices);
    if (isRepeat && (def.repeatable !== true)) {
      result.message = '这里已经调查过了。';
    }
    return result;
  }

  /** 玩家主动关闭事件弹层：清除进行中的事件，避免下次启动又重新弹出 */
  closeActiveEvent(): void {
    if (this.state.activeEventId !== '') {
      this.state.activeEventId = '';
      this.touch();
    }
  }

  /** 进程被回收后恢复：若存档中记录了正在进行的事件，重新给出该事件视图 */
  resumeActiveEvent(): ActionResult {
    const result: ActionResult = new ActionResult();
    if (this.isEnded() || this.state.activeEventId === '') {
      result.ok = false;
      result.code = ActionError.INVALID_EVENT;
      result.message = '没有进行中的事件';
      return result;
    }
    return this.openEvent(this.state.activeEventId);
  }

  choose(eventId: string, choiceId: string): ActionResult {
    const result: ActionResult = new ActionResult();
    if (this.isEnded()) {
      result.ok = false;
      result.code = ActionError.GAME_ENDED;
      result.message = '调查已经结案，请重新开始后再行动。';
      return result;
    }
    const def: EventNodeDef | undefined = this.findEvent(eventId);
    if (def === undefined) {
      result.ok = false;
      result.code = ActionError.INVALID_EVENT;
      result.message = '未知事件节点：' + eventId;
      return result;
    }
    const isRepeat: boolean = this.state.visitedEvents.includes(def.id);
    if (isRepeat && def.repeatable !== true) {
      result.ok = false;
      result.code = ActionError.ALREADY_DONE;
      result.message = '这里已经调查过了。';
      return result;
    }
    if (def.maxAlert !== undefined && this.state.alertLevel > def.maxAlert) {
      result.ok = false;
      result.code = ActionError.LOCKED;
      result.message = def.alertBlockedText !== undefined ? def.alertBlockedText : '现场已经被人抢先破坏。';
      return result;
    }
    const choice: ChoiceDef | undefined = def.choices.find((c: ChoiceDef) => c.id === choiceId);
    if (choice === undefined) {
      result.ok = false;
      result.code = ActionError.INVALID_CHOICE;
      result.message = '该事件中没有这个选项：' + choiceId;
      return result;
    }
    if (!this.isChoiceAvailable(choice)) {
      result.ok = false;
      result.code = ActionError.INVALID_CHOICE;
      result.message = '当前条件不满足，无法选择该行动。';
      return result;
    }

    // 1. 线索
    if (choice.clueId !== undefined) {
      const gained: boolean = this.addClue(choice.clueId);
      if (gained) {
        result.gainedClueId = choice.clueId;
      }
    }
    // 2. 标记
    if (choice.setFlags !== undefined) {
      for (const flag of choice.setFlags) {
        this.addFlag(flag);
      }
    }
    if (choice.removeFlags !== undefined) {
      for (const flag of choice.removeFlags) {
        this.removeFlag(flag);
      }
    }
    // 3. 场景解锁
    if (choice.unlockScenes !== undefined) {
      for (const sceneId of choice.unlockScenes) {
        if (this.unlockScene(sceneId)) {
          const scene: SceneDef | undefined = this.findScene(sceneId);
          if (scene !== undefined) {
            result.unlockedSceneId = sceneId;
            result.message = '新场景解锁：' + scene.name;
          }
        }
      }
    }
    // 4. 打草惊蛇值
    if (choice.alertDelta !== undefined && choice.alertDelta !== 0) {
      const before: number = this.state.alertLevel;
      const after: number = Math.max(0, Math.min(MAX_ALERT, before + choice.alertDelta));
      this.state.alertLevel = after;
      if (after > before) {
        this.pushLog('warn', '你的举动让沈砚起了警觉（打草惊蛇 +' + (after - before) + '，当前 ' + after + '/' + MAX_ALERT + '）');
      }
    }
    // 5. 记录结果
    result.ok = true;
    result.outcome = choice.outcome;
    result.message = result.message === '' ? '行动完成' : result.message;
    result.nextEventId = choice.nextEventId !== undefined ? choice.nextEventId : '';
    this.pushLog('action', '「' + def.hotspotTitle + '」' + choice.outcome);

    if (choice.completes !== false) {
      this.markVisited(def.id);
      if (result.nextEventId !== '') {
        this.state.activeEventId = result.nextEventId;
      } else {
        this.state.activeEventId = '';
      }
    } else {
      this.state.activeEventId = '';
    }
    this.touch();
    return result;
  }

  // ------------------------------------------------------------------ 推理验证

  verifyDeduction(deductionId: string, clueIds: string[]): DeductionResult {
    const result: DeductionResult = new DeductionResult();
    if (this.isEnded()) {
      result.code = ActionError.GAME_ENDED;
      result.message = '调查已经结案，请重新开始后再行动。';
      return result;
    }
    const def: DeductionDef | undefined = this.findDeduction(deductionId);
    if (def === undefined) {
      result.code = ActionError.INVALID_DEDUCTION;
      result.message = '未知的推理验证：' + deductionId;
      return result;
    }
    if (this.state.deductions.includes(def.id)) {
      result.code = ActionError.ALREADY_VERIFIED;
      result.passed = true;
      result.message = '这条推理链已经验证通过。';
      return result;
    }
    for (const pre of def.requiresDeductions) {
      if (!this.state.deductions.includes(pre)) {
        const preDef: DeductionDef | undefined = this.findDeduction(pre);
        result.code = ActionError.DEDUCTION_ORDER;
        result.message = '请先完成前一条推理链：' + (preDef !== undefined ? preDef.title : pre);
        return result;
      }
    }
    if (clueIds.length === 0) {
      result.code = ActionError.EMPTY_SELECTION;
      result.message = '请至少选择一条线索作为推理依据。';
      return result;
    }
    const selected: string[] = [];
    for (const id of clueIds) {
      if (!selected.includes(id)) {
        selected.push(id);
      }
    }
    for (const id of selected) {
      if (!this.hasClue(id)) {
        result.code = ActionError.CLUE_NOT_HELD;
        result.message = '你还没有获得所选线索，无法用它作为推理依据。';
        return result;
      }
    }

    // 走到这里才算一次有效提交
    this.state.deductionAttempts++;
    const matched: boolean = selected.length === def.requiredClues.length &&
      def.requiredClues.every((id: string) => selected.includes(id));
    if (matched) {
      this.state.deductions.push(def.id);
      const failIndex: number = this.state.failedDeductionIds.indexOf(def.id);
      if (failIndex >= 0) {
        this.state.failedDeductionIds.splice(failIndex, 1);
      }
      this.pushLog('deduce', '推理验证通过：「' + def.title + '」');
      this.touch();
      result.ok = true;
      result.code = ActionError.OK;
      result.passed = true;
      result.message = def.successText;
      result.gainedFlag = 'verified_' + def.id;
      return result;
    }

    this.state.deductionFailures++;
    if (!this.state.failedDeductionIds.includes(def.id)) {
      this.state.failedDeductionIds.push(def.id);
    }
    const hasUnrelated: boolean = selected.some((id: string) => !def.requiredClues.includes(id));
    const hasMissing: boolean = def.requiredClues.some((id: string) => !selected.includes(id));
    let reason: string = '';
    if (hasMissing && hasUnrelated) {
      reason = '所选线索里既有缺口，也混入了与结论无关的证据。';
    } else if (hasUnrelated) {
      reason = '所选线索都成立，但其中混入了与结论无关的证据。';
    } else {
      reason = '所选线索还不足以解释全部疑点，证据链没有闭合。';
    }
    this.pushLog('warn', '推理验证未通过：「' + def.title + '」');
    this.touch();
    result.ok = false;
    result.code = ActionError.DEDUCTION_FAILED;
    result.passed = false;
    result.message = reason + def.failureHint;
    return result;
  }

  // ------------------------------------------------------------------ 终局判断

  canJudge(): boolean {
    return !this.isEnded() && this.state.clues.length >= TRUTH_CONDITIONS.minCluesToJudge;
  }

  judge(judgment: FinalJudgment): JudgeResult {
    const result: JudgeResult = new JudgeResult();
    if (this.isEnded()) {
      result.code = ActionError.GAME_ENDED;
      result.message = '案件已经结案。';
      return result;
    }
    if (this.state.clues.length < TRUTH_CONDITIONS.minCluesToJudge) {
      result.code = ActionError.JUDGE_NOT_READY;
      result.message = '线索不足：至少收集 ' + TRUTH_CONDITIONS.minCluesToJudge + ' 条线索后才能作出最终判断。';
      return result;
    }
    const suspect: SuspectDef | undefined = this.content.suspects.find((s: SuspectDef) => s.id === judgment.suspectId);
    const motive: MotiveDef | undefined = this.content.motives.find((m: MotiveDef) => m.id === judgment.motiveId);
    if (suspect === undefined || motive === undefined) {
      result.code = ActionError.INVALID_JUDGMENT;
      result.message = '请先选择指认对象与事件性质。';
      return result;
    }
    const evidence: string[] = [];
    for (const id of judgment.evidenceClueIds) {
      if (!evidence.includes(id)) {
        evidence.push(id);
      }
    }
    if (evidence.length > MAX_EVIDENCE) {
      result.code = ActionError.INVALID_JUDGMENT;
      result.message = '最多只能提交 ' + MAX_EVIDENCE + ' 份关键物证。';
      return result;
    }
    for (const id of evidence) {
      if (!this.hasClue(id)) {
        result.code = ActionError.INVALID_JUDGMENT;
        result.message = '只能提交已经获得的线索作为物证。';
        return result;
      }
    }

    const suspectOk: boolean = judgment.suspectId === TRUTH_CONDITIONS.suspectId;
    const motiveOk: boolean = judgment.motiveId === TRUTH_CONDITIONS.motiveId;
    const evidenceOk: boolean = TRUTH_CONDITIONS.requiredEvidence.every((id: string) => evidence.includes(id));
    const deductionsOk: boolean = TRUTH_CONDITIONS.requiredDeductions.every((id: string) => this.state.deductions.includes(id));

    if (suspectOk && motiveOk && evidenceOk && deductionsOk) {
      result.endingId = 'ending_truth';
      result.endingReason = '证据链完整：伪造现场、目击者证词与私自送修的动机全部得到验证。';
    } else {
      result.endingId = 'ending_mist';
      if (!suspectOk) {
        result.endingReason = '你指认的对象并不是真正转移善本的人。';
      } else if (!motiveOk) {
        result.endingReason = '你找对了人，却误判了这件事的性质。';
      } else if (!deductionsOk) {
        const blockedTape: boolean = this.state.blockedEvents.includes('bell_tape');
        result.endingReason = blockedTape
          ? '你打草惊蛇，关键磁带被毁，推理链没能闭合便仓促结案。'
          : '你的方向没错，但推理链尚未闭合就仓促得出了结论。';
      } else {
        result.endingReason = '你的判断方向没错，但提交的关键物证还不足以支撑结论。';
      }
    }
    this.state.endingId = result.endingId;
    this.state.endingReason = result.endingReason;
    this.state.activeEventId = '';
    const ending: EndingDef | undefined = this.findEnding(result.endingId);
    this.pushLog('ending', '作出最终判断，进入结局「' + (ending !== undefined ? ending.title : result.endingId) + '」');
    this.touch();
    result.ok = true;
    result.code = ActionError.OK;
    result.message = result.endingReason;
    return result;
  }

  getEnding(): EndingDef | null {
    if (this.state.endingId === '') {
      return null;
    }
    const ending: EndingDef | undefined = this.findEnding(this.state.endingId);
    return ending === undefined ? null : ending;
  }

  getEndingReason(): string {
    return this.state.endingReason;
  }
}