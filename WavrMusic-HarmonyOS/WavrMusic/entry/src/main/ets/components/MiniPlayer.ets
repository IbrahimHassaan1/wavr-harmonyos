import { C, SK, Layout } from '../common/Constants';
import { Track } from '../models/Track';
import { PlayerService } from '../services/PlayerService';
import router from '@ohos.router';

@Component
export struct MiniPlayer {
  @StorageLink(SK.currentTrackJson) currentTrackJson: string = '';
  @StorageLink(SK.isPlaying) isPlaying: boolean = false;
  @StorageLink(SK.progressRatio) progressRatio: number = 0;
  @StorageLink(SK.positionStr) positionStr: string = '0:00';

  private get currentTrack(): Track | null {
    if (!this.currentTrackJson) return null;
    try {
      const obj = JSON.parse(this.currentTrackJson) as Record<string, Object>;
      return Track.fromJson(obj);
    } catch { return null; }
  }

  build() {
    if (this.currentTrack !== null) {
      Column() {
        // Progress strip at top
        Row() {
          Row()
            .height(2)
            .width(`${(this.progressRatio * 100).toFixed(1)}%`)
            .backgroundColor(C.crimson)
            .animation({ duration: 300, curve: Curve.Linear })
        }
        .width('100%')
        .height(2)
        .backgroundColor(C.bg3)

        // Player content
        Row({ space: 12 }) {
          // Album art
          Stack() {
            if (this.currentTrack!.imageUrl) {
              Image(this.currentTrack!.imageUrl)
                .width(44)
                .height(44)
                .borderRadius(6)
                .objectFit(ImageFit.Cover)
            } else {
              Column() {
                Text(this.currentTrack!.name.length > 0
                  ? this.currentTrack!.name[0].toUpperCase() : '♪')
                  .fontSize(18)
                  .fontWeight(FontWeight.Bold)
                  .fontColor(C.crimson)
              }
              .width(44)
              .height(44)
              .backgroundColor(C.bg3)
              .justifyContent(FlexAlign.Center)
              .alignItems(HorizontalAlign.Center)
              .borderRadius(6)
            }
          }

          // Track info
          Column({ space: 2 }) {
            Text(this.currentTrack!.name)
              .fontSize(13)
              .fontWeight(FontWeight.SemiBold)
              .fontColor(C.t1)
              .maxLines(1)
              .textOverflow({ overflow: TextOverflow.Ellipsis })
              .width('100%')

            Text(this.currentTrack!.artist)
              .fontSize(11)
              .fontColor(C.t3)
              .maxLines(1)
              .textOverflow({ overflow: TextOverflow.Ellipsis })
              .width('100%')
          }
          .layoutWeight(1)
          .alignItems(HorizontalAlign.Start)

          // Controls
          Row({ space: 4 }) {
            // Previous
            Button({ type: ButtonType.Circle }) {
              Image($r('sys.media.ohos_ic_public_play_last'))
                .width(22)
                .height(22)
                .fillColor(C.t2)
            }
            .width(36)
            .height(36)
            .backgroundColor(Color.Transparent)
            .onClick(async () => {
              await PlayerService.previous();
            })

            // Play/Pause
            Button({ type: ButtonType.Circle }) {
              Image(this.isPlaying
                ? $r('sys.media.ohos_ic_public_pause')
                : $r('sys.media.ohos_ic_public_play'))
                .width(22)
                .height(22)
                .fillColor(C.white)
            }
            .width(40)
            .height(40)
            .backgroundColor(C.crimson)
            .shadow({ radius: 8, color: `${C.crimson}50`, offsetY: 2 })
            .onClick(async () => {
              await PlayerService.togglePlay();
            })

            // Next
            Button({ type: ButtonType.Circle }) {
              Image($r('sys.media.ohos_ic_public_play_next'))
                .width(22)
                .height(22)
                .fillColor(C.t2)
            }
            .width(36)
            .height(36)
            .backgroundColor(Color.Transparent)
            .onClick(async () => {
              await PlayerService.next();
            })
          }
          .alignItems(VerticalAlign.Center)
        }
        .width('100%')
        .height(Layout.miniPlayerHeight - 2)
        .padding({ left: 14, right: 14 })
        .onClick(() => {
          router.pushUrl({ url: 'pages/NowPlayingPage' });
        })
      }
      .width('100%')
      .backgroundColor(C.bg1)
      .border({ width: { top: 1 }, color: C.border })
    }
  }
}
