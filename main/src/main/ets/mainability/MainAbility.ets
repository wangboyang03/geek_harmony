import { AbilityConstant, ConfigurationConstant, UIAbility, Want } from '@kit.AbilityKit';
import { window } from '@kit.ArkUI';
import { ScreenAdapter } from '../common/ScreenAdapter';

export default class MainAbility extends UIAbility {
  onCreate(want: Want, launchParam: AbilityConstant.LaunchParam) {
    try {
      this.context.getApplicationContext().setColorMode(ConfigurationConstant.ColorMode.COLOR_MODE_NOT_SET)
    } catch (_error) {}
  }

  onWindowStageCreate(windowStage: window.WindowStage) {
    // 首帧前同步初始化窗口尺寸、断点、安全区与沉浸式配置
    ScreenAdapter.init(windowStage)
    windowStage.loadContent("pages/Index", (_error) => {})
  }
}