export enum TabLabel {
  HOMEPAGE = "homepage",
  QUESTION = "question",
  VIDEO = "video",
  MINE = "mine",
}

@Observed export class TabModel {
  key: TabLabel = TabLabel.HOMEPAGE
  title: string = ""
  selectedIconOri: ResourceStr = {} as ResourceStr
  unselectedIcon: ResourceStr = {} as ResourceStr
  onClick?: () => void
}