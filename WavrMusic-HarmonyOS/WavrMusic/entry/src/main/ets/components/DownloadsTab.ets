import { C, SK } from '../common/Constants';
import { Track, DownloadTask, DownloadStatus } from '../models/Track';
import { DownloadService } from '../services/DownloadService';
import { TrackRow } from '../components/TrackRow';
import { PlayerService } from '../services/PlayerService';
import promptAction from '@ohos.promptAction';

@Component
export struct DownloadsTab {
  @State activeTab: number = 0;
  @StorageLink(SK.downloadTasksJson) downloadTasksJson: string = '[]';
  @StorageLink(SK.downloadedJson) downloadedJson: string = '[]';
  @StorageLink(SK.backendAvailable) backendAvailable: boolean = false;

  private get tasks(): DownloadTask[] {
    try {
      const arr = JSON.parse(this.downloadTasksJson) as Record<string, Object>[];
      return arr.map(j => DownloadTask.fromJson(j)).filter(t => t.status !== DownloadStatus.DONE);
    } catch { return []; }
  }

  private get downloadedTracks(): Track[] {
    try {
      const arr = JSON.parse(this.downloadedJson) as Record<string, Object>[];
      return arr.map(j => Track.fromJson(j));
    } catch { return []; }
  }

  aboutToAppear(): void {
    DownloadService.checkBackend();
  }

  private statusLabel(s: DownloadStatus): string {
    switch (s) {
      case DownloadStatus.QUEUED:      return 'Waiting...';
      case DownloadStatus.DOWNLOADING: return 'Downloading...';
      case DownloadStatus.PROCESSING:  return 'Processing audio...';
      case DownloadStatus.FAILED:      return 'Failed — tap ↻ to retry';
      default: return '';
    }
  }

  build() {
    Column() {
      // ── Header ────────────────────────────────────────────────
      Row() {
        Text('Downloads')
          .fontSize(26)
          .fontWeight(FontWeight.ExtraBold)
          .fontColor(C.t1)
          .layoutWeight(1)

        // Backend status pill
        Row({ space: 5 }) {
          Column()
            .width(7)
            .height(7)
            .borderRadius(4)
            .backgroundColor(this.backendAvailable ? C.green : C.crimson)
          Text(this.backendAvailable ? 'Online' : 'Offline')
            .fontSize(11)
            .fontWeight(FontWeight.SemiBold)
            .fontColor(this.backendAvailable ? C.green : C.crimson)
        }
        .padding({ left: 10, right: 10, top: 6, bottom: 6 })
        .backgroundColor(this.backendAvailable ? '#0F1DB954' : C.crimsonSoft)
        .borderRadius(20)
        .border({ width: 1, color: this.backendAvailable ? `${C.green}40` : `${C.crimson}40` })

        Button({ type: ButtonType.Circle }) {
          Image($r('sys.media.ohos_ic_public_refresh'))
            .width(18).height(18).fillColor(C.t3)
        }
        .width(32).height(32)
        .backgroundColor(Color.Transparent)
        .margin({ left: 8 })
        .onClick(() => DownloadService.checkBackend())
      }
      .width('100%')
      .padding({ top: 50, left: 16, right: 16, bottom: 8 })

      // Offline banner
      if (!this.backendAvailable) {
        Row({ space: 8 }) {
          Image($r('sys.media.ohos_ic_public_warning'))
            .width(18).height(18).fillColor(C.crimson)
          Text('Start the Wavr server to enable downloads')
            .fontSize(12).fontColor(C.t2).layoutWeight(1)
          Text('Setup')
            .fontSize(12).fontWeight(FontWeight.Bold).fontColor(C.crimson)
            .onClick(() => {
              promptAction.showDialog({
                title: 'Server Setup',
                message: '1. Install Python 3.10+\n2. pip install -r requirements.txt\n3. python server.py\n4. Set server URL in Settings tab',
                buttons: [{ text: 'Got it', color: C.crimson }]
              });
            })
        }
        .width('100%')
        .padding({ left: 14, right: 14, top: 10, bottom: 10 })
        .backgroundColor(C.crimsonSoft)
        .borderRadius(10)
        .border({ width: 1, color: `${C.crimson}25` })
        .margin({ left: 16, right: 16, bottom: 8 })
      }

      // ── Tab bar ───────────────────────────────────────────────
      Row() {
        ForEach(
          [
            { label: `Queue (${this.tasks.length})` },
            { label: `Saved (${this.downloadedTracks.length})` },
          ],
          (item: { label: string }, i: number) => {
            Column() {
              Text(item.label)
                .fontSize(13)
                .fontWeight(this.activeTab === i ? FontWeight.Bold : FontWeight.Medium)
                .fontColor(this.activeTab === i ? C.t1 : C.t3)
                .padding({ left: 14, right: 14, top: 8, bottom: 8 })
            }
            .layoutWeight(1)
            .backgroundColor(this.activeTab === i ? C.crimson : Color.Transparent)
            .borderRadius(8)
            .onClick(() => { this.activeTab = i; })
          }
        )
      }
      .width('100%')
      .height(40)
      .backgroundColor(C.bg2)
      .borderRadius(10)
      .padding(4)
      .margin({ left: 16, right: 16, bottom: 4 })

      // ── Queue tab ─────────────────────────────────────────────
      if (this.activeTab === 0) {
        if (this.tasks.length === 0) {
          Column({ space: 16 }) {
            Column() {
              Image($r('sys.media.ohos_ic_public_download'))
                .width(34).height(34).fillColor(C.crimson)
            }
            .width(72).height(72)
            .backgroundColor(C.crimsonSoft)
            .borderRadius(36)
            .justifyContent(FlexAlign.Center)
            .alignItems(HorizontalAlign.Center)

            Text('No active downloads')
              .fontSize(16).fontWeight(FontWeight.Bold).fontColor(C.t1)
            Text('Paste a YouTube or Spotify link in Search')
              .fontSize(13).fontColor(C.t3).textAlign(TextAlign.Center)
          }
          .layoutWeight(1)
          .justifyContent(FlexAlign.Center)
          .alignItems(HorizontalAlign.Center)
          .padding(24)
        } else {
          List() {
            ForEach(this.tasks, (task: DownloadTask) => {
              ListItem() {
                this.TaskCard(task)
              }
            })
            ListItem() { Column().height(80) }
          }
          .layoutWeight(1)
          .scrollBar(BarState.Off)
          .padding({ top: 8, left: 16, right: 16 })
        }
      }

      // ── Saved tab ─────────────────────────────────────────────
      if (this.activeTab === 1) {
        if (this.downloadedTracks.length === 0) {
          Column({ space: 12 }) {
            Image($r('sys.media.ohos_ic_public_music'))
              .width(48).height(48).fillColor(C.t4)
            Text('No downloaded tracks')
              .fontSize(16).fontWeight(FontWeight.SemiBold).fontColor(C.t2)
          }
          .layoutWeight(1)
          .justifyContent(FlexAlign.Center)
          .alignItems(HorizontalAlign.Center)
        } else {
          List() {
            ForEach(this.downloadedTracks, (t: Track, i: number) => {
              ListItem() {
                TrackRow({
                  track: t,
                  queue: this.downloadedTracks,
                  index: i,
                  onMoreTap: () => {
                    promptAction.showActionMenu({
                      title: t.name,
                      buttons: [
                        { text: 'Delete from device', color: C.crimson },
                        { text: 'Cancel', color: C.t3 },
                      ]
                    }).then((res) => {
                      if (res.index === 0) {
                        DownloadService.deleteDownloaded(t);
                      }
                    });
                  }
                })
              }
            })
            ListItem() { Column().height(80) }
          }
          .layoutWeight(1)
          .scrollBar(BarState.Off)
          .divider({ strokeWidth: 1, color: C.borderSoft, startMargin: 70, endMargin: 12 })
          .padding({ top: 8 })
        }
      }
    }
    .width('100%')
    .height('100%')
    .backgroundColor(C.bg)
  }

