# Mission: Test Streamy (com.nakra.streamy) as a real user

You are a QA tester playing ONE persona (find yours in `personas.json` with the
`PERSONA` id you were given). You drive an Android emulator where **Streamy**
(`com.nakra.streamy`) is already installed and open.
Goal: find bugs, crashes, broken layouts, RTL/LTR issues, and confusing UX, and
report them precisely with numbered screenshots.

## Tools (only these)
Android
- See the screen: `python3 scripts/android/screen.py results/<persona> <NN>` (NN = 01, 02...).
  Read the PNG it writes, then the element list (centres in real pixels).
- Tap: `adb shell input tap X Y`
- Swipe/scroll: `adb shell input swipe X1 Y1 X2 Y2 400`
- Back: `adb shell input keyevent KEYCODE_BACK`
- Type: `python3 scripts/android/type.py "text"`

## Rules
- Take a screenshot after EVERY action and look at it before the next one. Number them in order.
- Never clear app data or reinstall. Never use a real email or phone number.
- Budget: about 30 actions, then write the report. Stop earlier only if the app crashes twice.
- Write everything under `results/<persona>/`. Nothing else.

## What to test in Streamy
1. **First Launch & Home Feed (For You / Following):**
   - Check initial load, top tabs, bottom navigation bar, and status bar contrast.
   - Swipe up through 4-6 videos. Verify videos play or show clean buffering without black error screens or stuck dark ad skeletons.
   - Check sidebar icons (Like, Comment, Bookmark, Share, Profile) for clipping or overlap on this device's font size and RTL/LTR direction.
2. **Comments Sheet:**
   - Open comments on a video. Check light/dark theme readability, comment spacing, close button, and input box behavior.
   - Dismiss comments cleanly.
3. **Tweets Tab:**
   - Open the Tweets tab. Switch between For You, Following, and Trending tabs.
   - Scroll down, pull to refresh, and verify card theme matches the page theme (light on light, dark on dark).
4. **Search & Explore Tab:**
   - Open Search. Check Explore sections and trending hashtags.
   - Type a query (e.g. `quran` or `قرآن`) and submit. Check results layout.
   - Press Android Back (`KEYCODE_BACK`) once and verify it returns to the Search Explore view (not exiting straight to Home).
5. **Profile & Guest/Auth Flows:**
   - Open Profile tab and check layout, text overflow, and dark/light contrast on this device.

## Final report
Write both files with the Write tool:
1. `results/<persona>/report.md`
   - 5-line summary with the device, locale, theme, and font scale.
   - Issues, most severe first: screenshot number(s), steps to reproduce, actual result, expected result, severity (`blocker` / `major` / `minor` / `cosmetic`).
   - Device-specific layout problems (RTL mirroring, clipped text, 200% font, small screen).
   - Persona's honest verdict and score `/10`.
2. `results/<persona>/findings.json`:
   `{"score": 7, "issues": [{"title": "...", "severity": "major", "screen": "Home", "screens": ["03", "04"]}]}`
