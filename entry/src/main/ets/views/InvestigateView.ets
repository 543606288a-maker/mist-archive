import { SceneDef } from '../model/ContentModels';
import { LogEntry, ProgressInfo } from '../model/GameState';
import { EventCardView, SceneView } from '../model/GameViews';
import { Metrics, Palette, withAlpha } from '../common/Theme';

/**
 * 「调查」页：阶段进度、关键状态、场景切换、现场热点与调查手记。
 */
@Component
export struct InvestigateView {
  @Prop scenes: SceneView[] = [];
  @Prop cards: EventCardView[] = [];
  @Prop progress: ProgressInfo = new ProgressInfo();
  @Prop statusChips: string[] = [];
  @Prop recentLogs: LogEntry[] = [];
  @Prop saveFlash: string = '';
  @Prop sceneName: string = '';
  @Prop sceneSubtitle: string = '';
  @Prop sceneDesc: string = '';
  @Prop sceneAccent: string = '#D4A64A';
  @Prop sceneIcon: string = '🏛';
  onSwitchScene: (sceneId: string) => void = () => {
  };
  onOpenEvent: (eventId: string) => void = () => {
  };

  private logDotColor(kind: string): string {
    if (kind === 'clue' || kind === 'deduce') {
      return Palette.GOLD;
    }
    if (kind === 'warn') {
      return Palette.DANGER;
    }
    if (kind === 'scene') {
      return Palette.TEAL;
    }
    if (kind === 'ending') {
      return Palette.PURPLE;
    }
    return Palette.TEXT_DIM;
  }

  private cardBadgeColor(card: EventCardView): string {
    if (!card.unlocked) {
      return Palette.TEXT_DIM;
    }
    if (card.visited) {
      return Palette.SUCCESS;
    }
    return Palette.GOLD;
  }

  @Builder
  StatusChip(text: string) {
    Text(text)
      .fontSize(12)
      .fontColor(Palette.TEXT_SUB)
      .padding({ left: 12, right: 12, top: 6, bottom: 6 })
      .backgroundColor(Palette.SURFACE_ALT)
      .borderRadius(14)
      .border({ width: 1, color: Palette.BORDER })
  }

