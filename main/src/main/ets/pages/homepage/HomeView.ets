@Component export struct HomeView {
  build() {
    Column() {
      Text('首页 /homepage')
        .fontSize(24)
    }
    .width('100%')
    .height('100%')
    .justifyContent(FlexAlign.Center)
  }
}