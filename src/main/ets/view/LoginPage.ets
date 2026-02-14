import {
  ColumnCenter,
  LargePaddingVerticalScroll,
  P100,
  P60,
  P70,
  RowSpaceEvenlyCenter,
  SpaceVerticalLarge,
  SpaceVerticalSmall,
  SpaceVerticalXLarge,
  SpaceVerticalXXLarge
} from "@core/designsystem";
import { IBestButton } from "@core/ibestui";
import { getContainer } from "@core/di";
import { AppNavDestination, CommonIcon } from "@core/components";
import { LogoIcon } from "../components/LogoIcon";
import { bp } from "@core/layoutstate";
import { UserAgreement } from "../components/UserAgreement";
import LoginViewModel from "../viewmodel/LoginViewModel";
import { AUTH_NAV_SVC_KEY, IAuthNavSvc } from "@shared/contracts";
import { loginComponentManager, LoginWithHuaweiIDButton } from '@kit.AccountKit';

/**
 * @file 登录页面视图
 * @author Joker.X
 */
@ComponentV2
export struct LoginPage {
  /**
   * 登录页面 ViewModel
   */
  @Local
  private vm: LoginViewModel = new LoginViewModel();

  /**
   * 一键登录按钮背景色
   */
  @Param loginBtnBgColor: ResourceStr = '';

  /**
   * 构建登录页面
   * @returns {void} 无返回值
   */
  build(): void {
    AppNavDestination({
      viewModel: this.vm,
      pageBackgroundColor: $r("app.color.bg_white"),
      titleOptions: { backgroundColor: $r("app.color.bg_white") }
    }) {
      this.LoginContent();
    }
  }

  /**
   * 登录页面内容视图
   * @returns {void} 无返回值
   */
  @Builder
  private LoginContent(): void {
    LargePaddingVerticalScroll({ fillMaxSize: true }) {
      Column() {
        LogoIcon({ iconSize: 120 });
        SpaceVerticalLarge();
        this.buildAnonymousPhone();
        Blank().layoutWeight(1);
        this.buildActionSection();
      }
      .constraintSize({ minHeight: P100 });
    }
  }

  /**
   * 构建匿名手机信息区域
   * @returns {void} 无返回值
   */
  @Builder
  private buildAnonymousPhone(): void {
    Column() {
      Text(this.vm.anonymousPhone)
        .fontSize(30)
        .fontColor($r('sys.color.ohos_id_color_text_primary'))
        .fontFamily($r('sys.string.ohos_id_text_font_family_medium'))
        .fontWeight(FontWeight.Bold)
        .lineHeight(48)
        .textAlign(TextAlign.Center)
        .maxLines(1);

      Text($r("app.string.account_binding_number"))
        .fontSize(12)
        .fontColor($r('sys.color.ohos_id_color_text_secondary'))
        .fontFamily($r('sys.string.ohos_id_text_font_family_regular'))
        .fontWeight(FontWeight.Regular)
        .textAlign(TextAlign.Center)
        .maxLines(1)
        .constraintSize({ maxWidth: P100 })
        .margin({ top: 8 });
    }.margin({ top: 64 });
  }

  /**
   * 构建底部操作区域
   * @returns {void} 无返回值
   */
  @Builder
  private buildActionSection(): void {
    ColumnCenter({
      widthValue: bp({
        sm: P100,
        md: P70,
        lg: P60
      })
    }) {
      this.buildLoginButtons();
      this.buildThirdPartySection();
      this.buildUserAgreementSection();
    }
  }

  /**
   * 构建登录按钮区域
   * @returns {void} 无返回值
   */
  @Builder
  private buildLoginButtons(): void {
    Column() {
      LoginWithHuaweiIDButton({
        params: {
          style: loginComponentManager.Style.BUTTON_CUSTOM,
          loginType: loginComponentManager.LoginType.QUICK_LOGIN,
          supportDarkMode: true,
          customButtonParams: {
            fontColor: loginComponentManager.FontColor.WHITE,
            backgroundColor: this.loginBtnBgColor,
          },
        },
        controller: this.vm.huaweiLoginController,
      });
    }
    .height("44vp")
    .width(P100);

    SpaceVerticalXLarge();

    IBestButton({
      text: $r("app.string.sms_login"),
      type: "primary",
      plain: true,
      hairline: true,
      round: true,
      btnWidth: P100,
      onBtnClick: (): void => {
        getContainer().tryResolve<IAuthNavSvc>(AUTH_NAV_SVC_KEY)?.toSmsLogin();
      }
    });

    SpaceVerticalXXLarge();
    SpaceVerticalLarge();
  }

  /**
   * 构建第三方登录区域
   * @returns {void} 无返回值
   */
  @Builder
  private buildThirdPartySection(): void {
    Text($r("app.string.other_login_methods"))
      .fontSize($r("app.float.body_medium"))
      .fontColor($r("app.color.text_tertiary"));

    SpaceVerticalXLarge();

    RowSpaceEvenlyCenter({ widthValue: P100 }) {
      // 第三方登录按钮
      this.buildThirdPartyLoginButton($r("app.media.ic_wechat"), $r("app.string.wechat"), () => {
        this.vm.onWechatLoginClick();
      });

      this.buildThirdPartyLoginButton($r("app.media.ic_qq"), $r("app.string.qq"), () => {
        this.vm.onQQLoginClick();
      });

      this.buildThirdPartyLoginButton($r("app.media.ic_alipay"), $r("app.string.alipay"), () => {
        this.vm.onAlipayLoginClick();
      });
    }

    SpaceVerticalXXLarge();
  }

  /**
   * 构建第三方登录按钮
   * @param {ResourceStr} icon - 图标资源
   * @param {ResourceStr} name - 文案资源
   * @param {() => void} onTap - 点击回调
   * @returns {void} 无返回值
   */
  @Builder
  private buildThirdPartyLoginButton(icon: ResourceStr, name: ResourceStr, onTap: () => void): void {
    ColumnCenter({
      onTap: (): void => {
        onTap();
      }
    }) {
      CommonIcon({
        icon: icon,
        iconSize: bp({
          sm: 32,
          md: 36,
          lg: 40
        })
      });

      SpaceVerticalSmall();

      Text(name)
        .fontSize($r("app.float.body_medium"))
        .fontColor($r("app.color.text_tertiary"));
    }
  }

  /**
   * 构建用户协议区域
   * @returns {void} 无返回值
   */
  @Builder
  private buildUserAgreementSection(): void {
    UserAgreement({ centerAlignment: true });
  }
}
