import { ROUTER_ALIAS } from '../PageRouter'
import { Constants } from '../Constants'
import GeekNavPathStack from '../../pages/GeekNavPathStack'

export class RouterUtil {
  private static sInstance: RouterUtil
  private navPathStack: NavPathStack = new GeekNavPathStack()

  static getInstance(): RouterUtil {
    if (!RouterUtil.sInstance) {
      RouterUtil.sInstance = new RouterUtil()
    }
    return RouterUtil.sInstance;
  }

  /**
   * 目前这个NavPathStack是单例，如果接续的场景，应用生命周期重走，
   * 但是单例对象还是之前那个，需要清除重来，不然有坑
   */
  static restoreOnContinue() {
    RouterUtil.sInstance = new RouterUtil()
  }

  /**
   * 获取单例持有路由栈并返回
   * @returns
   */
  getNavPathStack(): NavPathStack {
    return this.navPathStack
  }

  /**
   * 把栈内所有页面名通过别名转成中文标题用于日志或埋点
   * @returns
   */
  static getNavPath(): string {
    let path = ""
    let paths = RouterUtil.getInstance().getNavPathStack().getAllPathName()
    paths.forEach(value => {
      let alias: string | undefined = ROUTER_ALIAS[value]
      if (!!alias) {
        if (path.length > 0) {
          path += "/" + alias
        } else {
          path = alias
        }
      }
      alias = "unknown"
    })
    return path
  }

  /**
   * 跳过栈顶 返回上一级页面链
   * @returns
   */
  static getPreviousNavPath(): string {
    let path = ""
    let paths = RouterUtil.getInstance().getNavPathStack().getAllPathName()
    paths.forEach((value, index) => {
      if (index != paths.length - 1) {
        let alias: string | undefined = ROUTER_ALIAS[value]
        if (!!alias) {
          if (path.length > 0) {
            path += "/" + alias
          } else {
            path = alias
          }
        }
        alias = "unknown"
      }
    })
    return path
  }

  /**
   * 获取栈顶原始路由名
   * @returns
   */
  static getCurrentPageName(): string {
    let pathNameArray = RouterUtil.getInstance().getNavPathStack().getAllPathName()
    let pageName = pathNameArray.length > 0 ? pathNameArray[pathNameArray.length - 1] : "首页"
    return pageName
  }

  /**
   * 判断栈顶是否为Index 当前是否停留在主Tab页
   * @returns
   */
  isMainOnTop(): boolean {
    let pathNameArray = this.navPathStack.getAllPathName()
    let stackSize = pathNameArray.length
    if (stackSize <= 0) {
      return false
    }
    return pathNameArray[stackSize - 1] == Constants.ROUTE_HOME
  }
}