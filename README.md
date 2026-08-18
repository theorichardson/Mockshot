# Mockshot

Simple iOS app for dropping app screenshots into an iPhone frame and exporting clean mockups.

## Features

- Pick a screenshot from Photos
- Share a screenshot from Photos (or elsewhere) into Mockshot via the iOS share sheet
- iPhone frame with accurate screen fit + Dynamic Island
- Background colors
- Export sizes: Story (9:16), Post (4:5), Square (1:1), Landscape (3:2), Wide (16:9), Cutout (transparent PNG)
- High-quality PNG export via the system share sheet
- Cutout export is a background-less PNG cropped tightly around the iPhone (and its shadow, if any)

## Cutout export

Pick **Export size → Cutout PNG** to export a transparent PNG cropped tightly around the iPhone. Shadows are included when one is selected; choose **None** for a silhouette-only file.

## Share from Photos

1. Open a screenshot in Photos
2. Tap Share → Mockshot
3. Mockshot opens with that screenshot already in the frame

If Mockshot doesn’t appear in the share sheet, tap **Edit Actions** / **More** and enable it.

**First build note:** both the app and share extension use the App Group `group.com.theodorerichardson.mockshot`. On first open in Xcode, confirm **Signing & Capabilities → App Groups** includes that identifier for the Mockshot and MockshotShare targets (Automatic signing usually creates it).

## Open in Xcode

```bash
cd ~/Projects/Mockshot
xcodegen generate
open Mockshot.xcodeproj
```

Select a simulator or device, then Run (⌘R).
