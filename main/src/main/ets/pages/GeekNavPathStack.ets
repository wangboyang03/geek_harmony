import { Constants } from '../common/Constants'
import GeekLog from '../common/util/GeekLog'

const TAG = "GeekNavPathStack"
export default class GeekNavPathStack extends NavPathStack {
  constructor() {
    super()
    this.installInterception()
  }

  /** 用 setInterception.didShow 追踪可见顶层并同步 isIndexShow */
  private installInterception() {
    this.setInterception({
      didShow: (from: NavDestinationContext | string, to: NavDestinationContext | string, _operation: NavigationOperation, _animated: boolean) => {
        let topId = ""
        if (typeof to != "string") {
          const id = to.navDestinationId
          if (id != undefined && id != null && id.length > 0) {
            topId = id
          }
        }
        const pathNameArray = this.getAllPathName()
        const top = pathNameArray.length > 0 ? pathNameArray[pathNameArray.length - 1] : ""
        AppStorage.setOrCreate<boolean>(Constants.IS_INDEX_SHOW, pathNameArray.length <= 1 || top == Constants.ROUTE_HOME)
        GeekLog.i(TAG, `didShow visibleTop=${topId}, top=${top}, fromType=${typeof from}, toType=${typeof to}`)
      }
    })
  }

  pushPath(info: NavPathInfo, animated?: boolean)
  pushPath(info: NavPathInfo, options?: NavigationOptions)
  pushPath(info: NavPathInfo, secArg?: boolean | NavigationOptions) {
    GeekLog.i(TAG, 'reached KGNavPathStack\'s pushPath');
    if (typeof secArg == "boolean") {
      super.pushPath(info, secArg)
    } else {
      super.pushPath(info, secArg)
    }
  }

  pop(animated?: boolean): NavPathInfo | undefined
  pop(result: Object, animated?: boolean): NavPathInfo | undefined
  pop(result?: Object, animated?: boolean | undefined): NavPathInfo | undefined {
    GeekLog.i(TAG, 'reached KGNavPathStack\'s pop')
    return super.pop(result, animated)
  }
}