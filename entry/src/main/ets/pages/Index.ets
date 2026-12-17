import { promptAction } from '@kit.ArkUI';
import { GAME_CONTENT } from '../data/GameContent';
import { CaseEngine } from '../engine/CaseEngine';
import { EndingDef, SceneDef } from '../model/ContentModels';
import { GameState, LogEntry, ProgressInfo } from '../model/GameState';
import {
  ClueView,
  DeductionView,
  EventCardView,
  EventView,
  FinalJudgment,
  SceneView
} from '../model/GameViews';
import { SaveRepository } from '../service/SaveRepository';
import { Metrics, Palette, withAlpha } from '../common/Theme';
import { HomeView } from '../views/HomeView';
import { InvestigateView } from '../views/InvestigateView';
import { ClueBoardView } from '../views/ClueBoardView';
import { DeductionPageView } from '../views/DeductionView';
import { FinalJudgmentView } from '../views/FinalJudgmentView';
import { EndingView } from '../views/EndingView';
import { EventSheet } from '../components/EventSheet';
import { ClueToast } from '../components/ClueToast';

const SCREEN_HOME: string = 'home';
const SCREEN_GAME: string = 'game';
const SCREEN_ENDING: string = 'ending';

/**
 * 应用唯一入口页：持有 CaseEngine 与界面状态，负责页面路由（标题 / 调查 / 结局）、
 * 自动存档、动画浮层，以及把引擎结果分发给各功能视图。
 */
@Entry
@Component
struct Index {
  private engine: CaseEngine | null = null;
  private savedState: GameState | null = null;
  private clueToastTimer: number = -1;
  private outcomeTimer: number = -1;

  @State screen: string = SCREEN_HOME;
  @State tab: number = 0; // 0 调查 1 线索板 2 推理 3 终局

  // 标题页
  @State hasSave: boolean = false;
  @State saveSummary: string = '';
  @State saveDetail: string = '';
  @State homeNotice: string = '';

  // 调查运行态
  @State snapshot: GameState = new GameState();
  @State progress: ProgressInfo = new ProgressInfo();
  @State scenes: SceneView[] = [];
  @State cards: EventCardView[] = [];
  @State clues: ClueView[] = [];
  @State deductions: DeductionView[] = [];
  @State statusChips: string[] = [];
  @State recentLogs: LogEntry[] = [];
  @State saveFlash: string = '';
  @State sceneName: string = '';
  @State sceneSubtitle: string = '';
  @State sceneDesc: string = '';
  @State sceneAccent: string = Palette.GOLD;
  @State sceneIcon: string = '🏛';

  // 浮层与反馈
  @State hasActiveEvent: boolean = false;
  @State currentEvent: EventView = new EventView();
  @State hasClueToast: boolean = false;
  @State clueToast: ClueView = new ClueView();
  @State outcomeBanner: string = '';
  @State deductionFeedback: string = '';
  @State deductionFeedbackOk: boolean = true;
  @State judgeFeedback: string = '';

  // 结局
  @State hasEnding: boolean = false;
  @State ending: EndingDef = GAME_CONTENT.endings[0];
  @State endingReason: string = '';

  aboutToAppear(): void {
    this.bootstrap();
  }

  aboutToDisappear(): void {
    if (this.clueToastTimer !== -1) {
      clearTimeout(this.clueToastTimer);
    }
    if (this.outcomeTimer !== -1) {
      clearTimeout(this.outcomeTimer);
    }
  }

  // ------------------------------------------------------------------ 初始化与存档

  private async bootstrap(): Promise<void> {
    const repo: SaveRepository = SaveRepository.getInstance();
    if (!repo.isBound()) {
      repo.bindMemory();
    }
    const result = await repo.load(GAME_CONTENT);
    if (result.status === 'ok' && result.state !== null) {
      this.savedState = result.state;
      this.applySaveSummary(result.state, false);
    } else if (result.status === 'corrupted') {
      this.hasSave = false;
      this.savedState = null;
      this.homeNotice = result.message + '，已为你准备新的调查。';
      await repo.clear();
    } else {
      this.hasSave = false;
      this.savedState = null;
    }
  }

