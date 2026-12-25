"""
Wavr Backend Server — HarmonyOS Edition
========================================
FastAPI server: YouTube & Spotify → MP3

Setup:
  pip install fastapi uvicorn yt-dlp spotipy python-dotenv aiofiles
  python server.py
"""

import json, os, re, uuid
from pathlib import Path
from typing import Optional

import uvicorn
from fastapi import FastAPI, HTTPException
from fastapi.middleware.cors import CORSMiddleware
from fastapi.responses import FileResponse
from pydantic import BaseModel

try:
    from dotenv import load_dotenv
    load_dotenv()
except ImportError:
    pass

try:
    import yt_dlp
    YTDLP_OK = True
except ImportError:
    YTDLP_OK = False
    print("⚠️  pip install yt-dlp")

SPOT_ID     = os.getenv("SPOTIFY_CLIENT_ID", "")
SPOT_SECRET = os.getenv("SPOTIFY_CLIENT_SECRET", "")
SPOT_OK     = False
try:
    import spotipy
    from spotipy.oauth2 import SpotifyClientCredentials
    if SPOT_ID and SPOT_SECRET:
        sp = spotipy.Spotify(auth_manager=SpotifyClientCredentials(
            client_id=SPOT_ID, client_secret=SPOT_SECRET))
        SPOT_OK = True
        print("✅ Spotify connected")
except ImportError:
    pass

DOWNLOADS = Path("downloads")
DOWNLOADS.mkdir(exist_ok=True)
META_FILE = Path("metadata.json")

app = FastAPI(title="Wavr Backend", version="1.0.0")
app.add_middleware(CORSMiddleware, allow_origins=["*"], allow_methods=["*"], allow_headers=["*"])

def load_meta() -> dict:
    if META_FILE.exists():
        try: return json.loads(META_FILE.read_text())
        except: return {}
    return {}

def save_meta(data: dict):
    META_FILE.write_text(json.dumps(data, indent=2))

class UrlReq(BaseModel):
    url: str

def is_yt(url):  return "youtube.com" in url or "youtu.be" in url
def is_sp(url):  return "spotify.com" in url
def sanitize(s): return re.sub(r'[<>:"/\\|?*\x00-\x1f]', '_', s)[:100]

def ytdlp_opts(out):
    return {
        "format": "bestaudio/best",
        "outtmpl": out,
        "noplaylist": True,
        "quiet": True,
        "no_warnings": True,
        "postprocessors": [
            {"key": "FFmpegExtractAudio", "preferredcodec": "mp3", "preferredquality": "192"},
            {"key": "FFmpegMetadata"},
        ],
        "addmetadata": True,
    }

def download_yt(url: str, tid: str) -> dict:
    if not YTDLP_OK: raise RuntimeError("yt-dlp not installed")
    out = str(DOWNLOADS / f"{tid}.%(ext)s")
    with yt_dlp.YoutubeDL(ytdlp_opts(out)) as ydl:
        info = ydl.extract_info(url, download=True)
    mp3 = DOWNLOADS / f"{tid}.mp3"
    if not mp3.exists():
        for ext in ["m4a","opus","webm","ogg"]:
            c = DOWNLOADS / f"{tid}.{ext}"
            if c.exists(): c.rename(mp3); break
    return {
        "id": tid,
        "title": info.get("title","Unknown"),
        "artist": info.get("uploader") or info.get("channel","Unknown"),
        "album": None,
        "thumbnail": info.get("thumbnail"),
        "duration": int(info.get("duration",0)),
        "file_path": str(mp3),
        "filename": mp3.name,
        "source": "youtube",
        "url": url,
    }

def sp_meta(url: str) -> Optional[dict]:
    if not SPOT_OK: return None
    m = re.search(r"track/([A-Za-z0-9]+)", url)
    if not m: return None
    try:
        t = sp.track(m.group(1))
        return {
            "title": t["name"],
            "artist": ", ".join(a["name"] for a in t["artists"]),
            "album": t["album"]["name"],
            "thumbnail": t["album"]["images"][0]["url"] if t["album"]["images"] else None,
            "duration": t["duration_ms"] // 1000,
        }
    except: return None

