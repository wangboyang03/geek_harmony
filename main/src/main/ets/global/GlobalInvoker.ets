import { Constants } from '../common/Constants'

export function setMainAbilityUIContext(aUIContext: UIContext): void {
  AppStorage.setOrCreate<UIContext>(Constants.UI_CONTEXT, aUIContext)
}

export function getMainAbilityUIContext(): UIContext | undefined {
  return AppStorage.get<UIContext>(Constants.UI_CONTEXT)
}
