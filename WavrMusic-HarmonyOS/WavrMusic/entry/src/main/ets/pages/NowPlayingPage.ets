import { C, SK } from '../common/Constants';
import { Track, TrackSource } from '../models/Track';
import { PlayerService, RepeatMode } from '../services/PlayerService';
import { StorageService } from '../services/StorageService';
import { EqBars } from '../components/EqBars';
import router from '@ohos.router';

@Entry
@Component
struct NowPlayingPage {
  @StorageLink(SK.currentTrackJson) currentTrackJson: string = '';
  @StorageLink(SK.isPlaying) isPlaying: boolean = false;
  @StorageLink(SK.progressRatio) progressRatio: number = 0;
  @StorageLink(SK.positionStr) positionStr: string = '0:00';
  @StorageLink(SK.durationStr) durationStr: string = '0:00';
  @StorageLink(SK.likedJson) likedJson: string = '[]';
  @StorageLink(SK.shuffle) shuffle: boolean = false;
  @StorageLink(SK.repeatMode) repeatMode: number = 0;
  @StorageLink(SK.queueJson) queueJson: string = '[]';
  @StorageLink(SK.queueIndex) queueIndex: number = 0;
  @StorageLink(SK.volume) volume: number = 0.8;

  @State artScale: number = 1.0;
  @State isSeeking: boolean = false;
  @State seekValue: number = 0;
  @State showQueue: boolean = false;
  @State slideIn: number = 1;

  private get currentTrack(): Track | null {
    if (!this.currentTrackJson) return null;
    try {
      const obj = JSON.parse(this.currentTrackJson) as Record<string, Object>;
      return Track.fromJson(obj);
    } catch { return null; }
  }

  private get isLiked(): boolean {
    if (!this.currentTrack) return false;
    try {
      const ids = JSON.parse(this.likedJson) as string[];
      return ids.includes(this.currentTrack.id);
    } catch { return false; }
  }

  private get queue(): Track[] {
    try {
      const arr = JSON.parse(this.queueJson) as Record<string, Object>[];
      return arr.map(j => Track.fromJson(j));
    } catch { return []; }
  }

  private get displayProgress(): number {
    return this.isSeeking ? this.seekValue : this.progressRatio;
  }

  private get repeatIcon(): Resource {
    if (this.repeatMode === RepeatMode.ONE) return $r('sys.media.ohos_ic_public_repeat_once');
    return $r('sys.media.ohos_ic_public_repeat');
  }

  private get sourceLabel(): string {
    if (!this.currentTrack) return '';
    switch (this.currentTrack.source) {
      case TrackSource.YOUTUBE: return 'YouTube';
      case TrackSource.SPOTIFY: return 'Spotify';
      default: return 'Jamendo';
    }
  }

  aboutToAppear(): void {
    // Pulse animation when playing
    this.updateArtScale();
  }

  private updateArtScale(): void {
    setInterval(() => {
      if (this.isPlaying) {
        this.artScale = this.artScale === 1.0 ? 0.97 : 1.0;
      } else {
        this.artScale = 0.97;
      }
    }, 1800);
  }

