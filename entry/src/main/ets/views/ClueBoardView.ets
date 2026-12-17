import { ClueView } from '../model/GameViews';
import { Metrics, Palette, withAlpha } from '../common/Theme';

/** 使用 @Observed + @ObjectLink 在卡片与详情面板之间共享“当前聚焦线索” */
@Observed
export class ClueFocus {
  selectedId: string = '';
}

@Component
struct ClueCard {
  @ObjectLink focus: ClueFocus;
  @Prop clue: ClueView = new ClueView();

  private isSelected(): boolean {
    return this.clue.unlocked && this.focus.selectedId === this.clue.id;
  }

  build() {
    Column({ space: 8 }) {
      Row() {
        Column() {
          Text(this.clue.unlocked ? this.clue.icon : '🔒')
            .fontSize(22)
            .opacity(this.clue.unlocked ? 1 : 0.5)
        }
        .width(42)
        .height(42)
        .borderRadius(13)
        .backgroundColor(this.clue.unlocked ? withAlpha(Palette.GOLD, 0.15) : Palette.SURFACE_ALT)
        .justifyContent(FlexAlign.Center)

        Blank()

        if (this.clue.unlocked) {
          Text(this.clue.tag)
            .fontSize(10)
            .fontColor(Palette.GOLD)
            .padding({ left: 7, right: 7, top: 3, bottom: 3 })
            .backgroundColor(withAlpha(Palette.GOLD, 0.12))
            .borderRadius(8)
        } else {
          Text('未发现')
            .fontSize(10)
            .fontColor(Palette.TEXT_DIM)
            .padding({ left: 7, right: 7, top: 3, bottom: 3 })
            .backgroundColor(Palette.SURFACE_ALT)
            .borderRadius(8)
        }
      }
      .width('100%')

      Text(this.clue.unlocked ? this.clue.name : '？？？')
        .fontSize(15)
        .fontWeight(FontWeight.Bold)
        .fontColor(this.clue.unlocked ? Palette.TEXT : Palette.TEXT_DIM)
        .maxLines(2)
        .textOverflow({ overflow: TextOverflow.Ellipsis })
        .width('100%')
        .height(40)

      Text(this.clue.summary)
        .fontSize(12)
        .lineHeight(18)
        .fontColor(this.clue.unlocked ? Palette.TEXT_SUB : Palette.TEXT_DIM)
        .maxLines(3)
        .textOverflow({ overflow: TextOverflow.Ellipsis })
        .width('100%')
        .height(54)
    }
    .alignItems(HorizontalAlign.Start)
    .width('48.5%')
    .padding(13)
    .margin({ bottom: 10 })
    .backgroundColor(this.isSelected() ? withAlpha(Palette.GOLD, 0.14) : (this.clue.unlocked ? Palette.SURFACE : withAlpha(Palette.SURFACE, 0.45)))
    .borderRadius(17)
    .border({
      width: this.isSelected() ? 1.5 : 1,
      color: this.isSelected() ? Palette.GOLD : Palette.BORDER
    })
    .opacity(this.clue.unlocked ? 1 : 0.66)
    .animation({ duration: 200, curve: Curve.EaseOut })
    .clickEffect({ level: ClickEffectLevel.LIGHT, scale: 0.97 })
    .onClick(() => {
      if (this.clue.unlocked) {
        this.focus.selectedId = this.clue.id;
      }
    })
  }
}

@Component
struct ClueDetailCard {
  @ObjectLink focus: ClueFocus;
  @Prop clues: ClueView[] = [];

  private selected(): ClueView | undefined {
    return this.clues.find((c: ClueView) => c.id === this.focus.selectedId && c.unlocked);
  }

  private iconText(): string {
    const c = this.selected();
    return c === undefined ? '🕯' : c.icon;
  }

  private titleText(): string {
    const c = this.selected();
    return c === undefined ? '选择一条线索查看详情' : '《' + c.name + '》';
  }

  private sourceText(): string {
    const c = this.selected();
    return c === undefined ? '线索详情会显示在这里' : '线索来源 · ' + c.source;
  }

  private detailText(): string {
    const c = this.selected();
    return c === undefined ? '点击上方已解锁的线索卡片，查看它的完整记录，并思考它能和哪些线索组合成推理链。' : c.detail;
  }

