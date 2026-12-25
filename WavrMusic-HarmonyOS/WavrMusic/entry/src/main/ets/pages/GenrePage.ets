import { C } from '../common/Constants';
import { Track } from '../models/Track';
import { ApiService } from '../services/ApiService';
import { TrackRow } from '../components/TrackRow';
import router from '@ohos.router';

// ── Genre Page ─────────────────────────────────────────────────────────────────

@Entry
@Component
struct GenrePage {
  @State tracks: Track[] = [];
  @State loading: boolean = true;
  @State genre: string = '';
  @State title: string = '';

  aboutToAppear(): void {
    const params = router.getParams() as Record<string, string>;
    this.genre = params['genre'] || 'electronic';
    this.title = params['title'] || 'Genre';
    this.loadTracks();
  }

  private async loadTracks(): Promise<void> {
    this.loading = true;
    this.tracks = await ApiService.fetchByGenre(this.genre, 30);
    this.loading = false;
  }

  build() {
    Column() {
      // ── App bar ──────────────────────────────────────────────
      Row() {
        Button({ type: ButtonType.Circle }) {
          Image($r('sys.media.ohos_ic_public_arrow_left'))
            .width(22).height(22).fillColor(C.t1)
        }
        .width(40).height(40).backgroundColor(Color.Transparent)
        .onClick(() => router.back())

        Text(this.title)
          .fontSize(20)
          .fontWeight(FontWeight.ExtraBold)
          .fontColor(C.t1)
          .layoutWeight(1)
          .textAlign(TextAlign.Center)

        Column().width(40)
      }
      .width('100%')
      .padding({ top: 50, left: 8, right: 8, bottom: 16 })
      .linearGradient({
        angle: 180,
        colors: [['#CC1122' + '30', 0.0], [`${C.bg}00`, 1.0]]
      })

      // Track count
      Text(`${this.tracks.length} tracks`)
        .fontSize(12)
        .fontColor(C.t3)
        .padding({ left: 16, bottom: 8 })
        .width('100%')

      // Content
      if (this.loading) {
        Column() {
          LoadingProgress().width(40).height(40).color(C.crimson)
        }
        .layoutWeight(1)
        .justifyContent(FlexAlign.Center)
        .alignItems(HorizontalAlign.Center)
      } else if (this.tracks.length === 0) {
        Column({ space: 12 }) {
          Image($r('sys.media.ohos_ic_public_music'))
            .width(48).height(48).fillColor(C.t4)
          Text('No tracks found')
            .fontSize(16).fontWeight(FontWeight.SemiBold).fontColor(C.t2)
        }
        .layoutWeight(1)
        .justifyContent(FlexAlign.Center)
        .alignItems(HorizontalAlign.Center)
      } else {
        List() {
          ForEach(this.tracks, (t: Track, i: number) => {
            ListItem() {
              TrackRow({ track: t, queue: this.tracks, index: i, showIndex: true })
            }
          })
          ListItem() { Column().height(80) }
        }
        .layoutWeight(1)
        .scrollBar(BarState.Off)
        .divider({ strokeWidth: 1, color: C.borderSoft, startMargin: 70, endMargin: 12 })
      }
    }
    .width('100%')
    .height('100%')
    .backgroundColor(C.bg)
  }
}
