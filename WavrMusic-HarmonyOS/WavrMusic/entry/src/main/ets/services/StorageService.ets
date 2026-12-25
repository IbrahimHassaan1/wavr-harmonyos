import preferences from '@ohos.data.preferences';
import common from '@ohos.app.ability.common';
import { SK, safeParseJson } from '../common/Constants';
import { Track, Playlist } from '../models/Track';

let prefs: preferences.Preferences | null = null;

export class StorageService {
  static async init(context: common.UIAbilityContext): Promise<void> {
    prefs = await preferences.getPreferences(context, 'wavr_prefs');
  }

  // ── Liked ──────────────────────────────────────────────────────
  static getLikedIds(): string[] {
    const json = AppStorage.get<string>(SK.likedJson) || '[]';
    return safeParseJson<string[]>(json, []);
  }

  static isLiked(trackId: string): boolean {
    return StorageService.getLikedIds().includes(trackId);
  }

  static async toggleLike(track: Track): Promise<void> {
    let ids = StorageService.getLikedIds();
    if (ids.includes(track.id)) {
      ids = ids.filter(id => id !== track.id);
    } else {
      ids.unshift(track.id);
    }
    const json = JSON.stringify(ids);
    AppStorage.set<string>(SK.likedJson, json);
    await StorageService.save(SK.likedJson, json);

    // Also update liked playlist
    StorageService.syncLikedPlaylist(track, ids.includes(track.id));
  }

  private static syncLikedPlaylist(track: Track, add: boolean): void {
    const playlists = StorageService.getPlaylists();
    const liked = playlists.find(p => p.id === 'liked');
    if (!liked) return;
    if (add) {
      if (!liked.tracks.find(t => t.id === track.id)) {
        liked.tracks.unshift(track);
      }
    } else {
      liked.tracks = liked.tracks.filter(t => t.id !== track.id);
    }
    StorageService.savePlaylists(playlists);
  }

  // ── Recent ─────────────────────────────────────────────────────
  static getRecent(): Track[] {
    const json = AppStorage.get<string>(SK.recentJson) || '[]';
    const arr = safeParseJson<Record<string, Object>[]>(json, []);
    return arr.map(j => Track.fromJson(j));
  }

  static async addRecent(track: Track): Promise<void> {
    let recent = StorageService.getRecent();
    recent = recent.filter(t => t.id !== track.id);
    recent.unshift(track);
    recent = recent.slice(0, 20);
    const json = JSON.stringify(recent.map(t => t.toJson()));
    AppStorage.set<string>(SK.recentJson, json);
    await StorageService.save(SK.recentJson, json);
  }

  // ── Playlists ──────────────────────────────────────────────────
  static getPlaylists(): Playlist[] {
    const json = AppStorage.get<string>(SK.playlistsJson) || '[]';
    const arr = safeParseJson<Record<string, Object>[]>(json, []);
    return arr.map(j => Playlist.fromJson(j));
  }

  static savePlaylists(playlists: Playlist[]): void {
    const json = JSON.stringify(playlists.map(p => p.toJson()));
    AppStorage.set<string>(SK.playlistsJson, json);
    StorageService.save(SK.playlistsJson, json);
  }

  static createPlaylist(name: string, emoji: string = '🎵'): Playlist {
    const p = new Playlist();
    p.id    = `pl_${Date.now()}`;
    p.name  = name;
    p.emoji = emoji;
    const playlists = StorageService.getPlaylists();
    playlists.push(p);
    StorageService.savePlaylists(playlists);
    return p;
  }

  static deletePlaylist(id: string): void {
    if (id === 'liked') return;
    const playlists = StorageService.getPlaylists().filter(p => p.id !== id);
    StorageService.savePlaylists(playlists);
  }

  static addTrackToPlaylist(playlistId: string, track: Track): void {
    const playlists = StorageService.getPlaylists();
    const pl = playlists.find(p => p.id === playlistId);
    if (pl && !pl.tracks.find(t => t.id === track.id)) {
      pl.tracks.push(track);
      StorageService.savePlaylists(playlists);
    }
  }

  static removeTrackFromPlaylist(playlistId: string, trackId: string): void {
    const playlists = StorageService.getPlaylists();
    const pl = playlists.find(p => p.id === playlistId);
    if (pl) {
      pl.tracks = pl.tracks.filter(t => t.id !== trackId);
      StorageService.savePlaylists(playlists);
    }
  }

  // ── Backend ────────────────────────────────────────────────────
  static getBackendUrl(): string {
    return AppStorage.get<string>(SK.backendUrl) || 'http://localhost:8000';
  }

  static async setBackendUrl(url: string): Promise<void> {
    AppStorage.set<string>(SK.backendUrl, url);
    await StorageService.save(SK.backendUrl, url);
  }

  // ── Preferences low-level ──────────────────────────────────────
  static async save(key: string, value: string): Promise<void> {
    if (!prefs) return;
    await prefs.put(key, value);
    await prefs.flush();
  }

  static async loadAll(): Promise<void> {
    if (!prefs) return;
    const keys = [
      SK.likedJson, SK.recentJson, SK.playlistsJson,
      SK.backendUrl, SK.shuffle, SK.repeatMode
    ];
    for (const key of keys) {
      const val = await prefs.get(key, '');
      if (val !== '' && val !== undefined) {
        if (typeof val === 'string') {
          AppStorage.set<string>(key, val as string);
        } else if (typeof val === 'boolean') {
          AppStorage.set<boolean>(key, val as boolean);
        } else if (typeof val === 'number') {
          AppStorage.set<number>(key, val as number);
        }
      }
    }
  }

  // ── Default data ───────────────────────────────────────────────
  static ensureDefaults(): void {
    const playlists = StorageService.getPlaylists();
    if (playlists.length === 0) {
      const liked  = new Playlist(); liked.id  = 'liked';  liked.name = 'Liked Songs'; liked.emoji = '❤️';
      const chill  = new Playlist(); chill.id  = 'chill';  chill.name = 'Chill Vibes'; chill.emoji = '🌊';
      const focus  = new Playlist(); focus.id  = 'focus';  focus.name = 'Deep Focus';  focus.emoji = '🎯';
      StorageService.savePlaylists([liked, chill, focus]);
    }
  }
}
