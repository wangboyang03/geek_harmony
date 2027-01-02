@Component export struct UserCenter {
  build() {
    Column() {
      Text('我的 /user')
        .fontSize(24)
    }
    .width('100%')
    .height('100%')
    .justifyContent(FlexAlign.Center)
  }
}
