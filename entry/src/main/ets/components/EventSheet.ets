import { ChoiceView, EventView } from '../model/GameViews';
import { Metrics, Palette, withAlpha } from '../common/Theme';

/**
 * 事件底部弹层：展示剧情段落、说话人与可选行动。
 * 通过条件渲染 + TransitionEffect 实现从底部滑入的动画。
 */
@Component
export struct EventSheet {
  @Prop event: EventView = new EventView();
  onChoose: (choiceId: string) => void = () => {
  };
  onClose: () => void = () => {
  };

  private typeLabel(): string {
    if (this.event.type === 'dialogue') {
      return '对话';
    }
    if (this.event.type === 'inspect') {
      return '现场调查';
    }
    return '剧情';
  }

  private typeColor(): string {
    if (this.event.type === 'dialogue') {
      return Palette.TEAL;
    }
    if (this.event.type === 'inspect') {
      return Palette.GOLD;
    }
    return Palette.PURPLE;
  }

  build() {
    Stack({ alignContent: Alignment.Bottom }) {
      // 遮罩
      Column()
        .width('100%')
        .height('100%')
        .backgroundColor('#B305080D')
        .onClick(() => {
          this.onClose();
        })

      // 弹层主体
      Column() {
        // 顶部拖拽条
        Row() {
          Column()
            .width(42)
            .height(4)
            .borderRadius(2)
            .backgroundColor(Palette.BORDER)
        }
        .width('100%')
        .justifyContent(FlexAlign.Center)
        .padding({ top: 10, bottom: 6 })

        Scroll() {
          Column({ space: 14 }) {
            // 标题区
            Row({ space: 10 }) {
              Text(this.typeLabel())
                .fontSize(12)
                .fontColor(this.typeColor())
                .padding({ left: 10, right: 10, top: 4, bottom: 4 })
                .backgroundColor(withAlpha(this.typeColor(), 0.16))
                .borderRadius(10)
              if (this.event.isRepeat) {
                Text('已到访')
                  .fontSize(12)
                  .fontColor(Palette.TEXT_SUB)
                  .padding({ left: 8, right: 8, top: 4, bottom: 4 })
                  .backgroundColor(Palette.SURFACE_ALT)
                  .borderRadius(10)
              }
              Blank()
              Text('✕')
                .fontSize(18)
                .fontColor(Palette.TEXT_SUB)
                .width(36)
                .height(36)
                .textAlign(TextAlign.Center)
                .onClick(() => {
                  this.onClose();
                })
            }
            .width('100%')

            Text(this.event.title)
              .fontSize(23)
              .fontWeight(FontWeight.Bold)
              .fontColor(Palette.TEXT)
              .width('100%')

            if (this.event.speaker !== '') {
              Row({ space: 8 }) {
                Column()
                  .width(3)
                  .height(16)
                  .backgroundColor(this.typeColor())
                  .borderRadius(2)
                Text('说话人 · ' + this.event.speaker)
                  .fontSize(13)
                  .fontColor(this.typeColor())
              }
              .width('100%')
            }

            // 正文段落
            Column({ space: 12 }) {
              ForEach(this.event.paragraphs, (para: string, index: number) => {
                Text(para)
                  .fontSize(16)
                  .lineHeight(28)
                  .fontColor(this.event.blocked ? Palette.WARN : Palette.TEXT)
                  .width('100%')
                  .opacity(0.96)
              }, (para: string, index: number) => index + '_' + para.length)
            }
            .width('100%')
            .padding(16)
            .backgroundColor(Palette.SURFACE_ALT)
            .borderRadius(Metrics.CARD_RADIUS)
            .border({ width: 1, color: Palette.BORDER })

            if (this.event.blocked) {
              Row({ space: 8 }) {
                Text('⚠')
                  .fontSize(16)
                  .fontColor(Palette.WARN)
                Text('现场已遭破坏，这条线索再也找不回来了。')
                  .fontSize(14)
                  .fontColor(Palette.WARN)
                  .layoutWeight(1)
              }
              .width('100%')
              .padding(12)
              .backgroundColor(withAlpha(Palette.WARN, 0.12))
              .borderRadius(12)
            }

            // 选项区
            if (this.event.choices.length > 0) {
              Text('选择你的行动')
                .fontSize(13)
                .fontColor(Palette.TEXT_DIM)
                .letterSpacing(1)
                .width('100%')
                .margin({ top: 2 })

              ForEach(this.event.choices, (choice: ChoiceView, index: number) => {
                Column({ space: 8 }) {
                  if (choice.badge !== '') {
                    Text('🔍 ' + choice.badge)
                      .fontSize(12)
                      .fontColor(Palette.GOLD)
                  }
                  Text(choice.text)
                    .fontSize(15)
                    .lineHeight(23)
                    .fontColor(Palette.TEXT)
                    .width('100%')
                }
                .alignItems(HorizontalAlign.Start)
                .width('100%')
                .padding(14)
                .backgroundColor(Palette.SURFACE_HIGH)
                .borderRadius(Metrics.CONTROL_RADIUS)
                .border({ width: 1, color: withAlpha(Palette.GOLD, 0.28) })
                .clickEffect({ level: ClickEffectLevel.LIGHT, scale: 0.97 })
                .onClick(() => {
                  this.onChoose(choice.id);
                })
              }, (choice: ChoiceView) => choice.id)
            } else {
              Button(this.event.blocked ? '离开现场' : '返回现场')
                .fontSize(16)
                .fontColor(Palette.BG)
                .fontWeight(FontWeight.Medium)
                .backgroundColor(Palette.GOLD)
                .width('100%')
                .height(48)
                .borderRadius(Metrics.CONTROL_RADIUS)
                .onClick(() => {
                  this.onClose();
                })
            }
          }
          .width('100%')
          .padding({ left: 20, right: 20, top: 6, bottom: 24 })
        }
        .scrollBar(BarState.Off)
        .edgeEffect(EdgeEffect.Spring)
        .constraintSize({ maxHeight: '76%' })
      }
      .width('100%')
      .backgroundColor(Palette.SURFACE)
      .borderRadius({ topLeft: 26, topRight: 26 })
      .border({ width: { top: 1 }, color: withAlpha(Palette.GOLD, 0.25) })
      .shadow({ radius: 30, color: '#99000000', offsetY: -6 })
      .transition(TransitionEffect.move(TransitionEdge.BOTTOM).animation({ duration: 280, curve: Curve.EaseOut }))
    }
    .width('100%')
    .height('100%')
  }
}