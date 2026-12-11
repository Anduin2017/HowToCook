import { common } from '@kit.AbilityKit';
import { preferences } from '@kit.ArkData';
import { window } from '@kit.ArkUI';

const FAVORITES_KEY = 'favorites_v1';
const STEPS_KEY = 'completed_steps_v1';
const DARK_KEY = 'dark_mode_v1';
const RECENT_KEY = 'recent_searches_v1';
const COOKED_KEY = 'cooked_recipes_v1';

export class AppStore {
  private static pref: preferences.Preferences | null = null;
  private static context: common.UIAbilityContext | null = null;

  static init(context: common.UIAbilityContext): void {
    AppStore.context = context;
    AppStore.pref = preferences.getPreferencesSync(context, { name: 'cook_state' });
    const pref = AppStore.pref;
    if (pref === null) {
      return;
    }
    AppStorage.setOrCreate<number[]>('favorites', AppStore.decodeNumbers(pref.getSync(FAVORITES_KEY, '') as string));
    AppStorage.setOrCreate<string[]>('completedSteps', AppStore.decodeStrings(pref.getSync(STEPS_KEY, '') as string));
    AppStorage.setOrCreate<number[]>('cookedRecipes', AppStore.decodeNumbers(pref.getSync(COOKED_KEY, '') as string));
    const storedDark = pref.getSync(DARK_KEY, false) as boolean;
    AppStorage.setOrCreate<boolean>('darkMode', storedDark);
    AppStore.applySystemBars(storedDark);
    AppStorage.setOrCreate<string[]>('recentSearches', AppStore.decodeStrings(pref.getSync(RECENT_KEY, '') as string));
  }

  private static decodeNumbers(value: string): number[] {
    if (!value) {
      return [];
    }
    return value.split(',').filter((part: string) => part.length > 0).map((part: string) => Number(part));
  }

  private static decodeStrings(value: string): string[] {
    if (!value) {
      return [];
    }
    return value.split(',').filter((part: string) => part.length > 0).map((part: string) => decodeURIComponent(part));
  }

  private static persist(key: string, value: string): void {
    if (AppStore.pref === null) {
      return;
    }
    AppStore.pref.putSync(key, value);
    AppStore.pref.flush().catch(() => {
      // The in-memory value remains usable even if disk persistence is unavailable.
    });
  }

  static toggleFavorite(id: number): void {
    const current = AppStorage.get<number[]>('favorites') ?? [];
    const next = current.includes(id)
      ? current.filter((item: number) => item !== id)
      : [id, ...current];
    AppStorage.setOrCreate<number[]>('favorites', next);
    AppStore.persist(FAVORITES_KEY, next.join(','));
  }

  static toggleStep(recipeId: number, blockId: string): void {
    const key = `${recipeId}:${blockId}`;
    const current = AppStorage.get<string[]>('completedSteps') ?? [];
    const next = current.includes(key)
      ? current.filter((item: string) => item !== key)
      : [...current, key];
    AppStorage.setOrCreate<string[]>('completedSteps', next);
    AppStore.persist(STEPS_KEY, next.map((item: string) => encodeURIComponent(item)).join(','));
  }

  static isStepDone(steps: string[], recipeId: number, blockId: string): boolean {
    return steps.includes(`${recipeId}:${blockId}`);
  }

  static markCooked(recipeId: number): void {
    const current = AppStorage.get<number[]>('cookedRecipes') ?? [];
    if (!current.includes(recipeId)) {
      const next = [recipeId, ...current];
      AppStorage.setOrCreate<number[]>('cookedRecipes', next);
      AppStore.persist(COOKED_KEY, next.join(','));
    }
  }

  static setDark(dark: boolean): void {
    AppStorage.setOrCreate<boolean>('darkMode', dark);
    AppStore.applySystemBars(dark);
    if (AppStore.pref !== null) {
      AppStore.pref.putSync(DARK_KEY, dark);
      AppStore.pref.flush().catch(() => {});
    }
  }

  static addRecentSearch(query: string): void {
    const clean = query.trim();
    if (!clean) {
      return;
    }
    const current = AppStorage.get<string[]>('recentSearches') ?? [];
    const next = [clean, ...current.filter((item: string) => item !== clean)].slice(0, 8);
    AppStorage.setOrCreate<string[]>('recentSearches', next);
    AppStore.persist(RECENT_KEY, next.map((item: string) => encodeURIComponent(item)).join(','));
  }

  static clearRecentSearches(): void {
    AppStorage.setOrCreate<string[]>('recentSearches', []);
    AppStore.persist(RECENT_KEY, '');
  }

  static clearRecipeSteps(recipeId: number): void {
    const prefix = `${recipeId}:`;
    const current = AppStorage.get<string[]>('completedSteps') ?? [];
    const next = current.filter((item: string) => !item.startsWith(prefix));
    AppStorage.setOrCreate<string[]>('completedSteps', next);
    AppStore.persist(STEPS_KEY, next.map((item: string) => encodeURIComponent(item)).join(','));
  }

  static clearSteps(): void {
    AppStorage.setOrCreate<string[]>('completedSteps', []);
    AppStore.persist(STEPS_KEY, '');
  }

  static async applySystemBars(dark: boolean): Promise<void> {
    if (AppStore.context === null) {
      return;
    }
    try {
      const mainWindow = await window.getLastWindow(AppStore.context);
      const properties: window.SystemBarProperties = {
        statusBarContentColor: dark ? '#F2EFE6' : '#252822',
        navigationBarContentColor: dark ? '#F2EFE6' : '#252822'
      };
      await mainWindow.setWindowSystemBarProperties(properties);
    } catch (error) {
      // System bar styling is optional on 2-in-1 and preview environments.
    }
  }

  static async openExternal(url: string): Promise<void> {
    if (AppStore.context === null) {
      return;
    }
    await AppStore.context.startAbility({
      action: 'ohos.want.action.viewData',
      uri: url
    });
  }
}
