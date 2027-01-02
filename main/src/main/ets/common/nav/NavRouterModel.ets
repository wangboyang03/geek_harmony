export class NavigationParams {
  url?: string = "" // 预留URL字段
  name?: string = "" // 目标页名 在系统路由表中注册
  params?: Object  // 目标页参数 实际传的是RouterParams或其子类
  action?: NavigationAction = NavigationAction.push // 本次要执行的栈操作
  identifier?: string = "" // 页面实例标识 RooterPage#onRouter 会写入 params.identifier 用于找回/区分实例
  popToName?: string = "" // 用于联动优先回退到的锚点页
}

export enum NavigationAction {
  push,                     // 压栈
  replace,                  // 替换栈
  replacePath,              // 替换栈顶
  replacePathOrRecall,      // 回退或替换
  singleTop,                // 栈顶复用模式
  home,                     // 首页模式
  popToName,                // 回退到指定页
  popToRoot,                // 回退到根页
  popToNameOrRoot,          // 回退或回根
  popToNameOrRootThenPush   // 回退后压栈
}