import { ConfigurationConstant } from '@kit.AbilityKit';
import { BusinessError, deviceInfo } from '@kit.BasicServicesKit';
import { display, window } from '@kit.ArkUI';
import { statusBarController } from './StatusBarController';
import { Constants } from './Constants';

const TAG: string = "geek_adapter"

export class ScreenAdapter {
  private static isInitialized: boolean = false

  static init(windowStage: window.WindowStage) {
    if (!ScreenAdapter.isInitialized) {
      try {
        const mainWindow = windowStage.getMainWindowSync()
        ScreenAdapter.isInitialized = true
        statusBarController.setThemeContentColor(ScreenAdapter.getThemeStatusBarContentColor())
        statusBarController.attachWindow(mainWindow)
        ScreenAdapter.updateMetrics(mainWindow)
        ScreenAdapter.enterImmersionFast(mainWindow)
        ScreenAdapter.registerListeners(mainWindow)
      } catch (error) {
        const businessError = error as BusinessError
        console.error(`[${TAG}] init failed: ${businessError.code}, ${businessError.message}`);
      }
    }
  }

  static updateMetrics(currentWindow: window.Window) {
    try {
      const properties = currentWindow.getWindowProperties();
      const rect = properties.windowRect
      const currentDisplay = display.getDisplayByIdSync(properties.displayId ?? 0)
      const density: number = currentDisplay.densityPixels > 0 ? currentDisplay.densityPixels : 3
      const widthVp: number = rect.width / density
      const heightVp: number = rect.height / density
      const ratio: number = widthVp > 0 ? heightVp / widthVp : 1.5

      const systemAvoid = currentWindow.getWindowAvoidArea(window.AvoidAreaType.TYPE_SYSTEM)
      const cutoutAvoid = currentWindow.getWindowAvoidArea(window.AvoidAreaType.TYPE_CUTOUT)
      const indicatorAvoid = currentWindow.getWindowAvoidArea(window.AvoidAreaType.TYPE_NAVIGATION_INDICATOR)
      const topAvoidPx: number = Math.max(systemAvoid.topRect.height, cutoutAvoid.topRect.height)

      AppStorage.setOrCreate<number>(Constants.WINDOW_WIDTH_PX, rect.width)
      AppStorage.setOrCreate<number>(Constants.WINDOW_HEIGHT_PX, rect.height)
      AppStorage.setOrCreate<number>(Constants.WINDOW_WIDTH, widthVp)
      AppStorage.setOrCreate<number>(Constants.WINDOW_HEIGHT, heightVp)
      AppStorage.setOrCreate<boolean>(Constants.IS_LANDSCAPE, widthVp > heightVp)
      AppStorage.setOrCreate<number>(Constants.TOP_HEIGHT, topAvoidPx)
      AppStorage.setOrCreate<number>(Constants.BOTTOM_HEIGHT, systemAvoid.bottomRect.height)
      AppStorage.setOrCreate<number>(Constants.BOTTOM_INDICATOR_HEIGHT, indicatorAvoid.bottomRect.height)
      AppStorage.setOrCreate<string>(Constants.CURRENT_BREAKPOINT, ScreenAdapter.getWidthBreakpoint(widthVp))
      AppStorage.setOrCreate<string>(Constants.CURRENT_HEIGHT_BREAKPOINT, ScreenAdapter.getHeightBreakpoint(ratio))
      AppStorage.setOrCreate<number>(Constants.GRID_COLUMNS, ScreenAdapter.updateGridColumns(widthVp, heightVp))
    } catch (error) {
      const businessError = error as BusinessError
      console.error(`[${TAG}] updateMetrics failed: ${businessError.code}, ${businessError.message}`)
    }
  }

  /** 深浅色主题对应的状态栏内容色 */
  static getThemeStatusBarContentColor(): string {
    const colorMode = AppStorage.get<ConfigurationConstant.ColorMode>(Constants.CURRENT_COLOR_MODE)
    return colorMode == ConfigurationConstant.ColorMode.COLOR_MODE_DARK ? Constants.STATUS_BAR_CONTENT_LIGHT : Constants.STATUS_BAR_CONTENT_DARK
  }

  /** 沉浸式全屏 */
  private static enterImmersionFast(currentWidnow: window.Window): void {
    try {
      currentWidnow.setWindowSystemBarEnable(["status", "navigation"]).then(() => {
          if (deviceInfo.deviceType !== '2in1') {
            return currentWidnow.setWindowLayoutFullScreen(true)
          }
          return Promise.resolve()
        })
        .then(() => {
          return currentWidnow.setWindowSystemBarProperties({
            statusBarColor: Constants.STATUS_BAR_BG_TRANSPARENT,
            navigationBarColor: Constants.STATUS_BAR_BG_TRANSPARENT,
            navigationBarContentColor: Constants.NAVIGATION_BAR_CONTENT_COLOR
          })
        })
        .then(() => {
          // 系统栏重新启用后强制重刷状态栏内容色
          statusBarController.setThemeContentColor(ScreenAdapter.getThemeStatusBarContentColor())
          statusBarController.refresh()
          ScreenAdapter.updateMetrics(currentWidnow)
        })
        .catch((err: BusinessError) => {
          console.error(`[${TAG}] setupWindow failed: ${err.code}, ${err.message}`);
        });
    } catch (error) {
      const businessError = error as BusinessError
      console.error(`[${TAG}] setupWindow sync failed: ${businessError.code}, ${businessError.message}`);
    }
  }

  private static registerListeners(currentWindow: window.Window) {
    try {
      currentWindow.on("windowSizeChange", () => ScreenAdapter.updateMetrics(currentWindow))
      currentWindow.on("avoidAreaChange", (data) => {
        if (data.type == window.AvoidAreaType.TYPE_SYSTEM) {
          AppStorage.setOrCreate<number>(Constants.TOP_HEIGHT, data.area.topRect.height)
          AppStorage.setOrCreate<number>(Constants.BOTTOM_HEIGHT, data.area.bottomRect.height)
        }
        if (data.type == window.AvoidAreaType.TYPE_NAVIGATION_INDICATOR) {
          AppStorage.setOrCreate<number>(Constants.BOTTOM_INDICATOR_HEIGHT, data.area.bottomRect.height)
        }
      })
    } catch (error) {
      const businessError = error as BusinessError
      console.error(`[${TAG}] registerListeners failed: ${businessError.code}, ${businessError.message}`);
    }
  }

  /** 宽度断点 */
  static getWidthBreakpoint(widthVp: number): string {
    if (widthVp < Constants.BP_WIDTH_XS) {
      return "xs"
    } else if (widthVp < Constants.BP_WIDTH_SM) {
      return "sm"
    } else if (widthVp < Constants.BP_WIDTH_MD) {
      return "md"
    } else if (widthVp < Constants.BP_WIDTH_LG) {
      return "lg"
    }
    return "xl"
  }

  /** 高度断点 */
  static getHeightBreakpoint(ratio: number): string {
    if (ratio < Constants.BP_RATIO_SM) {
      return "sm"
    } else if (ratio < Constants.BP_RATIO_MD) {
      return "md"
    }
    return "lg"
  }

  /** 栅格列数 */
  static updateGridColumns(widthVp: number, heightVp: number): number {
    if (widthVp < Constants.BP_WIDTH_SM || heightVp < Constants.BP_WIDTH_SM) {
      return 4
    } else if (widthVp < Constants.BP_WIDTH_MD && heightVp < Constants.BP_WIDTH_MD) {
      return 8
    }
    return 12
  }

  static isWideScreen(breakPoint: string) {
    return breakPoint == "md" || breakPoint == "lg"
  }
}