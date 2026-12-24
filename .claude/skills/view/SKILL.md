---
name: view
description: Show the user a mockup page (docs/mockups/*.html) the right way for where they are: in the desktop app's browser pane on PC, or as a live page link on the phone. "/view phone" or "/view pc" switches the mode and remembers it; "/view" alone, or "/view <page>", shows the current mockup in the current mode. Use whenever a mockup round is ready to show, and when the user says they are on their phone or back on the PC.
---

# View mockups on the PC or the phone

The user reviews mockups either at the PC (the Claude desktop app, with its browser pane) or on the phone
(no browser pane and no access to repo files, only what is sent to them).

## The mode

- The current mode is in the memory file `view-mode.md` (`pc` or `phone`; in a project, its shared memory). If it is missing, use `pc`.
- If a tool result or reminder this turn says the user is working over Remote Control, treat it as `phone`
  even if the memory says `pc`, and mention it in one line.

## Arguments

- `phone` (or `mobile`) or `pc`: write the new mode to `view-mode.md` (update the existing file; keep its frontmatter), then
  show the current mockup in that mode.
- A page name or path (for example `skillup-p2` or `docs/mockups/craft-compare.html`): show that page.
- Nothing: show the mockup this session last worked on (else the page named in docs/STATE.md as current).

## Showing a page

**PC (`pc`)**: open it in the browser pane.
1. `mcp__Claude_Browser__tabs_context`. Close any tab already on that page (it may hold an old copy, or one
   left frozen or muted by a check), then open it fresh:
   `mcp__Claude_Browser__preview_start` with `url: file:///<absolute path with forward slashes>`.
2. Don't script or bulk-test it there (memory: no heavy browser tests).

**Phone (`phone`)**: publish the page and send its link. Never send the `.html` file: the phone app opens it as source
code, not as a page (seen on Android, 2026-12-22).
1. Publish the page as a private artifact with the artifact tool the session has (`Artifact`, or the claude-artifacts
   `publish_files`). A new round is a new artifact; a fix to the same round republishes to the same link.
2. The page must carry everything inline (CSS, scripts, images as `data:`): files beside it and remote images don't load.
   `alert`, `confirm`, `prompt` and downloads do nothing there, and sound starts only after a tap.
3. Check it at phone width (about 412 px, upright) before sending: the preview shows and the panel is a bottom sheet.
   Sideways is too short for most pages, so say to hold the phone upright.
4. Send the link with one line on what to try (the button to tap, the moment to pick). In a project thread, attach the
   link to the message. No artifact tool: say so and send stills (PNG) instead, not the HTML.

Then, either way, end with the same short text as usual: the options in a few words each, what wasn't
checked, and the question.
