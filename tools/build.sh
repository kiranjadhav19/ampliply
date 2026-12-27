#!/usr/bin/env bash
# ------------------------------------------------------------------
# Ampliply static site builder.
#
# The site in the repo root is plain, ready-to-host HTML — you can edit
# those files directly if you prefer. This script exists so the shared
# <head>, navigation and footer only live in one place: it wraps each
# body file in tools/src/ with the shell below and writes the result.
#
#   ./tools/build.sh
#
# Tokens replaced in every body file:
#   {{BASE}}     relative path back to the site root ("" or "../")
#   {{UPDATED}}  the "last updated" date for legal pages
# ------------------------------------------------------------------
set -euo pipefail
cd "$(dirname "$0")/.."

SITE_URL="https://ampliply.com"
# Default "last updated" for legal pages. A page keeps its own date until its text
# actually changes, so a document is never re-dated just because another one was —
# pass an 8th argument to build_page to override it for that page.
UPDATED="27 November 2026"
# Pages whose text actually changed in a given round. Everything else keeps $UPDATED.
UPDATED_CURRENT="1 December 2026"
# 18 December: the master policy gained a fourth app supplement, and the Breeze policy
# was corrected — it had claimed infrared transmission needs no Android permission, which
# is wrong; TRANSMIT_IR is real and the app declares it.
UPDATED_BREEZE="18 December 2026"
# 27 December: Plip added. The master policy gained its supplement, and it and the terms
# stopped saying every app is ad-supported.
UPDATED_PLIP="27 December 2026"

esc() { printf '%s' "$1" | sed -e 's/[&/\]/\\&/g'; }

# --- shared chrome -------------------------------------------------
emit_head() { # $1 base  $2 title  $3 description  $4 canonical path
  local base="$1" title="$2" desc="$3" path="$4"
  cat <<HTML
<!doctype html>
<html lang="en">
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<title>${title}</title>
<meta name="description" content="${desc}">
<link rel="canonical" href="${SITE_URL}${path}">
<meta name="theme-color" content="#07080C" media="(prefers-color-scheme: dark)">
<meta name="theme-color" content="#FAF9F6" media="(prefers-color-scheme: light)">
<meta property="og:site_name" content="Ampliply">
<meta property="og:type" content="website">
<meta property="og:title" content="${title}">
<meta property="og:description" content="${desc}">
<meta property="og:url" content="${SITE_URL}${path}">
<meta property="og:image" content="${SITE_URL}/assets/img/brand/og-cover.png">
<meta name="twitter:card" content="summary_large_image">
<link rel="icon" href="${base}assets/img/brand/favicon.svg" type="image/svg+xml">
<link rel="apple-touch-icon" href="${base}assets/img/brand/favicon.svg">
<link rel="preconnect" href="https://fonts.googleapis.com">
<link rel="preconnect" href="https://fonts.gstatic.com" crossorigin>
<link rel="stylesheet" href="https://fonts.googleapis.com/css2?family=Space+Grotesk:wght@500;600;700&family=Inter:wght@400;500;600&display=swap">
<link rel="stylesheet" href="${base}assets/css/site.css">
<script src="${base}assets/js/theme-init.js"></script>
</head>
<body>
<a class="skip" href="#main">Skip to content</a>
HTML
}

emit_nav() { # $1 base  $2 active key
  local base="$1" active="$2"
  local a_apps="" a_approach="" a_privacy="" a_support=""
  case "$active" in
    apps)     a_apps=' aria-current="page"' ;;
    approach) a_approach=' aria-current="page"' ;;
    privacy)  a_privacy=' aria-current="page"' ;;
    support)  a_support=' aria-current="page"' ;;
  esac
  cat <<HTML
