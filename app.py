from fastapi import FastAPI, HTTPException
from pydantic import BaseModel
import yt_dlp

app = FastAPI(title="Y7 Media Extractor API")

class ExtractRequest(BaseModel):
    url: str
    mode: str = "4k_mp4"  # 4k_mp4 | 1080p_mp4 | mp3

@app.post("/extract")
def extract_media(req: ExtractRequest):
    if req.mode == "mp3":
        ydl_opts = {
            "format": "bestaudio/best",
            "quiet": True,
            "noplaylist": True,
        }
    elif req.mode == "4k_mp4":
        ydl_opts = {
            "format": "bestvideo[height<=2160][ext=mp4]+bestaudio[ext=m4a]/best[ext=mp4]/best",
            "quiet": True,
            "noplaylist": True,
        }
    else:
        ydl_opts = {
            "format": "bestvideo[height<=1080][ext=mp4]+bestaudio[ext=m4a]/best[ext=mp4]/best",
            "quiet": True,
            "noplaylist": True,
        }

    try:
        with yt_dlp.YoutubeDL(ydl_opts) as ydl:
            info = ydl.extract_info(req.url, download=False)
            direct_url = info.get("url")
            if not direct_url and "requested_formats" in info and info["requested_formats"]:
                direct_url = info["requested_formats"][0].get("url")
            if not direct_url:
                raise HTTPException(status_code=404, detail="لینکێ ڕاستەقینە نەهاتە دیتن.")
            return {
                "title": info.get("title", "media"),
                "download_url": direct_url,
                "ext": info.get("ext", "mp4"),
            }
    except HTTPException:
        raise
    except Exception as exc:
        raise HTTPException(status_code=400, detail=str(exc))
