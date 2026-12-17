import { promptAction } from '@kit.ArkUI';
import { GAME_CONTENT } from '../data/GameContent';
import { MotiveDef, SuspectDef } from '../model/ContentModels';
import { ClueView } from '../model/GameViews';
import { Metrics, Palette, withAlpha } from '../common/Theme';

/**
 * 「终局判断」页：指认对象 + 判断性质 + 提交关键物证，提交后由引擎判定结局。
 */
@Component
export struct FinalJudgmentView {
  @Prop clues: ClueView[] = [];
  @Prop clueCount: number = 0;
  @Prop totalClues: number = 6;
  @Prop passedCount: number = 0;
  @Prop totalDeductions: number = 3;
  @Prop feedback: string = '';
  @State suspectId: string = '';
  @State motiveId: string = '';
  @State evidenceIds: string[] = [];
  onSubmit: (suspectId: string, motiveId: string, evidenceIds: string[]) => void = () => {
  };

  private suspects(): SuspectDef[] {
    return GAME_CONTENT.suspects;
  }

  private motives(): MotiveDef[] {
    return GAME_CONTENT.motives;
  }

  private isEvidenceSelected(id: string): boolean {
    return this.evidenceIds.includes(id);
  }

  private toggleEvidence(clue: ClueView): void {
    if (!clue.unlocked) {
      return;
    }
    if (this.evidenceIds.includes(clue.id)) {
      this.evidenceIds = this.evidenceIds.filter((id: string) => id !== clue.id);
      return;
    }
    if (this.evidenceIds.length >= 2) {
      promptAction.showToast({ message: '最多提交两份关键物证', duration: 1800 });
      return;
    }
    this.evidenceIds = this.evidenceIds.concat([clue.id]);
  }

  private canSubmit(): boolean {
    return this.clueCount >= 3 && this.suspectId !== '' && this.motiveId !== '';
  }

  private confirmSubmit(): void {
    if (!this.canSubmit()) {
      return;
    }
    const suspect: string = this.suspectName();
    const motive: string = this.motiveName();
    AlertDialog.show({
      title: '提交最终判断？',
      message: '你将指认「' + suspect + '」，性质判断为「' + motive + '」。\n提交后将立即进入对应结局，无法修改。',
      autoCancel: true,
      alignment: DialogAlignment.Center,
      primaryButton: {
        value: '再想想',
        action: () => {
        }
      },
      secondaryButton: {
        value: '确认提交',
        fontColor: Palette.GOLD,
        action: () => {
          this.onSubmit(this.suspectId, this.motiveId, this.evidenceIds.slice());
        }
      }
    });
  }

  private suspectName(): string {
    const found: SuspectDef | undefined = GAME_CONTENT.suspects.find((s: SuspectDef) => s.id === this.suspectId);
    return found === undefined ? '未选择' : found.name;
  }

  private motiveName(): string {
    const found: MotiveDef | undefined = GAME_CONTENT.motives.find((m: MotiveDef) => m.id === this.motiveId);
    return found === undefined ? '未选择' : found.name;
  }

  @Builder
  SectionTitle(index: string, title: string, tip: string) {
    Row({ space: 8 }) {
      Text(index)
        .fontSize(11)
        .fontWeight(FontWeight.Bold)
        .fontColor(Palette.GOLD)
        .width(24)
        .height(24)
        .textAlign(TextAlign.Center)
        .backgroundColor(withAlpha(Palette.GOLD, 0.15))
        .borderRadius(12)
      Text(title)
        .fontSize(16)
        .fontWeight(FontWeight.Bold)
        .fontColor(Palette.TEXT)
      Blank()
      Text(tip)
        .fontSize(11)
        .fontColor(Palette.TEXT_DIM)
    }
    .width('100%')
  }

