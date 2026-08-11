# HaruMeditation — Privacy Policy & Terms site

Static, single-page site with the app's Privacy Policy and Terms of Use, in English and Brazilian Portuguese.

No build step, no dependencies, no external requests — just `index.html` and the bundled Chillax fonts.

## Files

```
website/
├── index.html            # entire page: markup + inline CSS + language toggle
├── favicon.ico           # 16/32/48/64, generated from the 1024 app icon
├── favicon-32.png
├── apple-touch-icon.png  # 180x180, full bleed so iOS applies its own mask
├── fonts/                # Chillax OTFs (copies of the ones the app registers at runtime)
└── README.md
```

## Preview locally

```bash
cd website && python3 -m http.server 4321
```

Then open <http://localhost:4321>.

## Deploy on Vercel

1. **New Project** → import this repository.
2. **Framework Preset:** `Other`.
3. **Root Directory:** `website`.
4. Leave Build Command and Output Directory empty.
5. **Deploy.**

Every push to `main` redeploys automatically.

## Where the URL goes in App Store Connect

Use the same URL in all three places.

- **App Privacy > Privacy Policy URL**, required.
- **App Information > Support URL**, required. Section 11 of the page covers support.
- **App Information > License Agreement**, optional. Point it here or keep Apple's standard EULA.

When filling out the App Privacy questionnaire, answer **Data Not Collected**, which is what this policy states.

## Editing the content

Both languages live in the same file, in two `<main data-lang="en">` / `<main data-lang="pt">` blocks. When you change a section in one language, change it in the other too, and bump the two "last updated" dates in the `<header>`.

## Fonts

`Chillax` is © [Indian Type Foundry](https://www.fontshare.com/fonts/chillax). The OTFs here are copies of the files at the repo root that `HaruFitApp.swift` registers at runtime. Body text uses `ui-rounded` (SF Pro Rounded on Apple devices), matching the app's `Font.system(design: .rounded)` without downloading anything.
