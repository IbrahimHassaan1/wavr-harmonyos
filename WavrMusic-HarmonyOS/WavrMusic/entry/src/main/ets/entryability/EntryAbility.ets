import UIAbility from '@ohos.app.ability.UIAbility';
import hilog from '@ohos.hilog';
import window from '@ohos.window';
import Want from '@ohos.app.ability.Want';
import AbilityConstant from '@ohos.app.ability.AbilityConstant';
import { PlayerService } from '../services/PlayerService';
import { StorageService } from '../services/StorageService';
import { DownloadService } from '../services/DownloadService';
import { SK } from '../common/Constants';

export default class EntryAbility extends UIAbility {
  async onCreate(want: Want, launchParam: AbilityConstant.LaunchParam): Promise<void> {
    hilog.info(0x0000, 'Wavr', 'onCreate');

    // Init AppStorage defaults
    AppStorage.setOrCreate<string>(SK.currentTrackJson, '');
    AppStorage.setOrCreate<boolean>(SK.isPlaying, false);
    AppStorage.setOrCreate<number>(SK.progressRatio, 0);
    AppStorage.setOrCreate<string>(SK.positionStr, '0:00');
    AppStorage.setOrCreate<string>(SK.durationStr, '0:00');
    AppStorage.setOrCreate<string>(SK.queueJson, '[]');
    AppStorage.setOrCreate<number>(SK.queueIndex, 0);
    AppStorage.setOrCreate<string>(SK.likedJson, '[]');
    AppStorage.setOrCreate<string>(SK.recentJson, '[]');
    AppStorage.setOrCreate<string>(SK.playlistsJson, '[]');
    AppStorage.setOrCreate<string>(SK.backendUrl, 'http://localhost:8000');
    AppStorage.setOrCreate<boolean>(SK.backendAvailable, false);
    AppStorage.setOrCreate<boolean>(SK.shuffle, false);
    AppStorage.setOrCreate<number>(SK.repeatMode, 0);
    AppStorage.setOrCreate<number>(SK.volume, 0.8);
    AppStorage.setOrCreate<string>(SK.downloadTasksJson, '[]');
    AppStorage.setOrCreate<string>(SK.downloadedJson, '[]');

    // Load persisted data
    await StorageService.init(this.context);
    await StorageService.loadAll();

    // Ensure default playlists exist
    StorageService.ensureDefaults();

    // Init player
    await PlayerService.init();

    // Check backend availability in background
    DownloadService.checkBackend();

    // Handle share intent (YouTube / Spotify link shared from other apps)
    if (want.action === 'ohos.want.action.sendData') {
      const sharedText = want.parameters?.['ohos.extra.TEXT'] as string;
      if (sharedText && (sharedText.includes('youtube') || sharedText.includes('spotify'))) {
        AppStorage.set<string>('pendingShareUrl', sharedText);
      }
    }
  }

  onDestroy(): void {
    hilog.info(0x0000, 'Wavr', 'onDestroy');
    PlayerService.release();
  }

  onWindowStageCreate(windowStage: window.WindowStage): void {
    hilog.info(0x0000, 'Wavr', 'onWindowStageCreate');

    windowStage.loadContent('pages/Index', (err) => {
      if (err.code) {
        hilog.error(0x0000, 'Wavr', 'loadContent failed: %{public}s', JSON.stringify(err));
        return;
      }
      hilog.info(0x0000, 'Wavr', 'loadContent success');
    });

    // Set status bar to dark/light
    windowStage.getMainWindow().then((win) => {
      win.setWindowSystemBarProperties({
        statusBarColor: '#FF080808',
        statusBarContentColor: '#FFF2F2F2',
        navigationBarColor: '#FF080808',
        navigationBarContentColor: '#FFF2F2F2',
      });
    });
  }

  onWindowStageDestroy(): void {
    hilog.info(0x0000, 'Wavr', 'onWindowStageDestroy');
  }

  onForeground(): void {
    hilog.info(0x0000, 'Wavr', 'onForeground');
  }

  onBackground(): void {
    hilog.info(0x0000, 'Wavr', 'onBackground');
  }
}
