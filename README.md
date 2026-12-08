# Swapnaneel Sarkar — Product Manager Portfolio

Flutter Web portfolio with a calm, content-first layout.

## Sections

| Section | Route | Description |
|---------|--------|-------------|
| Home | `/` | Hero, about, skills, previews |
| Projects | `/projects` | Shipped products (CodeContext, Bird, Grape) |
| Case Studies | `/case-studies` | External product analysis write-ups |
| Experience | `/experience` | Work history |
| Education | `/education` | Academic background |
| Contact | `/contact` | Form and contact details |

Case studies open on their own sites (e.g. [Rapido case study](https://docs.google.com/presentation/d/e/2PACX-1vQ3rq54jbtTAaNcRm0pveJQcdfR22N87B4uTJIIoX2jqYuA3HTlgcmMuvk350BJvC4yJi0WXoiJ2Gn3/pub?start=false&loop=false&delayms=5000)). Projects stay separate from case studies.

## Resume

[Resume on Google Drive](https://drive.google.com/file/d/1KLA3Ttu3Bv_EFI72DeNHV_dtl198Llt0/view?usp=sharing)

## Development

```bash
flutter pub get
flutter run -d chrome
```

Content lives in `lib/data/portfolio_content.dart`.

## Deploy

`build.sh` installs a pinned Flutter, runs `flutter build web --release`, and Netlify publishes `build/web`. Everything else under `web/` is static: `index.html` (meta tags, social preview, and a CSS boot screen that fades into the app), `sitemap.xml`, `robots.txt`, `_headers`, `_redirects` (SPA fallback), `og-image.png`, and the resume PDF.
