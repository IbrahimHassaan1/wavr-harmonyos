import { C, GENRES, SK } from '../common/Constants';
import { Track } from '../models/Track';
import { ApiService } from '../services/ApiService';
import { PlayerService } from '../services/PlayerService';
import { TrackCard, ShimmerCard } from '../components/TrackCard';
import router from '@ohos.router';

@Component
export struct HomeTab {
  @State featured: Track[] = [];
  @State newReleases: Track[] = [];
  @State loading: boolean = true;
  @StorageLink(SK.recentJson) recentJson: string = '[]';

  private get recent(): Track[] {
    try {
      const arr = JSON.parse(this.recentJson) as Record<string, Object>[];
      return arr.slice(0, 6).map(j => Track.fromJson(j));
    } catch { return []; }
  }

  private get greeting(): string {
    const h = new Date().getHours();
    if (h < 12) return 'Good Morning';
    if (h < 17) return 'Good Afternoon';
    return 'Good Evening';
  }

  aboutToAppear(): void {
    this.loadData();
  }

  private async loadData(): Promise<void> {
    this.loading = true;
    const [feat, newR] = await Promise.all([
      ApiService.fetchFeatured(12),
      ApiService.fetchNewReleases(12),
    ]);
    this.featured    = feat;
    this.newReleases = newR;
    this.loading     = false;
  }

