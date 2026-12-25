import { C, SK } from '../common/Constants';
import { ApiService } from '../services/ApiService';
import { DownloadService } from '../services/DownloadService';
import { StorageService } from '../services/StorageService';
import router from '@ohos.router';
import promptAction from '@ohos.promptAction';

@Entry
@Component
struct SettingsPage {
  @State serverUrl: string = 'http://localhost:8000';
  @State testing: boolean = false;
  @State testResult: boolean | null = null;
  @StorageLink(SK.backendAvailable) backendAvailable: boolean = false;

  aboutToAppear(): void {
    this.serverUrl = StorageService.getBackendUrl();
  }

  private async testConnection(): Promise<void> {
    this.testing = true;
    this.testResult = null;
    await StorageService.setBackendUrl(this.serverUrl.trim());
    const ok = await ApiService.checkHealth();
    await DownloadService.checkBackend();
    this.testing = false;
    this.testResult = ok;
    promptAction.showToast({
      message: ok ? '✅ Connected to backend!' : '❌ Could not connect. Check the URL and server.',
      duration: 2500
    });
  }

  build() {
    Column() {
      // App bar
      Row() {
        Button({ type: ButtonType.Circle }) {
          Image($r('sys.media.ohos_ic_public_arrow_left'))
            .width(22).height(22).fillColor(C.t1)
        }
        .width(40).height(40).backgroundColor(Color.Transparent)
        .onClick(() => router.back())

        Text('Settings')
          .fontSize(20).fontWeight(FontWeight.ExtraBold).fontColor(C.t1)
          .layoutWeight(1).padding({ left: 8 })
      }
      .width('100%')
      .padding({ top: 50, left: 8, right: 16, bottom: 16 })

      Scroll() {
        Column({ space: 0 }) {

          // ── Backend Server ──────────────────────────────────────
          this.SectionHeader('Backend Server')

          Column({ space: 12 }) {
            Text('Enter the URL of your Wavr Python server to enable YouTube & Spotify downloads.')
              .fontSize(13).fontColor(C.t3).lineHeight(20)

            // URL input
            Row({ space: 10 }) {
              Image($r('sys.media.ohos_ic_public_internet'))
                .width(18).height(18).fillColor(C.t3).margin({ left: 12 })
              TextInput({ placeholder: 'http://192.168.1.100:8000', text: this.serverUrl })
                .fontSize(14).fontColor(C.t1).placeholderColor(C.t3)
                .backgroundColor(Color.Transparent).border({ width: 0 })
                .layoutWeight(1).height(48)
                .onChange((v: string) => { this.serverUrl = v; })
            }
            .width('100%')
            .height(48)
            .backgroundColor(C.bg3)
            .borderRadius(10)
            .border({ width: 1, color: C.border })

            // Test button
            Row({ space: 12 }) {
              Button('Save & Test Connection')
                .width('100%')
                .height(48)
                .backgroundColor(C.crimson)
                .fontColor(C.white)
                .fontSize(14)
                .fontWeight(FontWeight.Bold)
                .borderRadius(10)
                .onClick(() => this.testConnection())
                .enabled(!this.testing)
                .opacity(this.testing ? 0.6 : 1.0)

              if (this.testing) {
                LoadingProgress().width(24).height(24).color(C.crimson)
              } else if (this.testResult !== null) {
                Image(this.testResult
                  ? $r('sys.media.ohos_ic_public_ok')
                  : $r('sys.media.ohos_ic_public_close'))
                  .width(24).height(24)
                  .fillColor(this.testResult ? C.green : C.crimson)
              }
            }
          }
          .width('100%')
          .padding(16)
          .backgroundColor(C.bg2)
          .borderRadius(12)
          .margin({ left: 16, right: 16, bottom: 20 })

          // ── Setup Guide ────────────────────────────────────────
          this.SectionHeader('Setup Guide')

          Column({ space: 10 }) {
            ForEach([
              'Install Python 3.10+ on your computer',
              'Install FFmpeg (brew install ffmpeg / apt install ffmpeg)',
              'cd wavr-backend',
              'pip install -r requirements.txt',
              'python server.py  →  starts on port 8000',
              'Find your PC local IP (ipconfig / ifconfig)',
              'Enter http://YOUR_IP:8000 above',
              'Make sure phone & PC are on the same WiFi',
            ], (step: string, i: number) => {
              Row({ space: 10 }) {
                Column() {
                  Text(`${i + 1}`)
                    .fontSize(10).fontWeight(FontWeight.Bold).fontColor(C.crimson)
                }
                .width(20).height(20)
                .backgroundColor(C.crimsonSoft)
                .borderRadius(10)
                .justifyContent(FlexAlign.Center)
                .alignItems(HorizontalAlign.Center)
                .flexShrink(0)

                Text(step)
                  .fontSize(13).fontColor(C.t2).lineHeight(18).layoutWeight(1)
              }
              .width('100%')
              .alignItems(VerticalAlign.Top)
            })

            // Spotify optional note
            Column({ space: 4 }) {
              Text('🎵  Optional: Spotify Metadata')
                .fontSize(13).fontWeight(FontWeight.Bold).fontColor(C.crimson)
              Text('Create a free app at developer.spotify.com, add credentials to backend/.env file. Without this, Spotify links still work via YouTube search.')
                .fontSize(12).fontColor(C.t3).lineHeight(18)
            }
            .width('100%')
            .padding(12)
            .backgroundColor(C.crimsonSoft)
            .borderRadius(10)
            .border({ width: 1, color: `${C.crimson}25` })
            .alignItems(HorizontalAlign.Start)
            .margin({ top: 4 })
          }
          .width('100%')
          .padding(16)
          .backgroundColor(C.bg2)
          .borderRadius(12)
          .margin({ left: 16, right: 16, bottom: 20 })
          .alignItems(HorizontalAlign.Start)

          // ── About ──────────────────────────────────────────────
          this.SectionHeader('About')

          Column({ space: 8 }) {
            Row() {
              Text('Wavr')
                .fontSize(22).fontWeight(FontWeight.ExtraBold).fontColor(C.crimson)
              Text('  v1.0.0')
                .fontSize(13).fontColor(C.t3)
            }
            Text('Free music streaming via Jamendo (Creative Commons). Download from YouTube & Spotify via the Python backend server.')
              .fontSize(13).fontColor(C.t3).lineHeight(20)

            Column() {
              Text('⚠️  Legal Notice')
                .fontSize(12).fontWeight(FontWeight.Bold).fontColor(C.t2).margin({ bottom: 4 })
              Text('Downloads are for personal use only. Do not redistribute downloaded files. Respect copyright laws in your region.')
                .fontSize(12).fontColor(C.t3).lineHeight(18)
            }
            .width('100%')
            .padding(10)
            .backgroundColor(C.bg3)
            .borderRadius(8)
            .alignItems(HorizontalAlign.Start)
          }
          .width('100%')
          .padding(16)
          .backgroundColor(C.bg2)
          .borderRadius(12)
          .margin({ left: 16, right: 16, bottom: 40 })
          .alignItems(HorizontalAlign.Start)
        }
        .width('100%')
      }
      .layoutWeight(1)
      .scrollBar(BarState.Off)
    }
    .width('100%')
    .height('100%')
    .backgroundColor(C.bg)
  }

  @Builder SectionHeader(label: string) {
    Text(label.toUpperCase())
      .fontSize(11)
      .fontWeight(FontWeight.Bold)
      .fontColor(C.t3)
      .letterSpacing(1.2)
      .padding({ left: 20, bottom: 8 })
      .width('100%')
  }
}
