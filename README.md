# tag-search.yazi

Show every file and folder with a macOS Finder tag in [Yazi](https://github.com/sxyazi/yazi), like clicking a tag in Finder's sidebar.

```
~ (search: tag Red)         Name                        Size  Date Modified ▼
                            Documents/Notes/Images/     1853  17.12.2026 12:10
                            Downloads/Resume.pdf       35.9K  15.12.2026 17:59
```

- A menu shows the tags you use, most used first, with a count: `r  Red (2)`. Pick one.
- The results open as a search view, the same as Yazi's `s` search: open, preview, select, copy and move them as usual. `Esc` leaves the results.
- Search your whole home folder, or only the current folder and the folders in it.
- Fast: it reads Spotlight's index through [`tag`](https://github.com/jdberry/tag), so it doesn't scan the disk.
- Custom tags ("Work", "Invoices") are listed too, not only the colours.

macOS only.

## Install

```sh
ya pkg add toto1384/tag-search
brew install tag
```

`~/.config/yazi/vfs.toml`, to register the search view:

```toml
[tagged.default]
kind = "view"
run  = "tag-search"
```

`~/.config/yazi/keymap.toml`:

```toml
[[mgr.prepend_keymap]]
on = ["b", "f"]
run = "plugin tag-search"
desc = "Show all files with a tag"

[[mgr.prepend_keymap]]
on = ["b", "F"]
run = "plugin tag-search here"
desc = "Show files with a tag in this folder"
```

The keys are examples. Pick ones that don't clash with your other bindings.

## Arguments

| Command | Searches |
|---|---|
| `plugin tag-search` | Your home folder |
| `plugin tag-search here` | The current folder and the folders in it |

## Works well with

- [mactag.yazi](https://github.com/yazi-rs/plugins/tree/main/mactag.yazi): shows tags as coloured dots and adds or removes them.
- [column-header.yazi](https://github.com/toto1384/column-header.yazi): a Finder-style column header that also shows the searched folder in search views.

## Notes

- Only files that Spotlight indexes are found. Folders excluded in System Settings → Spotlight → Search Privacy don't show.
- Tested on Yazi 26.9.1 nightly (December 2026). It needs the Lua search views added in that version.

## License

MIT