  private applySaveSummary(state: GameState, showHasSave: boolean): void {
    const temp: CaseEngine = CaseEngine.fromState(state, GAME_CONTENT);
    const p: ProgressInfo = temp.getProgress();
    this.saveSummary = p.stageName + ' · 线索 ' + p.clueCount + '/' + p.totalClues +
      ' · 推理链 ' + p.deductionCount + '/' + p.totalDeductions;
    this.saveDetail = '上次存档：' + this.clockLabel(state.updatedAt) + (state.endingId !== '' ? ' · 已结案' : ' · 调查中');
    this.hasSave = showHasSave;
    this.savedState = state;
  }

  private persistNow(): void {
    const eng: CaseEngine | null = this.engine;
    if (eng === null) {
      return;
    }
    const state: GameState = eng.getState();
    SaveRepository.getInstance().save(state).then((ok: boolean) => {
      this.saveFlash = ok ? this.clockLabel(state.updatedAt) : '存档失败';
    });
  }

  private refresh(): void {
    const eng: CaseEngine | null = this.engine;
    if (eng === null) {
      return;
    }
    this.snapshot = eng.getState();
    this.progress = eng.getProgress();
    this.scenes = eng.getSceneViews();
    this.cards = eng.getEventCards(this.snapshot.currentSceneId);
    this.clues = eng.getClueViews();
    this.deductions = eng.getDeductionViews();
    this.statusChips = eng.getKeyStatus();
    this.recentLogs = this.snapshot.log.slice(-3).reverse();
    const scene: SceneDef | undefined = eng.findScene(this.snapshot.currentSceneId);
    if (scene !== undefined) {
      this.sceneName = scene.name;
      this.sceneSubtitle = scene.subtitle;
      this.sceneDesc = scene.description;
      this.sceneAccent = scene.accent;
      this.sceneIcon = scene.icon;
    }
    if (this.progress.deductionCount >= this.progress.totalDeductions) {
      this.saveFlash = this.saveFlash === '' ? '证据链已闭合' : this.saveFlash;
    }
  }

  // ------------------------------------------------------------------ 标题页动作

  private confirmNewGame(): void {
    if (!this.hasSave) {
      this.startNewGame();
      return;
    }
    AlertDialog.show({
      title: '重新开始调查？',
      message: '当前存档将被清空，从校史馆序厅重新开始。',
      autoCancel: true,
      alignment: DialogAlignment.Center,
      primaryButton: {
        value: '取消',
        action: () => {
        }
      },
      secondaryButton: {
        value: '重新开始',
        fontColor: Palette.GOLD,
        action: () => {
          this.startNewGame();
        }
      }
    });
  }

  private async startNewGame(): Promise<void> {
    const repo: SaveRepository = SaveRepository.getInstance();
    await repo.clear();
    const eng: CaseEngine = CaseEngine.newGame(GAME_CONTENT, () => Date.now());
    this.engine = eng;
    this.hasSave = false;
    this.savedState = null;
    this.homeNotice = '';
    this.tab = 0;
    this.screen = SCREEN_GAME;
    this.hasActiveEvent = false;
    this.hasClueToast = false;
    this.hasEnding = false;
    this.outcomeBanner = '';
    this.deductionFeedback = '';
    this.judgeFeedback = '';
    this.endingReason = '';
    this.saveFlash = '';
    this.refresh();
    this.persistNow();
    // 首次进入自动弹出委托事件
    this.handleOpenEvent('hall_intro');
  }

  private continueGame(): void {
    if (this.savedState === null) {
      this.toast('没有可继续的存档');
      return;
    }
    const eng: CaseEngine = CaseEngine.fromState(this.savedState, GAME_CONTENT, () => Date.now());
    this.engine = eng;
    this.savedState = null;
    this.hasSave = false;
    this.homeNotice = '';
    this.hasActiveEvent = false;
    this.hasClueToast = false;
    this.outcomeBanner = '';
    this.deductionFeedback = '';
    this.judgeFeedback = '';
    this.tab = 0;
    this.refresh();
    if (eng.isEnded()) {
      this.openEndingView(eng);
      return;
    }
    this.screen = SCREEN_GAME;
    if (this.snapshot.activeEventId !== '') {
      const resumed = eng.resumeActiveEvent();
      if (resumed.ok && resumed.eventView !== null) {
        this.currentEvent = resumed.eventView;
        this.hasActiveEvent = true;
      }
    }
  }

  // ------------------------------------------------------------------ 调查页动作

