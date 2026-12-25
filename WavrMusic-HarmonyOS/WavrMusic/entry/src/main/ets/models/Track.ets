import { formatDuration } from '../common/Constants';

export enum TrackSource {
  JAMENDO  = 'jamendo',
  YOUTUBE  = 'youtube',
  SPOTIFY  = 'spotify',
  LOCAL    = 'local',
}

export class Track {
  id: string = '';
  name: string = '';
  artist: string = '';
  album: string = '';
  imageUrl: string = '';
  audioUrl: string = '';
  localPath: string = '';
  durationSeconds: number = 0;
  source: TrackSource = TrackSource.JAMENDO;

  get playableUrl(): string {
    return this.localPath || this.audioUrl;
  }

  get durationFormatted(): string {
    return formatDuration(this.durationSeconds);
  }

  get isDownloaded(): boolean {
    return this.localPath.length > 0;
  }

  static fromJamendo(json: Record<string, Object>): Track {
    const t = new Track();
    t.id       = `jamendo_${json['id'] as string}`;
    t.name     = (json['name'] as string) || '';
    t.artist   = (json['artist_name'] as string) || '';
    t.album    = (json['album_name'] as string) || '';
    t.imageUrl = (json['image'] as string) || '';
    t.audioUrl = (json['audio'] as string) || '';
    t.durationSeconds = Number(json['duration']) || 0;
    t.source   = TrackSource.JAMENDO;
    return t;
  }

  static fromDownloadResult(json: Record<string, Object>): Track {
    const t = new Track();
    t.id       = (json['id'] as string) || '';
    t.name     = (json['title'] as string) || 'Unknown';
    t.artist   = (json['artist'] as string) || 'Unknown';
    t.album    = (json['album'] as string) || '';
    t.imageUrl = (json['thumbnail'] as string) || '';
    t.audioUrl = (json['file_path'] as string) || '';
    t.durationSeconds = Number(json['duration']) || 0;
    t.source   = (json['source'] as string) === 'spotify'
      ? TrackSource.SPOTIFY
      : TrackSource.YOUTUBE;
    return t;
  }

  static fromJson(json: Record<string, Object>): Track {
    const t = new Track();
    t.id              = (json['id'] as string) || '';
    t.name            = (json['name'] as string) || '';
    t.artist          = (json['artist'] as string) || '';
    t.album           = (json['album'] as string) || '';
    t.imageUrl        = (json['imageUrl'] as string) || '';
    t.audioUrl        = (json['audioUrl'] as string) || '';
    t.localPath       = (json['localPath'] as string) || '';
    t.durationSeconds = Number(json['durationSeconds']) || 0;
    t.source          = (json['source'] as TrackSource) || TrackSource.JAMENDO;
    return t;
  }

  toJson(): Record<string, Object> {
    return {
      id: this.id,
      name: this.name,
      artist: this.artist,
      album: this.album,
      imageUrl: this.imageUrl,
      audioUrl: this.audioUrl,
      localPath: this.localPath,
      durationSeconds: this.durationSeconds,
      source: this.source,
    };
  }
}

export class Playlist {
  id: string = '';
  name: string = '';
  emoji: string = '🎵';
  tracks: Track[] = [];
  createdAt: number = Date.now();

  static fromJson(json: Record<string, Object>): Playlist {
    const p = new Playlist();
    p.id        = (json['id'] as string) || '';
    p.name      = (json['name'] as string) || '';
    p.emoji     = (json['emoji'] as string) || '🎵';
    p.createdAt = Number(json['createdAt']) || Date.now();
    const tracksRaw = json['tracks'] as Array<Record<string, Object>>;
    p.tracks    = Array.isArray(tracksRaw)
      ? tracksRaw.map(t => Track.fromJson(t))
      : [];
    return p;
  }

  toJson(): Record<string, Object> {
    return {
      id: this.id,
      name: this.name,
      emoji: this.emoji,
      createdAt: this.createdAt,
      tracks: this.tracks.map(t => t.toJson()),
    };
  }
}

export class DownloadTask {
  id: string = '';
  url: string = '';
  title: string = '';
  status: DownloadStatus = DownloadStatus.QUEUED;
  progress: number = 0;
  error: string = '';
  resultTrackJson: string = '';

  toJson(): Record<string, Object> {
    return {
      id: this.id,
      url: this.url,
      title: this.title,
      status: this.status,
      progress: this.progress,
      error: this.error,
      resultTrackJson: this.resultTrackJson,
    };
  }

  static fromJson(json: Record<string, Object>): DownloadTask {
    const t = new DownloadTask();
    t.id              = (json['id'] as string) || '';
    t.url             = (json['url'] as string) || '';
    t.title           = (json['title'] as string) || '';
    t.status          = (json['status'] as DownloadStatus) || DownloadStatus.QUEUED;
    t.progress        = Number(json['progress']) || 0;
    t.error           = (json['error'] as string) || '';
    t.resultTrackJson = (json['resultTrackJson'] as string) || '';
    return t;
  }
}

export enum DownloadStatus {
  QUEUED      = 'queued',
  DOWNLOADING = 'downloading',
  PROCESSING  = 'processing',
  DONE        = 'done',
  FAILED      = 'failed',
}
