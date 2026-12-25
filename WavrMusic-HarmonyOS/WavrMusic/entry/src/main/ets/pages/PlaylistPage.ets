import { C, SK } from '../common/Constants';
import { Track, Playlist } from '../models/Track';
import { StorageService } from '../services/StorageService';
import { TrackRow } from '../components/TrackRow';
import router from '@ohos.router';
import promptAction from '@ohos.promptAction';

@Entry
@Component
struct PlaylistPage {
  @State playlist: Playlist = new Playlist();
  @StorageLink(SK.playlistsJson) playlistsJson: string = '[]';
  private playlistId: string = '';

  aboutToAppear(): void {
    const params = router.getParams() as Record<string, string>;
    this.playlistId = params['playlistId'] || '';
    this.loadPlaylist();
  }

  private loadPlaylist(): void {
    const playlists = StorageService.getPlaylists();
    const found = playlists.find(p => p.id === this.playlistId);
    if (found) this.playlist = found;
  }

  private get tracks(): Track[] {
    // Re-derive from storage to stay reactive
    const playlists = StorageService.getPlaylists();
    return playlists.find(p => p.id === this.playlistId)?.tracks ?? [];
  }

  build() {
    Column() {
      // ── App bar ──────────────────────────────────────────────
      Stack({ alignContent: Alignment.TopStart }) {
        // Background gradient
        Column()
          .width('100%')
          .height(200)
          .linearGradient({
            angle: 180,
            colors: [[C.bg2, 0.0], [`${C.bg}00`, 1.0]]
          })

        // Emoji center
        Column() {
          Text(this.playlist.emoji || '🎵')
            .fontSize(64)
        }
        .width('100%')
        .height(200)
        .justifyContent(FlexAlign.Center)
        .alignItems(HorizontalAlign.Center)
        .padding({ top: 50 })

        // Nav row
        Row() {
          Button({ type: ButtonType.Circle }) {
            Image($r('sys.media.ohos_ic_public_arrow_left'))
              .width(22).height(22).fillColor(C.t1)
          }
          .width(40).height(40).backgroundColor(Color.Transparent)
          .onClick(() => router.back())

          Blank()

          if (this.playlist.id !== 'liked') {
            Button({ type: ButtonType.Circle }) {
              Image($r('sys.media.ohos_ic_public_delete'))
                .width(20).height(20).fillColor(C.t3)
            }
            .width(40).height(40).backgroundColor(Color.Transparent)
            .onClick(() => {
              promptAction.showDialog({
                title: 'Delete Playlist',
                message: `Delete "${this.playlist.name}"? This cannot be undone.`,
                buttons: [
                  { text: 'Cancel', color: C.t3 },
                  { text: 'Delete', color: C.crimson },
                ]
              }).then(res => {
                if (res.index === 1) {
                  StorageService.deletePlaylist(this.playlist.id);
                  router.back();
                }
              });
            })
          }
        }
        .width('100%')
        .padding({ top: 50, left: 8, right: 8 })
      }
      .height(200)
      .width('100%')

      // Playlist name + count
      Column({ space: 4 }) {
        Text(this.playlist.name)
          .fontSize(22)
          .fontWeight(FontWeight.ExtraBold)
          .fontColor(C.t1)
        Text(`${this.tracks.length} tracks`)
          .fontSize(12).fontColor(C.t3)
      }
      .width('100%')
      .padding({ left: 16, right: 16, bottom: 12 })
      .alignItems(HorizontalAlign.Start)

      // Tracks
      if (this.tracks.length === 0) {
        Column({ space: 12 }) {
          Image($r('sys.media.ohos_ic_public_queue_music'))
            .width(48).height(48).fillColor(C.t4)
          Text('Playlist is empty')
            .fontSize(16).fontWeight(FontWeight.SemiBold).fontColor(C.t2)
          Text('Like tracks or search to add music here')
            .fontSize(13).fontColor(C.t3).textAlign(TextAlign.Center)
        }
        .layoutWeight(1)
        .justifyContent(FlexAlign.Center)
        .alignItems(HorizontalAlign.Center)
        .padding(24)
      } else {
        List() {
          ForEach(this.tracks, (t: Track, i: number) => {
            ListItem() {
              TrackRow({
                track: t,
                queue: this.tracks,
                index: i,
                showIndex: true,
                onMoreTap: this.playlist.id !== 'liked' ? () => {
                  StorageService.removeTrackFromPlaylist(this.playlist.id, t.id);
                  this.loadPlaylist();
                } : undefined
              })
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
