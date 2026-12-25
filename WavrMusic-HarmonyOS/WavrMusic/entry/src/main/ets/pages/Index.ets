import { C, Layout, SK } from '../common/Constants';
import { MiniPlayer } from '../components/MiniPlayer';
import { HomeTab } from '../components/HomeTab';
import { SearchTab } from '../components/SearchTab';
import { LibraryTab } from '../components/LibraryTab';
import { DownloadsTab } from '../components/DownloadsTab';
import router from '@ohos.router';

interface NavItem {
  label: string;
  activeIcon: Resource;
  icon: Resource;
}

@Entry
@Component
struct Index {
  @State currentTab: number = 0;
  @StorageLink(SK.currentTrackJson) currentTrackJson: string = '';

  private readonly navItems: NavItem[] = [
    {
      label: 'Home',
      activeIcon: $r('sys.media.ohos_ic_public_home_filled'),
      icon: $r('sys.media.ohos_ic_public_home'),
    },
    {
      label: 'Search',
      activeIcon: $r('sys.media.ohos_ic_public_search_filled'),
      icon: $r('sys.media.ohos_ic_public_search'),
    },
    {
      label: 'Library',
      activeIcon: $r('sys.media.ohos_ic_public_music'),
      icon: $r('sys.media.ohos_ic_public_music'),
    },
    {
      label: 'Downloads',
      activeIcon: $r('sys.media.ohos_ic_public_download'),
      icon: $r('sys.media.ohos_ic_public_download'),
    },
    {
      label: 'Settings',
      activeIcon: $r('sys.media.ohos_ic_public_settings'),
      icon: $r('sys.media.ohos_ic_public_settings'),
    },
  ];

  build() {
    Column() {
      // ── Main content ──────────────────────────────────────────
      Stack({ alignContent: Alignment.TopStart }) {
        // Tabs rendered via conditional — keeps state between switches
        Column() {
          if (this.currentTab === 0) { HomeTab() }
          else if (this.currentTab === 1) { SearchTab() }
          else if (this.currentTab === 2) { LibraryTab() }
          else if (this.currentTab === 3) { DownloadsTab() }
        }
        .width('100%')
        .height('100%')
      }
      .layoutWeight(1)

      // ── Mini player ───────────────────────────────────────────
      if (this.currentTrackJson) {
        MiniPlayer()
      }

      // ── Tab bar ───────────────────────────────────────────────
      Row() {
        ForEach(this.navItems, (item: NavItem, i: number) => {
          Column({ space: 3 }) {
            // Active indicator
            Column()
              .width(this.currentTab === i ? 36 : 0)
              .height(3)
              .backgroundColor(C.crimson)
              .borderRadius(2)
              .margin({ bottom: 2 })
              .animation({ duration: 200, curve: Curve.EaseOut })

            Image(this.currentTab === i ? item.activeIcon : item.icon)
              .width(22)
              .height(22)
              .fillColor(this.currentTab === i ? C.crimson : C.t3)

            Text(item.label)
              .fontSize(9)
              .fontWeight(this.currentTab === i ? FontWeight.Bold : FontWeight.Medium)
              .fontColor(this.currentTab === i ? C.crimson : C.t3)
              .letterSpacing(0.3)
          }
          .layoutWeight(1)
          .height(Layout.tabBarHeight)
          .justifyContent(FlexAlign.Center)
          .alignItems(HorizontalAlign.Center)
          .onClick(() => {
            if (i === 4) {
              // Settings — push as page
              router.pushUrl({ url: 'pages/SettingsPage' });
            } else {
              this.currentTab = i;
            }
          })
        })
      }
      .width('100%')
      .height(Layout.tabBarHeight)
      .backgroundColor(C.bg1)
      .border({ width: { top: 1 }, color: C.border })
      .padding({ bottom: 0 })
    }
    .width('100%')
    .height('100%')
    .backgroundColor(C.bg)
  }
}
