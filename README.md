# didiwiki-theme-simplenotes

A theme for [DidiWiki](https://github.com/dazza1979/DidiWiki)/CiWiki that turns it into a Google-Keep-style note-taking app. The home page shows notes as a grid of cards, each with a preview, an image thumbnail if it has one, and a delete button.

DidiWiki only outputs plain HTML4 markup, and that can't be changed without patching its C source. This theme works around that limit using only CSS and a bit of JavaScript, so it still gets a modern look without touching the underlying wiki engine.

I also intentionally hid a few links (like editing or deleting the home, files, and help pages). The goal isn't to keep a general-purpose wiki, but to reshape it into a simple, portable note-taking app with file uploads, so anything that doesn't fit that purpose is tucked away.

## Production requirements

- A running CiWiki / DidiWiki instance. (https://sourceforge.net/projects/ciwiki)
- `inotify-tools` is recommended, so notes refresh instantly instead of through polling. (https://github.com/inotify-tools/inotify-tools)

## Development requirements

- `curl` for `make check`. (https://curl.se)
- `biomejs` for linting. (https://biomejs.dev)

## Usage

```
make install    # deploy the theme and restart the services
make check      # confirm the theme is actually being served
make uninstall  # remove the theme and restore DidiWiki's defaults
```

Once installed, just use the wiki normally: create notes from the home page, upload files, and search. The theme handles the rest.

`refresh-home.sh` keeps the home page showing live content: it watches for changes and regenerates the note grid automatically. It uses `inotify-tools` when available; otherwise it falls back to polling every 2 seconds.

## Development

```
make lint   # check formatting (CSS/JS/shell)
make fmt    # auto-format the JavaScript
make test   # run the unit tests
```

## License

GPLv2, see `LICENSE`.
