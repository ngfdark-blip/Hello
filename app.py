import re
from typing import Literal, Optional

from fastapi import FastAPI, HTTPException
from fastapi.middleware.cors import CORSMiddleware
from pydantic import BaseModel
import yt_dlp

app = FastAPI(title="Y7 Media Vault API", version="1.0.0")

app.add_middleware(
    CORSMiddleware,
    allow_origins=["*"],
    allow_credentials=True,
    allow_methods=["*"],
    allow_headers=["*"],
)


class ExtractRequest(BaseModel):
    url: str
    mode: Literal["4k_mp4", "1080p_mp4", "mp3"] = "4k_mp4"


class ExtractResponse(BaseModel):
    title: Optional[str] = "Y7_Media"
    download_url: str
    ext: str


def sanitize_filename(name: str) -> str:
    cleaned = re.sub(r'[\\/:*?"<>|]+', "_", name).strip()
    return cleaned[:80] if cleaned else "Y7_Media"


def build_ydl_format(mode: str) -> str:
    if mode == "mp3":
        return "bestaudio/best"
    if mode == "1080p_mp4":
        return "bestvideo[height<=1080][ext=mp4]+bestaudio[ext=m4a]/best[height<=1080][ext=mp4]/best[height<=1080]/best"
    # Default: 4k_mp4 (highest available resolution up to 2160p/4K)
    return "bestvideo[height<=2160][ext=mp4]+bestaudio[ext=m4a]/bestvideo[height<=2160]+bestaudio/best[height<=2160]/best"


@app.get("/")
def health_check():
    return {"status": "ok", "service": "Y7 Media Vault API"}


@app.post("/extract", response_model=ExtractResponse)
def extract_media(req: ExtractRequest):
    raw_url = req.url.strip()
    if not raw_url.startswith(("http://", "https://")):
        raise HTTPException(status_code=400, detail="لینکێ میدیایێ یێ دروست نینە.")

    ydl_opts = {
        "quiet": True,
        "no_warnings": True,
        "noplaylist": True,
        "format": build_ydl_format(req.mode),
    }

    try:
        with yt_dlp.YoutubeDL(ydl_opts) as ydl:
            info = ydl.extract_info(raw_url, download=False)
    except Exception as exc:
        raise HTTPException(status_code=400, detail=f"نەشیا میدیایێ دەر بینیت: {exc}")

    if not info:
        raise HTTPException(status_code=404, detail="چ زانیاریێن میدیایێ نەهاتنە دیتن.")

    direct_url: Optional[str] = info.get("url")

    # If yt-dlp returns separate requested_formats (e.g., video + audio), pick a direct playable stream URL
    if not direct_url and isinstance(info.get("requested_formats"), list):
        for fmt in reversed(info["requested_formats"]):
            if fmt.get("url"):
                direct_url = fmt["url"]
                break

    if not direct_url and isinstance(info.get("formats"), list):
        for fmt in reversed(info["formats"]):
            if fmt.get("url") and fmt.get("vcodec") != "none":
                direct_url = fmt["url"]
                break

    if not direct_url:
        raise HTTPException(status_code=404, detail="لینکێ ڕاستەوخۆ یێ داگرتنێ نەهاتە دەرئینان.")

    title = sanitize_filename(info.get("title") or "Y7_Media")
    ext = "mp3" if req.mode == "mp3" else (info.get("ext") or "mp4")

    return ExtractResponse(
        title=title,
        download_url=direct_url,
        ext=ext,
    )
