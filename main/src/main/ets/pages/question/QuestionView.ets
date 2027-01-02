@Component export struct QuestionView {
  build() {
    Column() {
      Text('问答 /question').fontSize(24)
    }
    .width('100%')
    .height('100%')
    .justifyContent(FlexAlign.Center)
  }
}