  private handleSwitchScene(sceneId: string): void {
    const eng: CaseEngine | null = this.engine;
    if (eng === null) {
      return;
    }
    const res = eng.switchScene(sceneId);
    if (!res.ok) {
      this.toast(res.message);
      return;
    }
    this.refresh();
    this.persistNow();
  }

  private handleOpenEvent(eventId: string): void {
    const eng: CaseEngine | null = this.engine;
    if (eng === null) {
      return;
    }
    const res = eng.openEvent(eventId);
    if (!res.ok) {
      this.toast(res.message);
      return;
    }
    if (res.eventView !== null) {
      this.currentEvent = res.eventView;
      this.hasActiveEvent = true;
      this.refresh();
      this.persistNow();
    }
  }

  private handleChoose(choiceId: string): void {
    const eng: CaseEngine | null = this.engine;
    if (eng === null || !this.hasActiveEvent) {
      return;
    }
    const eventId: string = this.currentEvent.eventId;
    const res = eng.choose(eventId, choiceId);
    if (!res.ok) {
      this.toast(res.message);
      return;
    }
    this.refresh();
    this.persistNow();
    if (res.gainedClueId !== '') {
      this.showClueToast(res.gainedClueId);
    }
    this.showOutcome(res.outcome);
    if (res.nextEventId !== '') {
      const next = eng.openEvent(res.nextEventId);
      if (next.ok && next.eventView !== null) {
        this.currentEvent = next.eventView;
        this.hasActiveEvent = true;
        this.refresh();
        this.persistNow();
        return;
      }
    }
    this.hasActiveEvent = false;
    this.currentEvent = new EventView();
  }

  private handleCloseEvent(): void {
    const eng: CaseEngine | null = this.engine;
    if (eng !== null) {
      eng.closeActiveEvent();
      this.persistNow();
    }
    this.hasActiveEvent = false;
    this.currentEvent = new EventView();
  }

  private handleSubmitDeduction(deductionId: string, clueIds: string[]): void {
    const eng: CaseEngine | null = this.engine;
    if (eng === null) {
      return;
    }
    const res = eng.verifyDeduction(deductionId, clueIds);
    this.deductionFeedback = res.message;
    this.deductionFeedbackOk = res.passed;
    this.refresh();
    this.persistNow();
  }

  private handleJudge(suspectId: string, motiveId: string, evidenceIds: string[]): void {
    const eng: CaseEngine | null = this.engine;
    if (eng === null) {
      return;
    }
    const judgment: FinalJudgment = {
      suspectId: suspectId,
      motiveId: motiveId,
      evidenceClueIds: evidenceIds
    };
    const res = eng.judge(judgment);
    if (!res.ok) {
      this.judgeFeedback = res.message;
      this.toast(res.message);
      return;
    }
    this.judgeFeedback = '';
    this.hasActiveEvent = false;
    this.hasClueToast = false;
    this.refresh();
    this.persistNow();
    this.openEndingView(eng);
  }

  private openEndingView(eng: CaseEngine): void {
    const ending: EndingDef | null = eng.getEnding();
    if (ending === null) {
      return;
    }
    this.ending = ending;
    this.endingReason = eng.getEndingReason();
    this.hasEnding = true;
    this.screen = SCREEN_ENDING;
  }

  private confirmRestart(): void {
    AlertDialog.show({
      title: '重新调查？',
      message: '当前结局与调查进度将被清空，从校史馆序厅重新开始。',
      autoCancel: true,
      alignment: DialogAlignment.Center,
      primaryButton: {
        value: '取消',
        action: () => {
        }
      },
      secondaryButton: {
        value: '重新调查',
        fontColor: Palette.GOLD,
        action: () => {
          this.startNewGame();
        }
      }
    });
  }

  private returnToHome(): void {
    const eng: CaseEngine | null = this.engine;
    if (eng !== null) {
      this.applySaveSummary(eng.getState(), true);
    }
    this.hasActiveEvent = false;
    this.screen = SCREEN_HOME;
    this.tab = 0;
  }

  // ------------------------------------------------------------------ 浮层控制

  private toast(message: string): void {
    promptAction.showToast({ message: message, duration: 2400 });
  }

  private showClueToast(clueId: string): void {
    const found: ClueView | undefined = this.clues.find((c: ClueView) => c.id === clueId);
    if (found === undefined) {
      return;
    }
    this.clueToast = found;
    this.hasClueToast = true;
    if (this.clueToastTimer !== -1) {
      clearTimeout(this.clueToastTimer);
    }
    this.clueToastTimer = setTimeout(() => {
      this.hasClueToast = false;
      this.clueToastTimer = -1;
    }, 2600);
  }

