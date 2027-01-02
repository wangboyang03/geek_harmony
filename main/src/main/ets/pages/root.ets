import { emitter } from '@kit.BasicServicesKit';
import { Constants } from '../common/Constants';
import { NavigationAction, NavigationParams } from '../common/nav/NavRouterModel';
import { RouterParams } from '../common/util/RouterParams';
import { RouterUtil } from '../common/util/RouterUtil';
import { setRootPageCreated } from '../common/PageRouter';
import { BottomTabContainer } from '../common/component/bottomTab/BottomTabContainer';
import GeekLog from '../common/util/GeekLog';

export let localStorage = LocalStorage.getShared()

export { NavigationAction as NavRouterAction, NavigationParams as NavRouterParams } from '../common/nav/NavRouterModel';

const TAG = "root"

@Entry(localStorage) @Component struct Root {
  @Provide('navPathStack') navPathStack: NavPathStack = RouterUtil.getInstance().getNavPathStack()

  build() {
    Stack({ alignContent: Alignment.Bottom }) {
      RooterPageNavigation().height('100%')
      BottomTabContainer()
    }
    .width('100%')
    .height('100%')
  }
}

@Component export struct RooterPageNavigation {
  @LocalStorageLink(Constants.ROUTER_URL) @Watch("onRouter") params: NavigationParams = new NavigationParams()
  @LocalStorageLink(Constants.ROUTER_ACTION) @Watch("onBack") backAction: string = ""
  @Consume @Watch("onPageChanged") navPathStack: NavPathStack
  @Provide pageStack: NavPathStack = RouterUtil.getInstance().getNavPathStack()

  onPageChanged(): void {
    const pathNameArray = this.navPathStack.getAllPathName()
    const top = pathNameArray.length > 0 ? pathNameArray[pathNameArray.length - 1] : ""
    AppStorage.setOrCreate<boolean>(Constants.IS_INDEX_SHOW, pathNameArray.length <= 1 || top == Constants.ROUTE_HOME)
    GeekLog.i(TAG, `onPageChanged: ${JSON.stringify(pathNameArray)}`)
  }

  onBack(): void {
    if (this.backAction.length > 0) {
      this.navPathStack.pop()
      this.backAction = ""
    }
  }

  onRouter(): void {
    let targetAction = this.params.action
    const identifier = this.params.identifier
    if (!!identifier) {
      if (!!this.params.params) {
        if (this.params.params instanceof RouterParams) {
          (this.params.params as RouterParams).identifier = identifier
        }
      } else {
        const routerParams = new RouterParams()
        routerParams.identifier = identifier
        this.params.params = routerParams
        // 给undefined对象赋值会强制触发@Watch 需要返回
        return
      }
    }

    GeekLog.i(TAG, `handle route: ${JSON.stringify(this.params)}`)
    switch (targetAction) {
      case NavigationAction.singleTop: // 栈内已有该页面则拉到前台而非新开
        const targetIndex = this.navPathStack.moveToTop(this.params.name)
        if (targetIndex < 0) {
          this.navPathStack.pushPath({
            name: this.params.name,
            param: this.params.params,
          })
        }
        break
      case NavigationAction.replace:
        this.navPathStack.removeByName(this.params.name)
        this.navPathStack.pushPath({
          name: this.params.name,
          param: this.params.params
        })
        break
      case NavigationAction.popToName: // 出栈到指定页面
        if (this.params.name) {
          this.navPathStack.popToName(this.params.name)
        }
        break
      case NavigationAction.replacePath:
        this.navPathStack.replacePath({ name: this.params.name, param: this.params.params })
        break
      case NavigationAction.replacePathOrRecall: {
        const recallPathNames = this.navPathStack.getAllPathName()
        let recallTargetExists = false
        for (let index = 0; index < recallPathNames.length; index++) {
          if (recallPathNames[index] == this.params.name) {
            recallTargetExists = true
            break
          }
        }
        if (recallTargetExists) {
          let existParams: Object[] = this.navPathStack.getParamByName(this.params.name) as Object[]
          if (existParams.length > 0) {
            if (this.params.params != undefined && existParams[0] != undefined && existParams[0] != null) {
              let targetParam: Record<string, Object> = existParams[0] as Record<string, Object>
              let newParam: Record<string, Object> = this.params.params as Record<string, Object>
              let keys: string[] = Object.keys(newParam)
              for (let key of keys) {
                targetParam[key] = newParam[key]
              }
            } else if (this.params.params != undefined && (existParams[0] == undefined || existParams[0] == null)) {
              this.navPathStack.replacePath({ name: this.params.name, param: this.params.params })
              break
            }
          }
          this.navPathStack.popToName(this.params.name)
        } else {
          this.navPathStack.replacePath({ name: this.params.name, param: this.params.params })
        }
        break
      }
      case NavigationAction.popToRoot:
        this.navPathStack.popToIndex(0)
        break
      case NavigationAction.popToNameOrRoot: {
        const orRootAnchor = this.params.popToName ?? this.params.name
        if (orRootAnchor && orRootAnchor.length > 0 &&
          this.navPathStack.getAllPathName().includes(orRootAnchor)) {
          this.navPathStack.popToName(orRootAnchor)
        } else {
          this.navPathStack.popToIndex(0)
        }
        break
      }
      case NavigationAction.popToNameOrRootThenPush: {
        const thenPushAnchor = this.params.popToName
        if (thenPushAnchor && thenPushAnchor.length > 0 &&
          this.navPathStack.getAllPathName().includes(thenPushAnchor)) {
          this.navPathStack.popToName(thenPushAnchor)
        } else {
          this.navPathStack.popToIndex(0)
        }
        if (this.params.name && this.params.name.length > 0) {
          this.navPathStack.pushPath({
            name: this.params.name,
            param: this.params.params,
          })
        }
        break
      }
      default:
        this.navPathStack.pushPath({
          name: this.params.name,
          param: this.params.params,
          onPop: (popInfo) => {
            GeekLog.d(TAG, `pop name is ${popInfo.info.name}`)
            if (popInfo.info.name == Constants.ROUTE_ARTICLE || popInfo.info.name == Constants.ROUTE_USER_PROFILE || popInfo.info.name == Constants.ROUTE_USER_CHAT) {
              if (popInfo.result != undefined && popInfo.result != "cancel") {
                emitter.emit(popInfo.info.name + "_close", { data: popInfo.result })
              } else {
                emitter.emit(popInfo.info.name + "_close", { data: false })
              }
            }
          }
        })
        break
    }
    const pathNameArray = this.navPathStack.getAllPathName()
    const top = pathNameArray.length > 0 ? pathNameArray[pathNameArray.length - 1] : ""
    AppStorage.setOrCreate<boolean>(Constants.IS_INDEX_SHOW, pathNameArray.length <= 1 || top == Constants.ROUTE_HOME)
    GeekLog.i(TAG, `handle route finish: ${JSON.stringify(pathNameArray)}`)
  }

  build() {
    Navigation(this.navPathStack)
      .id("root_navigation")
      .hideTitleBar(true)
      .hideBackButton(true)
      .hideNavBar(true)
      .height('100%')
      .onAppear(() => {
        this.navPathStack.pushPathByName(Constants.ROUTE_HOME, null, false)
        setRootPageCreated(true)
        emitter.emit(Constants.NAVIGATION_CREATE_EVENT)
      })
      .onDisAppear(() => setRootPageCreated(false))
  }
}
