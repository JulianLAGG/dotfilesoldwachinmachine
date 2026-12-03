#!/bin/bash
GTK_CSS="$HOME/.config/gtk-3.0/noctalia.css"
YTM_DIR="$HOME/.config/YouTube Music Desktop App"
YTM_CSS="$YTM_DIR/custom.css"
YTM_CONFIG="$YTM_DIR/config.json"

mkdir -p "$YTM_DIR"

if [ -f "$GTK_CSS" ]; then
    ACCENT=$(grep "@define-color accent_color" "$GTK_CSS" | head -n1 | awk '{print $3}' | tr -d ';')
    ACCENT_FG=$(grep "@define-color accent_fg_color" "$GTK_CSS" | head -n1 | awk '{print $3}' | tr -d ';')
    BG=$(grep "@define-color window_bg_color" "$GTK_CSS" | head -n1 | awk '{print $3}' | tr -d ';')
    SURFACE=$(grep "@define-color headerbar_bg_color" "$GTK_CSS" | head -n1 | awk '{print $3}' | tr -d ';')
    FG=$(grep "@define-color window_fg_color" "$GTK_CSS" | head -n1 | awk '{print $3}' | tr -d ';')
fi

# Fallback defaults if values not found
ACCENT=${ACCENT:-#acc7ff}
ACCENT_FG=${ACCENT_FG:-#0f2f60}
BG=${BG:-#111318}
SURFACE=${SURFACE:-#1e2025}
FG=${FG:-#e2e2e9}

cat <<CSSEOF > "$YTM_CSS"
/* Auto-generated YouTube Music Desktop Theme from Noctalia / Material You */
:root {
  --ytmusic-brand-background-solid: ${BG} !important;
  --ytmusic-general-background-a: ${BG} !important;
  --ytmusic-general-background-b: ${BG} !important;
  --ytmusic-general-background-c: ${SURFACE} !important;
  --ytmusic-head-background: ${SURFACE} !important;
  --ytmusic-nav-bar: ${SURFACE} !important;
  --ytmusic-player-bar-background: ${SURFACE} !important;
  --ytmusic-dialog-background: ${SURFACE} !important;
  --ytmusic-search-background: ${SURFACE} !important;
  --ytmusic-overlay-background-brand-color: ${BG} !important;
  --ytmusic-primary-text-color: ${FG} !important;
  --ytmusic-secondary-text-color: #c4c6d0 !important;
  --ytmusic-tertiary-text-color: #8e9099 !important;
  --ytmusic-brand-link-text: ${ACCENT} !important;
  --ytmusic-static-brand-red: ${ACCENT} !important;
  --ytmusic-color-black1: ${BG} !important;
  --ytmusic-color-black4: ${SURFACE} !important;
  --ytmusic-play-button-color: ${ACCENT} !important;
  --ytmusic-setting-option-color: ${ACCENT} !important;
  --yt-spec-brand-background-solid: ${BG} !important;
  --yt-spec-general-background-a: ${BG} !important;
  --yt-spec-general-background-b: ${BG} !important;
  --yt-spec-badge-chip-background: ${SURFACE} !important;
  --yt-spec-text-primary: ${FG} !important;
  --yt-spec-text-secondary: #c4c6d0 !important;
  --yt-spec-brand-link-text: ${ACCENT} !important;
  --yt-spec-static-brand-red: ${ACCENT} !important;
  --yt-spec-icon-active-other: ${ACCENT} !important;
}

body, html, ytmusic-app, ytmusic-browse-response, ytmusic-player-page {
  background-color: var(--ytmusic-general-background-a) !important;
}

ytmusic-nav-bar {
  background-color: var(--ytmusic-nav-bar) !important;
  border-bottom: 1px solid rgba(255, 255, 255, 0.08) !important;
}

ytmusic-guide-renderer, ytmusic-guide-section-renderer {
  background-color: var(--ytmusic-general-background-c) !important;
}

ytmusic-player-bar {
  background-color: var(--ytmusic-player-bar-background) !important;
  border-top: 1px solid rgba(255, 255, 255, 0.08) !important;
}

#progress-bar.ytmusic-player-bar,
#progress-bar.ytmusic-player-bar[focused] {
  --paper-slider-active-color: ${ACCENT} !important;
  --paper-slider-knob-color: ${ACCENT} !important;
}

paper-slider#volume-slider {
  --paper-slider-active-color: ${ACCENT} !important;
  --paper-slider-knob-color: ${ACCENT} !important;
}

ytmusic-play-button-shape {
  --ytmusic-play-button-icon-color: ${ACCENT} !important;
}

ytmusic-chip-cloud-chip-renderer[is-selected] a {
  background-color: ${ACCENT} !important;
  color: ${ACCENT_FG} !important;
}
CSSEOF
