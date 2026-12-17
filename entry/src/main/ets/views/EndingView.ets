import { Metrics, Palette, withAlpha } from '../common/Theme';

/**
 * 结局页：根据引擎判定结果展示真相 / 遗憾结局、数据统计与重开入口。
 */
@Component
export struct EndingView {
  @Prop endingTitle: string = '';
  @Prop endingSubtitle: string = '';
  @Prop endingRank: string = 'S';
  @Prop endingAccent: string = '#D4A64A';
  @Prop paragraphs: string[] = [];
  @Prop reason: string = '';
  @Prop clueCount: number = 0;
  @Prop totalClues: number = 6;
  @Prop deductionCount: number = 0;
  @Prop totalDeductions: number = 3;
  @Prop attempts: number = 0;
  @Prop failures: number = 0;
  @Prop alertLevel: number = 0;
  @Prop statusChips: string[] = [];
  @Prop isTruth: boolean = false;
  onRestart: () => void = () => {
  };
  onHome: () => void = () => {
  };

  @Builder
  StatTile(value: string, label: string, color: string) {
    Column({ space: 4 }) {
      Text(value)
        .fontSize(18)
        .fontWeight(FontWeight.Bold)
        .fontColor(color)
      Text(label)
        .fontSize(10)
        .fontColor(Palette.TEXT_DIM)
    }
    .layoutWeight(1)
    .padding({ top: 12, bottom: 12 })
    .backgroundColor(Palette.SURFACE)
    .borderRadius(14)
    .border({ width: 1, color: Palette.BORDER })
  }

