/**
 * 引擎返回值与界面展示用的视图模型。
 * 所有视图模型均为纯数据对象，不直接持有引擎内部引用。
 */
import { GameState } from './GameState';

export class ChoiceView {
  id: string = '';
  text: string = '';
  /** 需要出示线索的选项会带上线索名，便于界面提示 */
  badge: string = '';
}

export class EventView {
  eventId: string = '';
  sceneId: string = '';
  title: string = '';
  speaker: string = '';
  type: string = 'story';
  paragraphs: string[] = [];
  choices: ChoiceView[] = [];
  isRepeat: boolean = false;
  blocked: boolean = false;
  blockedText: string = '';
}

export class ActionResult {
  ok: boolean = true;
  code: string = 'OK';
  message: string = '';
  outcome: string = '';
  gainedClueId: string = '';
  unlockedSceneId: string = '';
  nextEventId: string = '';
  eventView: EventView | null = null;
}

export class DeductionView {
  id: string = '';
  order: number = 0;
  title: string = '';
  question: string = '';
  passed: boolean = false;
  unlocked: boolean = false;
  attempted: boolean = false;
  lockedHint: string = '';
  successText: string = '';
  cluePool: ClueView[] = [];
}

export class ClueView {
  id: string = '';
  name: string = '';
  source: string = '';
  summary: string = '';
  detail: string = '';
  icon: string = '';
  tag: string = '';
  unlocked: boolean = false;
}

export class DeductionResult {
  ok: boolean = false;
  code: string = 'OK';
  message: string = '';
  passed: boolean = false;
  gainedFlag: string = '';
}

export class FinalJudgment {
  suspectId: string = '';
  motiveId: string = '';
  evidenceClueIds: string[] = [];
}

export class JudgeResult {
  ok: boolean = false;
  code: string = 'OK';
  message: string = '';
  endingId: string = '';
  endingReason: string = '';
}

export class LoadResult {
  status: string = 'empty';
  state: GameState | null = null;
  message: string = '';
}

export class EventCardView {
  eventId: string = '';
  title: string = '';
  subtitle: string = '';
  icon: string = '';
  type: string = 'inspect';
  unlocked: boolean = true;
  visited: boolean = false;
  isNew: boolean = false;
  badge: string = '';
}

export class SceneView {
  id: string = '';
  name: string = '';
  subtitle: string = '';
  description: string = '';
  accent: string = '#D4A64A';
  icon: string = '';
  unlocked: boolean = true;
  current: boolean = false;
  newCount: number = 0;
}

export class ChoiceOutcome {
  outcome: string = '';
  gainedClueName: string = '';
  unlockedSceneName: string = '';
  alertRaised: boolean = false;
}