  build() {
    Scroll() {
      Column({ space: 16 }) {
        // ---------------- 顶部阶段与进度 ----------------
        Column({ space: 12 }) {
          Row() {
            Column({ space: 4 }) {
              Text('调查现场')
                .fontSize(24)
                .fontWeight(FontWeight.Bold)
                .fontColor(Palette.TEXT)
              Row({ space: 8 }) {
                Text(this.progress.stageName)
                  .fontSize(12)
                  .fontColor(Palette.GOLD)
                  .padding({ left: 10, right: 10, top: 4, bottom: 4 })
                  .backgroundColor(withAlpha(Palette.GOLD, 0.14))
                  .borderRadius(10)
                Text('阶段 ' + this.progress.stage + ' / 5')
                  .fontSize(12)
                  .fontColor(Palette.TEXT_DIM)
              }
            }
            .alignItems(HorizontalAlign.Start)

            Blank()

            Column({ space: 4 }) {
              Row({ space: 6 }) {
                Column()
                  .width(6)
                  .height(6)
                  .borderRadius(3)
                  .backgroundColor(Palette.SUCCESS)
                Text('自动存档')
                  .fontSize(11)
                  .fontColor(Palette.SUCCESS)
              }
              Text(this.saveFlash !== '' ? this.saveFlash : '等待首次行动')
                .fontSize(10)
                .fontColor(Palette.TEXT_DIM)
            }
            .alignItems(HorizontalAlign.End)
          }
          .width('100%')

          // 进度条（宽度变化带补间动画）
          Stack({ alignContent: Alignment.Start }) {
            Row()
              .width('100%')
              .height(8)
              .borderRadius(4)
              .backgroundColor(Palette.SURFACE_HIGH)
            Row()
              .width(this.progress.percent + '%')
              .height(8)
              .borderRadius(4)
              .linearGradient({
                angle: 90,
                colors: [[Palette.PURPLE, 0.0], [Palette.GOLD, 1.0]]
              })
              .animation({ duration: 520, curve: Curve.EaseOut })
          }
          .width('100%')
          .height(8)

          Row() {
            Text(this.progress.hint)
              .fontSize(13)
              .lineHeight(20)
              .fontColor(Palette.TEXT_SUB)
              .layoutWeight(1)
            Text(this.progress.percent + '%')
              .fontSize(14)
              .fontWeight(FontWeight.Bold)
              .fontColor(Palette.GOLD)
              .margin({ left: 10 })
          }
          .width('100%')
          .alignItems(VerticalAlign.Top)

          // 关键状态提示
          Scroll() {
            Row({ space: 8 }) {
              ForEach(this.statusChips, (chip: string, index: number) => {
                this.StatusChip(chip)
              }, (chip: string, index: number) => index + '_' + chip)
            }
          }
          .scrollable(ScrollDirection.Horizontal)
          .scrollBar(BarState.Off)
          .width('100%')
        }
        .width('100%')
        .padding(16)
        .backgroundColor(Palette.SURFACE)
        .borderRadius(Metrics.CARD_RADIUS)
        .border({ width: 1, color: Palette.BORDER })

        // ---------------- 场景切换 ----------------
        Column({ space: 10 }) {
          Row() {
            Text('调查地点')
              .fontSize(14)
              .fontColor(Palette.TEXT_SUB)
              .letterSpacing(1)
            Blank()
            Text('点击切换场景')
              .fontSize(11)
              .fontColor(Palette.TEXT_DIM)
          }
          .width('100%')

          Scroll() {
            Row({ space: 10 }) {
              ForEach(this.scenes, (scene: SceneView) => {
                Column({ space: 6 }) {
                  Row() {
                    Text(scene.icon)
                      .fontSize(22)
                      .opacity(scene.unlocked ? 1 : 0.4)
                    Blank()
                    if (!scene.unlocked) {
                      Text('🔒')
                        .fontSize(13)
                    } else if (scene.newCount > 0) {
                      Text(scene.newCount + ' 处新线索')
                        .fontSize(10)
                        .fontColor('#1A1206')
                        .padding({ left: 6, right: 6, top: 2, bottom: 2 })
                        .backgroundColor(Palette.GOLD)
                        .borderRadius(8)
                    }
                  }
                  .width('100%')

                  Text(scene.name)
                    .fontSize(13)
                    .fontWeight(FontWeight.Bold)
                    .fontColor(scene.current ? Palette.TEXT : Palette.TEXT_SUB)
                    .maxLines(1)
                    .textOverflow({ overflow: TextOverflow.Ellipsis })
                    .width('100%')
                  Text(scene.current ? '当前所在' : (scene.unlocked ? scene.subtitle : '尚未解锁'))
                    .fontSize(10)
                    .fontColor(scene.current ? withAlpha(Palette.GOLD, 1) : Palette.TEXT_DIM)
                    .maxLines(1)
                    .textOverflow({ overflow: TextOverflow.Ellipsis })
                    .width('100%')
                }
                .alignItems(HorizontalAlign.Start)
                .width(146)
                .padding(12)
                .backgroundColor(scene.current ? withAlpha(scene.accent, 0.16) : Palette.SURFACE)
                .borderRadius(16)
                .border({
                  width: scene.current ? 1.5 : 1,
                  color: scene.current ? scene.accent : Palette.BORDER
                })
                .opacity(scene.unlocked ? 1 : 0.55)
                .animation({ duration: 220, curve: Curve.EaseOut })
                .clickEffect({ level: ClickEffectLevel.LIGHT, scale: 0.96 })
                .onClick(() => {
                  this.onSwitchScene(scene.id);
                })
              }, (scene: SceneView) => scene.id + '_' + scene.current + '_' + scene.unlocked + '_' + scene.newCount)
            }
          }
          .scrollable(ScrollDirection.Horizontal)
          .scrollBar(BarState.Off)
          .width('100%')
        }
        .width('100%')

        // ---------------- 当前场景 ----------------
        Column({ space: 12 }) {
          Row({ space: 12 }) {
            Column() {
              Text(this.sceneIcon)
                .fontSize(32)
            }
            .width(62)
            .height(62)
            .borderRadius(20)
            .backgroundColor(withAlpha(this.sceneAccent, 0.2))
            .border({ width: 1, color: withAlpha(this.sceneAccent, 0.45) })
            .justifyContent(FlexAlign.Center)

            Column({ space: 4 }) {
              Text(this.sceneName)
                .fontSize(19)
                .fontWeight(FontWeight.Bold)
                .fontColor(Palette.TEXT)
              Text(this.sceneSubtitle)
                .fontSize(12)
                .fontColor(this.sceneAccent)
            }
            .alignItems(HorizontalAlign.Start)
            .layoutWeight(1)
          }
          .width('100%')

          Text(this.sceneDesc)
            .fontSize(14)
            .lineHeight(23)
            .fontColor(Palette.TEXT_SUB)
            .width('100%')
        }
        .width('100%')
        .padding(16)
        .borderRadius(22)
        .linearGradient({
          angle: 140,
          colors: [[withAlpha(this.sceneAccent, 0.22), 0.0], [Palette.SURFACE, 0.9]]
        })
        .border({ width: 1, color: withAlpha(this.sceneAccent, 0.35) })

        // ---------------- 现场热点 ----------------
        Column({ space: 10 }) {
          Row() {
            Text('现场调查')
              .fontSize(14)
              .fontColor(Palette.TEXT_SUB)
              .letterSpacing(1)
            Blank()
            Text('已调查 ' + this.countVisited() + ' / ' + this.cards.length)
              .fontSize(11)
              .fontColor(Palette.TEXT_DIM)
          }
          .width('100%')

          ForEach(this.cards, (card: EventCardView) => {
            Row({ space: 12 }) {
              Column() {
                Text(card.icon)
                  .fontSize(22)
                  .opacity(card.unlocked ? 1 : 0.4)
              }
              .width(48)
              .height(48)
              .borderRadius(14)
              .backgroundColor(card.isNew ? withAlpha(Palette.GOLD, 0.16) : Palette.SURFACE_ALT)
              .justifyContent(FlexAlign.Center)

              Column({ space: 4 }) {
                Row({ space: 8 }) {
                  Text(card.title)
                    .fontSize(16)
                    .fontWeight(FontWeight.Bold)
                    .fontColor(card.unlocked ? Palette.TEXT : Palette.TEXT_DIM)
                    .maxLines(1)
                    .textOverflow({ overflow: TextOverflow.Ellipsis })
                  if (card.isNew) {
                    Column()
                      .width(7)
                      .height(7)
                      .borderRadius(4)
                      .backgroundColor(Palette.GOLD)
                  }
                }

                Text(card.subtitle)
                  .fontSize(12)
                  .fontColor(card.unlocked ? Palette.TEXT_SUB : Palette.TEXT_DIM)
                  .maxLines(1)
                  .textOverflow({ overflow: TextOverflow.Ellipsis })
                  .width('100%')
              }
              .alignItems(HorizontalAlign.Start)
              .layoutWeight(1)

              Text(card.badge)
                .fontSize(11)
                .fontColor(this.cardBadgeColor(card))
                .padding({ left: 8, right: 8, top: 4, bottom: 4 })
                .backgroundColor(withAlpha(this.cardBadgeColor(card), 0.12))
                .borderRadius(9)
            }
            .width('100%')
            .padding(12)
            .backgroundColor(card.unlocked ? Palette.SURFACE : withAlpha(Palette.SURFACE, 0.5))
            .borderRadius(16)
            .border({ width: 1, color: Palette.BORDER })
            .opacity(card.unlocked ? 1 : 0.62)
            .clickEffect({ level: ClickEffectLevel.LIGHT, scale: 0.98 })
            .onClick(() => {
              this.onOpenEvent(card.eventId);
            })
          }, (card: EventCardView) => card.eventId + '_' + card.unlocked + '_' + card.visited + '_' + card.badge)
        }
        .width('100%')

        // ---------------- 调查手记 ----------------
        Column({ space: 10 }) {
          Row({ space: 8 }) {
            Text('调查手记')
              .fontSize(14)
              .fontColor(Palette.TEXT_SUB)
              .letterSpacing(1)
            Blank()
            Text('最近 ' + this.recentLogs.length + ' 条')
              .fontSize(11)
              .fontColor(Palette.TEXT_DIM)
          }
          .width('100%')

          if (this.recentLogs.length === 0) {
            Text('还没有记录。点击上方热点，开始你的第一次调查。')
              .fontSize(13)
              .fontColor(Palette.TEXT_DIM)
              .width('100%')
          } else {
            ForEach(this.recentLogs, (entry: LogEntry, index: number) => {
              Row({ space: 10 }) {
                Column()
                  .width(7)
                  .height(7)
                  .borderRadius(4)
                  .backgroundColor(this.logDotColor(entry.kind))
                  .margin({ top: 6 })
                Text(entry.text)
                  .fontSize(13)
                  .lineHeight(20)
                  .fontColor(Palette.TEXT_SUB)
                  .layoutWeight(1)
                  .maxLines(3)
                  .textOverflow({ overflow: TextOverflow.Ellipsis })
              }
              .width('100%')
              .alignItems(VerticalAlign.Top)
            }, (entry: LogEntry, index: number) => index + '_' + entry.time + '_' + entry.text.length)
          }
        }
        .width('100%')
        .padding(14)
        .backgroundColor(withAlpha(Palette.SURFACE, 0.7))
        .borderRadius(Metrics.CARD_RADIUS)
        .border({ width: 1, color: Palette.BORDER })
        .margin({ bottom: 16 })
      }
      .width('100%')
      .padding({ left: Metrics.PAGE_PADDING, right: Metrics.PAGE_PADDING, top: 10 })
    }
    .width('100%')
    .height('100%')
    .scrollBar(BarState.Off)
    .edgeEffect(EdgeEffect.Spring)
  }

  private countVisited(): number {
    let count: number = 0;
    for (const card of this.cards) {
      if (card.visited) {
        count++;
      }
    }
    return count;
  }
}