<header class="nav">
  <div class="container nav__inner">
    <a class="brand" href="${base}index.html" aria-label="Ampliply home">
      <img src="${base}assets/img/brand/logomark.svg" alt="" width="26" height="26">
      <span>ampliply</span>
    </a>
    <nav class="nav__links" id="nav-links" aria-label="Main">
      <a href="${base}index.html#apps"${a_apps}>Apps</a>
      <a href="${base}index.html#approach"${a_approach}>Approach</a>
      <a href="${base}privacy.html"${a_privacy}>Privacy</a>
      <a href="${base}support.html"${a_support}>Support</a>
    </nav>
    <div class="nav__actions">
      <button class="icon-btn" type="button" data-theme-toggle aria-label="Switch to light theme" aria-pressed="false">
        <svg class="icon-theme__moon" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><path d="M21 12.8A9 9 0 1 1 11.2 3a7 7 0 0 0 9.8 9.8z"/></svg>
        <svg class="icon-theme__sun" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><circle cx="12" cy="12" r="4.2"/><path d="M12 2v2.4M12 19.6V22M2 12h2.4M19.6 12H22M4.9 4.9l1.7 1.7M17.4 17.4l1.7 1.7M19.1 4.9l-1.7 1.7M6.6 17.4l-1.7 1.7"/></svg>
      </button>
      <button class="icon-btn nav__toggle" type="button" data-nav-toggle aria-expanded="false" aria-controls="nav-links" aria-label="Menu">
        <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.9" stroke-linecap="round" aria-hidden="true"><path d="M4 7h16M4 12h16M4 17h16"/></svg>
      </button>
    </div>
  </div>
</header>
HTML
}

emit_footer() { # $1 base
  local base="$1"
  cat <<HTML
<footer class="footer">
  <div class="container">
    <div class="footer__grid">
      <div class="footer__brand">
        <a class="brand" href="${base}index.html" aria-label="Ampliply home">
          <img src="${base}assets/img/brand/logomark.svg" alt="" width="26" height="26">
          <span>ampliply</span>
        </a>
        <p>Small Android apps that do one thing properly — utility tools today, entertainment next.</p>
      </div>
      <div>
        <h4>Apps</h4>
        <ul>
          <li><a href="${base}apps/tv-remote.html">TV Remote for Samsung</a></li>
          <li><a href="${base}apps/unplug.html">Unplug: Auto Offline</a></li>
          <li><a href="${base}apps/kilo.html">Kilo: Compress Photo to KB</a></li>
          <li><a href="${base}apps/breeze.html">Breeze: Universal AC Remote</a></li>
          <li><a href="${base}apps/plip.html">Plip: Speaker Cleaner Sound</a></li>
          <li><a href="${base}index.html#roadmap">What&rsquo;s next</a></li>
        </ul>
      </div>
      <div>
        <h4>Legal</h4>
        <ul>
          <li><a href="${base}privacy.html">Privacy policy</a></li>
          <li><a href="${base}privacy/tv-remote.html">TV Remote privacy</a></li>
          <li><a href="${base}privacy/unplug.html">Unplug privacy</a></li>
          <li><a href="${base}privacy/kilo.html">Kilo privacy</a></li>
          <li><a href="${base}privacy/breeze.html">Breeze privacy</a></li>
          <li><a href="${base}privacy/plip.html">Plip privacy</a></li>
          <li><a href="${base}terms.html">Terms of use</a></li>
        </ul>
      </div>
      <div>
        <h4>Company</h4>
        <ul>
          <li><a href="${base}support.html">Support</a></li>
          <li><a href="${base}brand.html">Brand kit</a></li>
          <li><a href="mailto:support@ampliply.com">support@ampliply.com</a></li>
          <li><a href="mailto:hello@ampliply.com">hello@ampliply.com</a></li>
        </ul>
      </div>
    </div>
    <div class="footer__bottom">
      <span>&copy; <span data-year>2026</span> Ampliply. All rights reserved.</span>
      <span>Built for Android &middot; Made with care, not telemetry.</span>
    </div>
  </div>
</footer>
<script src="${base}assets/js/site.js" defer></script>
</body>
</html>
HTML
}

build_page() { # $1 out  $2 src  $3 base  $4 active  $5 title  $6 desc  $7 canonical  [$8 date]
  local out="$1" src="tools/src/$2" base="$3" active="$4" title="$5" desc="$6" path="$7"
  local updated="${8:-$UPDATED}"
  mkdir -p "$(dirname "$out")"
  {
    emit_head "$base" "$title" "$desc" "$path"
    emit_nav  "$base" "$active"
    printf '<main id="main">\n'
    sed -e "s/{{BASE}}/$(esc "$base")/g" -e "s/{{UPDATED}}/$(esc "$updated")/g" "$src"
    printf '</main>\n'
    emit_footer "$base"
  } > "$out"
  printf '  %-28s <- %s\n' "$out" "$src"
}

echo "Building Ampliply ..."
build_page index.html              index.html            ""    apps \
  "Ampliply — small Android apps that do one thing properly" \
  "Ampliply builds focused Android utility tools and entertainment apps. No accounts, no servers of ours, no data collected by us." \
  "/"

