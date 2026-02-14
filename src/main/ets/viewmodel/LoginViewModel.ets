import { BaseViewModel } from "@core/base";
import { authentication, loginComponentManager } from '@kit.AccountKit';
import { util } from '@kit.ArkTS';
import { ContextUtil, Logger, ToastUtils } from "@core/util";
import { APP_ID_ALI, APP_ID_WX, APP_SECRET_WX, LoginErrorCode } from "../models/Constant";
import { AFServiceParams, AFWantParams, AFServiceCenter, AFAuthServiceResponse, AFService } from '@alipay/afservicesdk';
import { ShareWxSdk, WechatUserUserInfo } from "@zyl/wxcommonlibhar";
import { BaseResp, SendAuthResp } from "@tencent/wechat_open_sdk";

const LogTag: string = '[QuickLoginButtonComponent]';

/**
 * @file 登录页面 ViewModel
 * @author Joker.X
 */
@ObservedV2
export default class LoginViewModel extends BaseViewModel {
  /**
   * 华为账号一键登录: unionID
   */
  @Trace
  unionID: string = "";

  /**
   * 华为账号一键登录: openID
   */
  @Trace
  openID: string = "";

  /**
   * 华为账号一键登录: 匿名手机号
   */
  @Trace
  anonymousPhone: string = ""

  constructor() {
    super();
    this.getQuickLoginAnonymousPhone();
  }

  /**
   * 微信登录点击
   * @returns {Promise<void>} 无返回值
   */
  async onWechatLoginClick(): Promise<void> {
    const share: ShareWxSdk = new ShareWxSdk(APP_ID_WX);
    const scope = "snsapi_userinfo";
    const state = util.generateRandomUUID();
    try {
      const res: BaseResp = await share.wechatOAuth(scope, state, ()=>{
        // 跳转到了微信，但是还没有回调的时候的函数,一般情况下没啥用
      })
      if (res instanceof SendAuthResp) {
        //获取用户信息，调用了一个rcp，请求微信的接口
        const data: WechatUserUserInfo =  await share.getUserInfo(APP_SECRET_WX, res);
        Logger.info("WechatUserUserInfo: " + JSON.stringify(data), LogTag);
      }
    }catch (e) {
      Logger.error("onWechatLoginClick error: " + JSON.stringify(e), LogTag);
    }
  }

  /**
   * QQ 登录点击
   * @returns {void} 无返回值
   */
  onQQLoginClick(): void {
    // 第三方登录暂未接入，等待后续实现
  }

  /**
   * 支付宝登录点击
   * @returns {void} 无返回值
   */
  onAlipayLoginClick(): void {
    if(!AFServiceCenter.canOpenAliPay()) {
      // 未安装支付宝... 不拦截会打开支付宝下载页面
    }
    const bizParams = new Map<string, string>();
    const url = encodeURIComponent(`https://authweb.alipay.com/auth?auth_type=PURE_OAUTH_SDK&app_id=${APP_ID_ALI}&scope=auth_user&state=init`);
    bizParams.set("url", url);

    const context = ContextUtil.getUIAbilityCtx();
    const backWant: AFWantParams = {
      bundleName: context.abilityInfo.bundleName,
      moduleName: context.abilityInfo.moduleName,
      abilityName: context.abilityInfo.name,
    };

    const params = new AFServiceParams(bizParams, false, true, 'scheme:demo', backWant, (response: AFAuthServiceResponse) => {
        Logger.info('=========Alipay Login Response=' + JSON.stringify(response), LogTag);
      });
    AFServiceCenter.call(AFService.AFServiceAuth, params);
  }

  /**
   * 华为一键登录控制器
   */
  huaweiLoginController: loginComponentManager.LoginWithHuaweiIDButtonController =
    new loginComponentManager.LoginWithHuaweiIDButtonController()
    // 需要用户同意协议才能完成华为账号登录，请先设置协议状态为NOT_ACCEPTED，当用户同意协议后设置协议状态为ACCEPTED，才可以完成华为账号登录
      .setAgreementStatus(loginComponentManager.AgreementStatus.ACCEPTED)
      .onClickLoginWithHuaweiIDButton((error: BusinessError, response: loginComponentManager.HuaweiIDCredential) => {
        // 处理用户点击一键登录按钮逻辑，灰度传入undefined模拟流程，应用申请权限后，传入error
        this.handleLoginWithHuaweiIDButton(error, response);
      });

