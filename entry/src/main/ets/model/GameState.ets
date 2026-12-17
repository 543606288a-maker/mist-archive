/**
 * 可持久化的运行时状态。字段全部为可 JSON 序列化的基础类型与数组，
 * 避免 Map / Set 等无法直接序列化的结构。
 */

export class LogEntry {
  time: number = 0;
  kind: string = 'info';
  text: string = '';

  constructor(time: number, kind: string, text: string) {
    this.time = time;
    this.kind = kind;
    this.text = text;
  }
}

export class GameState {
  schemaVersion: number = 1;
  startedAt: number = 0;
  updatedAt: number = 0;
  currentSceneId: string = 'hall';
  unlockedScenes: string[] = ['hall'];
  visitedEvents: string[] = [];
  clues: string[] = [];
  flags: string[] = [];
  deductions: string[] = [];
  deductionAttempts: number = 0;
  deductionFailures: number = 0;
  failedDeductionIds: string[] = [];
  /** 因打草惊蛇而被抢先破坏的事件节点 */
  blockedEvents: string[] = [];
  /** 打草惊蛇值：0 无人察觉，1 略有风声，2 沈砚开始防备，3 沈砚抢先销毁证据 */
  alertLevel: number = 0;
  log: LogEntry[] = [];
  endingId: string = '';
  endingReason: string = '';
  activeEventId: string = '';
}

export class ProgressInfo {
  /** 0 未开始，1 接受委托，2 现场搜证，3 推理验证，4 终局判断，5 已结案 */
  stage: number = 0;
  stageName: string = '';
  percent: number = 0;
  hint: string = '';
  clueCount: number = 0;
  totalClues: number = 0;
  deductionCount: number = 0;
  totalDeductions: number = 0;
}

export class ActionError {
  static readonly OK: string = 'OK';
  static readonly LOCKED: string = 'LOCKED';
  static readonly INVALID_EVENT: string = 'INVALID_EVENT';
  static readonly INVALID_SCENE: string = 'INVALID_SCENE';
  static readonly SCENE_LOCKED: string = 'SCENE_LOCKED';
  static readonly INVALID_CHOICE: string = 'INVALID_CHOICE';
  static readonly ALREADY_DONE: string = 'ALREADY_DONE';
  static readonly INVALID_DEDUCTION: string = 'INVALID_DEDUCTION';
  static readonly DEDUCTION_ORDER: string = 'DEDUCTION_ORDER';
  static readonly DEDUCTION_FAILED: string = 'DEDUCTION_FAILED';
  static readonly ALREADY_VERIFIED: string = 'ALREADY_VERIFIED';
  static readonly CLUE_NOT_HELD: string = 'CLUE_NOT_HELD';
  static readonly EMPTY_SELECTION: string = 'EMPTY_SELECTION';
  static readonly JUDGE_NOT_READY: string = 'JUDGE_NOT_READY';
  static readonly INVALID_JUDGMENT: string = 'INVALID_JUDGMENT';
  static readonly GAME_ENDED: string = 'GAME_ENDED';
}