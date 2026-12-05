[🇫🇷 Français](README.fr.md)

# Zann

Downloads music from YouTube / YouTube Music for a portable player: best available audio as M4A with no re-encoding, full tags, embedded square cover, sorted into **Artist / Album / Track**.

Built on top of [yt-dlp](https://github.com/yt-dlp/yt-dlp): a config profile, a fish function and a small script for artists without an official channel.

## Usage

```fish
ytdl <link>                 # track, album, playlist or artist channel
ytdl list.txt               # one link per line (# = comment)
ytdl link1 list.txt link2   # can be mixed
ytdl -v <link>              # yt-dlp options accepted (--option=value form)
```

- **Artist channel** (`@handle` or `/channel/UC…`): downloads all their albums, EPs and singles.
- **Artist without an official channel** ("Topic" channel): the list of releases is fetched automatically from YouTube Music (`ytdl-albums`), nothing else to do.
- **Already downloaded**: skipped thanks to the archive, safe to run again.

```fish
ytdl-albums <UC… ID>        # only list an artist's albums (debug)
```

## Installation

Dependencies: `yt-dlp`, `ffmpeg`, `python-mutagen`, `deno`, `yt-dlp-ejs`, `python-ytmusicapi`.

```fish
git clone https://github.com/Amirlaevin/Zann.git ~/Zann
fish ~/Zann/install.fish
```

The script puts the files in place (links to the repository: updating the repository is enough) and reports missing dependencies, without installing anything.

Tracks are saved to `~/Music/Zann`, sorted by artist.

## Known limitations

- The `ytdl` command only works in fish.
- Age-restricted videos: skipped (no cookies).
- Music videos slipped into some albums by YouTube: downloaded as is (less clean title).

## License

GPL-3.0
