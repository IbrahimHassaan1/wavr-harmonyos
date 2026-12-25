import { C, SK } from '../common/Constants';
import { Track } from '../models/Track';
import { PlayerService } from '../services/PlayerService';

@Component
export struct TrackCard {
  @Prop track: Track = new Track();
  @Prop queue: Track[] = [];
  @Prop index: number = 0;
  @Prop size: number = 148;
  @StorageLink(SK.currentTrackJson) currentTrackJson: string = '';
  @StorageLink(SK.isPlaying) isPlaying: boolean = false;

  private get isCurrent(): boolean {
    if (!this.currentTrackJson) return false;
    try {
      const obj = JSON.parse(this.currentTrackJson) as Record<string, Object>;
      return (obj['id'] as string) === this.track.id;
    } catch { return false; }
  }

  build() {
    Column({ space: 8 }) {
      // Art
      Stack() {
        if (this.track.imageUrl) {
          Image(this.track.imageUrl)
            .width(this.size)
            .height(this.size)
            .borderRadius(12)
            .objectFit(ImageFit.Cover)
        } else {
          Column() {
            Text(this.track.name.length > 0 ? this.track.name[0].toUpperCase() : '♪')
              .fontSize(40)
              .fontWeight(FontWeight.Bold)
              .fontColor(C.crimson)
              .opacity(0.7)
          }
          .width(this.size)
          .height(this.size)
          .backgroundColor(C.bg3)
          .borderRadius(12)
          .justifyContent(FlexAlign.Center)
          .alignItems(HorizontalAlign.Center)
        }

        // Now-playing badge
        if (this.isCurrent) {
          Column() {
            Image($r('sys.media.ohos_ic_public_sound'))
              .width(20)
              .height(20)
              .fillColor(C.white)
          }
          .width(32)
          .height(32)
          .backgroundColor(C.crimson)
          .borderRadius(16)
          .justifyContent(FlexAlign.Center)
          .alignItems(HorizontalAlign.Center)
          .shadow({ radius: 8, color: `${C.crimson}80`, offsetY: 2 })
          .position({ right: 8, bottom: 8 })
        }
      }
      .borderRadius(12)
      .clip(true)

      // Info
      Column({ space: 2 }) {
        Text(this.track.name)
          .fontSize(13)
          .fontWeight(FontWeight.SemiBold)
          .fontColor(C.t1)
          .maxLines(1)
          .textOverflow({ overflow: TextOverflow.Ellipsis })
          .width(this.size)

        Text(this.track.artist)
          .fontSize(11)
          .fontColor(C.t3)
          .maxLines(1)
          .textOverflow({ overflow: TextOverflow.Ellipsis })
          .width(this.size)
      }
      .alignItems(HorizontalAlign.Start)
    }
    .width(this.size)
    .onClick(async () => {
      await PlayerService.playTrack(this.track, this.queue, this.index);
    })
    .scale(this.isCurrent ? { x: 0.97, y: 0.97 } : { x: 1.0, y: 1.0 })
    .animation({ duration: 200, curve: Curve.EaseOut })
  }
}

// ── Shimmer skeleton card ─────────────────────────────────────────────────────

@Component
export struct ShimmerCard {
  @Prop size: number = 148;
  @State private shimmerX: number = -1;

  aboutToAppear(): void {
    this.startShimmer();
  }

  private startShimmer(): void {
    setInterval(() => {
      this.shimmerX = this.shimmerX >= 2 ? -1 : this.shimmerX + 0.2;
    }, 50);
  }

  build() {
    Column({ space: 8 }) {
      Column()
        .width(this.size)
        .height(this.size)
        .borderRadius(12)
        .backgroundColor(C.bg3)
        .linearGradient({
          angle: 90,
          colors: [
            [C.bg3, 0.0],
            [C.bg4, 0.5],
            [C.bg3, 1.0],
          ]
        })

      Column()
        .width(this.size * 0.8)
        .height(12)
        .borderRadius(6)
        .backgroundColor(C.bg3)

      Column()
        .width(this.size * 0.55)
        .height(10)
        .borderRadius(5)
        .backgroundColor(C.bg3)
    }
    .alignItems(HorizontalAlign.Start)
  }
}
