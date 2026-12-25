import { SK, safeParseJson } from '../common/Constants';
import { Track, DownloadTask, DownloadStatus } from '../models/Track';
import { ApiService } from './ApiService';

class DownloadServiceImpl {
  // ── Backend availability ───────────────────────────────────────
  async checkBackend(): Promise<void> {
    const ok = await ApiService.checkHealth();
    AppStorage.set<boolean>(SK.backendAvailable, ok);
    if (ok) {
      await this.refreshDownloaded();
    }
  }

  get isBackendAvailable(): boolean {
    return AppStorage.get<boolean>(SK.backendAvailable) ?? false;
  }

  // ── Tasks ──────────────────────────────────────────────────────
  getTasks(): DownloadTask[] {
    const json = AppStorage.get<string>(SK.downloadTasksJson) || '[]';
    const arr = safeParseJson<Record<string, Object>[]>(json, []);
    return arr.map(j => DownloadTask.fromJson(j));
  }

  private saveTasks(tasks: DownloadTask[]): void {
    AppStorage.set<string>(SK.downloadTasksJson, JSON.stringify(tasks.map(t => t.toJson())));
  }

  private updateTask(task: DownloadTask): void {
    const tasks = this.getTasks();
    const idx = tasks.findIndex(t => t.id === task.id);
    if (idx >= 0) {
      tasks[idx] = task;
    } else {
      tasks.unshift(task);
    }
    this.saveTasks(tasks);
  }

  // ── Download ───────────────────────────────────────────────────
  async startDownload(url: string, title?: string): Promise<DownloadTask | null> {
    if (!this.isBackendAvailable) return null;
    if (!ApiService.isSupportedUrl(url)) return null;

    const task = new DownloadTask();
    task.id     = `dl_${Date.now()}`;
    task.url    = url;
    task.title  = title || this.extractTitle(url);
    task.status = DownloadStatus.QUEUED;

    const tasks = this.getTasks();
    tasks.unshift(task);
    this.saveTasks(tasks);

    // Execute async
    this.executeDownload(task);
    return task;
  }

  private async executeDownload(task: DownloadTask): Promise<void> {
    task.status   = DownloadStatus.DOWNLOADING;
    task.progress = 0.1;
    this.updateTask(task);

    try {
      const result = await ApiService.downloadUrl(task.url);
      task.status          = DownloadStatus.PROCESSING;
      task.progress        = 0.9;
      this.updateTask(task);

      const track = Track.fromDownloadResult(result);
      task.resultTrackJson = JSON.stringify(track.toJson());
      task.status          = DownloadStatus.DONE;
      task.progress        = 1.0;
      this.updateTask(task);

      await this.refreshDownloaded();
    } catch (e) {
      task.status = DownloadStatus.FAILED;
      task.error  = String(e);
      this.updateTask(task);
    }
  }

  async retryTask(taskId: string): Promise<void> {
    const tasks = this.getTasks();
    const task = tasks.find(t => t.id === taskId);
    if (!task) return;
    task.status   = DownloadStatus.QUEUED;
    task.progress = 0;
    task.error    = '';
    this.updateTask(task);
    this.executeDownload(task);
  }

  removeTask(taskId: string): void {
    const tasks = this.getTasks().filter(t => t.id !== taskId);
    this.saveTasks(tasks);
  }

  // ── Downloaded tracks (on backend) ────────────────────────────
  getDownloadedTracks(): Track[] {
    const json = AppStorage.get<string>(SK.downloadedJson) || '[]';
    const arr = safeParseJson<Record<string, Object>[]>(json, []);
    return arr.map(j => Track.fromJson(j));
  }

  async refreshDownloaded(): Promise<void> {
    const tracks = await ApiService.getDownloadedTracks();
    AppStorage.set<string>(
      SK.downloadedJson,
      JSON.stringify(tracks.map(t => t.toJson()))
    );
  }

  async deleteDownloaded(track: Track): Promise<void> {
    const cleanId = track.id.replace('/stream/', '');
    await ApiService.deleteDownload(cleanId);
    await this.refreshDownloaded();
  }

  // ── Helpers ────────────────────────────────────────────────────
  private extractTitle(url: string): string {
    if (ApiService.isSpotifyUrl(url)) return 'Spotify Track';
    if (ApiService.isYouTubeUrl(url)) return 'YouTube Track';
    return url;
  }

  get activeCount(): number {
    return this.getTasks().filter(t => t.status === DownloadStatus.DOWNLOADING).length;
  }
}

export const DownloadService = new DownloadServiceImpl();
