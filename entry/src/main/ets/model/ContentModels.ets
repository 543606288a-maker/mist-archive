/**
 * 静态内容模型：场景、事件节点、线索、推理验证、结局。
 * 全部为只读定义，由 data/GameContent.ets 提供唯一实例。
 */

export interface SceneDef {
  id: string;
  name: string;
  subtitle: string;
  description: string;
  accent: string;
  icon: string;
  eventIds: string[];
}

export interface ClueDef {
  id: string;
  name: string;
  source: string;
  summary: string;
  detail: string;
  icon: string;
  tag: string;
}

export interface ChoiceDef {
  id: string;
  text: string;
  outcome: string;
  /** 选择后是否把该事件标记为已调查，默认 true；false 表示可再次到访 */
  completes?: boolean;
  /** 选择后获得的线索 */
  clueId?: string;
  setFlags?: string[];
  removeFlags?: string[];
  unlockScenes?: string[];
  /** 打草惊蛇值增量（0—3） */
  alertDelta?: number;
  /** 选择后进入的后续事件节点 */
  nextEventId?: string;
  requiresClue?: string;
  requiresFlags?: string[];
  requiresAnyFlag?: string[];
  excludeFlags?: string[];
}

export interface EventNodeDef {
  id: string;
  sceneId: string;
  hotspotTitle: string;
  hotspotSubtitle: string;
  icon: string;
  /** story：剧情；inspect：现场调查；dialogue：人物对话 */
  type: string;
  speaker: string;
  paragraphs: string[];
  /** 已调查后再次进入时展示的文字 */
  repeatParagraphs?: string[];
  repeatable?: boolean;
  requiresFlags?: string[];
  requiresAnyFlag?: string[];
  requiresClue?: string;
  requiresCluesAny?: string[];
  lockedText?: string;
  /** 当打草惊蛇值超过该值时，事件被破坏（仅部分事件配置） */
  maxAlert?: number;
  alertBlockedText?: string;
  /** 首次打开即自动获得的线索 / 标记 / 解锁场景 */
  grantClueOnOpen?: string;
  grantFlagsOnOpen?: string[];
  unlockScenesOnOpen?: string[];
  choices: ChoiceDef[];
}

export interface DeductionDef {
  id: string;
  order: number;
  title: string;
  question: string;
  requiredClues: string[];
  requiresDeductions: string[];
  successText: string;
  failureHint: string;
}

export interface SuspectDef {
  id: string;
  name: string;
  role: string;
  desc: string;
}

export interface MotiveDef {
  id: string;
  name: string;
  desc: string;
}

export interface EndingDef {
  id: string;
  title: string;
  subtitle: string;
  rank: string;
  accent: string;
  paragraphs: string[];
}

export interface GameContent {
  title: string;
  tagline: string;
  scenes: SceneDef[];
  clues: ClueDef[];
  events: EventNodeDef[];
  deductions: DeductionDef[];
  suspects: SuspectDef[];
  motives: MotiveDef[];
  endings: EndingDef[];
}