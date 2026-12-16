# pinkha-app/.github

Organization-wide files for pinkha-app.

| path | what it does |
|---|---|
| `profile/README.md` | the page shown at [github.com/pinkha-app](https://github.com/pinkha-app) |
| `diagrams/` | the diagrams of that page, and the style every pinkha-app diagram shares |
| `.github/workflows/sync-project.yml` | keeps the org project board in step with every repository |

## Diagrams

Diagrams are written in [D2](https://d2lang.com) and rendered twice, dark and
light. A README picks one with `<picture>` and `prefers-color-scheme`.

```sh
brew install d2
diagrams/render.py                    # every diagrams/*.d2 → profile/
diagrams/render.py path/a.d2 out/dir  # one diagram, anywhere
```

Rules, for every pinkha-app repository:

- **`render.py` is the original.** Other repositories copy it unchanged.
- **A `.d2` file holds structure and classes only**, never a color. The
  classes are `source`, `tool`, `data`, `reader`, `detail`, `person`, `title`,
  `group`, `arrow` and `arrow-gold`.
- **Keep the accessibility style:** 22 px text, 3 px strokes, and a contrast
  of 7:1 or more (WCAG AAA) for every color against every background, in
  both themes. The author reads in dark mode with low vision.
- **Every `<img>` has an `alt`** that describes the whole diagram in
  sentences.
- **Check the dark render as an image** before publishing:
  `qlmanage -t -s 1400 -o <dir> x-dark.svg`.

The style comes from
[ONTBible/.github](https://github.com/ONTBible/.github/tree/main/diagrams);
only the palette differs. It is the brand palette of
[pinkha.app](https://pinkha.app): ink, cream and clay.

## Project sync

`.github/workflows/sync-project.yml` runs every 15 minutes and on demand. It
puts every open issue and pull request of every repository on the
[Pinkha project](https://github.com/orgs/pinkha-app/projects/1). It also sets
their **Status**: Todo for an open issue, In Progress for an open pull
request, Done once closed or merged.

It needs one secret, `PROJECT_SYNC_TOKEN`: a fine-grained personal access
token, resource owner `pinkha-app`, with

- Organization permissions → **Projects: Read and write**
- Repository permissions (all repositories) → **Issues: Read**, **Pull requests: Read**, **Metadata: Read**

The default `GITHUB_TOKEN` cannot write to an organization project.