  build() {
    Scroll() {
      Column({ space: 14 }) {
        // 标题与就绪状态
        Column({ space: 10 }) {
          Text('终局判断')
            .fontSize(24)
            .fontWeight(FontWeight.Bold)
            .fontColor(Palette.TEXT)
            .width('100%')
          Text('校庆说明会即将开始。指认转移善本的人，判断事情的性质，并提交最关键的两份物证。')
            .fontSize(13)
            .lineHeight(21)
            .fontColor(Palette.TEXT_SUB)
            .width('100%')

          Row({ space: 10 }) {
            Row({ space: 6 }) {
              Text(this.clueCount >= 3 ? '✓' : '!')
                .fontSize(12)
                .fontColor(this.clueCount >= 3 ? Palette.SUCCESS : Palette.WARN)
                .fontWeight(FontWeight.Bold)
              Text('线索 ' + this.clueCount + ' / ' + this.totalClues + '（至少 3 条）')
                .fontSize(12)
                .fontColor(this.clueCount >= 3 ? Palette.SUCCESS : Palette.WARN)
            }
            .padding({ left: 10, right: 10, top: 6, bottom: 6 })
            .backgroundColor(withAlpha(this.clueCount >= 3 ? Palette.SUCCESS : Palette.WARN, 0.12))
            .borderRadius(10)

            Row({ space: 6 }) {
              Text(this.passedCount >= this.totalDeductions ? '✓' : '!')
                .fontSize(12)
                .fontColor(this.passedCount >= this.totalDeductions ? Palette.SUCCESS : Palette.WARN)
                .fontWeight(FontWeight.Bold)
              Text('推理链 ' + this.passedCount + ' / ' + this.totalDeductions)
                .fontSize(12)
                .fontColor(this.passedCount >= this.totalDeductions ? Palette.SUCCESS : Palette.WARN)
            }
            .padding({ left: 10, right: 10, top: 6, bottom: 6 })
            .backgroundColor(withAlpha(this.passedCount >= this.totalDeductions ? Palette.SUCCESS : Palette.WARN, 0.12))
            .borderRadius(10)
          }
          .width('100%')

          if (this.clueCount < 3) {
            Text('线索不足：至少收集 3 条线索后才能作出最终判断。')
              .fontSize(12)
              .fontColor(Palette.WARN)
              .width('100%')
          } else if (this.passedCount < this.totalDeductions) {
            Text('提示：推理链尚未全部闭合。现在提交也可以，但结论可能缺乏支撑。')
              .fontSize(12)
              .fontColor(Palette.TEXT_DIM)
              .width('100%')
          }
        }
        .width('100%')
        .padding(16)
        .backgroundColor(Palette.SURFACE)
        .borderRadius(Metrics.CARD_RADIUS)
        .border({ width: 1, color: Palette.BORDER })

        // 1. 指认对象
        Column({ space: 10 }) {
          this.SectionTitle('1', '谁转移了善本？', '单选')
          Flex({ wrap: FlexWrap.Wrap, justifyContent: FlexAlign.SpaceBetween }) {
            ForEach(this.suspects(), (suspect: SuspectDef) => {
              Column({ space: 5 }) {
                Row() {
                  Column() {
                    Text(suspect.name.substring(0, 1))
                      .fontSize(16)
                      .fontWeight(FontWeight.Bold)
                      .fontColor(this.suspectId === suspect.id ? '#1A1206' : Palette.GOLD)
                  }
                  .width(34)
                  .height(34)
                  .borderRadius(17)
                  .backgroundColor(this.suspectId === suspect.id ? Palette.GOLD : withAlpha(Palette.GOLD, 0.14))
                  .justifyContent(FlexAlign.Center)

                  Blank()

                  Text(suspect.name)
                    .fontSize(16)
                    .fontWeight(FontWeight.Bold)
                    .fontColor(Palette.TEXT)
                }
                .width('100%')

                Text(suspect.role)
                  .fontSize(11)
                  .fontColor(this.suspectId === suspect.id ? Palette.GOLD : Palette.TEXT_SUB)
                  .width('100%')
                Text(suspect.desc)
                  .fontSize(11)
                  .lineHeight(17)
                  .fontColor(Palette.TEXT_DIM)
                  .width('100%')
                  .maxLines(2)
                  .textOverflow({ overflow: TextOverflow.Ellipsis })
              }
              .alignItems(HorizontalAlign.Start)
              .width('48.5%')
              .padding(12)
              .margin({ bottom: 10 })
              .backgroundColor(this.suspectId === suspect.id ? withAlpha(Palette.GOLD, 0.13) : Palette.SURFACE)
              .borderRadius(16)
              .border({
                width: this.suspectId === suspect.id ? 1.5 : 1,
                color: this.suspectId === suspect.id ? Palette.GOLD : Palette.BORDER
              })
              .animation({ duration: 180, curve: Curve.EaseOut })
              .clickEffect({ level: ClickEffectLevel.LIGHT, scale: 0.97 })
              .onClick(() => {
                this.suspectId = suspect.id;
              })
            }, (suspect: SuspectDef) => suspect.id + '_' + (this.suspectId === suspect.id))
          }
          .width('100%')
        }
        .width('100%')
        .padding(16)
        .backgroundColor(Palette.SURFACE)
        .borderRadius(Metrics.CARD_RADIUS)
        .border({ width: 1, color: Palette.BORDER })

        // 2. 事件性质
        Column({ space: 10 }) {
          this.SectionTitle('2', '这件事的性质是？', '单选')
          ForEach(this.motives(), (motive: MotiveDef) => {
            Row({ space: 12 }) {
              Column() {
                if (this.motiveId === motive.id) {
                  Column()
                    .width(10)
                    .height(10)
                    .borderRadius(5)
                    .backgroundColor(Palette.GOLD)
                }
              }
              .width(20)
              .height(20)
              .borderRadius(10)
              .border({ width: 1.5, color: this.motiveId === motive.id ? Palette.GOLD : Palette.TEXT_DIM })
              .justifyContent(FlexAlign.Center)

              Column({ space: 3 }) {
                Text(motive.name)
                  .fontSize(15)
                  .fontWeight(FontWeight.Medium)
                  .fontColor(this.motiveId === motive.id ? Palette.TEXT : Palette.TEXT_SUB)
                  .width('100%')
                Text(motive.desc)
                  .fontSize(12)
                  .lineHeight(18)
                  .fontColor(Palette.TEXT_DIM)
                  .width('100%')
              }
              .alignItems(HorizontalAlign.Start)
              .layoutWeight(1)
            }
            .width('100%')
            .padding(13)
            .backgroundColor(this.motiveId === motive.id ? withAlpha(Palette.GOLD, 0.12) : Palette.SURFACE_ALT)
            .borderRadius(14)
            .border({
              width: this.motiveId === motive.id ? 1.5 : 1,
              color: this.motiveId === motive.id ? Palette.GOLD : Palette.BORDER
            })
            .animation({ duration: 180, curve: Curve.EaseOut })
            .clickEffect({ level: ClickEffectLevel.LIGHT, scale: 0.98 })
            .onClick(() => {
              this.motiveId = motive.id;
            })
          }, (motive: MotiveDef) => motive.id + '_' + (this.motiveId === motive.id))
        }
        .width('100%')
        .padding(16)
        .backgroundColor(Palette.SURFACE)
        .borderRadius(Metrics.CARD_RADIUS)
        .border({ width: 1, color: Palette.BORDER })

        // 3. 关键物证
        Column({ space: 10 }) {
          this.SectionTitle('3', '提交关键物证', '最多 2 项')
          Text('从已经获得的线索中选出最能支撑你结论的物证。')
            .fontSize(12)
            .fontColor(Palette.TEXT_DIM)
            .width('100%')

          Flex({ wrap: FlexWrap.Wrap }) {
            ForEach(this.clues, (clue: ClueView) => {
              Row({ space: 6 }) {
                Text(clue.unlocked ? clue.icon : '🔒')
                  .fontSize(14)
                Text(clue.unlocked ? clue.name : '？？？')
                  .fontSize(13)
                  .fontColor(this.isEvidenceSelected(clue.id) ? Palette.TEXT : (clue.unlocked ? Palette.TEXT_SUB : Palette.TEXT_DIM))
                  .maxLines(1)
                  .textOverflow({ overflow: TextOverflow.Ellipsis })
                  .constraintSize({ maxWidth: 200 })
                if (this.isEvidenceSelected(clue.id)) {
                  Text('✓')
                    .fontSize(12)
                    .fontWeight(FontWeight.Bold)
                    .fontColor(Palette.GOLD)
                }
              }
              .padding({ left: 11, right: 11, top: 8, bottom: 8 })
              .margin({ right: 8, bottom: 8 })
              .backgroundColor(this.isEvidenceSelected(clue.id) ? withAlpha(Palette.GOLD, 0.18) : Palette.SURFACE_ALT)
              .borderRadius(12)
              .border({
                width: this.isEvidenceSelected(clue.id) ? 1.5 : 1,
                color: this.isEvidenceSelected(clue.id) ? Palette.GOLD : Palette.BORDER
              })
              .opacity(clue.unlocked ? 1 : 0.5)
              .animation({ duration: 180, curve: Curve.EaseOut })
              .clickEffect({ level: ClickEffectLevel.LIGHT, scale: 0.96 })
              .onClick(() => {
                this.toggleEvidence(clue);
              })
            }, (clue: ClueView) => clue.id + '_' + clue.unlocked + '_' + this.isEvidenceSelected(clue.id))
          }
          .width('100%')
        }
        .width('100%')
        .padding(16)
        .backgroundColor(Palette.SURFACE)
        .borderRadius(Metrics.CARD_RADIUS)
        .border({ width: 1, color: Palette.BORDER })

        if (this.feedback !== '') {
          Row({ space: 8 }) {
            Text('!')
              .fontSize(13)
              .fontWeight(FontWeight.Bold)
              .fontColor(Palette.DANGER)
            Text(this.feedback)
              .fontSize(13)
              .fontColor(Palette.DANGER)
              .layoutWeight(1)
          }
          .width('100%')
          .padding(12)
          .backgroundColor(withAlpha(Palette.DANGER, 0.12))
          .borderRadius(12)
        }

        // 提交区
        Column({ space: 8 }) {
          Button('提交最终判断')
            .fontSize(17)
            .fontWeight(FontWeight.Bold)
            .fontColor(this.canSubmit() ? '#1A1206' : Palette.TEXT_DIM)
            .backgroundColor(this.canSubmit() ? Palette.GOLD : Palette.SURFACE_HIGH)
            .width('100%')
            .height(52)
            .borderRadius(Metrics.CONTROL_RADIUS)
            .enabled(this.canSubmit())
            .clickEffect({ level: ClickEffectLevel.LIGHT, scale: 0.97 })
            .onClick(() => {
              this.confirmSubmit();
            })

          Text('提交后将立即进入对应结局，无法修改。')
            .fontSize(11)
            .fontColor(Palette.TEXT_DIM)
            .width('100%')
            .textAlign(TextAlign.Center)
        }
        .width('100%')
        .margin({ bottom: 18 })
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