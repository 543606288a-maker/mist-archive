import { ClueView, DeductionView as DeductionViewModel } from '../model/GameViews';
import { Metrics, Palette, withAlpha } from '../common/Theme';

@Component
struct DeductionCard {
  @Prop view: DeductionViewModel = new DeductionViewModel();
  @State selectedIds: string[] = [];
  onSubmit: (deductionId: string, clueIds: string[]) => void = () => {
  };

  private isSelected(clueId: string): boolean {
    return this.selectedIds.includes(clueId);
  }

  private toggle(clueId: string): void {
    if (this.selectedIds.includes(clueId)) {
      this.selectedIds = this.selectedIds.filter((id: string) => id !== clueId);
    } else {
      this.selectedIds = this.selectedIds.concat([clueId]);
    }
  }

  private statusText(): string {
    if (this.view.passed) {
      return '已通过';
    }
    if (!this.view.unlocked) {
      return '未解锁';
    }
    if (this.view.attempted) {
      return '待重新验证';
    }
    return '待验证';
  }

  private statusColor(): string {
    if (this.view.passed) {
      return Palette.SUCCESS;
    }
    if (!this.view.unlocked) {
      return Palette.TEXT_DIM;
    }
    return Palette.GOLD;
  }

  @Builder
  ClueChip(clue: ClueView) {
    Row({ space: 6 }) {
      Text(clue.icon)
        .fontSize(14)
      Text(clue.name)
        .fontSize(13)
        .fontColor(this.isSelected(clue.id) ? Palette.TEXT : Palette.TEXT_SUB)
        .maxLines(1)
        .textOverflow({ overflow: TextOverflow.Ellipsis })
        .constraintSize({ maxWidth: 210 })
      if (this.isSelected(clue.id)) {
        Text('✓')
          .fontSize(12)
          .fontColor(Palette.GOLD)
          .fontWeight(FontWeight.Bold)
      }
    }
    .padding({ left: 11, right: 11, top: 8, bottom: 8 })
    .margin({ right: 8, bottom: 8 })
    .backgroundColor(this.isSelected(clue.id) ? withAlpha(Palette.GOLD, 0.18) : Palette.SURFACE_ALT)
    .borderRadius(12)
    .border({
      width: this.isSelected(clue.id) ? 1.5 : 1,
      color: this.isSelected(clue.id) ? Palette.GOLD : Palette.BORDER
    })
    .animation({ duration: 180, curve: Curve.EaseOut })
    .clickEffect({ level: ClickEffectLevel.LIGHT, scale: 0.96 })
    .onClick(() => {
      this.toggle(clue.id);
    })
  }

  build() {
    Column({ space: 12 }) {
      // 标题行
      Row({ space: 12 }) {
        Column() {
          if (this.view.passed) {
            Text('✓')
              .fontSize(18)
              .fontWeight(FontWeight.Bold)
              .fontColor('#0B1A12')
          } else {
            Text(this.view.order.toString())
              .fontSize(16)
              .fontWeight(FontWeight.Bold)
              .fontColor(this.view.unlocked ? Palette.GOLD : Palette.TEXT_DIM)
          }
        }
        .width(38)
        .height(38)
        .borderRadius(19)
        .backgroundColor(this.view.passed ? Palette.SUCCESS : withAlpha(this.statusColor(), 0.14))
        .justifyContent(FlexAlign.Center)

        Column({ space: 3 }) {
          Text('推理链 ' + this.view.order)
            .fontSize(11)
            .fontColor(Palette.TEXT_DIM)
            .letterSpacing(1)
          Text(this.view.title)
            .fontSize(17)
            .fontWeight(FontWeight.Bold)
            .fontColor(this.view.unlocked ? Palette.TEXT : Palette.TEXT_DIM)
        }
        .alignItems(HorizontalAlign.Start)
        .layoutWeight(1)

        Text(this.statusText())
          .fontSize(11)
          .fontColor(this.statusColor())
          .padding({ left: 9, right: 9, top: 4, bottom: 4 })
          .backgroundColor(withAlpha(this.statusColor(), 0.13))
          .borderRadius(9)
      }
      .width('100%')

      if (!this.view.unlocked) {
        Row({ space: 8 }) {
          Text('🔒')
            .fontSize(14)
          Text(this.view.lockedHint)
            .fontSize(13)
            .fontColor(Palette.TEXT_SUB)
            .layoutWeight(1)
        }
        .width('100%')
        .padding(12)
        .backgroundColor(Palette.SURFACE_ALT)
        .borderRadius(12)
      } else {
        Text(this.view.question)
          .fontSize(14)
          .lineHeight(23)
          .fontColor(Palette.TEXT_SUB)
          .width('100%')

        if (this.view.passed) {
          Row({ space: 10 }) {
            Column()
              .width(3)
              .height('100%')
              .backgroundColor(Palette.SUCCESS)
              .borderRadius(2)
            Column({ space: 4 }) {
              Text('推理成立')
                .fontSize(12)
                .fontColor(Palette.SUCCESS)
                .fontWeight(FontWeight.Bold)
              Text(this.view.successText)
                .fontSize(13)
                .lineHeight(22)
                .fontColor(Palette.TEXT)
            }
            .alignItems(HorizontalAlign.Start)
            .layoutWeight(1)
          }
          .width('100%')
          .alignItems(VerticalAlign.Top)
          .padding(13)
          .backgroundColor(withAlpha(Palette.SUCCESS, 0.10))
          .borderRadius(13)
          .border({ width: 1, color: withAlpha(Palette.SUCCESS, 0.3) })
        } else {
          Text('从已获得的线索中选择你的依据：')
            .fontSize(12)
            .fontColor(Palette.TEXT_DIM)
            .width('100%')

          if (this.view.cluePool.length === 0) {
            Text('暂无可用的线索，先去现场搜证吧。')
              .fontSize(13)
              .fontColor(Palette.TEXT_DIM)
              .width('100%')
              .padding(12)
              .backgroundColor(Palette.SURFACE_ALT)
              .borderRadius(12)
          } else {
            Flex({ wrap: FlexWrap.Wrap }) {
              ForEach(this.view.cluePool, (clue: ClueView) => {
                this.ClueChip(clue)
              }, (clue: ClueView) => clue.id + '_' + this.isSelected(clue.id))
            }
            .width('100%')
          }

          Row({ space: 12 }) {
            Text('已选 ' + this.selectedIds.length + ' 条')
              .fontSize(12)
              .fontColor(this.selectedIds.length > 0 ? Palette.GOLD : Palette.TEXT_DIM)
              .layoutWeight(1)

            Button('验证这条推理链')
              .fontSize(14)
              .fontWeight(FontWeight.Medium)
              .fontColor(this.selectedIds.length > 0 ? '#1A1206' : Palette.TEXT_DIM)
              .backgroundColor(this.selectedIds.length > 0 ? Palette.GOLD : Palette.SURFACE_HIGH)
              .height(42)
              .padding({ left: 18, right: 18 })
              .borderRadius(12)
              .enabled(this.selectedIds.length > 0)
              .clickEffect({ level: ClickEffectLevel.LIGHT, scale: 0.97 })
              .onClick(() => {
                this.onSubmit(this.view.id, this.selectedIds.slice());
              })
          }
          .width('100%')
        }
      }
    }
    .width('100%')
    .padding(16)
    .backgroundColor(this.view.passed ? withAlpha(Palette.SUCCESS, 0.06) : Palette.SURFACE)
    .borderRadius(Metrics.CARD_RADIUS)
    .border({
      width: 1,
      color: this.view.passed ? withAlpha(Palette.SUCCESS, 0.35) : (this.view.unlocked ? Palette.BORDER : withAlpha(Palette.BORDER, 0.6))
    })
    .opacity(this.view.unlocked ? 1 : 0.72)
  }
}

