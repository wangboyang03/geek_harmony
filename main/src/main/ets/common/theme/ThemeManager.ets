import { ConfigurationConstant } from '@kit.AbilityKit';
import { Constants } from '../Constants';
import { AppTheme, DarkAppTheme, LightAppTheme } from './AppTheme';

export class ThemeManager {
  static applyByColorMode(mode?: ConfigurationConstant.ColorMode) {
    const colorMode = mode ?? ConfigurationConstant.ColorMode.COLOR_MODE_LIGHT
    AppStorage.setOrCreate<ConfigurationConstant.ColorMode>(Constants.CURRENT_COLOR_MODE, colorMode)
    const theme: AppTheme =
      colorMode == ConfigurationConstant.ColorMode.COLOR_MODE_DARK ? new DarkAppTheme() : new LightAppTheme()
    AppStorage.setOrCreate<AppTheme>(Constants.APP_THEME, theme)
  }

  static setTheme(theme: AppTheme) {
    AppStorage.setOrCreate<AppTheme>(Constants.APP_THEME, theme)
  }
}