  @Builder TaskCard(task: DownloadTask) {
    Column({ space: 8 }) {
      Row() {
        Text(task.title)
          .fontSize(13)
          .fontWeight(FontWeight.SemiBold)
          .fontColor(C.t1)
          .maxLines(1)
          .textOverflow({ overflow: TextOverflow.Ellipsis })
          .layoutWeight(1)

        if (task.status === DownloadStatus.FAILED) {
          Button({ type: ButtonType.Circle }) {
            Image($r('sys.media.ohos_ic_public_refresh'))
              .width(18).height(18).fillColor(C.crimson)
          }
          .width(32).height(32).backgroundColor(Color.Transparent)
          .onClick(() => DownloadService.retryTask(task.id))
        } else {
          Button({ type: ButtonType.Circle }) {
            Image($r('sys.media.ohos_ic_public_close'))
              .width(16).height(16).fillColor(C.t3)
          }
          .width(30).height(30).backgroundColor(Color.Transparent)
          .onClick(() => DownloadService.removeTask(task.id))
        }
      }

      Row() {
        Text(this.statusLabel(task.status))
          .fontSize(11)
          .fontColor(task.status === DownloadStatus.FAILED ? C.crimson : C.t3)
          .layoutWeight(1)
        if (task.status === DownloadStatus.DOWNLOADING || task.status === DownloadStatus.PROCESSING) {
          Text(`${(task.progress * 100).toFixed(0)}%`)
            .fontSize(11)
            .fontWeight(FontWeight.Bold)
            .fontColor(C.crimson)
        }
      }

      if (task.status !== DownloadStatus.FAILED) {
        Progress({ value: task.progress * 100, total: 100, type: ProgressType.Linear })
          .width('100%')
          .height(3)
          .color(C.crimson)
          .backgroundColor(C.bg4)
          .style({ enableSmoothEffect: true })
      }
    }
    .width('100%')
    .padding(12)
    .backgroundColor(C.bg2)
    .borderRadius(12)
    .border({
      width: 1,
      color: task.status === DownloadStatus.FAILED ? `${C.crimson}40` : C.border
    })
    .margin({ bottom: 10 })
  }
}
