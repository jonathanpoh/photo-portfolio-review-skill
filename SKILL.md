---
name: portfolio-review
description: Comprehensive portfolio review for photography. Extract EXIF metadata, analyze composition/technical execution using vision models, generate ratings and critiques. Use when reviewing multiple photos for portfolio curation, getting feedback on photo quality, or identifying strongest work.
---

# Portfolio Review

Automated portfolio review workflow that extracts metadata, analyzes images with vision models, and generates comprehensive critiques with ratings.

## Workflow

### 1. Prepare Review

```bash
scripts/prepare-review.sh <image-directory> <output-directory>
```

This script:
- Extracts EXIF data from all JPG images in the source directory
- Creates a review manifest JSON file with metadata placeholders
- Copies images to the output directory for subagent access

**Output**: `review-manifest.json` in the output directory

### 2. Run Analysis

Spawn a subagent to analyze images sequentially with rate limit throttling:

```markdown
Use sessions_spawn with this task:

"Review {N} photographs sequentially using the image tool.

For each image in the directory, analyze with this prompt:
'Professional portfolio critique: 1. Description of subject/scene, 2. Composition and visual appeal analysis, 3. Technical execution assessment, 4. Meaningful critique for improvement, 5. Portfolio strength rating (1-10) with justification. Format as: Subject: [text], Composition: [text], Technique: [text], Critique: [text], Rating: [X/10] - [justification]. Keep critiques concise but substantive.'

Process images in alphabetical order. Wait 10 seconds between each image analysis to avoid rate limits.

Output format for each image:
### [filename]
[critique]

---
"

Model: qwen/qwen3-vl-30b via LMStudio (http://192.168.2.200:1234/v1)
Label: portfolio-review-batch
```

**Important**: Copy images to the subagent's sandbox directory first:
```bash
cp <output-directory>/*.jpg /home/jpoh/.openclaw/sandboxes/agent-main-<SUBAGENT_ID>/
```

You'll need to create the subagent first to get the sandbox ID, or use a stable sandbox location.

**Local Model (LMStudio)**: Use `qwen/qwen3-vl-30b` via LMStudio at `http://192.168.2.200:1234/v1`. This provides private, local image analysis with a 30B vision-language model — significantly more capable than Gemini flash for detailed photography critique.

### 3. Merge Results

```bash
scripts/merge-results.sh <output-directory>/review-manifest.json <subagent-output-file>
```

Parses the subagent's output and merges ratings/critiques back into the manifest JSON.

### 4. Generate Report

```bash
scripts/generate-report.sh <output-directory>/review-manifest.json <output-directory>/portfolio-report.md
```

Creates a human-readable markdown report grouped by tier:
- **Portfolio Keepers (8-10)**: Standout images
- **Strong Supporting (6-7)**: Solid work, not portfolio lead
- **Needs Work (≤5)**: What's missing, how to improve

## Metadata Format

See [references/manifest-schema.md](references/manifest-schema.md) for the complete review manifest JSON schema.

## Rate Limiting

The workflow includes 10-second delays between image analyses to stay within API rate limits (Google Gemini: 1M tokens/minute). For large batches (>50 images), consider splitting into multiple subagent runs.

## Orchestration Pattern

The three bash scripts are an orchestration layer, not standalone utilities. They handle metadata plumbing and result assembly while vision analysis is delegated to subagents via sessions_spawn:
- prepare-review.sh: Extracts EXIF, generates manifest
- subagent (spawned by agent): Performs vision analysis on each image
- merge-results.sh: Parses subagent output, merges critiques into manifest
- generate-report.sh: Renders the final markdown report

Don't judge script completeness by looking at merge-results.sh or generate-report.sh in isolation — their job is to slot subagent output into the right structure, not do the analysis themselves.

## Vision Model Options

**Default (remote):** google/gemini-3-flash-preview via OpenRouter — cheaper, fast, adequate for batch processing

**Local (LMStudio):** qwen/qwen3-vl-30b at http://192.168.2.200:1234 — more capable critique, private, no API limits. Use when image quality needs outweigh batch speed concerns.

Override the model in the subagent spawn task as needed.

## Tips

- **Clean exports**: Remove watermarks and export at full resolution for accurate critique
- **EXIF preservation**: Ensure EXIF data is intact (camera, lens, settings provide valuable context)
- **Composite/HDR shots**: Note in filenames or separate list, as EXIF won't show blending
- **Test run first**: Try with 5-10 images to validate workflow before processing full portfolio