  build() {
    Stack() {
      // ── Background blur from art ───────────────────────────────
      if (this.currentTrack?.imageUrl) {
        Image(this.currentTrack!.imageUrl)
          .width('100%')
          .height('100%')
          .objectFit(ImageFit.Cover)
          .opacity(0.12)
          .blur(30)
      }

      // Dark overlay gradient
      Column()
        .width('100%')
        .height('100%')
        .linearGradient({
          angle: 180,
          colors: [
            [C.overlay, 0.0],
            [C.bg, 0.5],
            [C.bg, 1.0],
          ]
        })

      // ── Main content ──────────────────────────────────────────
      Column() {
        // Header
        Row() {
          Button({ type: ButtonType.Circle }) {
            Image($r('sys.media.ohos_ic_public_arrow_down'))
              .width(24).height(24).fillColor(C.t2)
          }
          .width(40).height(40)
          .backgroundColor(Color.Transparent)
          .onClick(() => router.back())

          Text('NOW PLAYING')
            .fontSize(11)
            .fontWeight(FontWeight.Bold)
            .fontColor(C.t3)
            .letterSpacing(1.5)
            .layoutWeight(1)
            .textAlign(TextAlign.Center)

          Button({ type: ButtonType.Circle }) {
            Image($r('sys.media.ohos_ic_public_list'))
              .width(22).height(22).fillColor(C.t2)
          }
          .width(40).height(40)
          .backgroundColor(Color.Transparent)
          .onClick(() => { this.showQueue = !this.showQueue; })
        }
        .width('100%')
        .padding({ top: 50, left: 8, right: 8, bottom: 8 })

        // Album art
        Column() {
          Stack() {
            if (this.currentTrack?.imageUrl) {
              Image(this.currentTrack!.imageUrl)
                .width('100%')
                .height('100%')
                .objectFit(ImageFit.Cover)
                .borderRadius(20)
            } else {
              Column() {
                Text(this.currentTrack?.name.length
                  ? this.currentTrack!.name[0].toUpperCase() : '♪')
                  .fontSize(72)
                  .fontWeight(FontWeight.ExtraBold)
                  .fontColor(C.crimson)
              }
              .width('100%').height('100%')
              .backgroundColor(C.bg3)
              .borderRadius(20)
              .justifyContent(FlexAlign.Center)
              .alignItems(HorizontalAlign.Center)
            }
          }
          .width('100%')
          .aspectRatio(1)
          .borderRadius(20)
          .clip(true)
          .shadow({ radius: 40, color: `${C.crimson}40`, offsetY: 16 })
          .shadow({ radius: 20, color: '#80000000', offsetY: 8 })
        }
        .padding({ left: 28, right: 28 })
        .scale({ x: this.artScale, y: this.artScale })
        .animation({ duration: 1800, curve: Curve.EaseInOut })

        // Track info + like
        Row() {
          Column({ space: 3 }) {
            Text(this.currentTrack?.name || '—')
              .fontSize(22)
              .fontWeight(FontWeight.ExtraBold)
              .fontColor(C.t1)
              .maxLines(1)
              .textOverflow({ overflow: TextOverflow.Ellipsis })

            Text(this.currentTrack?.artist || '—')
              .fontSize(15)
              .fontColor(C.t3)
              .maxLines(1)
              .textOverflow({ overflow: TextOverflow.Ellipsis })
          }
          .layoutWeight(1)
          .alignItems(HorizontalAlign.Start)

          Button({ type: ButtonType.Circle }) {
            Image(this.isLiked
              ? $r('sys.media.ohos_ic_public_favor_filled')
              : $r('sys.media.ohos_ic_public_favor'))
              .width(26).height(26)
              .fillColor(this.isLiked ? C.crimson : C.t3)
          }
          .width(44).height(44)
          .backgroundColor(Color.Transparent)
          .onClick(async () => {
            if (this.currentTrack) await StorageService.toggleLike(this.currentTrack);
          })
        }
        .width('100%')
        .padding({ left: 28, right: 28, top: 20, bottom: 16 })

        // Seek bar
        Column({ space: 6 }) {
          Slider({
            value: this.displayProgress * 100,
            min: 0,
            max: 100,
            step: 0.1,
            style: SliderStyle.OutSet,
          })
            .trackColor(C.bg4)
            .selectedColor(C.crimson)
            .blockColor(C.crimson)
            .trackThickness(4)
            .blockSize({ width: 14, height: 14 })
            .width('100%')
            .onChange((value: number, mode: SliderChangeMode) => {
              if (mode === SliderChangeMode.Begin || mode === SliderChangeMode.Moving) {
                this.isSeeking = true;
                this.seekValue = value / 100;
              } else if (mode === SliderChangeMode.End) {
                PlayerService.seekTo(this.seekValue);
                this.isSeeking = false;
              }
            })

          Row() {
            Text(this.positionStr)
              .fontSize(11).fontColor(C.t3)
            Blank()
            Text(this.durationStr)
              .fontSize(11).fontColor(C.t3)
          }
          .width('100%')
          .padding({ left: 4, right: 4 })
        }
        .padding({ left: 24, right: 24 })

        // Controls
        Row() {
          // Shuffle
          Button({ type: ButtonType.Circle }) {
            Image($r('sys.media.ohos_ic_public_shuffle'))
              .width(22).height(22)
              .fillColor(this.shuffle ? C.crimson : C.t3)
          }
          .width(44).height(44)
          .backgroundColor(Color.Transparent)
          .onClick(() => PlayerService.toggleShuffle())

          // Previous
          Button({ type: ButtonType.Circle }) {
            Image($r('sys.media.ohos_ic_public_play_last'))
              .width(32).height(32).fillColor(C.t1)
          }
          .width(52).height(52)
          .backgroundColor(Color.Transparent)
          .onClick(async () => await PlayerService.previous())

          // Play/Pause
          Button({ type: ButtonType.Circle }) {
            Image(this.isPlaying
              ? $r('sys.media.ohos_ic_public_pause')
              : $r('sys.media.ohos_ic_public_play'))
              .width(32).height(32).fillColor(C.white)
          }
          .width(68).height(68)
          .backgroundColor(C.crimson)
          .shadow({ radius: 20, color: `${C.crimson}50`, offsetY: 6 })
          .onClick(async () => await PlayerService.togglePlay())
          .scale(this.isPlaying ? { x: 1.0, y: 1.0 } : { x: 0.95, y: 0.95 })
          .animation({ duration: 200 })

          // Next
          Button({ type: ButtonType.Circle }) {
            Image($r('sys.media.ohos_ic_public_play_next'))
              .width(32).height(32).fillColor(C.t1)
          }
          .width(52).height(52)
          .backgroundColor(Color.Transparent)
          .onClick(async () => await PlayerService.next())

          // Repeat
          Button({ type: ButtonType.Circle }) {
            Image(this.repeatIcon)
              .width(22).height(22)
              .fillColor(this.repeatMode !== RepeatMode.OFF ? C.crimson : C.t3)
          }
          .width(44).height(44)
          .backgroundColor(Color.Transparent)
          .onClick(() => PlayerService.cycleRepeat())
        }
        .width('100%')
        .padding({ left: 24, right: 24, top: 20 })
        .justifyContent(FlexAlign.SpaceBetween)
        .alignItems(VerticalAlign.Center)

        // Volume + source
        Row() {
          // Source badge
          Row({ space: 4 }) {
            Image($r('sys.media.ohos_ic_public_internet'))
              .width(12).height(12).fillColor(C.t3)
            Text(this.sourceLabel)
              .fontSize(11).fontColor(C.t3)
          }
          .padding({ left: 10, right: 10, top: 5, bottom: 5 })
          .backgroundColor(C.bg3)
          .borderRadius(20)

          Blank()

          // Volume slider
          Row({ space: 6 }) {
            Image($r('sys.media.ohos_ic_public_sound'))
              .width(14).height(14).fillColor(C.t3)
            Slider({
              value: this.volume * 100,
              min: 0,
              max: 100,
              step: 1,
              style: SliderStyle.InSet,
            })
              .trackColor(C.bg4)
              .selectedColor(C.t2)
              .blockColor(C.t1)
              .trackThickness(3)
              .blockSize({ width: 10, height: 10 })
              .width(100)
              .onChange((v: number) => {
                PlayerService.setVolume(v / 100);
              })
            Image($r('sys.media.ohos_ic_public_sound_filled'))
              .width(14).height(14).fillColor(C.t3)
          }
        }
        .width('100%')
        .padding({ left: 28, right: 28, top: 20, bottom: 16 })
      }
      .width('100%')
      .height('100%')

      // ── Queue panel (slide up) ────────────────────────────────
      if (this.showQueue) {
        Column() {
          // Backdrop
          Column()
            .width('100%')
            .height('100%')
            .backgroundColor('#80000000')
            .onClick(() => { this.showQueue = false; })

          // Sheet
          Column() {
            Row() {
              Text('Queue')
                .fontSize(18).fontWeight(FontWeight.ExtraBold).fontColor(C.t1)
                .layoutWeight(1)
              Button({ type: ButtonType.Circle }) {
                Image($r('sys.media.ohos_ic_public_close'))
                  .width(18).height(18).fillColor(C.t3)
              }
              .width(32).height(32).backgroundColor(Color.Transparent)
              .onClick(() => { this.showQueue = false; })
            }
            .padding({ left: 18, right: 18, top: 16, bottom: 12 })
            .border({ width: { bottom: 1 }, color: C.borderSoft })

            List() {
              ForEach(this.queue, (t: Track, i: number) => {
                ListItem() {
                  Row({ space: 10 }) {
                    Stack() {
                      if (t.imageUrl) {
                        Image(t.imageUrl)
                          .width(40).height(40).borderRadius(4).objectFit(ImageFit.Cover)
                      } else {
                        Column() {
                          Text(t.name[0]?.toUpperCase() || '♪')
                            .fontSize(16).fontWeight(FontWeight.Bold).fontColor(C.crimson)
                        }
                        .width(40).height(40).backgroundColor(C.bg3).borderRadius(4)
                        .justifyContent(FlexAlign.Center).alignItems(HorizontalAlign.Center)
                      }
                    }
                    Column({ space: 2 }) {
                      Text(t.name)
                        .fontSize(13)
                        .fontWeight(FontWeight.Medium)
                        .fontColor(i === this.queueIndex ? C.crimson : C.t1)
                        .maxLines(1).textOverflow({ overflow: TextOverflow.Ellipsis })
                      Text(t.artist)
                        .fontSize(11).fontColor(C.t3)
                        .maxLines(1).textOverflow({ overflow: TextOverflow.Ellipsis })
                    }
                    .layoutWeight(1).alignItems(HorizontalAlign.Start)
                  }
                  .width('100%')
                  .padding({ left: 16, right: 16, top: 8, bottom: 8 })
                  .backgroundColor(i === this.queueIndex ? C.crimsonSoft : Color.Transparent)
                  .onClick(async () => {
                    await PlayerService.playTrack(t, this.queue, i);
                    this.showQueue = false;
                  })
                }
              })
            }
            .layoutWeight(1)
            .scrollBar(BarState.Off)
          }
          .width('100%')
          .height('70%')
          .backgroundColor(C.bg2)
          .borderRadius({ topLeft: 20, topRight: 20 })
        }
        .width('100%')
        .height('100%')
        .position({ x: 0, y: 0 })
        .zIndex(100)
      }
    }
    .width('100%')
    .height('100%')
    .backgroundColor(C.bg)
  }
}
