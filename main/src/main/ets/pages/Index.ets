import { Constants } from '../common/Constants';
import { ScreenAdapter } from '../common/ScreenAdapter';

@Entry @Component struct Index {
  @State message: string = 'Hello World';
  @StorageProp(Constants.CURRENT_BREAKPOINT) currentBreakpoint: string = "sm"
  @StorageProp(Constants.TOP_HEIGHT) topHeight: number = 0
  mUIContext = this.getUIContext()

  build() {
    RelativeContainer() {
      Text(this.message)
        .id('HelloWorld')
        .fontSize(ScreenAdapter.isWideScreen(this.currentBreakpoint) ? 60 : 50)
        .fontWeight(FontWeight.Bold)
        .alignRules({
          center: { anchor: '__container__', align: VerticalAlign.Center },
          middle: { anchor: '__container__', align: HorizontalAlign.Center }
        })
        .onClick(() => {
          this.message = 'Welcome';
        })
    }
    .padding({ top: this.mUIContext.px2vp(this.topHeight) })
    // .backgroundColor(Color.Pink)
    .height('100%')
    .width('100%')
  }
}