  build() {
    Scroll() {
      Column({ space: 0 }) {

        // ── Header ──────────────────────────────────────────────
        Column({ space: 4 }) {
          Row() {
            Column({ space: 2 }) {
              Text(this.greeting)
                .fontSize(13)
                .fontColor(C.t3)
                .fontWeight(FontWeight.Medium)

              Row() {
                Text('Wav')
                  .fontSize(32)
                  .fontWeight(FontWeight.ExtraBold)
                  .fontColor(C.t1)
                Text('r')
                  .fontSize(32)
                  .fontWeight(FontWeight.ExtraBold)
                  .fontColor(C.crimson)
              }
            }
            .alignItems(HorizontalAlign.Start)
            .layoutWeight(1)

            // Logo icon
            Column() {
              Image($r('sys.media.ohos_ic_public_equalizer'))
                .width(24)
                .height(24)
                .fillColor(C.crimson)
            }
            .width(44)
            .height(44)
            .backgroundColor(C.crimsonSoft)
            .borderRadius(12)
            .border({ width: 1, color: `${C.crimson}50` })
            .justifyContent(FlexAlign.Center)
            .alignItems(HorizontalAlign.Center)
          }
          .width('100%')
          .padding({ left: 16, right: 16 })
        }
        .width('100%')
        .padding({ top: 50, bottom: 20 })
        .linearGradient({
          angle: 180,
          colors: [[C.crimsonSoft, 0.0], [`${C.bg}00`, 1.0]]
        })

        // ── Recent quick grid ────────────────────────────────────
        if (this.recent.length > 0) {
          Column({ space: 12 }) {
            Grid() {
              ForEach(this.recent, (t: Track, i: number) => {
                GridItem() {
                  Row({ space: 0 }) {
                    Stack() {
                      if (t.imageUrl) {
                        Image(t.imageUrl)
                          .width(52)
                          .height(52)
                          .objectFit(ImageFit.Cover)
                      } else {
                        Column() {
                          Text(t.name[0]?.toUpperCase() || '♪')
                            .fontSize(20)
                            .fontWeight(FontWeight.Bold)
                            .fontColor(C.crimson)
                        }
                        .width(52)
                        .height(52)
                        .backgroundColor(C.crimsonSoft)
                        .justifyContent(FlexAlign.Center)
                        .alignItems(HorizontalAlign.Center)
                      }
                    }

                    Text(t.name)
                      .fontSize(12)
                      .fontWeight(FontWeight.SemiBold)
                      .fontColor(C.t1)
                      .maxLines(1)
                      .textOverflow({ overflow: TextOverflow.Ellipsis })
                      .layoutWeight(1)
                      .padding({ left: 10, right: 8 })
                  }
                  .width('100%')
                  .height(52)
                  .backgroundColor(C.bg2)
                  .borderRadius(8)
                  .clip(true)
                  .onClick(async () => {
                    await PlayerService.playTrack(t, this.recent, i);
                  })
                }
              })
            }
            .columnsTemplate('1fr 1fr')
            .rowsGap(8)
            .columnsGap(8)
            .height(Math.ceil(this.recent.length / 2) * 60)
            .padding({ left: 16, right: 16 })
          }
          .margin({ bottom: 8 })
        }

        // ── Featured ─────────────────────────────────────────────
        Column({ space: 12 }) {
          Row() {
            Text('🔥  Featured')
              .fontSize(18)
              .fontWeight(FontWeight.ExtraBold)
              .fontColor(C.t1)
              .layoutWeight(1)
            Text('See all')
              .fontSize(12)
              .fontColor(C.t3)
          }
          .padding({ left: 16, right: 16 })

          Scroll() {
            Row({ space: 14 }) {
              if (this.loading) {
                ForEach([0, 1, 2, 3, 4], (_: number) => {
                  ShimmerCard({ size: 148 })
                })
              } else {
                ForEach(this.featured, (t: Track, i: number) => {
                  TrackCard({ track: t, queue: this.featured, index: i, size: 148 })
                })
              }
            }
            .padding({ left: 16, right: 16, bottom: 8 })
          }
          .scrollable(ScrollDirection.Horizontal)
          .scrollBar(BarState.Off)
          .height(210)
        }
        .margin({ top: 16, bottom: 8 })

        // ── Genres ───────────────────────────────────────────────
        Column({ space: 12 }) {
          Text('🎛️  Browse Genres')
            .fontSize(18)
            .fontWeight(FontWeight.ExtraBold)
            .fontColor(C.t1)
            .padding({ left: 16 })

          Grid() {
            ForEach(GENRES, (g: { name: string, color: string, tag: string }) => {
              GridItem() {
                Stack({ alignContent: Alignment.BottomStart }) {
                  Column()
                    .width('100%')
                    .height('100%')
                    .borderRadius(12)
                    .linearGradient({
                      angle: 135,
                      colors: [[g.color, 0.0], [`${g.color}80`, 1.0]]
                    })

                  Text(g.name)
                    .fontSize(16)
                    .fontWeight(FontWeight.ExtraBold)
                    .fontColor(C.white)
                    .padding({ left: 12, bottom: 12 })
                    .shadow({ radius: 4, color: '#80000000', offsetY: 1 })
                }
                .width('100%')
                .height(72)
                .borderRadius(12)
                .clip(true)
                .onClick(() => {
                  router.pushUrl({
                    url: 'pages/GenrePage',
                    params: { genre: g.tag, title: g.name }
                  });
                })
              }
            })
          }
          .columnsTemplate('1fr 1fr')
          .rowsGap(10)
          .columnsGap(10)
          .height(Math.ceil(GENRES.length / 2) * 82)
          .padding({ left: 16, right: 16 })
        }
        .margin({ top: 8, bottom: 8 })

        // ── New Releases ─────────────────────────────────────────
        Column({ space: 12 }) {
          Row() {
            Text('✨  New Releases')
              .fontSize(18)
              .fontWeight(FontWeight.ExtraBold)
              .fontColor(C.t1)
              .layoutWeight(1)
            Text('See all')
              .fontSize(12)
              .fontColor(C.t3)
          }
          .padding({ left: 16, right: 16 })

          Scroll() {
            Row({ space: 14 }) {
              if (this.loading) {
                ForEach([0, 1, 2, 3], (_: number) => {
                  ShimmerCard({ size: 148 })
                })
              } else {
                ForEach(this.newReleases, (t: Track, i: number) => {
                  TrackCard({ track: t, queue: this.newReleases, index: i, size: 148 })
                })
              }
            }
            .padding({ left: 16, right: 16, bottom: 8 })
          }
          .scrollable(ScrollDirection.Horizontal)
          .scrollBar(BarState.Off)
          .height(210)
        }
        .margin({ top: 8, bottom: 100 })
      }
      .width('100%')
    }
    .width('100%')
    .height('100%')
    .scrollBar(BarState.Off)
    .backgroundColor(C.bg)
  }
}
