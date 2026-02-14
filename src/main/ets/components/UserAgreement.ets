import { ColumnStart, P100, P90, P95, SpaceVerticalMedium } from "@core/designsystem";
import { webview } from "@kit.ArkWeb";

/**
 * @file 用户协议组件
 * @author Joker.X
 */
@ComponentV2
export struct UserAgreement {
  /**
   * 协议前缀文案
   */
  @Param
  prefix: ResourceStr = $r("app.string.login_agreement_prefix");
  /**
   * 是否居中对齐
   */
  @Param
  centerAlignment: boolean = false;
  /**
   * 是否打开授权或隐私协议
   */
  @Local
  private isAgreementLoading: boolean = false;
  /**
   * 打开的目标地址
   */
  @Local
  private requestUrl: ResourceStr = "";
  /**
   * 模态窗口标题
   */
  @Local
  private title: ResourceStr = "";

  /**
   * 构建用户协议区域
   * @returns {void} 无返回值
   */
  build(): void {
    ColumnStart({ widthValue: P100 }) {
      Text() {
        Span(this.prefix)
          .fontSize($r("app.float.body_medium"))
          .fontColor($r("app.color.text_tertiary"));

        Span($r("app.string.user_agreement"))
          .fontSize($r("app.float.body_medium"))
          .fontColor($r("app.color.primary"))
          .onClick((): void => {
            this.requestUrl = "https://privacy.consumer.huawei.com/legal/id/authentication-terms.htm?code=CN&language=zh-CN";
            this.title = $r("app.string.user_agreement");
            this.isAgreementLoading = true;
          });

        Span($r("app.string.and"))
          .fontSize($r("app.float.body_medium"))
          .fontColor($r("app.color.text_tertiary"));

        Span($r("app.string.privacy_policy"))
          .fontSize($r("app.float.body_medium"))
          .fontColor($r("app.color.primary"))
          .onClick((): void => {
            this.requestUrl = $rawfile("PrivacyPolicy.html");
            this.title = $r("app.string.privacy_policy");
            this.isAgreementLoading = true;
          });
      }
      .width(P100)
      .textAlign(this.centerAlignment ? TextAlign.Center : TextAlign.Start)
      .bindSheet($$this.isAgreementLoading, this.WebLoading(), {
        height: P100,
        title: { title: this.title }
      })

      if (!this.centerAlignment) {
        SpaceVerticalMedium();
      }
    }
  }

  /**
   * 加载隐私协议、登录授权的web容器
   * @returns {void} 无返回值
   */
  @Builder
  WebLoading() {
    Column() {
      Web({ src: this.requestUrl, controller: new webview.WebviewController() })
        .javaScriptAccess(true)
        .cacheMode(CacheMode.Online)
        .backgroundColor($r('sys.color.background_secondary'))
    }
    .height(P100)
    .width(P100)
    .justifyContent(FlexAlign.Center)
  }
}
