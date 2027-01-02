import { Constants } from '../Constants';

export enum SystemTheme {
  DEFAULT_LIGHT = 0,
  DEFAULT_DARK = 1,
}

export class ThemeColor {
  dt: string = '#FC6627'      // 主文字/选中态
  dtz: string = '#646566'     // 未选中态文字
  nt: string = '#333333'      // 普通主文字
  st: string = '#999999'      // 次级文字
  gc: string = '#FC6627'      // 品牌强调色
}

export class ThemeImage {
  tab_home_select: Resource = $r('app.media.icon_common_homepage_base_selected')
  tab_home_normal: Resource = $r('app.media.icon_common_homepage_base_unselected')
  tab_qa_select: Resource = $r('app.media.icon_common_question_base_selected')
  tab_qa_normal: Resource = $r('app.media.icon_common_question_base_unselected')
  tab_video_select: Resource = $r('app.media.icon_common_video_base_selected')
  tab_video_normal: Resource = $r('app.media.icon_common_video_base_unselected')
  tab_mine_select: Resource = $r('app.media.icon_common_mine_base_selected')
  tab_mine_normal: Resource = $r('app.media.icon_common_mine_base_unselected')
}

export class DarkThemeImage extends ThemeImage {
  tab_home_select: Resource = $r('app.media.icon_common_homepage_dark_selected')
  tab_home_normal: Resource = $r('app.media.icon_common_homepage_dark_unselected')
  tab_qa_select: Resource = $r('app.media.icon_common_question_dark_selected')
  tab_qa_normal: Resource = $r('app.media.icon_common_question_dark_unselected')
  tab_video_select: Resource = $r('app.media.icon_common_video_dark_selected')
  tab_video_normal: Resource = $r('app.media.icon_common_video_dark_unselected')
  tab_mine_select: Resource = $r('app.media.icon_common_mine_dark_selected')
  tab_mine_normal: Resource = $r('app.media.icon_common_mine_dark_unselected')
}

export class AppTheme {
  id: SystemTheme = SystemTheme.DEFAULT_LIGHT
  color: ThemeColor = new ThemeColor()
  image: ThemeImage = new ThemeImage()
}

export class LightAppTheme extends AppTheme {
  id: SystemTheme = SystemTheme.DEFAULT_LIGHT
}

export class DarkAppTheme extends AppTheme {
  id: SystemTheme = SystemTheme.DEFAULT_DARK
  constructor() {
    super()
    this.image = new DarkThemeImage()
    this.color.dt = "#FC6627"
    this.color.dtz = "#99FFFFFF"
    this.color.nt = "#FFCBDBEB"
    this.color.st = "#8E8E93"
    this.color.gc = "#FC6627"
  }
}

export function getTheme(): AppTheme | undefined {
  return AppStorage.get<AppTheme>(Constants.APP_THEME)
}