import media from '@ohos.multimedia.media';
import { SK, formatMs } from '../common/Constants';
import { Track } from '../models/Track';
import { StorageService } from './StorageService';

export enum RepeatMode {
  OFF = 0,
  ALL = 1,
  ONE = 2,
}

class PlayerServiceImpl {
  private avPlayer: media.AVPlayer | null = null;
  private _initialized: boolean = false;

  // ── Init ───────────────────────────────────────────────────────
  async init(): Promise<void> {
    if (this._initialized) return;
    try {
      this.avPlayer = await media.createAVPlayer();
      this._attachEvents();
      this._initialized = true;
    } catch (e) {
      console.error('PlayerService init error:', JSON.stringify(e));
    }
  }

  private _attachEvents(): void {
    if (!this.avPlayer) return;

    this.avPlayer.on('stateChange', (state: string) => {
      if (state === 'playing') {
        AppStorage.set<boolean>(SK.isPlaying, true);
      } else if (state === 'paused' || state === 'stopped' || state === 'completed') {
        AppStorage.set<boolean>(SK.isPlaying, false);
        if (state === 'completed') {
          this._onComplete();
        }
      }
    });

    this.avPlayer.on('timeUpdate', (time: number) => {
      const dur = this.avPlayer?.duration ?? 0;
      const ratio = dur > 0 ? time / dur : 0;
      AppStorage.set<number>(SK.progressRatio, ratio);
      AppStorage.set<string>(SK.positionStr, formatMs(time));
    });

    this.avPlayer.on('durationUpdate', (dur: number) => {
      AppStorage.set<string>(SK.durationStr, formatMs(dur));
    });

    this.avPlayer.on('error', (err: BusinessError) => {
      console.error('AVPlayer error:', err.code, err.message);
      AppStorage.set<boolean>(SK.isPlaying, false);
    });
  }

  // ── Play Track ─────────────────────────────────────────────────
  async playTrack(track: Track, queue?: Track[], index?: number): Promise<void> {
    if (!this._initialized) await this.init();
    if (!this.avPlayer) return;

    // Update queue
    if (queue) {
      AppStorage.set<string>(SK.queueJson, JSON.stringify(queue.map(t => t.toJson())));
      AppStorage.set<number>(SK.queueIndex, index ?? 0);
    } else {
      const currentQueue = this.getQueue();
      if (!currentQueue.find(t => t.id === track.id)) {
        AppStorage.set<string>(SK.queueJson, JSON.stringify([track.toJson()]));
        AppStorage.set<number>(SK.queueIndex, 0);
      }
    }

    // Store current track
    AppStorage.set<string>(SK.currentTrackJson, JSON.stringify(track.toJson()));
    AppStorage.set<string>(SK.positionStr, '0:00');
    AppStorage.set<number>(SK.progressRatio, 0);

    // Save to recent
    await StorageService.addRecent(track);

    // Load and play
    try {
      await this.avPlayer.reset();
      const url = track.playableUrl;
      if (!url) { console.error('No playable URL for track'); return; }
      this.avPlayer.url = url;
      await this.avPlayer.prepare();
      await this.avPlayer.play();
    } catch (e) {
      console.error('playTrack error:', JSON.stringify(e));
    }
  }

  // ── Controls ───────────────────────────────────────────────────
  async togglePlay(): Promise<void> {
    if (!this.avPlayer) return;
    const playing = AppStorage.get<boolean>(SK.isPlaying) ?? false;
    try {
      if (playing) {
        await this.avPlayer.pause();
      } else {
        await this.avPlayer.play();
      }
    } catch (e) {
      console.error('togglePlay error:', JSON.stringify(e));
    }
  }

  async next(): Promise<void> {
    const queue = this.getQueue();
    if (!queue.length) return;
    let idx = AppStorage.get<number>(SK.queueIndex) ?? 0;
    const shuffle = AppStorage.get<boolean>(SK.shuffle) ?? false;
    const repeat = AppStorage.get<number>(SK.repeatMode) ?? RepeatMode.OFF;

    if (shuffle) {
      idx = Math.floor(Math.random() * queue.length);
    } else {
      idx++;
      if (idx >= queue.length) {
        if (repeat === RepeatMode.ALL) idx = 0;
        else return;
      }
    }
    AppStorage.set<number>(SK.queueIndex, idx);
    await this.playTrack(queue[idx]);
  }

  async previous(): Promise<void> {
    const pos = this.avPlayer?.currentTime ?? 0;
    if (pos > 3000) {
      await this.avPlayer?.seek(0);
      return;
    }
    const queue = this.getQueue();
    if (!queue.length) return;
    let idx = (AppStorage.get<number>(SK.queueIndex) ?? 0) - 1;
    if (idx < 0) idx = queue.length - 1;
    AppStorage.set<number>(SK.queueIndex, idx);
    await this.playTrack(queue[idx]);
  }

  async seekTo(ratio: number): Promise<void> {
    if (!this.avPlayer) return;
    const dur = this.avPlayer.duration ?? 0;
    const ms = Math.round(dur * ratio);
    await this.avPlayer.seek(ms);
  }

  async setVolume(volume: number): Promise<void> {
    if (!this.avPlayer) return;
    this.avPlayer.volume = Math.max(0, Math.min(1, volume));
    AppStorage.set<number>(SK.volume, volume);
  }

  toggleShuffle(): void {
    const current = AppStorage.get<boolean>(SK.shuffle) ?? false;
    AppStorage.set<boolean>(SK.shuffle, !current);
  }

  cycleRepeat(): void {
    const current = AppStorage.get<number>(SK.repeatMode) ?? 0;
    AppStorage.set<number>(SK.repeatMode, (current + 1) % 3);
  }

  // ── State getters ──────────────────────────────────────────────
  getCurrentTrack(): Track | null {
    const json = AppStorage.get<string>(SK.currentTrackJson) || '';
    if (!json) return null;
    try {
      const obj = JSON.parse(json) as Record<string, Object>;
      return Track.fromJson(obj);
    } catch {
      return null;
    }
  }

  getQueue(): Track[] {
    const json = AppStorage.get<string>(SK.queueJson) || '[]';
    try {
      const arr = JSON.parse(json) as Array<Record<string, Object>>;
      return arr.map(j => Track.fromJson(j));
    } catch {
      return [];
    }
  }

  get isPlaying(): boolean {
    return AppStorage.get<boolean>(SK.isPlaying) ?? false;
  }

  get currentTime(): number {
    return this.avPlayer?.currentTime ?? 0;
  }

  get duration(): number {
    return this.avPlayer?.duration ?? 0;
  }

  // ── Internal ───────────────────────────────────────────────────
  private _onComplete(): void {
    const repeat = AppStorage.get<number>(SK.repeatMode) ?? RepeatMode.OFF;
    if (repeat === RepeatMode.ONE) {
      this.avPlayer?.seek(0);
      this.avPlayer?.play();
    } else {
      this.next();
    }
  }

  async release(): Promise<void> {
    await this.avPlayer?.release();
    this.avPlayer = null;
    this._initialized = false;
  }
}

export const PlayerService = new PlayerServiceImpl();

// BusinessError type for catch blocks
interface BusinessError {
  code: number;
  message: string;
}
