import { window } from '@kit.ArkUI';
import { Constants } from './Constants';

/** 状态栏内容样式 */
export enum StatusBarContentPolicy {
  /** 普通页面 跟随当前应用主题 */
  FOLLOW_THEME = 0,
  /** 深色背景页面 白色时间和系统图标 */
  LIGHT_CONTENT = 1,
  /** 浅色背景页面 黑色时间和系统图标 */
  DARK_CONTENT = 2,
}

class StatusBarRequest {
  token: number
  policy: StatusBarContentPolicy

  constructor(token: number, policy: StatusBarContentPolicy) {
    this.token = token
    this.policy = policy
  }
}

/** 状态栏内容色统一控制器 */
export class StatusBarController {
  private mainWindow: window.Window | undefined = undefined
  private themeContentColor: string = Constants.STATUS_BAR_CONTENT_DARK
  private basePolicy: StatusBarContentPolicy = StatusBarContentPolicy.FOLLOW_THEME
  private baseContentColor: string = Constants.STATUS_BAR_CONTENT_DARK
  private useExplicitBaseColor = false
  private requests: StatusBarRequest[] = []
  private nextToken: number = 1

  private isApplying = false
  private pendingColor: string | undefined = undefined
  private lastAppliedColor: string = ""

  attachWindow(mainWindow: window.Window) {
    this.mainWindow = mainWindow
    this.lastAppliedColor = ""
    this.scheduleApply(true)
  }

  /** 更新应用主题对应的状态栏内容色 不覆盖当前页面请求 */
  setThemeContentColor(color: string) {
    this.themeContentColor = color
    this.scheduleApply(true)
  }

  /** 基础容器使用的语义策略 */
  setBasePolicy(policy: StatusBarContentPolicy) {
    this.basePolicy = policy
    this.useExplicitBaseColor = false
    this.scheduleApply(true)
  }

  /** 兼容直接指定内容色 页面请求仍具有更高优先级 */
  setBaseContentColor(color: string) {
    this.baseContentColor = color
    this.useExplicitBaseColor = true
    this.scheduleApply(true)
  }

  /** 申请页面级状态栏策略 返回用于精确释放的token */
  acquire(policy: StatusBarContentPolicy): number {
    const token = this.nextToken++
    this.requests.push(new StatusBarRequest(token, policy))
    this.scheduleApply(true)
    return token
  }

  /** 按token释放任意层请求 兼容页面生命周期交错 */
  release(token: number) {
    if (token > 0) {
      const index = this.requests.findIndex((request: StatusBarRequest) => request.token == token)
      if (index >= 0) {
        this.requests.splice(index, 1)
        this.scheduleApply(true)
      }
    }
  }

  /** 系统栏重新启用等场景强制重刷当前最终颜色 */
  refresh() {
    this.scheduleApply(true)
  }

  getResolvedContentColor(): string {
    let color = this.policyColor(this.basePolicy)
    if (this.useExplicitBaseColor) {
      color = this.baseContentColor
    }
    if (this.requests.length > 0) {
      color = this.policyColor(this.requests[this.requests.length - 1].policy)
    }
    return color
  }

  private policyColor(policy: StatusBarContentPolicy): string {
    let color = this.themeContentColor
    if (policy == StatusBarContentPolicy.LIGHT_CONTENT) {
      color = Constants.STATUS_BAR_CONTENT_LIGHT
    }
    if (policy == StatusBarContentPolicy.DARK_CONTENT) {
      color = Constants.STATUS_BAR_CONTENT_DARK
    }
    return color
  }

  private scheduleApply(force: boolean = false): void {
    const color = this.getResolvedContentColor()
    const needApply = force || this.isApplying || this.pendingColor != undefined || color != this.lastAppliedColor
    if (needApply) {
      this.pendingColor = color
      if (this.isApplying == false) {
        this.flushPendingColor()
      }
    }
  }

  private async flushPendingColor(): Promise<void> {
    if (this.isApplying == false) {
      this.isApplying = true
      while (this.pendingColor != undefined) {
        const color = this.pendingColor
        const mainWindow = this.mainWindow
        if (mainWindow != undefined) {
          this.pendingColor = undefined
          try {
            await mainWindow.setWindowSystemBarProperties({ statusBarContentColor: color })
            this.lastAppliedColor = color
          } catch (_error) {}
        }
        if (mainWindow == undefined) {
          break
        }
      }
      this.isApplying = false
    }
  }
}

export const statusBarController = new StatusBarController();