import urllib.request
import os

images = ["forest.jpg", "evening.jpg", "ocean.jpg", "morning.jpg", "library.jpg", "rain.jpg"]
audios = ["forest.mp3", "evening.mp3", "ocean.mp3", "morning.mp3", "library.mp3", "rain.mp3"]

image_url = "https://images.unsplash.com/photo-1510798831971-661eb04b3739?q=80&w=600&auto=format&fit=crop"
audio_url = "https://www.soundhelix.com/examples/mp3/SoundHelix-Song-1.mp3"

os.makedirs(os.path.join("assets", "images"), exist_ok=True)
os.makedirs(os.path.join("assets", "audio"), exist_ok=True)

for img in images:
    print(f"Downloading {img}...")
    try:
        urllib.request.urlretrieve(image_url, os.path.join("assets", "images", img))
    except Exception as e:
        print(f"Failed: {e}")

for aud in audios:
    print(f"Downloading {aud}...")
    try:
        urllib.request.urlretrieve(audio_url, os.path.join("assets", "audio", aud))
    except Exception as e:
        print(f"Failed: {e}")

print("Done.")
