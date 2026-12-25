import { C, SK } from '../common/Constants';
import { Track, Playlist } from '../models/Track';
import { StorageService } from '../services/StorageService';
import { TrackRow } from '../components/TrackRow';
import router from '@ohos.router';
import promptAction from '@ohos.promptAction';

@Component
export struct LibraryTab {
  @State activeTab: number = 0;
  @StorageLink(SK.playlistsJson) playlistsJson: string = '[]';
  @StorageLink(SK.likedJson) likedJson: string = '[]';
  @StorageLink(SK.recentJson) recentJson: string = '[]';

  private get playlists(): Playlist[] {
    try {
      const arr = JSON.parse(this.playlistsJson) as Record<string, Object>[];
      return arr.map(j => Playlist.fromJson(j));
    } catch { return []; }
  }

  private get likedTracks(): Track[] {
    const pl = this.playlists.find(p => p.id === 'liked');
    return pl?.tracks ?? [];
  }

  private get recentTracks(): Track[] {
    try {
      const arr = JSON.parse(this.recentJson) as Record<string, Object>[];
      return arr.map(j => Track.fromJson(j));
    } catch { return []; }
  }

  private showCreateDialog(): void {
    promptAction.showDialog({
      title: 'New Playlist',
      message: 'Enter a name for your playlist:',
      buttons: [
        { text: 'Cancel', color: C.t3 },
        { text: 'Create', color: C.crimson },
      ]
    }).then((result) => {
      if (result.index === 1) {
        StorageService.createPlaylist('My Playlist ' + new Date().toLocaleDateString());
      }
    });
  }

  build() {
    Column() {
      // ── Header ────────────────────────────────────────────────
      Row() {
        Text('Your Library')
          .fontSize(26)
          .fontWeight(FontWeight.ExtraBold)
          .fontColor(C.t1)
          .layoutWeight(1)

        Button({ type: ButtonType.Circle }) {
          Image($r('sys.media.ohos_ic_public_add'))
            .width(20)
            .height(20)
            .fillColor(C.t2)
        }
        .width(36)
        .height(36)
        .backgroundColor(C.bg3)
        .onClick(() => this.showCreateDialog())
      }
      .width('100%')
      .padding({ top: 50, left: 16, right: 16, bottom: 16 })

      // ── Tab selector ──────────────────────────────────────────
      Row() {
        ForEach(
          [
            { label: 'Playlists', count: this.playlists.length },
            { label: 'Liked', count: this.likedTracks.length },
            { label: 'Recent', count: this.recentTracks.length },
          ],
          (item: { label: string, count: number }, i: number) => {
            Column() {
              Text(`${item.label}`)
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

      // ── Content ───────────────────────────────────────────────
      if (this.activeTab === 0) {
        this.PlaylistsContent()
      } else if (this.activeTab === 1) {
        this.LikedContent()
      } else {
        this.RecentContent()
      }
    }
    .width('100%')
    .height('100%')
    .backgroundColor(C.bg)
  }

  @Builder PlaylistsContent() {
    if (this.playlists.length === 0) {
      Column({ space: 12 }) {
        Image($r('sys.media.ohos_ic_public_music'))
          .width(48).height(48).fillColor(C.t4)
        Text('No playlists yet')
          .fontSize(16).fontWeight(FontWeight.SemiBold).fontColor(C.t2)
        Text('Tap + to create your first playlist')
          .fontSize(13).fontColor(C.t3)
      }
      .layoutWeight(1)
      .justifyContent(FlexAlign.Center)
      .alignItems(HorizontalAlign.Center)
    } else {
      List() {
        ForEach(this.playlists, (pl: Playlist) => {
          ListItem() {
            Row({ space: 12 }) {
              Column() {
                Text(pl.emoji || '🎵')
                  .fontSize(22)
              }
              .width(50)
              .height(50)
              .backgroundColor(pl.id === 'liked' ? C.crimsonSoft : C.bg3)
              .borderRadius(8)
              .justifyContent(FlexAlign.Center)
              .alignItems(HorizontalAlign.Center)

              Column({ space: 3 }) {
                Text(pl.name)
                  .fontSize(14)
                  .fontWeight(FontWeight.SemiBold)
                  .fontColor(C.t1)
                  .maxLines(1)
                  .textOverflow({ overflow: TextOverflow.Ellipsis })
                Text(`${pl.tracks.length} tracks`)
                  .fontSize(12)
                  .fontColor(C.t3)
              }
              .layoutWeight(1)
              .alignItems(HorizontalAlign.Start)

              Image($r('sys.media.ohos_ic_public_arrow_right'))
                .width(16).height(16).fillColor(C.t4)
            }
            .width('100%')
            .padding({ left: 16, right: 16, top: 10, bottom: 10 })
            .backgroundColor(C.bg2)
            .borderRadius(10)
            .margin({ left: 16, right: 16, bottom: 8 })
            .onClick(() => {
              router.pushUrl({
                url: 'pages/PlaylistPage',
                params: { playlistId: pl.id }
              });
            })
          }
        })
        ListItem() { Column().height(80) }
      }
      .layoutWeight(1)
      .scrollBar(BarState.Off)
      .padding({ top: 8 })
    }
  }

  @Builder LikedContent() {
    if (this.likedTracks.length === 0) {
      Column({ space: 12 }) {
        Image($r('sys.media.ohos_ic_public_favor'))
          .width(48).height(48).fillColor(C.t4)
        Text('No liked songs yet')
          .fontSize(16).fontWeight(FontWeight.SemiBold).fontColor(C.t2)
        Text('Heart any track to save it here')
          .fontSize(13).fontColor(C.t3)
      }
      .layoutWeight(1)
      .justifyContent(FlexAlign.Center)
      .alignItems(HorizontalAlign.Center)
    } else {
      List() {
        ForEach(this.likedTracks, (t: Track, i: number) => {
          ListItem() {
            TrackRow({ track: t, queue: this.likedTracks, index: i, showIndex: true })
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

  @Builder RecentContent() {
    if (this.recentTracks.length === 0) {
      Column({ space: 12 }) {
        Image($r('sys.media.ohos_ic_public_clock'))
          .width(48).height(48).fillColor(C.t4)
        Text('No recent plays')
          .fontSize(16).fontWeight(FontWeight.SemiBold).fontColor(C.t2)
      }
      .layoutWeight(1)
      .justifyContent(FlexAlign.Center)
      .alignItems(HorizontalAlign.Center)
    } else {
      List() {
        ForEach(this.recentTracks, (t: Track, i: number) => {
          ListItem() {
            TrackRow({ track: t, queue: this.recentTracks, index: i })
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
