import { C, SK } from '../common/Constants';
import { Track } from '../models/Track';
import { ApiService } from '../services/ApiService';
import { DownloadService } from '../services/DownloadService';
import { TrackRow } from '../components/TrackRow';
import promptAction from '@ohos.promptAction';

@Component
export struct SearchTab {
  @State query: string = '';
  @State results: Track[] = [];
  @State loading: boolean = false;
  @State isUrl: boolean = false;
  @State urlSource: string = '';
  @StorageLink(SK.backendAvailable) backendAvailable: boolean = false;

  private debounceTimer: number = -1;

  private onQueryChange(q: string): void {
    this.query = q;
    this.detectUrl(q);

    if (!q.trim()) {
      this.results = [];
      return;
    }
    if (this.isUrl) return;

    clearTimeout(this.debounceTimer);
    this.debounceTimer = setTimeout(async () => {
      await this.doSearch(q);
    }, 500) as number;
  }

  private detectUrl(q: string): void {
    const trimmed = q.trim();
    if (ApiService.isYouTubeUrl(trimmed)) {
      this.isUrl = true;
      this.urlSource = 'YouTube';
    } else if (ApiService.isSpotifyUrl(trimmed)) {
      this.isUrl = true;
      this.urlSource = 'Spotify';
    } else {
      this.isUrl = false;
      this.urlSource = '';
    }
  }

  private async doSearch(q: string): Promise<void> {
    this.loading = true;
    this.results = await ApiService.search(q);
    this.loading = false;
  }

  private async handleDownload(): Promise<void> {
    if (!this.backendAvailable) {
      promptAction.showDialog({
        title: 'Backend Not Connected',
        message: 'Start the Wavr Python server and set the URL in Settings to enable downloads.',
        buttons: [{ text: 'OK', color: C.crimson }]
      });
      return;
    }
    const task = await DownloadService.startDownload(this.query.trim());
    if (task) {
      promptAction.showToast({
        message: 'Download started! Check Downloads tab.',
        duration: 2500
      });
      this.query = '';
      this.isUrl = false;
      this.urlSource = '';
    }
  }

  build() {
    Column() {
      // ── Header ────────────────────────────────────────────────
      Column({ space: 14 }) {
        Text('Search')
          .fontSize(26)
          .fontWeight(FontWeight.ExtraBold)
          .fontColor(C.t1)
          .width('100%')

        // Search input
        Row({ space: 10 }) {
          Image($r('sys.media.ohos_ic_public_search'))
            .width(20)
            .height(20)
            .fillColor(C.t3)
            .margin({ left: 14 })

          TextInput({ placeholder: 'Search or paste YouTube / Spotify link...', text: this.query })
            .fontSize(14)
            .fontColor(C.t1)
            .placeholderColor(C.t3)
            .backgroundColor(Color.Transparent)
            .border({ width: 0 })
            .layoutWeight(1)
            .height(48)
            .onChange((val: string) => this.onQueryChange(val))
            .onSubmit(() => {
              if (this.isUrl) this.handleDownload();
              else if (this.query.trim()) this.doSearch(this.query.trim());
            })

          if (this.query.length > 0) {
            Button({ type: ButtonType.Circle }) {
              Image($r('sys.media.ohos_ic_public_close'))
                .width(16)
                .height(16)
                .fillColor(C.t3)
            }
            .width(32)
            .height(32)
            .backgroundColor(Color.Transparent)
            .margin({ right: 8 })
            .onClick(() => {
              this.query = '';
              this.results = [];
              this.isUrl = false;
            })
          }
        }
        .width('100%')
        .height(48)
        .backgroundColor(C.bg2)
        .borderRadius(12)
        .border({ width: 1, color: C.border })

        // URL detection banner
        if (this.isUrl) {
          Row({ space: 10 }) {
            Image($r('sys.media.ohos_ic_public_download'))
              .width(20)
              .height(20)
              .fillColor(C.crimson)

            Column({ space: 2 }) {
              Text(`${this.urlSource} link detected!`)
                .fontSize(13)
                .fontWeight(FontWeight.Bold)
                .fontColor(C.crimson)
              Text('Tap to download as MP3')
                .fontSize(11)
                .fontColor(C.t3)
            }
            .layoutWeight(1)
            .alignItems(HorizontalAlign.Start)

            Image($r('sys.media.ohos_ic_public_arrow_right'))
              .width(14)
              .height(14)
              .fillColor(C.crimson)
          }
          .width('100%')
          .padding({ left: 14, right: 14, top: 12, bottom: 12 })
          .backgroundColor(C.crimsonSoft)
          .borderRadius(10)
          .border({ width: 1, color: `${C.crimson}40` })
          .onClick(() => this.handleDownload())
        }
      }
      .padding({ top: 50, left: 16, right: 16, bottom: 8 })
      .backgroundColor(C.bg)

      // ── Results ───────────────────────────────────────────────
      if (this.loading) {
        Column() {
          LoadingProgress()
            .width(40)
            .height(40)
            .color(C.crimson)
        }
        .layoutWeight(1)
        .justifyContent(FlexAlign.Center)
        .alignItems(HorizontalAlign.Center)
      } else if (this.results.length === 0 && !this.isUrl) {
        Column({ space: 16 }) {
          if (this.query.length === 0) {
            // Start state
            Column() {
              Image($r('sys.media.ohos_ic_public_search'))
                .width(36)
                .height(36)
                .fillColor(C.crimson)
            }
            .width(80)
            .height(80)
            .backgroundColor(C.crimsonSoft)
            .borderRadius(40)
            .justifyContent(FlexAlign.Center)
            .alignItems(HorizontalAlign.Center)

            Text('Search for music')
              .fontSize(18)
              .fontWeight(FontWeight.Bold)
              .fontColor(C.t1)
            Text('Or paste a YouTube / Spotify link\nto download it as MP3')
              .fontSize(13)
              .fontColor(C.t3)
              .textAlign(TextAlign.Center)
          } else {
            Image($r('sys.media.ohos_ic_public_sound'))
              .width(48)
              .height(48)
              .fillColor(C.t4)
            Text(`No results for "${this.query}"`)
              .fontSize(15)
              .fontWeight(FontWeight.SemiBold)
              .fontColor(C.t2)
            Text('Try a different search')
              .fontSize(13)
              .fontColor(C.t3)
          }
        }
        .layoutWeight(1)
        .justifyContent(FlexAlign.Center)
        .alignItems(HorizontalAlign.Center)
        .padding(24)
      } else {
        List() {
          ForEach(this.results, (t: Track, i: number) => {
            ListItem() {
              TrackRow({ track: t, queue: this.results, index: i })
            }
          })
          ListItem() { Column().height(80) }
        }
        .layoutWeight(1)
        .divider({ strokeWidth: 1, color: C.borderSoft, startMargin: 70, endMargin: 12 })
        .scrollBar(BarState.Off)
      }
    }
    .width('100%')
    .height('100%')
    .backgroundColor(C.bg)
  }
}