  /**
   * 处理点击华为一键登录后的方法
   * @returns {void} 无返回值
   */
  private handleLoginWithHuaweiIDButton(error: BusinessError | undefined, response: loginComponentManager.HuaweiIDCredential) {
    // if部分内容配置好可用的调试证书和client_id后再放开
    if (error) {
      Logger.error(`Failed to click LoginWithHuaweiIDButton. Code is ${error.code}, message is ${error.message}`, LogTag);
      if (error.code === LoginErrorCode.ERROR_CODE_NETWORK_ERROR) {
        ToastUtils.showError($r("app.string.no_internet_connection"));
      } else if (error.code === LoginErrorCode.ERROR_CODE_AGREEMENT_STATUS_NOT_ACCEPTED) {
        // 未同意协议，弹出协议弹框，推荐使用该回调方式
      } else if (error.code === LoginErrorCode.ERROR_CODE_LOGIN_OUT) {
        // 华为账号未登录提示
        ToastUtils.showError($r('app.string.not_login_in'));
      } else if (error.code === LoginErrorCode.ERROR_CODE_NOT_SUPPORTED) {
        // 账号不支持该scopes或permissions提示
        ToastUtils.showError($r('app.string.scope_not_supported'));
      } else if (error.code === LoginErrorCode.ERROR_CODE_NOT_REQUIRED_SCOPE_OR_PERMISSION) {
        // 应用没有申请scope权限
        ToastUtils.showError($r('app.string.app_not_required_scopes_or_permissions'));
      } else {
        // 其他提示系统或服务异常
        ToastUtils.showError($r('app.string.service_error'));
      }
      return;
    }
    try {
      // 配置好可用的调试证书和client_id后需要处理response
      Logger.info('Succeed in clicking LoginWithHuaweiIDButton, ' + JSON.stringify(response), LogTag);
      // 登录成功...可以显示头像等用户信息
    } catch (e) {
      Logger.info(`Failed to LoginWithHuaweiIDButton, errCode: ${e.code}, errMessage: ${e.message}`, LogTag);
      ToastUtils.showError($r('app.string.service_error'));
    }
  }

  /**
   * 获取当前绑定华为账号的匿名手机和账号信息
   * @returns {void} 无返回值
   */
  private getQuickLoginAnonymousPhone() {
    // 创建授权请求，并设置参数
    const authRequest = new authentication.HuaweiIDProvider().createAuthorizationWithHuaweiIDRequest();
    // 获取匿名手机号需传quickLoginAnonymousPhone这个scope，传参之前需要先申请“华为账号一键登录”权限
    authRequest.scopes = ['quickLoginAnonymousPhone'];
    // 用于防跨站点请求伪造
    authRequest.state = util.generateRandomUUID();
    // 一键登录场景该参数必须设置为false
    authRequest.forceAuthorization = false;
    const controller = new authentication.AuthenticationController();
    try {
      controller.executeRequest(authRequest).then((response: authentication.AuthorizationWithHuaweiIDResponse) => {
        // 获取到UnionID、OpenID、匿名手机号
        this.unionID = response.data?.unionID ?? '';
        this.openID = response.data?.openID ?? '';
        const anonymousPhone = response.data?.extraInfo?.quickLoginAnonymousPhone as string;
        if (anonymousPhone) {
          Logger.info('Succeeded in authentication.', LogTag);
          this.anonymousPhone = anonymousPhone;
          return;
        }
        Logger.info('Succeeded in authentication. AnonymousPhone is empty.', LogTag);
      }).catch((error: BusinessError) => {
        // 以下内容配置好可用的调试证书和client_id后删除，当前为模拟数据
        this.unionID = util.generateRandomUUID();
        this.openID = util.generateRandomUUID();
        this.anonymousPhone = '159******47';
      });
    } catch (error) {
      Logger.info('quick login failed ' + JSON.stringify(error));
    }
  }
}