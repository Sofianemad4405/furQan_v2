import urllib.request
import os

url = "https://raw.githubusercontent.com/google/material-design-icons/master/png/social/notifications/materialicons/48dp/2x/baseline_notifications_white_48dp.png"
output_path = "android/app/src/main/res/drawable/ic_notification.png"

# Ensure drawable dir exists
os.makedirs(os.path.dirname(output_path), exist_ok=True)

urllib.request.urlretrieve(url, output_path)
print("Saved ic_notification.png")
