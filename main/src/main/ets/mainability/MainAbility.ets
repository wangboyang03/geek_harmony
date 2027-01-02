import { AbilityConstant, Configuration, ConfigurationConstant, UIAbility, Want } from '@kit.AbilityKit';
import { window } from '@kit.ArkUI';
import { Constants } from '../common/Constants';
import { ScreenAdapter } from '../common/ScreenAdapter';
import { statusBarController } from '../common/StatusBarController';
import GeekLog from '../common/util/GeekLog';

export default class MainAbility extends UIAbility {
  onCreate(want: Want, launchParam: AbilityConstant.LaunchParam) {
    GeekLog.init(this.context)
    try {
      this.context.getApplicationContext().setColorMode(ConfigurationConstant.ColorMode.COLOR_MODE_NOT_SET)
    } catch (_error) {}
    AppStorage.setOrCreate<ConfigurationConstant.ColorMode>(Constants.CURRENT_COLOR_MODE, this.context.config.colorMode)
  }

  onWindowStageCreate(windowStage: window.WindowStage) {
    // 首帧前同步初始化窗口尺寸、断点、安全区、沉浸式与状态栏内容色
    ScreenAdapter.init(windowStage)
    windowStage.loadContent("pages/Index", (_error) => {})
  }

  onConfigurationUpdate(newConfig: Configuration) {
    AppStorage.setOrCreate<ConfigurationConstant.ColorMode>(Constants.CURRENT_COLOR_MODE, newConfig.colorMode)
    statusBarController.setThemeContentColor(ScreenAdapter.getThemeStatusBarContentColor())
  }
}