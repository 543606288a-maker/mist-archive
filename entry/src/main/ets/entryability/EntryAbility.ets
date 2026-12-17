import { AbilityConstant, ConfigurationConstant, UIAbility, Want } from '@kit.AbilityKit';
import { hilog } from '@kit.PerformanceAnalysisKit';
import { window } from '@kit.ArkUI';
import { SaveRepository } from '../service/SaveRepository';
import { PreferencesSaveStore } from '../service/PreferencesSaveStore';

const DOMAIN = 0x0000;
const TAG = 'MistArchive';

export default class EntryAbility extends UIAbility {
  onCreate(want: Want, launchParam: AbilityConstant.LaunchParam): void {
    this.context.getApplicationContext().setColorMode(ConfigurationConstant.ColorMode.COLOR_MODE_DARK);
    hilog.info(DOMAIN, TAG, '%{public}s', 'EntryAbility onCreate');
  }

  onDestroy(): void {
    hilog.info(DOMAIN, TAG, '%{public}s', 'EntryAbility onDestroy');
  }

  onWindowStageCreate(windowStage: window.WindowStage): void {
    // 在 UI 加载前初始化存档仓库：Preferences 实例在 Ability 生命周期内只创建一次
    this.initRepository().then(() => {
      windowStage.loadContent('pages/Index', (err) => {
        if (err.code) {
          hilog.error(DOMAIN, TAG, 'Failed to load the content. Cause: %{public}s', JSON.stringify(err));
          return;
        }
        hilog.info(DOMAIN, TAG, 'Succeeded in loading the content.');
      });
    }).catch((err: Error) => {
      hilog.error(DOMAIN, TAG, 'Init repository failed: %{public}s', err.message);
      // Preferences 初始化失败时降级为内存存档，保证应用仍可进入
      SaveRepository.getInstance().bindMemory();
      windowStage.loadContent('pages/Index');
    });
  }

  private async initRepository(): Promise<void> {
    const store = await PreferencesSaveStore.open(this.context);
    SaveRepository.getInstance().bind(store);
    hilog.info(DOMAIN, TAG, 'SaveRepository initialized.');
  }

  onWindowStageDestroy(): void {
    hilog.info(DOMAIN, TAG, '%{public}s', 'EntryAbility onWindowStageDestroy');
  }

  onForeground(): void {
    hilog.info(DOMAIN, TAG, '%{public}s', 'EntryAbility onForeground');
  }

  onBackground(): void {
    hilog.info(DOMAIN, TAG, '%{public}s', 'EntryAbility onBackground');
  }
}