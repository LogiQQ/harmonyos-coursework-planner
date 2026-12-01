import { ConfigurationConstant, UIAbility } from '@kit.AbilityKit';
import { window } from '@kit.ArkUI';
import { hilog } from '@kit.PerformanceAnalysisKit';

export default class EntryAbility extends UIAbility {
  onWindowStageCreate(stage: window.WindowStage): void {
    try {
      this.context.getApplicationContext().setColorMode(ConfigurationConstant.ColorMode.COLOR_MODE_LIGHT);
    } catch (error) {
      hilog.warn(0x1234, 'CourseList', '无法设置窗口颜色模式 %{public}d', error.code ?? -1);
    }
    stage.loadContent('pages/Index', (error) => {
      if (error.code) {
        hilog.error(0x1234, 'CourseList', '页面加载失败 %{public}d', error.code);
      }
    });
  }
}