  private showOutcome(text: string): void {
    this.outcomeBanner = text;
    if (this.outcomeTimer !== -1) {
      clearTimeout(this.outcomeTimer);
    }
    this.outcomeTimer = setTimeout(() => {
      this.outcomeBanner = '';
      this.outcomeTimer = -1;
    }, 3600);
  }

  private pad2(value: number): string {
    return value < 10 ? '0' + value : value.toString();
  }

  private clockLabel(ms: number): string {
    const d: Date = new Date(ms);
    return this.pad2(d.getHours()) + ':' + this.pad2(d.getMinutes()) + ':' + this.pad2(d.getSeconds());
  }

  // ------------------------------------------------------------------ 底部导航

  @Builder
  BottomNavItem(index: number, icon: string, label: string, badgeText: string) {
    Column({ space: 2 }) {
      Row({ space: 3 }) {
        Text(icon)
          .fontSize(17)
          .opacity(this.tab === index ? 1 : 0.5)
        if (badgeText !== '') {
          Text(badgeText)
            .fontSize(9)
            .fontWeight(FontWeight.Bold)
            .fontColor(this.tab === index ? '#1A1206' : Palette.TEXT_DIM)
            .padding({ left: 5, right: 5, top: 1, bottom: 1 })
            .backgroundColor(this.tab === index ? Palette.GOLD : Palette.SURFACE_HIGH)
            .borderRadius(7)
        }
      }
      Text(label)
        .fontSize(11)
        .fontWeight(this.tab === index ? FontWeight.Bold : FontWeight.Normal)
        .fontColor(this.tab === index ? Palette.GOLD : Palette.TEXT_DIM)
      Column()
        .width(this.tab === index ? 18 : 0)
        .height(2)
        .borderRadius(1)
        .backgroundColor(Palette.GOLD)
        .animation({ duration: 220, curve: Curve.EaseOut })
    }
    .layoutWeight(1)
    .height(60)
    .justifyContent(FlexAlign.Center)
    .onClick(() => {
      this.tab = index;
    })
  }

  @Builder
  BottomNav() {
    Row() {
      this.BottomNavItem(0, '🔍', '调查', '')
      this.BottomNavItem(1, '📌', '线索板', this.progress.clueCount + '/' + this.progress.totalClues)
      this.BottomNavItem(2, '🧩', '推理', this.progress.deductionCount + '/' + this.progress.totalDeductions)
      this.BottomNavItem(3, '⚖️', '终局', '')
    }
    .width('100%')
    .padding({ left: 6, right: 6, bottom: 6 })
    .backgroundColor('#F2131A26')
    .border({ width: { top: 1 }, color: Palette.BORDER })
  }

