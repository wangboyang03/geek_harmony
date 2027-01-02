import { Constants } from '../../Constants';
import { selectTab } from '../../PageRouter';
import { AppTheme, LightAppTheme } from '../../theme/AppTheme';
import { TabLabel, TabModel } from './TabModel';

/**
 * 独立底部导航栏：主题色与图标走 AppTheme（浅色 / 深色），尺寸布局对齐 music_develop
 */
@Component export struct BottomTabContainer {
  @StorageLink(Constants.APP_THEME) @Watch('onThemeChanged') theme: AppTheme = new LightAppTheme()
  @StorageProp(Constants.TAB_SELECTED) @Watch('onTabChanged') mainTabLabel: TabLabel = TabLabel.HOMEPAGE
  @StorageProp(Constants.IS_INDEX_SHOW) isIndexShow: boolean = true
  @StorageProp(Constants.BOTTOM_INDICATOR_HEIGHT) bottomIndicatorHeight: number = 0
  @State selectedIndex: number = 0

  @State tabsList: TabModel[] = [
    this.createTab(TabLabel.HOMEPAGE, '首页'),
    this.createTab(TabLabel.QUESTION, '问答'),
    this.createTab(TabLabel.VIDEO, '视频'),
    this.createTab(TabLabel.MINE, '我的'),
  ]

  private createTab(key: TabLabel, title: string): TabModel {
    const tab = new TabModel()
    tab.key = key
    tab.title = title
    return tab
  }

  aboutToAppear(): void {
    this.syncThemeIcons()
    this.syncTab()
  }

  onThemeChanged(): void {
    this.syncThemeIcons()
  }

  onTabChanged() {
    this.syncTab()
  }

  private syncThemeIcons(): void {
    this.tabsList[0].selectedIconOri = this.theme.image.tab_home_select
    this.tabsList[0].unselectedIcon = this.theme.image.tab_home_normal
    this.tabsList[1].selectedIconOri = this.theme.image.tab_qa_select
    this.tabsList[1].unselectedIcon = this.theme.image.tab_qa_normal
    this.tabsList[2].selectedIconOri = this.theme.image.tab_video_select
    this.tabsList[2].unselectedIcon = this.theme.image.tab_video_normal
    this.tabsList[3].selectedIconOri = this.theme.image.tab_mine_select
    this.tabsList[3].unselectedIcon = this.theme.image.tab_mine_normal
  }

  private syncTab(): void {
    const index = this.tabsList.findIndex((item: TabModel) => item.key == this.mainTabLabel)
    this.selectedIndex = index >= 0 ? index : 0
  }

  private getIndicatorHeight(): number {
    return this.getUIContext().px2vp(this.bottomIndicatorHeight)
  }

  @Builder tabBuilder(item: TabModel, index: number) {
    Column() {
      Stack() {
        Image(this.selectedIndex == index ? item.selectedIconOri : item.unselectedIcon)
          .width('100%')
          .height('100%')
          .syncLoad(true)
          .draggable(false)
      }
      .width(23)
      .height(23)
      .alignContent(Alignment.Center)
      .clip(false)

      Text(item.title)
        .fontSize(10)
        .fontColor(this.selectedIndex == index ? this.theme.color.dt : this.theme.color.dtz)
        .fontWeight(this.selectedIndex == index ? 500 : 400)
        .maxLines(1)
        .width(48)
        .textAlign(TextAlign.Center)
        .margin({ top: 3 })
    }
    .width('100%')
    .height('100%')
    .alignItems(HorizontalAlign.Center)
    .justifyContent(FlexAlign.Center)
    .layoutWeight(1)
    .onClick(() => selectTab(item.key))
  }

  build() {
    Row() {
      ForEach(this.tabsList, (item: TabModel, index: number) => {
        this.tabBuilder(item, index)
      }, (item: TabModel) => item.key)
    }
    .width('100%')
    .height(Constants.BOTTOM_TAB_HEIGHT + this.getIndicatorHeight())
    .padding({ bottom: this.getIndicatorHeight() })
    .backgroundColor($r('app.color.main_background_color'))
    .visibility(this.isIndexShow ? Visibility.Visible : Visibility.Hidden)
  }
}
