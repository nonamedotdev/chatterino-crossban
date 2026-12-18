# chatterino_crossban

A simple crossban plugin for [Chatterino](https://chatterino.com) 2 / Chatterino Nightly.

## Features

- Auto-detects the open channels where you are a moderator (Nightly builds only)
- Bans a user in all of those channels with a single command
- Add and remove channels manually with commands
- Keeps the channel list in a plain text file, without duplicates

## Requirements

- A Chatterino build with plugin support enabled. Nightly is recommended, since auto-detection needs an API that is not in stable 2.5.5.
- Plugins enabled in Chatterino's settings.
- An `info.json` in the plugin folder that grants the `FilesystemRead` and `FilesystemWrite` permissions, so the plugin can store its channel list.

## Installation

### Automatic (Linux only)

```sh
./install.sh
```

The script creates a symlink to the repository in Chatterino's `Plugins` folder.
To remove it again, run `./uninstall.sh`. This deletes only the link, not your files.
If your `Plugins` folder is somewhere else, pass it as an argument: `./install.sh /path/to/Plugins`.

### Manual

Copy this folder into Chatterino's `Plugins` folder (it is in Chatterino's data directory, next to `Settings` and `Logs`).

Afterwards, enable the plugin in Chatterino's settings and reload it.

## Usage

| Command | Description |
| --- | --- |
| `/cross <user>` | Bans the user in every channel on the list where you are a moderator |
| `/show` | Lists the channels on the crossban list |
| `/add <channel>` | Adds an open channel where you are a moderator |
| `/remove <channel>` | Removes a channel and stops auto-detection from adding it again |
| `/setinfochannel <channel>` | Sets the channel where the plugin prints its messages (default: `/whispers`) |

On Nightly, open channels where you are a moderator are added to the list automatically.
Channels that are not open when you run `/cross` are skipped, because the ban command can only be sent from an open channel.

## Files

The plugin stores its data in the plugin's `data/` folder:

- `channels.txt` holds the crossban list.
- `excluded.txt` holds channels you removed, so they are not auto-added again.

## To-do

- [ ] Automatic installation for Windows and macOS
