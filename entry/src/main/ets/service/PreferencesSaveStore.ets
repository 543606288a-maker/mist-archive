import { common } from '@kit.AbilityKit';
import { preferences } from '@kit.ArkData';
import { SaveStore } from './SaveStore';

const STORE_NAME: string = 'mist_archive_store';
const SAVE_KEY: string = 'save_slot_main';

/** 基于 HarmonyOS Preferences 的持久化实现 */
export class PreferencesSaveStore implements SaveStore {
  private pref: preferences.Preferences;

  constructor(pref: preferences.Preferences) {
    this.pref = pref;
  }

  async loadRaw(): Promise<string> {
    const value = await this.pref.get(SAVE_KEY, '');
    if (typeof value === 'string') {
      return value as string;
    }
    return '';
  }

  async saveRaw(value: string): Promise<void> {
    await this.pref.put(SAVE_KEY, value);
    await this.pref.flush();
  }

  async remove(): Promise<void> {
    await this.pref.delete(SAVE_KEY);
    await this.pref.flush();
  }

  /** 由 EntryAbility 在加载页面前调用，确保实例可用 */
  static async open(context: common.UIAbilityContext): Promise<PreferencesSaveStore> {
    const pref: preferences.Preferences = await preferences.getPreferences(context, STORE_NAME);
    return new PreferencesSaveStore(pref);
  }
}