# Last Sins — Stage 1 Android Prototype v2 (Virtual TEC)

A **Godot 4.3** Android prototype featuring:
- A 3D test arena with lighting and landmarks
- **Zhen** placeholder character (charcoal/midnight-blue silhouette + blade)
- **Keeper** placeholder enemy (*Volt Fox (Placeholder)*) with health, hit flash, knockback, and defeat state
- Real combat hit detection (`Area3D` swing hitbox) and a **Keeper health bar** on the HUD
- Third-person orbit camera (drag right side of screen)
- Mobile touch controls (left virtual joystick + **ATK**, **DODGE**, **JUMP** buttons)
- Automated **GitHub Actions** workflow (`barichello/godot-ci:4.3`) with template/SDK verification and headless import before exporting the debug `.apk`

## How to Build the APK on Your Phone (No PC)

1. Unzip this folder and upload all files (including the hidden `.github/workflows/build-android.yml` file) to your GitHub repository.
2. Open your repository on **github.com** in your phone browser.
3. Tap the **Actions** tab → select **Build Android APK** → wait for the green checkmark.
4. Scroll to **Artifacts** and tap **last-sins-debug-apk** to download the `.apk`.
5. Tap the downloaded APK on your Android phone to install and play!
