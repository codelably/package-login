import { SmsLoginPage } from "../view/SmsLoginPage";

/**
 * @file 短信登录页面导航入口
 * @returns {void} 无返回值
 * @author Joker.X
 */
@Builder
export function SmsLoginNavBuilder(): void {
  SmsLoginPage();
}

/**
 * 导出包装后的构建器
 */
export const smsLoginNavBuilderWrapper: WrappedBuilder<[]> = wrapBuilder(SmsLoginNavBuilder);