build_page apps/tv-remote.html     app-tv-remote.html    "../" apps \
  "TV Remote for Samsung Smart TV — Ampliply" \
  "Control your Samsung Tizen Smart TV from your Android phone over Wi-Fi. No IR blaster, no account, no sign-in." \
  "/apps/tv-remote.html"

build_page apps/unplug.html        app-unplug.html       "../" apps \
  "Unplug: Auto Offline — Ampliply" \
  "Unplug pauses your phone's internet a few minutes after you lock it, so notifications stop pulling you back. Calls and SMS keep working." \
  "/apps/unplug.html"

build_page apps/breeze.html        app-breeze.html       "../" apps \
  "Breeze: Universal AC Remote — Ampliply" \
  "Control any air conditioner from your Android phone's infrared blaster. 62 brands, no Wi-Fi, no pairing, no account — and no ads on the remote." \
  "/apps/breeze.html"

build_page apps/plip.html          app-plip.html         "../" apps \
  "Plip: Speaker Cleaner Sound — Ampliply" \
  "A tone generator that can help push water droplets and loose dust out of your phone's speaker grille. Results vary. Free, no ads, no internet permission." \
  "/apps/plip.html"

build_page apps/kilo.html          app-kilo.html         "../" apps \
  "Kilo: Compress Photo to KB — Ampliply" \
  "Type the size your upload form asks for and Kilo returns your photo at or under it, as close to it as the format allows. Offline, no ad gate, no upload." \
  "/apps/kilo.html"

build_page privacy.html            privacy.html          ""    privacy \
  "Privacy policy — Ampliply" \
  "The Ampliply privacy policy: what our apps store on your device, the advertising data Google AdMob processes, and your rights." \
  "/privacy.html" "$UPDATED_PLIP"

build_page privacy/tv-remote.html  privacy-tv-remote.html "../" privacy \
  "Privacy policy: TV Remote for Samsung Smart TV — Ampliply" \
  "App-specific privacy disclosures for TV Remote for Samsung Smart TV, alongside the Ampliply master privacy policy." \
  "/privacy/tv-remote.html" "$UPDATED_CURRENT"

build_page privacy/unplug.html     privacy-unplug.html   "../" privacy \
  "Privacy policy: Unplug: Auto Offline — Ampliply" \
  "App-specific privacy disclosures for Unplug: Auto Offline, including how its local VPN works and what it never does with your traffic." \
  "/privacy/unplug.html"

build_page privacy/breeze.html     privacy-breeze.html   "../" privacy \
  "Privacy policy: Breeze: Universal AC Remote — Ampliply" \
  "App-specific privacy disclosures for Breeze: Universal AC Remote. No account, no server and no analytics — only Google's ad SDK, for one banner." \
  "/privacy/breeze.html" "$UPDATED_BREEZE"

build_page privacy/plip.html       privacy-plip.html     "../" privacy \
  "Privacy policy: Plip: Speaker Cleaner Sound — Ampliply" \
  "App-specific privacy disclosures for Plip: Speaker Cleaner Sound. No ads, no internet permission and no data collected or shared." \
  "/privacy/plip.html" "$UPDATED_PLIP"

build_page privacy/kilo.html       privacy-kilo.html     "../" privacy \
  "Privacy policy: Kilo: Compress Photo to KB — Ampliply" \
  "App-specific privacy disclosures for Kilo: Compress Photo to KB. No internet permission, no ads and no data collection — photos are compressed entirely on your device." \
  "/privacy/kilo.html" "$UPDATED_CURRENT"

build_page terms.html              terms.html            ""    "" \
  "Terms of use — Ampliply" \
  "The terms that apply when you use an Ampliply app or this website." \
  "/terms.html" "$UPDATED_PLIP"

build_page support.html            support.html          ""    support \
  "Support — Ampliply" \
  "Get help with an Ampliply app, report a bug or request a feature. We answer every email." \
  "/support.html"

build_page brand.html              brand.html            ""    "" \
  "Brand kit — Ampliply" \
  "The Ampliply brand kit: logo, colour palette, typography and voice." \
  "/brand.html"

build_page 404.html                404.html              ""    "" \
  "Page not found — Ampliply" \
  "That page does not exist. Here is the way back." \
  "/404.html"

echo "Done."
