import { Constants } from '../common/Constants';
import { ScreenAdapter } from '../common/ScreenAdapter';
import { StatusBarContentPolicy, statusBarController } from '../common/StatusBarController';

@Entry @Component struct Index {
  @State message: string = 'Hello World';
  @StorageProp(Constants.CURRENT_BREAKPOINT) currentBreakpoint: string = "sm"
  @StorageProp(Constants.TOP_HEIGHT) topHeight: number = 0
  mUIContext = this.getUIContext()
  private statusBarToken: number = 0

  aboutToAppear(): void {
    this.statusBarToken = statusBarController.acquire(StatusBarContentPolicy.FOLLOW_THEME)
  }

  aboutToDisappear(): void {
    statusBarController.release(this.statusBarToken)
  }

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