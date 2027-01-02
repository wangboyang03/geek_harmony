import { hilog } from '@kit.PerformanceAnalysisKit'
import { preferences } from '@kit.ArkData'
import { Context } from '@kit.AbilityKit'

/**
 * 鸿蒙版极客园日志工具
 */
namespace GeekLog {
  /** 调试模式 */
  export let DEBUG = true

  const DEFAULT_DOMAIN = 0x0000
  const LOG_NAME = "geek_log_settings"
  const LOG_KEY_DEBUG = "debug_log_enabled"

  export function init(context?: Context) {
    if (!!context) {
      try {
        const preferencesInstance = preferences.getPreferencesSync(context, { name: LOG_NAME })
        const enabled = preferencesInstance.getSync(LOG_KEY_DEBUG, false) as boolean
        DEBUG = DEBUG || enabled
      } catch (_error) {
        // 调试开关读取失败不影响日志功能
      }
    }
  }

  /** 运行时开关 可在调试页调用并持久化 */
  export function setDebugEnabled(enabled: boolean, context?: Context) {
    DEBUG = enabled
    if (!!context) {
      try {
        const preferencesInstance = preferences.getPreferencesSync(context, { name: LOG_NAME })
        preferencesInstance.putSync(LOG_KEY_DEBUG, enabled)
        preferencesInstance.flushSync()
      } catch (_error) {
        // 忽略存储异常
      }
    }
  }

  function output(level: "debug" | "info" | "warn" | "error" | "fatal", tag: string, message: string, error?: Error, domain = DEFAULT_DOMAIN) {
    if (DEBUG) {
      let content = message
      if (error) {
        content += ` withStack:\r\n${error.stack ?? error.message}`
      }
      switch (level) {
        case "debug":
          hilog.debug(domain, tag, "%{public}s", content)
          break
        case "info":
          hilog.info(domain, tag, "%{public}s", content)
          break
        case "warn":
          hilog.warn(domain, tag, "%{public}s", content)
          break
        case "error":
          hilog.error(domain, tag, "%{public}s", content)
          break
        case "fatal":
          hilog.fatal(domain, tag, "%{public}s", content)
          break
      }
    }
  }

  export function d(tag: string, msg: string, domain?: number) {
    output("debug", tag, msg, undefined, domain)
  }

  export function i(tag: string, msg: string, domain?: number) {
    output("info", tag, msg, undefined, domain)
  }

  export function w(tag: string, msg: string, domain?: number) {
    output("warn", tag, msg, undefined, domain)
  }

  export function e(tag: string, msg: string, error?: Error, domain?: number) {
    output("error", tag, msg, error, domain)
  }

  export function fatal(tag: string, msg: string, error?: Error, domain?: number) {
    output("fatal", tag, msg, error, domain)
  }
}

export default GeekLog