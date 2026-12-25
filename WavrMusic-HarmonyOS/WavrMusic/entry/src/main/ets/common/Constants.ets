// ── Design Tokens ─────────────────────────────────────────────────────────────
export const C = {
  // Backgrounds
  bg:           '#080808',
  bg1:          '#0F0F0F',
  bg2:          '#161616',
  bg3:          '#1C1C1C',
  bg4:          '#242424',
  bg5:          '#2C2C2C',

  // Brand red
  crimson:      '#CC1122',
  crimsonDark:  '#9B0D1A',
  crimsonBright:'#E8192C',
  crimsonSoft:  '#1ACC1122',
  crimsonGlow:  '#33CC1122',

  // Text
  t1:           '#F2F2F2',
  t2:           '#AAAAAA',
  t3:           '#666666',
  t4:           '#3A3A3A',

  // Borders
  border:       '#282828',
  borderSoft:   '#1E1E1E',

  // Misc
  white:        '#FFFFFF',
  black:        '#000000',
  green:        '#1DB954',
  overlay:      '#CC080808',
} as const;

// ── Layout ────────────────────────────────────────────────────────────────────
export const Layout = {
  tabBarHeight:    62,
  miniPlayerHeight:68,
  statusBarHeight: 40,
  radius:          10,
  radiusMd:        14,
  radiusLg:        20,
} as const;

// ── AppStorage Keys ───────────────────────────────────────────────────────────
export const SK = {
  currentTrackJson: 'currentTrackJson',
  isPlaying:        'isPlaying',
  progressRatio:    'progressRatio',
  positionStr:      'positionStr',
  durationStr:      'durationStr',
  queueJson:        'queueJson',
  queueIndex:       'queueIndex',
  likedJson:        'likedJson',
  recentJson:       'recentJson',
  playlistsJson:    'playlistsJson',
  backendUrl:       'backendUrl',
  backendAvailable: 'backendAvailable',
  showNowPlaying:   'showNowPlaying',
  activeTabIndex:   'activeTabIndex',
  shuffle:          'shuffle',
  repeatMode:       'repeatMode',
  volume:           'volume',
  downloadTasksJson:'downloadTasksJson',
  downloadedJson:   'downloadedJson',
} as const;

// ── Jamendo ───────────────────────────────────────────────────────────────────
export const JAMENDO = {
  CLIENT_ID: 'b6747d04',
  BASE:      'https://api.jamendo.com/v3.0',
} as const;

// ── Genres ────────────────────────────────────────────────────────────────────
export const GENRES: Array<{ name: string; color: string; tag: string }> = [
  { name: 'Electronic', color: '#6C3BCE', tag: 'electronic' },
  { name: 'Pop',        color: '#CC1122', tag: 'pop'        },
  { name: 'Hip Hop',    color: '#D4780A', tag: 'hiphop'     },
  { name: 'Jazz',       color: '#0A6BA8', tag: 'jazz'       },
  { name: 'Rock',       color: '#1E4A1E', tag: 'rock'       },
  { name: 'Classical',  color: '#7B3F1A', tag: 'classical'  },
  { name: 'Ambient',    color: '#1C4A5A', tag: 'ambient'    },
  { name: 'Funk',       color: '#5A2D5A', tag: 'funk'       },
];

// ── Utilities ─────────────────────────────────────────────────────────────────
export function formatDuration(seconds: number): string {
  const m = Math.floor(seconds / 60);
  const s = Math.floor(seconds % 60);
  return `${m}:${s.toString().padStart(2, '0')}`;
}

export function formatMs(ms: number): string {
  return formatDuration(ms / 1000);
}

export function safeParseJson<T>(json: string, fallback: T): T {
  try {
    return JSON.parse(json) as T;
  } catch {
    return fallback;
  }
}

export function debounce(fn: Function, delay: number): (args: Object) => void {
  let timer: number = -1;
  return (args: Object) => {
    clearTimeout(timer);
    timer = setTimeout(() => fn(args), delay);
  };
}
