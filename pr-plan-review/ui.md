# UI changes

Applies to every change a user can see: desktop app, web, mobile, or TUI.

## States

List every screen the change touches. For each screen, trigger every state for real: default, loading, empty, each error message, success, disabled, and long text. Add offline or permission denied when they apply. Use bad input, a stopped network, or a mocked failure. Reading the code is not a test.

## Checks per state

Run the checks in a script, and give the agent only a text summary of the results.

- **Layout**: find elements whose `scrollWidth > clientWidth`, text that is clipped, and boxes that overlap. Check a small and a large window, plus light and dark themes when the app supports them.
- **Errors**: record console errors and page errors, and the app's own log.
- **Flicker**: record load and each transition with CDP `Page.startScreencast`. It sends a timestamped frame only when the screen changes. A frame that stays on screen for less than 200ms before a visible change is flicker. Do not use repeated `screenshot()` calls, because they capture only about 8 frames per second and miss short flashes.
- **Error messages**: each one is visible and tells the user what to do next.

## Cost

- Look only at screenshots of states that fail a check, downscaled to about 800px wide. Never look at frames one by one.
- Save every screenshot to a file and attach it to the PR as evidence. Do not send screenshots to the model.
- Report one line per state: `screen/state: pass` or `fail: <reason>`.

## Tools

| Surface | Tool |
|---|---|
| Web, Electron | Playwright (`screenshot`, `recordVideo`, `page.on('console')`) |
| Tauri on Windows | Playwright `connectOverCDP`, with the app started with `WEBVIEW2_ADDITIONAL_BROWSER_ARGUMENTS=--remote-debugging-port=<port>` |
| Tauri on Linux | `tauri-driver`, under Xvfb on a machine without a display |
| macOS or native UI | `screencapture`, plus a screen recording for flicker |
| TUI | `tmux capture-pane` |

A state you could not trigger is untested, so the PR becomes a best-effort PR.