/**
 * 「推理验证」页：把线索两两组合，验证三段推理链。
 */
@Component
export struct DeductionPageView {
  @Prop deductions: DeductionViewModel[] = [];
  @Prop feedback: string = '';
  @Prop feedbackOk: boolean = true;
  onSubmit: (deductionId: string, clueIds: string[]) => void = () => {
  };

  private passedCount(): number {
    let count: number = 0;
    for (const d of this.deductions) {
      if (d.passed) {
        count++;
      }
    }
    return count;
  }

  build() {
    Scroll() {
      Column({ space: 14 }) {
        Column({ space: 10 }) {
          Row() {
            Column({ space: 4 }) {
              Text('推理验证')
                .fontSize(24)
                .fontWeight(FontWeight.Bold)
                .fontColor(Palette.TEXT)
              Text('把线索组合成能自圆其说的证据链')
                .fontSize(12)
                .fontColor(Palette.TEXT_DIM)
            }
            .alignItems(HorizontalAlign.Start)

            Blank()

            Column({ space: 2 }) {
              Text(this.passedCount() + ' / ' + this.deductions.length)
                .fontSize(22)
                .fontWeight(FontWeight.Bold)
                .fontColor(Palette.GOLD)
              Text('推理链已通过')
                .fontSize(10)
                .fontColor(Palette.TEXT_DIM)
            }
            .alignItems(HorizontalAlign.End)
          }
          .width('100%')

          Text('每条推理链需要选出恰好两条能相互印证的线索。选错不会消耗线索，但会记录一次失败；推理链需要按顺序完成。')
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

        // 验证结果反馈（正常通过 / 失败提示 / 顺序锁定）
        if (this.feedback !== '') {
          Row({ space: 10 }) {
            Text(this.feedbackOk ? '✓' : '✕')
              .fontSize(15)
              .fontWeight(FontWeight.Bold)
              .fontColor(this.feedbackOk ? Palette.SUCCESS : Palette.DANGER)
            Text(this.feedback)
              .fontSize(13)
              .lineHeight(21)
              .fontColor(this.feedbackOk ? Palette.TEXT : Palette.TEXT_SUB)
              .layoutWeight(1)
          }
          .width('100%')
          .alignItems(VerticalAlign.Top)
          .padding(13)
          .backgroundColor(this.feedbackOk ? withAlpha(Palette.SUCCESS, 0.12) : withAlpha(Palette.DANGER, 0.12))
          .borderRadius(13)
          .border({ width: 1, color: withAlpha(this.feedbackOk ? Palette.SUCCESS : Palette.DANGER, 0.35) })
        }

        ForEach(this.deductions, (item: DeductionViewModel) => {
          DeductionCard({
            view: item,
            onSubmit: (id: string, clueIds: string[]) => {
              this.onSubmit(id, clueIds);
            }
          })
        }, (item: DeductionViewModel) => item.id + '_' + item.passed + '_' + item.unlocked + '_' + item.cluePool.length)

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