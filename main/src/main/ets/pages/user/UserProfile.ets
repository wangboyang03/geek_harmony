import { Constants } from '../../common/Constants';

@Component export struct UserProfile {
  @StorageProp(Constants.TOP_HEIGHT) topHeight: number = 0

  build() {
    NavDestination() {
      Column() {
        Text('编辑资料 /user/profile')
          .fontSize(24)
      }
      .width('100%')
      .height('100%')
      .justifyContent(FlexAlign.Center)
    }
    .hideTitleBar(true)
    .padding({ top: this.getUIContext().px2vp(this.topHeight) })
  }
}

@Builder export function UserProfileBuilder() {
  UserProfile()
}