import { AbilityConstant, Configuration, ConfigurationConstant, UIAbility, Want } from '@kit.AbilityKit';
import { window } from '@kit.ArkUI';
import { Constants } from '../common/Constants';
import { ScreenAdapter } from '../common/ScreenAdapter';
import { statusBarController } from '../common/StatusBarController';
import { ThemeManager } from '../common/theme/ThemeManager';
import GeekLog from '../common/util/GeekLog';
import { setMainAbilityUIContext } from '../global/GlobalInvoker';

export default class MainAbility extends UIAbility {
  localStorage: LocalStorage = new LocalStorage()

  onCreate(want: Want, launchParam: AbilityConstant.LaunchParam) {
    GeekLog.init(this.context)
    try {
      this.context.getApplicationContext().setColorMode(ConfigurationConstant.ColorMode.COLOR_MODE_NOT_SET)
    } catch (_error) {}
    ThemeManager.applyByColorMode(this.context.config.colorMode)
  }

  onWindowStageCreate(windowStage: window.WindowStage) {
    // 首帧前同步初始化窗口尺寸、断点、安全区、沉浸式与状态栏内容色
    ScreenAdapter.init(windowStage)
    try {
      setMainAbilityUIContext(windowStage.getMainWindowSync().getUIContext())
    } catch (_error) {}
    windowStage.loadContent("pages/root", this.localStorage, (_error) => {})
  }

  onConfigurationUpdate(newConfig: Configuration) {
    ThemeManager.applyByColorMode(newConfig.colorMode)
    statusBarController.setThemeContentColor(ScreenAdapter.getThemeStatusBarContentColor())
  }
}