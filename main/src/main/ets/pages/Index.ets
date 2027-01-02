import { Constants } from '../common/Constants';
import { StatusBarContentPolicy, statusBarController } from '../common/StatusBarController';
import { selectTab } from '../common/PageRouter';
import { TabLabel } from '../common/component/bottomTab/TabModel';
import { HomeView } from './homepage/HomeView';
import { QuestionView } from './question/QuestionView';
import { VideoView } from './video/VideoView';
import { UserCenter } from './user/UserCenter';

/** 首页内容容器 */
@Component export struct Index {
  @State defaultTabIndex: number = 0
  @StorageProp(Constants.TAB_SELECTED) @Watch("onTabChanged") mainShow: TabLabel = TabLabel.HOMEPAGE
  @StorageProp(Constants.TOP_HEIGHT) topHeight: number = 0
  controller: TabsController = new TabsController()
  private tabArray: TabLabel[] = [TabLabel.HOMEPAGE, TabLabel.QUESTION, TabLabel.VIDEO, TabLabel.MINE]
  private statusBarToken: number = 0

  aboutToAppear(): void {
    this.statusBarToken = statusBarController.acquire(StatusBarContentPolicy.FOLLOW_THEME)
    const index = this.tabArray.indexOf(this.mainShow)
    this.defaultTabIndex = index >= 0 ? index : 0
  }

  aboutToDisappear(): void {
    statusBarController.release(this.statusBarToken)
  }

  onTabChanged() {
    const index = this.tabArray.indexOf(this.mainShow)
    if (index >= 0) {
      this.defaultTabIndex = index
      this.controller.changeIndex(index)
    }
  }

  build() {
    NavDestination() {
      Stack() {
        Tabs({ controller: this.controller, index: this.defaultTabIndex }) {
          ForEach(this.tabArray, (tab: TabLabel) => {
            TabContent() {
              if (tab == TabLabel.HOMEPAGE) {
                HomeView()
              } else if (tab == TabLabel.QUESTION) {
                QuestionView()
              } else if (tab == TabLabel.VIDEO) {
                VideoView()
              } else if (tab == TabLabel.MINE) {
                UserCenter()
              }
            }
          }, (tab: TabLabel) => tab)
        }
        .height("100%")
        .animationDuration(0)
        .barHeight(0)
        .scrollable(false)
        .onChange((index: number) => {
          this.defaultTabIndex = index
          selectTab(this.tabArray[index])
        })
      }
    }
    .hideTitleBar(true)
    .padding({ top: this.getUIContext().px2vp(this.topHeight) })
  }
}

@Builder export function IndexBuilder() {
  Index()
}