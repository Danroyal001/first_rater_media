# First Rater Media: news and all

Nigerian and world headlines on one page, read at the source. A
[Dartvel](https://dartvel.dev) web app by SigmaDev Digital.

**Live:** https://firstratermedia.sigmadev.digital

The server reads public RSS and Atom feeds every 15 minutes (Premium Times,
Punch, Channels TV, Vanguard, BBC News, The Guardian, Al Jazeera, TechCabal,
Ars Technica, Nairametrics, BBC Sport and more), keeps each headline for a week
in the app's database, and shows the headline, the publisher's own short
summary, the source and the time. Every story links to the publisher's site:
the app never copies an article's text or pictures.

The 2020 version of this repo was a Flutter app on newsapi.org. It has been
rebuilt in Dartvel and no longer uses NewsAPI or any API key. The key that the
old version committed (`api-key.txt`, removed) is still in this public repo's
history, so it must be revoked in the newsapi.org account that issued it.

## What it does

- **Top stories** (`/`): the newest stories, mixed across sections so no one
  section or source fills the page.
- **Sections** (`/news/nigeria`, `/news/world`, `/news/tech`,
  `/news/business`, `/news/sport`) with a filter by source.
- **Sources** (`/source/<id>`): one publisher's headlines.
- **Search** (`/search?q=...`): every word must match a headline, its summary
  or its source, over this week's headlines.
- **A page per story** (`/article/<id>`): title, source, time, summary and a
  clear "Read at <source>" link.
- **Saved stories** (`/saved`) for signed-in readers. Accounts are Dartvel's
  own: sign up, sign in, sign out, forgot/reset password (mail through the
  server's SMTP), devices, and delete account (saved stories go with it).
- `/about`, `/privacy`, `/terms`, `sitemap.xml` (fixed pages) and
  `sitemap-news.xml` (every story page kept).

Every page is server-rendered in the first frame (headlines included, from
`lib/backend/page_data/index.dart`), then Flutter takes over in place.

## Layout

| Path | What |
|---|---|
| `lib/services/news_sources.dart` | Sections and the feeds that fill them, the server's User-Agent, refresh interval |
| `lib/services/feed_parser.dart` | RSS 2.0 / Atom to clean stories (never `content:encoded`) |
| `lib/services/headline_rules.dart` | Story ids, summary cleaning (280 chars max), feed dates, "5 min ago", search |
| `lib/services/front_page.dart` | The front page's mix |
| `lib/models/news.dart` | `Headline` and `Bookmark` data models |
| `lib/backend/newsroom.dart` | Server only: fetches feeds, saves and prunes headlines, bookmarks |
| `lib/backend/boot.dart`, `refresh_feeds.dart` | First read at start-up; `@DVBackendCron('*/15 * * * *')` |
| `lib/backend/functions/` | `headlines`, `story`, `related_headlines`, `save_story`, `unsave_story`, `saved_stories`, `story_saved`, `sitemap-news.xml` |
| `lib/components/`, `lib/pages/` | Screens, all in Dartvel primitives |

Feeds are fetched only by the server, with the User-Agent
`FirstRaterMedia/1.0 (+https://firstratermedia.sigmadev.digital)`, never from
the browser. To add or remove a source, edit `feedSources`.

## Run it

```sh
dartvel dev            # http://localhost:8915
flutter test           # unit and widget tests
```

`FIRST_RATER_FEEDS=0` turns feed reading off (for offline work).

## Deploy (sigmadev VPS)

The site runs as one web-server binary, systemd unit `firstratermedia`, on
127.0.0.1:8915 behind nginx and Cloudflare.

```sh
dartvel build web-server                       # build/server
R=/srv/firstratermedia.sigmadev.digital
T=$(date +%Y%m%d-%H%M%S)
mkdir -p $R/releases/$T && cp build/server $R/releases/$T/server
ln -sfn $R/releases/$T $R/current && sudo systemctl restart firstratermedia
curl -sI https://firstratermedia.sigmadev.digital/
```

`/srv/firstratermedia.sigmadev.digital/env` (root, mode 600) sets
`DARTVEL_PORT=8915`, `DARTVEL_DATA_DIR` and `DARTVEL_CACHE_DIR` outside
`releases/` (the database survives every deploy), `DARTVEL_PRIVACY_KEY`,
`DARTVEL_SIGNING_KEYS` (password-reset links), and `SMTP_HOST`/`SMTP_PORT`/
`MAIL_FROM` for account mail. nginx: `/etc/nginx/sites-enabled/firstratermedia.sigmadev.digital.conf`.

## Licences

Instrument Serif and Work Sans are under the SIL Open Font License
(`assets/fonts/`). Headlines and summaries belong to their publishers.
