import { getMainAbilityUIContext } from '../../global/GlobalInvoker'
import { NavigationParams } from '../nav/NavRouterModel'
import { RouterParams } from '../util/RouterParams'

export function getRouterPro(): SubscribedAbstractProperty<NavigationParams> | undefined {
  try {
    let localStorage = getMainAbilityUIContext()?.getSharedLocalStorage() ?? LocalStorage.getShared();
    if (localStorage) {
      return localStorage.setAndLink?.('router_url', new RouterParams());
    } else {
      return undefined
    }
  } catch (err) {
    return undefined;
  }
}