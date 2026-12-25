import http from '@ohos.net.http';
import { JAMENDO, SK, safeParseJson } from '../common/Constants';
import { Track } from '../models/Track';

class ApiServiceImpl {
  private get backendUrl(): string {
    return AppStorage.get<string>(SK.backendUrl) || 'http://localhost:8000';
  }

  // ── Low-level HTTP ─────────────────────────────────────────────
  private async httpGet(url: string): Promise<Record<string, Object>> {
    const req = http.createHttp();
    try {
      const resp = await req.request(url, {
        method: http.RequestMethod.GET,
        header: { 'Content-Type': 'application/json' },
        connectTimeout: 10000,
        readTimeout: 15000,
      });
      if (resp.responseCode !== 200) {
        throw new Error(`HTTP ${resp.responseCode}`);
      }
      const body = resp.result as string;
      return JSON.parse(body) as Record<string, Object>;
    } finally {
      req.destroy();
    }
  }

  private async httpPost(url: string, body: Record<string, string>): Promise<Record<string, Object>> {
    const req = http.createHttp();
    try {
      const resp = await req.request(url, {
        method: http.RequestMethod.POST,
        header: { 'Content-Type': 'application/json' },
        extraData: JSON.stringify(body),
        connectTimeout: 10000,
        readTimeout: 300000, // 5 min for downloads
      });
      const result = resp.result as string;
      return JSON.parse(result) as Record<string, Object>;
    } finally {
      req.destroy();
    }
  }

  private buildJamendoUrl(endpoint: string, params: Record<string, string>): string {
    const baseParams: Record<string, string> = {
      client_id:   JAMENDO.CLIENT_ID,
      format:      'json',
      audioformat: 'mp31',
      imagesize:   '400',
    };
    const merged = Object.assign({}, baseParams, params);
    const qs = Object.entries(merged).map(([k, v]) => `${k}=${encodeURIComponent(v)}`).join('&');
    return `${JAMENDO.BASE}${endpoint}?${qs}`;
  }

  private parseJamendoTracks(data: Record<string, Object>): Track[] {
    const results = data['results'] as Array<Record<string, Object>>;
    if (!Array.isArray(results)) return [];
    return results.map(j => Track.fromJamendo(j));
  }

  // ── Jamendo ────────────────────────────────────────────────────
  async fetchFeatured(limit: number = 20, offset: number = 0): Promise<Track[]> {
    try {
      const url = this.buildJamendoUrl('/tracks', {
        limit:   limit.toString(),
        offset:  offset.toString(),
        order:   'popularity_week',
        include: 'musicinfo',
      });
      const data = await this.httpGet(url);
      return this.parseJamendoTracks(data);
    } catch (e) {
      console.error('fetchFeatured error:', e);
      return [];
    }
  }

  async fetchNewReleases(limit: number = 20): Promise<Track[]> {
    try {
      const url = this.buildJamendoUrl('/tracks', {
        limit: limit.toString(),
        order: 'releasedate_desc',
      });
      const data = await this.httpGet(url);
      return this.parseJamendoTracks(data);
    } catch (e) {
      return [];
    }
  }

  async fetchByGenre(tag: string, limit: number = 30): Promise<Track[]> {
    try {
      const url = this.buildJamendoUrl('/tracks', {
        limit: limit.toString(),
        tags:  tag,
        order: 'popularity_week',
        include: 'musicinfo',
      });
      const data = await this.httpGet(url);
      return this.parseJamendoTracks(data);
    } catch (e) {
      return [];
    }
  }

  async search(query: string, limit: number = 30): Promise<Track[]> {
    try {
      const url = this.buildJamendoUrl('/tracks', {
        search:  query,
        limit:   limit.toString(),
        order:   'popularity_week',
        include: 'musicinfo',
      });
      const data = await this.httpGet(url);
      return this.parseJamendoTracks(data);
    } catch (e) {
      return [];
    }
  }

  // ── Backend ────────────────────────────────────────────────────
  async checkHealth(): Promise<boolean> {
    try {
      const req = http.createHttp();
      const resp = await req.request(`${this.backendUrl}/health`, {
        method: http.RequestMethod.GET,
        connectTimeout: 5000,
        readTimeout: 5000,
      });
      req.destroy();
      return resp.responseCode === 200;
    } catch {
      return false;
    }
  }

  async getUrlInfo(url: string): Promise<Record<string, Object> | null> {
    try {
      return await this.httpPost(`${this.backendUrl}/info`, { url });
    } catch {
      return null;
    }
  }

  async downloadUrl(url: string): Promise<Record<string, Object>> {
    return this.httpPost(`${this.backendUrl}/download`, { url });
  }

  async getDownloadedTracks(): Promise<Track[]> {
    try {
      const req = http.createHttp();
      const resp = await req.request(`${this.backendUrl}/downloads`, {
        method: http.RequestMethod.GET,
        connectTimeout: 5000,
        readTimeout: 10000,
      });
      req.destroy();
      if (resp.responseCode !== 200) return [];
      const list = JSON.parse(resp.result as string) as Array<Record<string, Object>>;
      return list.map(j => Track.fromDownloadResult(j));
    } catch {
      return [];
    }
  }

  async deleteDownload(trackId: string): Promise<void> {
    const req = http.createHttp();
    try {
      await req.request(`${this.backendUrl}/downloads/${trackId}`, {
        method: http.RequestMethod.DELETE,
      });
    } finally {
      req.destroy();
    }
  }

  streamUrl(trackId: string): string {
    return `${this.backendUrl}/stream/${trackId}`;
  }

  isYouTubeUrl(url: string): boolean {
    return url.includes('youtube.com') || url.includes('youtu.be');
  }

  isSpotifyUrl(url: string): boolean {
    return url.includes('spotify.com');
  }

  isSupportedUrl(url: string): boolean {
    return this.isYouTubeUrl(url) || this.isSpotifyUrl(url);
  }
}

export const ApiService = new ApiServiceImpl();