  build() {
    Stack({ alignContent: Alignment.Top }) {
      // 全局暗色渐变背景
      Column()
        .width('100%')
        .height('100%')
        .linearGradient({
          angle: 180,
          colors: [[Palette.BG_GRADIENT_TOP, 0.0], [Palette.BG, 0.5], [Palette.BG_GRADIENT_BOTTOM, 1.0]]
        })

      // ---------------- 标题页 ----------------
      if (this.screen === SCREEN_HOME) {
        HomeView({
          hasSave: this.hasSave,
          saveSummary: this.saveSummary,
          saveDetail: this.saveDetail,
          notice: this.homeNotice,
          onContinue: () => {
            this.continueGame();
          },
          onNewGame: () => {
            this.confirmNewGame();
          }
        })
      }

      // ---------------- 调查主界面 ----------------
      if (this.screen === SCREEN_GAME) {
        Column() {
          Column() {
            if (this.tab === 0) {
              InvestigateView({
                scenes: this.scenes,
                cards: this.cards,
                progress: this.progress,
                statusChips: this.statusChips,
                recentLogs: this.recentLogs,
                saveFlash: this.saveFlash,
                sceneName: this.sceneName,
                sceneSubtitle: this.sceneSubtitle,
                sceneDesc: this.sceneDesc,
                sceneAccent: this.sceneAccent,
                sceneIcon: this.sceneIcon,
                onSwitchScene: (sceneId: string) => {
                  this.handleSwitchScene(sceneId);
                },
                onOpenEvent: (eventId: string) => {
                  this.handleOpenEvent(eventId);
                }
              })
            } else if (this.tab === 1) {
              ClueBoardView({ clues: this.clues })
            } else if (this.tab === 2) {
              DeductionPageView({
                deductions: this.deductions,
                feedback: this.deductionFeedback,
                feedbackOk: this.deductionFeedbackOk,
                onSubmit: (deductionId: string, clueIds: string[]) => {
                  this.handleSubmitDeduction(deductionId, clueIds);
                }
              })
            } else {
              FinalJudgmentView({
                clues: this.clues,
                clueCount: this.progress.clueCount,
                totalClues: this.progress.totalClues,
                passedCount: this.progress.deductionCount,
                totalDeductions: this.progress.totalDeductions,
                feedback: this.judgeFeedback,
                onSubmit: (suspectId: string, motiveId: string, evidenceIds: string[]) => {
                  this.handleJudge(suspectId, motiveId, evidenceIds);
                }
              })
            }
          }
          .width('100%')
          .layoutWeight(1)

          this.BottomNav()
        }
        .width('100%')
        .height('100%')
      }

      // ---------------- 结局页 ----------------
      if (this.screen === SCREEN_ENDING && this.hasEnding) {
        EndingView({
          endingTitle: this.ending.title,
          endingSubtitle: this.ending.subtitle,
          endingRank: this.ending.rank,
          endingAccent: this.ending.accent,
          paragraphs: this.ending.paragraphs,
          reason: this.endingReason,
          clueCount: this.progress.clueCount,
          totalClues: this.progress.totalClues,
          deductionCount: this.progress.deductionCount,
          totalDeductions: this.progress.totalDeductions,
          attempts: this.snapshot.deductionAttempts,
          failures: this.snapshot.deductionFailures,
          alertLevel: this.snapshot.alertLevel,
          statusChips: this.statusChips,
          isTruth: this.ending.id === 'ending_truth',
          onRestart: () => {
            this.confirmRestart();
          },
          onHome: () => {
            this.returnToHome();
          }
        })
      }

      // ---------------- 获得线索浮层 ----------------
      if (this.hasClueToast) {
        Column() {
          ClueToast({ clue: this.clueToast })
        }
        .width('100%')
        .alignItems(HorizontalAlign.Center)
        .margin({ top: 50 })
        .hitTestBehavior(HitTestMode.None)
        .transition(TransitionEffect.move(TransitionEdge.TOP).combine(TransitionEffect.OPACITY)
          .animation({ duration: 300, curve: Curve.EaseOut }))
      }

      // ---------------- 事件底部弹层 ----------------
      if (this.hasActiveEvent) {
        EventSheet({
          event: this.currentEvent,
          onChoose: (choiceId: string) => {
            this.handleChoose(choiceId);
          },
          onClose: () => {
            this.handleCloseEvent();
          }
        })
          .transition(TransitionEffect.OPACITY.animation({ duration: 180 }))
      }

      // ---------------- 行动结果横幅（浮在弹层之上，不拦截点击） ----------------
      if (this.outcomeBanner !== '' && this.screen === SCREEN_GAME) {
        Column() {
          Row({ space: 8 }) {
            Text('✦')
              .fontSize(13)
              .fontColor(Palette.GOLD)
            Text(this.outcomeBanner)
              .fontSize(13)
              .lineHeight(20)
              .fontColor(Palette.TEXT)
              .layoutWeight(1)
              .maxLines(3)
              .textOverflow({ overflow: TextOverflow.Ellipsis })
          }
          .width('100%')
          .padding(13)
          .backgroundColor('#F51C2535')
          .borderRadius(Metrics.CONTROL_RADIUS)
          .border({ width: 1, color: withAlpha(Palette.GOLD, 0.45) })
          .shadow({ radius: 20, color: '#99000000', offsetY: 6 })
        }
        .width('100%')
        .height('100%')
        .justifyContent(FlexAlign.End)
        .padding({
          left: Metrics.PAGE_PADDING,
          right: Metrics.PAGE_PADDING,
          bottom: this.hasActiveEvent ? 28 : 88
        })
        .hitTestBehavior(HitTestMode.None)
        .transition(TransitionEffect.OPACITY.animation({ duration: 200 }))
      }
    }
    .width('100%')
    .height('100%')
    .backgroundColor(Palette.BG)
  }
}