def download_sp(url: str, tid: str) -> dict:
    meta = sp_meta(url)
    query = f"ytsearch1:{meta['title']} {meta['artist']} audio" if meta else f"ytsearch1:{url}"
    if not YTDLP_OK: raise RuntimeError("yt-dlp not installed")
    out = str(DOWNLOADS / f"{tid}.%(ext)s")
    with yt_dlp.YoutubeDL(ytdlp_opts(out)) as ydl:
        info = ydl.extract_info(query, download=True)
        if "entries" in info and info["entries"]: info = info["entries"][0]
    mp3 = DOWNLOADS / f"{tid}.mp3"
    if not mp3.exists():
        for ext in ["m4a","opus","webm"]:
            c = DOWNLOADS / f"{tid}.{ext}"
            if c.exists(): c.rename(mp3); break
    return {
        "id": tid,
        "title": meta["title"] if meta else info.get("title","Unknown"),
        "artist": meta["artist"] if meta else info.get("uploader","Unknown"),
        "album": meta.get("album") if meta else None,
        "thumbnail": meta.get("thumbnail") if meta else info.get("thumbnail"),
        "duration": meta["duration"] if meta else int(info.get("duration",0)),
        "file_path": str(mp3),
        "filename": mp3.name,
        "source": "spotify",
        "url": url,
    }

@app.get("/health")
def health():
    return {"status":"ok","ytdlp":YTDLP_OK,"spotify":SPOT_OK,"version":"1.0.0"}

@app.post("/info")
def info(req: UrlReq):
    if not YTDLP_OK: raise HTTPException(503,"yt-dlp not installed")
    if is_sp(req.url):
        m = sp_meta(req.url)
        if m: return {**m,"source":"spotify","url":req.url}
    try:
        with yt_dlp.YoutubeDL({"quiet":True,"skip_download":True}) as ydl:
            i = ydl.extract_info(req.url, download=False)
        return {"title":i.get("title"),"artist":i.get("uploader"),"duration":i.get("duration",0),
                "thumbnail":i.get("thumbnail"),"source":"youtube","url":req.url}
    except Exception as e:
        raise HTTPException(400, str(e))

@app.post("/download")
def download(req: UrlReq):
    if not YTDLP_OK: raise HTTPException(503,"yt-dlp not installed")
    if not (is_yt(req.url) or is_sp(req.url)):
        raise HTTPException(400,"Must be YouTube or Spotify URL")
    tid = str(uuid.uuid4())[:8]
    try:
        r = download_sp(req.url,tid) if is_sp(req.url) else download_yt(req.url,tid)
    except Exception as e:
        raise HTTPException(500, str(e))
    if not Path(r["file_path"]).exists():
        raise HTTPException(500,"File not found after download")
    meta = load_meta(); meta[r["id"]] = r; save_meta(meta)
    r["file_path"] = f"/stream/{r['id']}"
    return r

@app.get("/downloads")
def list_downloads():
    meta = load_meta()
    out = []
    for tid, d in meta.items():
        mp3 = DOWNLOADS / f"{tid}.mp3"
        if mp3.exists():
            d2 = dict(d); d2["file_path"] = f"/stream/{tid}"; out.append(d2)
    return out

@app.delete("/downloads/{track_id}")
def delete_dl(track_id: str):
    meta = load_meta()
    if track_id not in meta: raise HTTPException(404,"Not found")
    for ext in ["mp3","m4a","opus","webm","jpg","png","webp"]:
        f = DOWNLOADS / f"{track_id}.{ext}"
        if f.exists(): f.unlink()
    del meta[track_id]; save_meta(meta)
    return {"deleted": track_id}

@app.get("/stream/{track_id}")
def stream(track_id: str):
    for ext in ["mp3","m4a","opus","webm"]:
        p = DOWNLOADS / f"{track_id}.{ext}"
        if p.exists():
            return FileResponse(p, media_type="audio/mpeg",
                headers={"Accept-Ranges":"bytes"})
    raise HTTPException(404,"Audio file not found")

if __name__ == "__main__":
    print("="*50)
    print("  🎵  Wavr Backend — HarmonyOS Edition")
    print("="*50)
    print(f"  yt-dlp:  {'✅' if YTDLP_OK else '❌ pip install yt-dlp'}")
    print(f"  Spotify: {'✅' if SPOT_OK else 'ℹ️  optional (.env)'}")
    print(f"  URL:     http://0.0.0.0:8000")
    print("="*50)
    uvicorn.run("server:app", host="0.0.0.0", port=8000, reload=False)
