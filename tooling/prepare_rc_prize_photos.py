"""Cache approved catalogue image sources in the build. Never fabricate a missing photo."""
import io
import json
import re
from concurrent.futures import ThreadPoolExecutor
from pathlib import Path
from urllib.request import Request, urlopen
from PIL import Image, ImageOps

SOURCES = {
  "iPhone 18 Pro Max": "https://www.fkaysmartphone.co.ke/web/image/625029-c40cb6ec/apple-iphone-18-pro-max-11.jpg",
  "Galaxy Z Fold8 Ultra": "https://cdn.shopify.com/s/files/1/0024/9803/5810/files/Fold8_Ultra_54d709ea-e61a-4d28-9814-ff49da2ede79.png?v=1784173266&width=1280",
  "Galaxy S26 Ultra": "https://cdn.shopify.com/s/files/1/0641/9388/8321/files/50097863_1045908.png?v=1772440243",
  "Galaxy Z Fold8": "https://shop.samsung.com/ie/images/products/30619/39368/2000x2000/H8Mid512.webp",
  "Galaxy Z Flip8": "https://t.vietgiaitri.com/2026/7/8/nhung-nang-cap-dang-chu-y-cua-samsung-galaxy-z-flip8-gia-tu-3199-trieu-tai-viet-nam-800x576-857-7739679.webp",
  "Galaxy Z Flip7": "https://ktstore.net/img/thumb/flip7_blue.png",
  "PlayStation 5": "https://gmedia.playstation.com/is/image/SIEPDC/ps5-slim-edition-left-image-block-01-en-24jun24?%24native%24=",
  "PS5 HD Camera": "https://gmedia.playstation.com/is/image/SIEPDC/hd-camera-video-block-ps5-01-en-14jul20?%24native%24=",
  "DJI Avata 2": "https://se-cdn.djiits.com/tpc/uploads/spu_bundle/cover/7b0aaa43cc6ad0897614e18434d8e10d%40small.png",
  "iPhone 17": "https://youget.pt/245640-large_default/apple-iphone-17-63-256gb-verde-salvia.jpg",
  "iPhone 17 Pro Max": "https://shopaz.vteximg.com.br/arquivos/ids/741984/-assets-vtex.catalog-images-products-8732184073ltclmZUaM5VUqorH67Dtfh3mAHxTsdbtZwqqJs___34d9314a05fc715eee14d5382788f364.jpg"
}
OUT = Path("assets/image")
LIMIT = 12 * 1024 * 1024

def prepare(item):
    name, url = item
    slug = re.sub(r"[^a-z0-9]+", "_", name.lower())
    path = OUT / f"rc_prize_{slug}.webp"
    cached = Path(__file__).parent / 'prize_cache' / (path.name + '.b64')
    if cached.is_file():
        import base64
        path.write_bytes(base64.b64decode(cached.read_bytes(), validate=True))
        return {"name": name, "source": url, "bundled": True}
    try:
        req = Request(url, headers={"User-Agent": "Mozilla/5.0 (RoyalOne catalogue build)", "Accept": "image/*"})
        with urlopen(req, timeout=16) as response:
            data = response.read(LIMIT + 1)
        if len(data) > LIMIT:
            raise ValueError("image too large")
        with Image.open(io.BytesIO(data)) as original:
            if original.width * original.height > 32_000_000:
                raise ValueError("image exceeds pixel limit")
            im = ImageOps.exif_transpose(original).convert("RGBA")
            im.thumbnail((1200, 1200), Image.Resampling.LANCZOS)
            im.save(path, format="WEBP", quality=94, method=5)
        return {"name": name, "source": url, "bundled": True}
    except Exception as exc:
        path.unlink(missing_ok=True)
        return {"name": name, "source": url, "bundled": False, "reason": type(exc).__name__}

if __name__ == "__main__":
    OUT.mkdir(parents=True, exist_ok=True)
    with ThreadPoolExecutor(max_workers=5) as pool:
        report = list(pool.map(prepare, SOURCES.items()))
    print(json.dumps(report, ensure_ascii=False, indent=2))
    print("Bundled images:", sum(row["bundled"] for row in report), "/", len(report))
