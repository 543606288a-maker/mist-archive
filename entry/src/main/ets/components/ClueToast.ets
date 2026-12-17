import { ClueView } from '../model/GameViews';
import { Palette, withAlpha } from '../common/Theme';

/**
 * 获得线索时的顶部浮层提示，配合 transition 实现弹出与回收动画。
 */
@Component
export struct ClueToast {
  @Prop clue: ClueView = new ClueView();

  build() {
    Row({ space: 12 }) {
      Column() {
        Text(this.clue.icon)
          .fontSize(24)
      }
      .width(48)
      .height(48)
      .borderRadius(14)
      .backgroundColor(withAlpha(Palette.GOLD, 0.18))
      .justifyContent(FlexAlign.Center)

      Column({ space: 3 }) {
        Text('获得新线索')
          .fontSize(12)
          .fontColor(Palette.GOLD)
          .letterSpacing(1)
        Text('《' + this.clue.name + '》')
          .fontSize(16)
          .fontWeight(FontWeight.Bold)
          .fontColor(Palette.TEXT)
          .maxLines(1)
          .textOverflow({ overflow: TextOverflow.Ellipsis })
      }
      .alignItems(HorizontalAlign.Start)
      .layoutWeight(1)
    }
    .width('90%')
    .padding(14)
    .backgroundColor('#F21B2434')
    .borderRadius(18)
    .border({ width: 1, color: withAlpha(Palette.GOLD, 0.5) })
    .shadow({ radius: 24, color: '#80000000', offsetY: 8 })
  }
}