import { AbilityConstant, UIAbility, Want } from '@kit.AbilityKit';
import { font, window } from '@kit.ArkUI';
import { AppStore } from '../utils/Store';

export default class EntryAbility extends UIAbility {
  onCreate(want: Want, launchParam: AbilityConstant.LaunchParam): void {
    AppStore.init(this.context);
    font.registerFont({
      familyName: 'Cook Serif',
      familySrc: $rawfile('fonts/recipe-serif.otf')
    });
  }

  onDestroy(): void {
  }

  onWindowStageCreate(windowStage: window.WindowStage): void {
    windowStage.loadContent('pages/Index', (err) => {
      if (err.code) {
        console.error(`Failed to load content: ${JSON.stringify(err)}`);
      } else {
        AppStore.applySystemBars(AppStorage.get<boolean>('darkMode') ?? false);
      }
    });
  }

  onWindowStageDestroy(): void {
  }

  onForeground(): void {
  }

  onBackground(): void {
  }
}
