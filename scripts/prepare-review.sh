#!/usr/bin/env bash
set -euo pipefail

# Portfolio Review: Prepare Review
# Extracts EXIF metadata and creates review manifest

if [ $# -lt 2 ]; then
    echo "Usage: $0 <image-directory> <output-directory>"
    echo "Example: $0 ~/photos ./portfolio-review-output"
    exit 1
fi

IMAGE_DIR="$1"
OUTPUT_DIR="$2"

# Create output directory
mkdir -p "$OUTPUT_DIR"

# Find all JPG images
IMAGES=($(find "$IMAGE_DIR" -maxdepth 1 -type f \( -iname "*.jpg" -o -iname "*.jpeg" \) | sort))

if [ ${#IMAGES[@]} -eq 0 ]; then
    echo "Error: No JPG images found in $IMAGE_DIR"
    exit 1
fi

echo "Found ${#IMAGES[@]} images"
echo "Extracting EXIF data..."

# Start JSON array
echo "[" > "$OUTPUT_DIR/review-manifest.json"

for i in "${!IMAGES[@]}"; do
    IMAGE="${IMAGES[$i]}"
    FILENAME=$(basename "$IMAGE")
    
    # Extract EXIF data
    CAMERA=$(exiftool -s -s -s -Make "$IMAGE" 2>/dev/null || echo "Unknown")
    MODEL=$(exiftool -s -s -s -Model "$IMAGE" 2>/dev/null || echo "Unknown")
    LENS=$(exiftool -s -s -s -LensModel "$IMAGE" 2>/dev/null || echo "Unknown")
    FOCAL=$(exiftool -s -s -s -FocalLength "$IMAGE" 2>/dev/null || echo "Unknown")
    APERTURE=$(exiftool -s -s -s -FNumber "$IMAGE" 2>/dev/null || echo "Unknown")
    SHUTTER=$(exiftool -s -s -s -ExposureTime "$IMAGE" 2>/dev/null || echo "Unknown")
    ISO=$(exiftool -s -s -s -ISO "$IMAGE" 2>/dev/null || echo "Unknown")
    DATE=$(exiftool -s -s -s -DateTimeOriginal "$IMAGE" 2>/dev/null || echo "Unknown")
    
    # Build JSON object
    cat >> "$OUTPUT_DIR/review-manifest.json" << EOF
  {
    "filename": "$FILENAME",
    "path": "$IMAGE",
    "metadata": {
      "camera": "$CAMERA",
      "model": "$MODEL",
      "lens": "$LENS",
      "focal_length": "$FOCAL",
      "aperture": "$APERTURE",
      "shutter_speed": "$SHUTTER",
      "iso": "$ISO",
      "date": "$DATE"
    },
    "critique": null,
    "rating": null,
    "portfolio_tier": null
  }
EOF
    
    # Add comma if not last element
    if [ $i -lt $((${#IMAGES[@]} - 1)) ]; then
        echo "," >> "$OUTPUT_DIR/review-manifest.json"
    fi
    
    echo "  - $FILENAME"
done

# Close JSON array
echo "]" >> "$OUTPUT_DIR/review-manifest.json"

echo ""
echo "EXIF extraction complete!"
echo "Manifest created: $OUTPUT_DIR/review-manifest.json"
echo ""
echo "Next step: Copy images to subagent sandbox and run analysis"
