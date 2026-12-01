import { CARD, FOREST, INK, LINE, MINT, MUTED } from './Palette';

@ComponentV2
export struct PageBar {
  @Param title: string = '';
  @Event back: () => void = () => {};

  build() {
    Row({ space: 12 }) {
      Button('‹')
        .type(ButtonType.Circle)
        .fontSize(29)
        .fontColor(INK)
        .backgroundColor(CARD)
        .border({ width: 1, color: LINE })
        .width(48)
        .height(48)
        .accessibilityText('返回')
        .id('pageBack')
        .onClick(() => this.back())
      Text(this.title)
        .fontSize(20)
        .fontWeight(FontWeight.Bold)
        .fontColor(INK)
    }
    .width('100%')
  }
}

@ComponentV2
export struct EmptyCard {
  @Param title: string = '';
  @Param message: string = '';

  build() {
    Column({ space: 8 }) {
      Text(this.title).fontSize(18).fontWeight(FontWeight.Bold).fontColor(INK)
      Text(this.message).fontSize(14).fontColor(MUTED).textAlign(TextAlign.Center)
    }
    .padding(26)
    .width('100%')
    .borderRadius(18)
    .backgroundColor(CARD)
    .border({ width: 1, color: LINE })
  }
}

@ComponentV2
export struct Tag {
  @Param label: string = '';
  @Param color: string = FOREST;
  @Param tint: string = MINT;

  build() {
    Text(this.label)
      .fontSize(12)
      .fontWeight(FontWeight.Medium)
      .fontColor(this.color)
      .padding({ left: 9, right: 9, top: 4, bottom: 4 })
      .backgroundColor(this.tint)
      .borderRadius(20)
  }
}
