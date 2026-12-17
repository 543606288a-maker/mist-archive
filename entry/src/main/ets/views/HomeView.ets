import { Metrics, Palette, withAlpha } from '../common/Theme';

/**
 * 标题页：展示核心信息与存档摘要，提供「开始 / 继续调查」入口。
 */
@Component
export struct HomeView {
  @Prop hasSave: boolean = false;
  @Prop saveSummary: string = '';
  @Prop saveDetail: string = '';
  @Prop notice: string = '';
  onContinue: () => void = () => {
  };
  onNewGame: () => void = () => {
  };

  @Builder
  FeatureChip(icon: string, title: string, desc: string) {
    Column({ space: 6 }) {
      Text(icon)
        .fontSize(22)
      Text(title)
        .fontSize(14)
        .fontWeight(FontWeight.Bold)
        .fontColor(Palette.TEXT)
      Text(desc)
        .fontSize(11)
        .fontColor(Palette.TEXT_SUB)
        .textAlign(TextAlign.Center)
    }
    .layoutWeight(1)
    .padding({ top: 12, bottom: 12, left: 4, right: 4 })
    .backgroundColor(Palette.SURFACE)
    .borderRadius(14)
    .border({ width: 1, color: Palette.BORDER })
  }

  build() {
    Stack({ alignContent: Alignment.Top }) {
      // 氛围光斑
      Circle()
        .width(260)
        .height(260)
        .fill(withAlpha(Palette.GOLD, 0.10))
        .blur(60)
        .position({ x: -60, y: -40 })
      Circle()
        .width(220)
        .height(220)
        .fill(withAlpha(Palette.PURPLE, 0.12))
        .blur(70)
        .position({ x: '72%', y: 120 })

      Scroll() {
        Column({ space: 18 }) {
          // 顶部标签
          Row({ space: 8 }) {
            Column()
              .width(24)
              .height(1)
              .backgroundColor(Palette.GOLD)
            Text('临江大学 · 校报调查档案')
              .fontSize(12)
              .fontColor(Palette.GOLD)
              .letterSpacing(2)
          }
          .width('100%')
          .margin({ top: 26 })

          // 主标题
          Column({ space: 6 }) {
            Text('迷雾档案')
              .fontSize(46)
              .fontWeight(FontWeight.Bold)
              .fontColor(Palette.TEXT)
              .letterSpacing(6)
              .textShadow({ radius: 18, color: withAlpha(Palette.GOLD, 0.45), offsetX: 0, offsetY: 4 })
            Text('M I S T   A R C H I V E')
              .fontSize(12)
              .fontColor(Palette.TEXT_DIM)
              .letterSpacing(3)
          }
          .alignItems(HorizontalAlign.Start)
          .width('100%')

          Text('校庆前夜，镇馆之宝《雾江书院志》明刻本不翼而飞。\n你是校报最有名的“学生侦探”——这一次，真相藏在三处现场、六条线索与三次选择里。')
            .fontSize(15)
            .lineHeight(26)
            .fontColor(Palette.TEXT_SUB)
            .width('100%')

          // 核心数据卡
          Row({ space: 10 }) {
            this.FeatureChip('🏛', '3 处场景', '序厅 · 地下室\n钟楼播音室')
            this.FeatureChip('🔍', '6 条线索', '物证 · 书证\n视听资料')
            this.FeatureChip('🧩', '3 段推理', '验证条件\n补全证据链')
            this.FeatureChip('🌫', '2 种结局', '不同条件\n触发不同结局')
          }
          .width('100%')

          // 存档与操作
          Column({ space: 12 }) {
            if (this.notice !== '') {
              Row({ space: 8 }) {
                Text('⚠')
                  .fontColor(Palette.WARN)
                Text(this.notice)
                  .fontSize(13)
                  .fontColor(Palette.WARN)
                  .layoutWeight(1)
              }
              .width('100%')
              .padding(12)
              .backgroundColor(withAlpha(Palette.WARN, 0.10))
              .borderRadius(12)
            }

            if (this.hasSave) {
              Column({ space: 4 }) {
                Row({ space: 8 }) {
                  Column()
                    .width(8)
                    .height(8)
                    .borderRadius(4)
                    .backgroundColor(Palette.SUCCESS)
                  Text('发现未完成的调查')
                    .fontSize(13)
                    .fontColor(Palette.SUCCESS)
                }
                Text(this.saveSummary)
                  .fontSize(18)
                  .fontWeight(FontWeight.Bold)
                  .fontColor(Palette.TEXT)
                Text(this.saveDetail)
                  .fontSize(12)
                  .fontColor(Palette.TEXT_SUB)
              }
              .alignItems(HorizontalAlign.Start)
              .width('100%')
              .padding(16)
              .backgroundColor(Palette.SURFACE)
              .borderRadius(Metrics.CARD_RADIUS)
              .border({ width: 1, color: Palette.BORDER })

              Button('继续调查  →')
                .fontSize(18)
                .fontWeight(FontWeight.Bold)
                .fontColor('#1A1206')
                .backgroundColor(Palette.GOLD)
                .width('100%')
                .height(54)
                .borderRadius(Metrics.CONTROL_RADIUS)
                .shadow({ radius: 18, color: withAlpha(Palette.GOLD, 0.35), offsetY: 6 })
                .clickEffect({ level: ClickEffectLevel.LIGHT, scale: 0.97 })
                .onClick(() => {
                  this.onContinue();
                })

              Button('重新开始调查')
                .fontSize(15)
                .fontColor(Palette.TEXT_SUB)
                .backgroundColor(Color.Transparent)
                .width('100%')
                .height(44)
                .border({ width: 1, color: Palette.BORDER })
                .borderRadius(Metrics.CONTROL_RADIUS)
                .onClick(() => {
                  this.onNewGame();
                })
            } else {
              Button('开始调查  →')
                .fontSize(18)
                .fontWeight(FontWeight.Bold)
                .fontColor('#1A1206')
                .backgroundColor(Palette.GOLD)
                .width('100%')
                .height(54)
                .borderRadius(Metrics.CONTROL_RADIUS)
                .shadow({ radius: 18, color: withAlpha(Palette.GOLD, 0.35), offsetY: 6 })
                .clickEffect({ level: ClickEffectLevel.LIGHT, scale: 0.97 })
                .onClick(() => {
                  this.onNewGame();
                })
            }

            Text('每次行动都会自动存档 · 杀掉进程后回来可继续调查')
              .fontSize(12)
              .fontColor(Palette.TEXT_DIM)
              .width('100%')
              .textAlign(TextAlign.Center)
          }
          .width('100%')
          .margin({ top: 4 })

          // 玩法说明
          Column({ space: 10 }) {
            Text('调查须知')
              .fontSize(13)
              .fontColor(Palette.GOLD)
              .letterSpacing(2)
              .width('100%')
            Row({ space: 10 }) {
              Text('01')
                .fontSize(12)
                .fontColor(Palette.GOLD)
                .fontWeight(FontWeight.Bold)
              Text('走访场景，调查热点，收集 6 条线索')
                .fontSize(14)
                .fontColor(Palette.TEXT_SUB)
                .layoutWeight(1)
            }
            .width('100%')

            Row({ space: 10 }) {
              Text('02')
                .fontSize(12)
                .fontColor(Palette.GOLD)
                .fontWeight(FontWeight.Bold)
              Text('你的选择会改变人物态度与后续事件，甚至让证据被毁')
                .fontSize(14)
                .fontColor(Palette.TEXT_SUB)
                .layoutWeight(1)
            }
            .width('100%')

            Row({ space: 10 }) {
              Text('03')
                .fontSize(12)
                .fontColor(Palette.GOLD)
                .fontWeight(FontWeight.Bold)
              Text('在线索板组合证据通过 3 段推理验证，再作出最终判断')
                .fontSize(14)
                .fontColor(Palette.TEXT_SUB)
                .layoutWeight(1)
            }
            .width('100%')
          }
          .width('100%')
          .padding(16)
          .backgroundColor(withAlpha(Palette.SURFACE, 0.75))
          .borderRadius(Metrics.CARD_RADIUS)
          .border({ width: 1, color: Palette.BORDER })

          Text('HarmonyOS 综合应用开发 · ArkTS / ArkUI')
            .fontSize(11)
            .fontColor(Palette.TEXT_DIM)
            .width('100%')
            .textAlign(TextAlign.Center)
            .margin({ top: 8, bottom: 18 })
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