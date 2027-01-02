@Component
export struct VideoView {
  build() {
    Column() {
      Text('视频 /video')
        .fontSize(24)
    }
    .width('100%')
    .height('100%')
    .justifyContent(FlexAlign.Center)
  }
}
