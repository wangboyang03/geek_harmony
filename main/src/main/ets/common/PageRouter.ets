import { emitter } from '@kit.BasicServicesKit';
import { Constants } from './Constants';
import { TabLabel } from './component/bottomTab/TabModel';
import { NavigationAction } from './nav/NavRouterModel';
import { getRouterPro } from './store/RouterStorage';
import GeekLog from './util/GeekLog';
import { RouterUtil } from './util/RouterUtil';
import { RouterParams } from './util/RouterParams';

const TAG = "PageRouter"
let rootPageCreated: boolean = false

export const ROUTER_ALIAS: Record<string, string> = {
  "Index": "首页",
  "Article": "文章详情",
  "Login": "登录",
  "UserProfile": "编辑资料",
  "UserChat": "聊天",
}

/**
 * 异步等待主 Navigation 创建完成后再执行回调 若已创建立即执行 否则监听 Navigation 创建
 * 用于启动阶段比 root#onAppear 更早到来的跳转（深链、推送）
 */
export async function runAfterNavigationCreated(callBack: () => void) {
  if (!isRootPageCreated()) {
    await new Promise<void>((resolve) => {
      let navigationCreate = () => resolve()
      emitter.once(Constants.NAVIGATION_CREATE_EVENT, navigationCreate)
    })
  }
  callBack()
}

/**
 * 主 Navigation 显示和消失时调用，标记 Navigation 是否已经初始化
 */
export function setRootPageCreated(isCreated: boolean) {
  GeekLog.i(TAG, `setRootPageCreated: ${isCreated}`)
  rootPageCreated = isCreated;
}

/**
 * 当前主 Navigation 是否已经创建
 */
export function isRootPageCreated(): boolean {
  return rootPageCreated;
}

/** 由TabLabel切换 */
export function selectTab(tab: TabLabel) {
  GeekLog.i(TAG, `switchTab: ${tab}`)
  AppStorage.setOrCreate<TabLabel>(Constants.TAB_SELECTED, tab)}

/** 回到首页 */
export function openIndex(tab: TabLabel = TabLabel.HOMEPAGE) {
  GeekLog.i(TAG, `openIndex, tab=${tab}`)
  getRouterPro()?.set({ name: Constants.ROUTE_HOME, action: NavigationAction.popToName })
  AppStorage.setOrCreate<TabLabel>(Constants.TAB_SELECTED, tab)
}

/** 跳转登录页 */
export function openLogin() {
  getRouterPro()?.set({ name: Constants.ROUTE_LOGIN })
}

/** 跳转用户信息 */
export function openUserProfile() {
  getRouterPro()?.set({ name: Constants.ROUTE_USER_PROFILE })
}

/** 跳转聊天页 */
export function openUserChat() {
  getRouterPro()?.set({ name: Constants.ROUTE_USER_CHAT })
}

/** 跳转文章详情 */
export function openArticle() {
  getRouterPro()?.set({ name: Constants.ROUTE_ARTICLE })
}

/** 关闭指定页面 */
export function removePageByNavDestinationId(id: string) {
  RouterUtil.getInstance().getNavPathStack().removeByNavDestinationId(id)
}

/** 路由返回到指定index */
export function backToPage(params: RouterParams) {
  if (params.pageIndex != undefined) {
    RouterUtil.getInstance().getNavPathStack().popToIndex(params.pageIndex)
  }
}