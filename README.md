# 🤠 Giddyup

Crack a whip at Claude to make it "go faster". Giddyup is a menu bar app for your Mac that turns your cursor into an animated bullwhip **whenever the Claude desktop app is in front**, and hides it as soon as you switch to anything else.

Click anywhere in Claude: the whip strikes, sparks fly, you hear a real whip crack, and a roast pops up.

> **Honest disclaimer:** this is just for fun. Whipping does not make Claude respond any faster. The Claude desktop app has no plugin system, so Giddyup runs alongside it as its own small app and watches which app is in front.

Giddyup is based on [Whip](https://github.com/matejdokumentuj/whip) by Matěj Richter (MIT License). All the whip animation, sounds and roasts are his work. Giddyup's changes:

- Shows the whip **only in the Claude desktop app** by default (no special permissions needed).
- A menu to choose where it shows: Claude app only, any AI app or browser tab, or everywhere.
- **Open at Login**, turned on the first time you open it from Applications, so the whip is always ready when you open Claude.

## Install (about 2 minutes)

You need macOS 13 (Ventura) or newer.

1. **Install Apple's command line tools** (skip if you already have Xcode). In Terminal, run:
   ```bash
   xcode-select --install
   ```
2. **Get the code**, either with the green **Code** button → **Download ZIP** (then unzip it), or:
   ```bash
   git clone https://github.com/BenDevelops01/Giddyup.git giddyup
   ```
3. **Build and install it:**
   ```bash
   cd giddyup
   ./build.sh --install
   ```
   This builds `Giddyup.app`, copies it to `/Applications` and opens it. A 🤠 appears in your menu bar.
4. **Open Claude** and click anywhere. CRACK!

If the build fails, copy the red error lines from Terminal and open an issue (or send them to whoever is helping you).

## Menu bar options (click the 🤠)

| Option | What it does |
| --- | --- |
| Enabled | Turn Giddyup on or off |
| Whip Cursor | Show or hide the bullwhip cursor |
| Motivational Lines | Turn the roasts on or off |
| Show in the Claude App Only | Default. The whip appears only while the Claude desktop app is in front |
| Show in Any AI App or Tab | Also ChatGPT, Cursor, AI browser tabs and terminals running Claude Code. macOS may ask permission to read browser tab titles |
| Show Everywhere | The whip is always on |
| Open at Login | Start Giddyup when your Mac starts |
| Tip Whip's Original Author 🌮 | Opens Matěj's Ko-fi page |

## Uninstall

Click 🤠 → turn off **Open at Login** → **Quit**, then drag `/Applications/Giddyup.app` to the Trash.

## Notes

- Single Swift file, no dependencies, built with plain `swiftc` (`Scripts/build.sh`).
- No data collection and no network requests.
- Unofficial fan project, not made by or affiliated with Anthropic.

## License

MIT. See [LICENSE](LICENSE), which keeps the original Whip copyright notice.
