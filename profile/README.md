# Pinkha

**Notes for iPhone and iPad with the fluidity of Craft and the structure of
Notion.** The interface is native SwiftUI, and the engine underneath is Rust.

| where | what |
|---|---|
| [pinkha.app](https://pinkha.app) | the website, in English and French |
| [TestFlight](https://testflight.apple.com/join/hGhCJJBM) | the public beta |
| [pinkha-app/pinkha](https://github.com/pinkha-app/pinkha) | the app's code |

---

## How it fits together

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="overview-dark.svg">
  <img src="overview-light.svg" alt="You write in Pinkha, the SwiftUI app for iPhone and iPad. The app calls the Rust core through UniFFI. The core holds leaves, books, shelves and the chaqaq editor, and reads and writes your library: a SQLite database on the device. The library is backed up to iCloud Drive as snapshots every 6 hours, the last 7 kept. Notes come in from Notion, Bear and Craft through the core; signing in to Notion goes through notion-proxy, an AWS Lambda that holds the Notion secret. In progress: Markdown files becoming the source of truth instead of the database.">
</picture>

- **Your notes stay on your device.** There is no Pinkha account. The library
  is a SQLite database next to the app.
- **Nothing is held hostage.** *Export library* writes one `.zip` with the
  database, the images and a plain-text README. The database is standard
  SQLite, readable without Pinkha.
- **One server, for one job.** `notion-proxy` exists only because Notion's
  `client_secret` must never ship inside the app. It stores nothing.

---

## In progress: your notes as Markdown files

The next step moves the source of truth from the database to **plain Markdown
files in a folder you choose**, written to the conventions of Obsidian:

- iCloud Drive syncs them, with no Pinkha server in between;
- an Obsidian vault opens in Pinkha, and a Pinkha folder opens in Obsidian;
- the database becomes an index rebuilt from the files.

The format is specified in
[`VAULT-FORMAT.md`](https://github.com/pinkha-app/pinkha/blob/device/utilities/docs/VAULT-FORMAT.md).
The code that reads and writes it is being built. Until it ships, the
database above is still where notes live.

---

## Repositories

| repository | what it holds | language |
|---|---|---|
| [`pinkha`](https://github.com/pinkha-app/pinkha) | the app: Rust core, SwiftUI interface, importers | Rust · Swift |
| [`notion-proxy`](https://github.com/pinkha-app/notion-proxy) | the Notion sign-in exchange, on AWS Lambda | Rust |
| [`landing-page`](https://github.com/pinkha-app/landing-page) | [pinkha.app](https://pinkha.app), on Vercel | Astro |
| [`.github`](https://github.com/pinkha-app/.github) | this page, the shared diagram style, the project board sync | Python · Bash |

Two crates from `pinkha` are published on crates.io, under MIT OR Apache-2.0:

| crate | what it does |
|---|---|
| [`chaqaq`](https://crates.io/crates/chaqaq) | the rich-text editing engine: styles, cursor, undo and redo |
| [`realm-codec`](https://crates.io/crates/realm-codec) | reads and writes Realm database files, used to import from Craft |

---

Made by **Gloire Bikouta**.
