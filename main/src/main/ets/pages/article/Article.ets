import { Constants } from '../../common/Constants';

@Component export struct Article {
  @StorageProp(Constants.TOP_HEIGHT) topHeight: number = 0

  build() {
    NavDestination() {
      Column() {
        Text('文章详情 /article').fontSize(24)
      }
      .width('100%')
      .height('100%')
      .justifyContent(FlexAlign.Center)
    }
    .hideTitleBar(true)
    .padding({ top: this.getUIContext().px2vp(this.topHeight) })
  }
}

@Builder export function ArticleBuilder() {
  Article()
}