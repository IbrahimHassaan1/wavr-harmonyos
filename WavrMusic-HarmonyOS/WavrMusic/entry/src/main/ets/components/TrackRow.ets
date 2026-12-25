import { C, SK } from '../common/Constants';
import { Track, TrackSource } from '../models/Track';
import { PlayerService } from '../services/PlayerService';
import { StorageService } from '../services/StorageService';
import { EqBars } from './EqBars';

@Component
export struct TrackRow {
  @Prop track: Track = new Track();
  @Prop queue: Track[] = [];
  @Prop index: number = 0;
  @Prop showIndex: boolean = false;
  @Prop compact: boolean = false;
  @StorageLink(SK.currentTrackJson) currentTrackJson: string = '';
  @StorageLink(SK.isPlaying) isPlaying: boolean = false;
  @StorageLink(SK.likedJson) likedJson: string = '[]';
  onMoreTap?: () => void = undefined;

  private get isCurrent(): boolean {
    if (!this.currentTrackJson) return false;
    try {
      const obj = JSON.parse(this.currentTrackJson) as Record<string, Object>;
      return (obj['id'] as string) === this.track.id;
    } catch { return false; }
  }

  private get isLiked(): boolean {
    try {
      const ids = JSON.parse(this.likedJson) as string[];
      return ids.includes(this.track.id);
    } catch { return false; }
  }

  private get sourceBadge(): string {
    if (this.track.source === TrackSource.YOUTUBE) return 'YT';
    if (this.track.source === TrackSource.SPOTIFY) return 'SP';
    return '';
  }

  private get sourceBadgeColor(): string {
    if (this.track.source === TrackSource.YOUTUBE) return '#FFCC0000';
    if (this.track.source === TrackSource.SPOTIFY) return '#FF1DB954';
    return C.crimson;
  }

  build() {
    Row({ space: 12 }) {
      // Index / EQ
      if (this.showIndex) {
        Stack() {
          if (this.isCurrent) {
            EqBars({ playing: this.isPlaying })
          } else {
            Text(`${this.index + 1}`)
              .fontSize(12)
              .fontColor(this.isCurrent ? C.crimson : C.t3)
              .width(20)
              .textAlign(TextAlign.Center)
          }
        }
        .width(24)
        .height(24)
      }

      // Album art
      Stack() {
        if (this.track.imageUrl) {
          Image(this.track.imageUrl)
            .width(this.compact ? 40 : 46)
            .height(this.compact ? 40 : 46)
            .borderRadius(6)
            .objectFit(ImageFit.Cover)
        } else {
          Column() {
            Text(this.track.name.length > 0 ? this.track.name[0].toUpperCase() : '♪')
              .fontSize(18)
              .fontWeight(FontWeight.Bold)
              .fontColor(C.crimson)
          }
          .width(this.compact ? 40 : 46)
          .height(this.compact ? 40 : 46)
          .backgroundColor(C.bg3)
          .justifyContent(FlexAlign.Center)
          .alignItems(HorizontalAlign.Center)
          .borderRadius(6)
        }
      }

      // Track info
      Column({ space: 3 }) {
        Text(this.track.name)
          .fontSize(14)
          .fontWeight(FontWeight.Medium)
          .fontColor(this.isCurrent ? C.crimson : C.t1)
          .maxLines(1)
          .textOverflow({ overflow: TextOverflow.Ellipsis })
          .width('100%')

        Row({ space: 4 }) {
          // Source badge
          if (this.sourceBadge) {
            Text(this.sourceBadge)
              .fontSize(9)
              .fontWeight(FontWeight.Bold)
              .fontColor(this.sourceBadgeColor)
              .padding({ left: 4, right: 4, top: 1, bottom: 1 })
              .backgroundColor(`${this.sourceBadgeColor}26`)
              .borderRadius(3)
          }
          // Downloaded indicator
          if (this.track.isDownloaded) {
            Image($r('sys.media.ohos_ic_public_download'))
              .width(12)
              .height(12)
              .fillColor(C.crimson)
          }
          Text(this.track.artist)
            .fontSize(12)
            .fontColor(C.t3)
            .maxLines(1)
            .textOverflow({ overflow: TextOverflow.Ellipsis })
            .layoutWeight(1)
        }
        .width('100%')
      }
      .layoutWeight(1)
      .alignItems(HorizontalAlign.Start)

      // Duration
      if (this.track.durationSeconds > 0) {
        Text(this.track.durationFormatted)
          .fontSize(11)
          .fontColor(C.t3)
          .margin({ right: 4 })
      }

      // Like button
      Button({ type: ButtonType.Circle }) {
        Image(this.isLiked
          ? $r('sys.media.ohos_ic_public_favor_filled')
          : $r('sys.media.ohos_ic_public_favor'))
          .width(18)
          .height(18)
          .fillColor(this.isLiked ? C.crimson : C.t4)
      }
      .width(36)
      .height(36)
      .backgroundColor(Color.Transparent)
      .onClick(async () => {
        await StorageService.toggleLike(this.track);
      })

      // More button
      if (this.onMoreTap) {
        Button({ type: ButtonType.Circle }) {
          Image($r('sys.media.ohos_ic_public_more'))
            .width(18)
            .height(18)
            .fillColor(C.t3)
        }
        .width(36)
        .height(36)
        .backgroundColor(Color.Transparent)
        .onClick(() => {
          if (this.onMoreTap) this.onMoreTap();
        })
      }
    }
    .width('100%')
    .padding({ left: 12, right: 12, top: this.compact ? 6 : 8, bottom: this.compact ? 6 : 8 })
    .borderRadius(8)
    .onClick(async () => {
      await PlayerService.playTrack(this.track, this.queue, this.index);
    })
    .stateStyles({
      pressed: {
        .backgroundColor(C.bg2)
      }
    })
  }
}