  build() {
    Stack({ alignContent: Alignment.Top }) {
      Circle()
        .width(300)
        .height(300)
        .fill(withAlpha(this.endingAccent, 0.14))
        .blur(80)
        .position({ x: '20%', y: -70 })

      Scroll() {
        Column({ space: 16 }) {
          // 结局徽章与标题
          Column({ space: 8 }) {
            Text(this.endingSubtitle)
              .fontSize(12)
              .fontColor(this.endingAccent)
              .letterSpacing(3)
              .margin({ top: 34 })

            Column() {
              Text(this.endingRank)
                .fontSize(44)
                .fontWeight(FontWeight.Bold)
                .fontColor(this.endingAccent)
            }
            .width(92)
            .height(92)
            .borderRadius(46)
            .backgroundColor(withAlpha(this.endingAccent, 0.14))
            .border({ width: 2, color: withAlpha(this.endingAccent, 0.75) })
            .justifyContent(FlexAlign.Center)
            .shadow({ radius: 28, color: withAlpha(this.endingAccent, 0.4), offsetY: 4 })
            .margin({ top: 6, bottom: 6 })

            Text(this.endingTitle)
              .fontSize(40)
              .fontWeight(FontWeight.Bold)
              .fontColor(Palette.TEXT)
              .letterSpacing(4)
              .textShadow({ radius: 20, color: withAlpha(this.endingAccent, 0.5), offsetX: 0, offsetY: 4 })

            Row({ space: 8 }) {
              Column()
                .width(30)
                .height(1)
                .backgroundColor(withAlpha(this.endingAccent, 0.7))
              Text(this.isTruth ? '真相结局已达成' : '遗憾结局 · 仍有疑点未解')
                .fontSize(12)
                .fontColor(Palette.TEXT_SUB)
              Column()
                .width(30)
                .height(1)
                .backgroundColor(withAlpha(this.endingAccent, 0.7))
            }
          }
          .width('100%')

          // 判定理由
          Column({ space: 8 }) {
            Text('判定依据')
              .fontSize(11)
              .fontColor(Palette.TEXT_DIM)
              .letterSpacing(2)
              .width('100%')
            Text(this.reason)
              .fontSize(14)
              .lineHeight(23)
              .fontColor(this.isTruth ? Palette.GOLD : Palette.WARN)
              .width('100%')
          }
          .width('100%')
          .padding(14)
          .backgroundColor(withAlpha(this.endingAccent, 0.09))
          .borderRadius(15)
          .border({ width: 1, color: withAlpha(this.endingAccent, 0.35) })

          // 正文
          Column({ space: 14 }) {
            ForEach(this.paragraphs, (para: string, index: number) => {
              Text(para)
                .fontSize(15)
                .lineHeight(27)
                .fontColor(Palette.TEXT)
                .width('100%')
                .opacity(0.94)
            }, (para: string, index: number) => index + '_' + para.length)
          }
          .width('100%')
          .padding(18)
          .backgroundColor(Palette.SURFACE)
          .borderRadius(Metrics.CARD_RADIUS)
          .border({ width: 1, color: Palette.BORDER })

          // 数据统计
          Column({ space: 10 }) {
            Text('本次调查档案')
              .fontSize(11)
              .fontColor(Palette.TEXT_DIM)
              .letterSpacing(2)
              .width('100%')

            Row({ space: 8 }) {
              this.StatTile(this.clueCount + '/' + this.totalClues, '收集线索', Palette.GOLD)
              this.StatTile(this.deductionCount + '/' + this.totalDeductions, '推理链通过', Palette.SUCCESS)
              this.StatTile(this.attempts.toString(), '验证提交', Palette.TEAL)
              this.StatTile(this.alertLevel + '/3', '打草惊蛇', this.alertLevel >= 2 ? Palette.DANGER : Palette.PURPLE)
            }
            .width('100%')

            if (this.statusChips.length > 0) {
              Flex({ wrap: FlexWrap.Wrap }) {
                ForEach(this.statusChips, (chip: string, index: number) => {
                  Text(chip)
                    .fontSize(11)
                    .fontColor(Palette.TEXT_SUB)
                    .padding({ left: 10, right: 10, top: 5, bottom: 5 })
                    .margin({ right: 6, bottom: 6 })
                    .backgroundColor(Palette.SURFACE_ALT)
                    .borderRadius(10)
                    .border({ width: 1, color: Palette.BORDER })
                }, (chip: string, index: number) => index + '_' + chip)
              }
              .width('100%')
            }

            if (!this.isTruth) {
              Text('提示：还有推理链未通过或线索未收集。换一种调查方式，也许雾会散。')
                .fontSize(12)
                .lineHeight(19)
                .fontColor(Palette.TEXT_DIM)
                .width('100%')
            }
          }
          .width('100%')
          .padding(14)
          .backgroundColor(withAlpha(Palette.SURFACE, 0.7))
          .borderRadius(Metrics.CARD_RADIUS)
          .border({ width: 1, color: Palette.BORDER })

          // 操作按钮
          Column({ space: 10 }) {
            Button('重新调查  ↻')
              .fontSize(17)
              .fontWeight(FontWeight.Bold)
              .fontColor('#1A1206')
              .backgroundColor(Palette.GOLD)
              .width('100%')
              .height(52)
              .borderRadius(Metrics.CONTROL_RADIUS)
              .shadow({ radius: 18, color: withAlpha(Palette.GOLD, 0.3), offsetY: 6 })
              .clickEffect({ level: ClickEffectLevel.LIGHT, scale: 0.97 })
              .onClick(() => {
                this.onRestart();
              })

            Button('返回标题')
              .fontSize(15)
              .fontColor(Palette.TEXT_SUB)
              .backgroundColor(Color.Transparent)
              .width('100%')
              .height(46)
              .borderRadius(Metrics.CONTROL_RADIUS)
              .border({ width: 1, color: Palette.BORDER })
              .onClick(() => {
                this.onHome();
              })
          }
          .width('100%')
          .margin({ bottom: 26 })
        }
        .width('100%')
        .padding({ left: Metrics.PAGE_PADDING, right: Metrics.PAGE_PADDING })
      }
      .width('100%')
      .height('100%')
      .scrollBar(BarState.Off)
      .edgeEffect(EdgeEffect.Spring)
    }
    .width('100%')
    .height('100%')
  }
}