export class Constants {
  public static readonly BP_WIDTH_XS = 320
  public static readonly BP_WIDTH_SM = 600
  public static readonly BP_WIDTH_MD = 840
  public static readonly BP_WIDTH_LG = 1440
  
  public static readonly BP_RATIO_SM = 0.8
  public static readonly BP_RATIO_MD = 1.2
  
  public static readonly CURRENT_BREAKPOINT = "currentBreakpoint"
  public static readonly CURRENT_HEIGHT_BREAKPOINT = "currentHeightBreakpoint"
  public static readonly WINDOW_WIDTH = "windowWidth"       // vp
  public static readonly WINDOW_HEIGHT = "windowHeight"     // vp
  public static readonly WINDOW_WIDTH_PX = "winWidth"       // px
  public static readonly WINDOW_HEIGHT_PX = "winHeight"     // px
  public static readonly TOP_HEIGHT = "topHeight"           // px
  public static readonly BOTTOM_HEIGHT = "bottomHeight"     // px
  public static readonly BOTTOM_INDICATOR_HEIGHT = "bottomIndicatorHeight" // px
  public static readonly IS_LANDSCAPE = "isLandScape"
  public static readonly GRID_COLUMNS = "gridColumns"

  // 主题与状态栏内容颜色适配
  public static readonly APP_THEME = "app_theme"
  public static readonly CURRENT_COLOR_MODE = "currentColorMode"
  public static readonly STATUS_BAR_CONTENT_LIGHT = "#FFFFFFFF"  // 深色背景
  public static readonly STATUS_BAR_CONTENT_DARK = "#FF000000"   // 浅色背景
  public static readonly STATUS_BAR_BG_TRANSPARENT = "#00000000"
  public static readonly NAVIGATION_BAR_CONTENT_COLOR = "#FF000000"

  // Navigation
  public static readonly ROUTER_URL = "router_url"
  public static readonly ROUTER_ACTION = "router_action"
  public static readonly UI_CONTEXT = "UIContext"
  public static readonly TAB_SELECTED = "mainShow"
  public static readonly IS_INDEX_SHOW = "isIndexShow"
  public static readonly NAVIGATION_CREATE_EVENT = "navigation_create_event"

  // 业务路由名
  public static readonly ROUTE_HOME = "Index"
  public static readonly ROUTE_LOGIN = "Login"
  public static readonly ROUTE_USER_PROFILE = "UserProfile"
  public static readonly ROUTE_USER_CHAT = "UserChat"
  public static readonly ROUTE_ARTICLE = "Article"

  public static readonly BOTTOM_TAB_HEIGHT = 50
}