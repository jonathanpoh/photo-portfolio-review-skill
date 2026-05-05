# Review Manifest Schema

The review manifest is a JSON array containing one object per reviewed image.

## Schema

```json
[
  {
    "filename": "string",          // Image filename (e.g., "IMG_7955.jpg")
    "path": "string",              // Full path to original image
    "metadata": {
      "camera": "string",          // Camera make (e.g., "Canon", "Apple")
      "model": "string",           // Camera model (e.g., "EOS R5", "iPhone 13 Pro")
      "lens": "string",            // Lens model (e.g., "RF 24-70mm F2.8")
      "focal_length": "string",    // Focal length (e.g., "35mm", "50.0 mm")
      "aperture": "string",        // F-stop (e.g., "f/2.8", "5.6")
      "shutter_speed": "string",   // Exposure time (e.g., "1/250", "2.5")
      "iso": "string",             // ISO value (e.g., "100", "3200")
      "date": "string"             // Date taken (e.g., "2025:08:28 18:59:00")
    },
    "critique": "string | null",   // AI-generated critique text
    "rating": "number | null",     // Strength rating (1-10)
    "portfolio_tier": "string | null"  // "keeper" | "supporting" | "cut"
  }
]
```

## Portfolio Tiers

- **keeper** (rating 8-10): Portfolio standouts with strong composition, execution, impact
- **supporting** (rating 6-7): Solid technical work, not portfolio lead material
- **cut** (rating ≤5): Images with significant areas for improvement

## Example

```json
[
  {
    "filename": "CaboEspichel_FullMoon.jpg",
    "path": "/home/user/photos/CaboEspichel_FullMoon.jpg",
    "metadata": {
      "camera": "Canon",
      "model": "EOS R5",
      "lens": "RF 24-70mm F2.8 L IS USM",
      "focal_length": "70.0 mm",
      "aperture": "2.8",
      "shutter_speed": "1/250",
      "iso": "400",
      "date": "2025:11:15 21:30:45"
    },
    "critique": "Lighthouse with full moon aligned behind lantern. Excellent planning and execution, precise alignment, striking contrast. Light beams add movement. Minor noise in shadows (expected for night photography).",
    "rating": 9,
    "portfolio_tier": "keeper"
  }
]
```