  build() {
    Column({ space: 10 }) {
      Row({ space: 12 }) {
        Column() {
          Text(this.iconText())
            .fontSize(26)
        }
        .width(54)
        .height(54)
        .borderRadius(16)
        .backgroundColor(withAlpha(Palette.GOLD, 0.16))
        .justifyContent(FlexAlign.Center)

        Column({ space: 4 }) {
          Text(this.titleText())
            .fontSize(17)
            .fontWeight(FontWeight.Bold)
            .fontColor(Palette.TEXT)
            .maxLines(2)
            .textOverflow({ overflow: TextOverflow.Ellipsis })
          Text(this.sourceText())
            .fontSize(12)
            .fontColor(Palette.TEXT_DIM)
            .maxLines(1)
            .textOverflow({ overflow: TextOverflow.Ellipsis })
        }
        .alignItems(HorizontalAlign.Start)
        .layoutWeight(1)
      }
      .width('100%')

      Divider()
        .color(Palette.BORDER)
        .strokeWidth(1)

      Text(this.detailText())
        .fontSize(14)
        .lineHeight(24)
        .fontColor(Palette.TEXT_SUB)
        .width('100%')
    }
    .width('100%')
    .padding(16)
    .backgroundColor(Palette.SURFACE_ALT)
    .borderRadius(Metrics.CARD_RADIUS)
    .border({ width: 1, color: Palette.BORDER })
  }
}

/**
 * 「线索板」页：展示 6 条线索的解锁状态，并通过 @ObjectLink 联动详情面板。
 */
@Component
export struct ClueBoardView {
  @Prop clues: ClueView[] = [];
  @State focus: ClueFocus = new ClueFocus();

  private unlockedCount(): number {
    let count: number = 0;
    for (const clue of this.clues) {
      if (clue.unlocked) {
        count++;
      }
    }
    return count;
  }

  private progressDots(): string {
    let text: string = '';
    for (let i = 0; i < this.clues.length; i++) {
      text += i < this.unlockedCount() ? '● ' : '○ ';
    }
    return text;
  }

  build() {
    Scroll() {
      Column({ space: 14 }) {
        // 标题区
        Column({ space: 10 }) {
          Row() {
            Column({ space: 4 }) {
              Text('线索板')
                .fontSize(24)
                .fontWeight(FontWeight.Bold)
                .fontColor(Palette.TEXT)
              Text('把散落的证据钉在同一面墙上')
                .fontSize(12)
                .fontColor(Palette.TEXT_DIM)
            }
            .alignItems(HorizontalAlign.Start)

            Blank()

            Column({ space: 2 }) {
              Text(this.unlockedCount() + ' / ' + this.clues.length)
                .fontSize(22)
                .fontWeight(FontWeight.Bold)
                .fontColor(Palette.GOLD)
              Text('已收集线索')
                .fontSize(10)
                .fontColor(Palette.TEXT_DIM)
            }
            .alignItems(HorizontalAlign.End)
          }
          .width('100%')

          Text(this.progressDots())
            .fontSize(13)
            .fontColor(Palette.GOLD)
            .letterSpacing(2)
            .width('100%')

          Text('点击已解锁的线索查看详情。收集到足够的线索后，前往「推理」把它们组合成能闭合的推理链。')
            .fontSize(13)
            .lineHeight(21)
            .fontColor(Palette.TEXT_SUB)
            .width('100%')
        }
        .width('100%')
        .padding(16)
        .backgroundColor(Palette.SURFACE)
        .borderRadius(Metrics.CARD_RADIUS)
        .border({ width: 1, color: Palette.BORDER })

        // 双列线索卡
        Flex({ wrap: FlexWrap.Wrap, justifyContent: FlexAlign.SpaceBetween }) {
          ForEach(this.clues, (clue: ClueView) => {
            ClueCard({ focus: this.focus, clue: clue })
          }, (clue: ClueView) => clue.id + '_' + clue.unlocked)
        }
        .width('100%')

        // 详情面板
        ClueDetailCard({ focus: this.focus, clues: this.clues })

        Blank()
          .height(10)
      }
      .width('100%')
      .padding({ left: Metrics.PAGE_PADDING, right: Metrics.PAGE_PADDING, top: 10 })
    }
    .width('100%')
    .height('100%')
    .scrollBar(BarState.Off)
    .edgeEffect(EdgeEffect.Spring)
  }
}