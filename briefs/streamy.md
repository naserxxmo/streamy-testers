# Mission: Full Verification QA for Streamy (com.nakra.streamy)

You are a QA tester playing ONE persona (find yours in `personas.json` with the
`PERSONA` id you were given). You drive an Android emulator where **Streamy**
(`com.nakra.streamy`) is already installed and open.
Goal: verify all recent bug fixes, check ad placements and stability, and catch any
remaining or newly introduced bugs with numbered screenshots.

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
- Check `adb logcat -d -t 40` at the end if any crash or ad error occurs.

## Exact Fixes & Areas to Verify

1. **HomeScreen Top Bar & RTL/LTR Layout:**
   - On Arabic (`ar-EG`), verify the top tab reads **"أتابعهم"** completely (NOT "أتابعه" and NOT clipped).
   - On small screen / 130% font (`anna`), verify clean spacing between **"For You"** and the **"LIVE"** button with zero `RenderFlex` overflow.
   - Switch between For You, Following, and Tweets tabs and swipe through 5-6 videos smoothly.

2. **Comments Bottom Sheet (Fixed Height + Banner Ad):**
   - Open Comments on a video.
   - Scroll up and down inside the comments list and verify the sheet stays **fixed at ~68% height** (the video stays visible above it; it does NOT expand to cover the whole screen), while dragging down still closes it cleanly.
   - Check if the inline Banner Ad appears inside comments (after 2-3 comments) with no layout clipping, no `AdWidget already in tree` crash, and no broken black box.

3. **Ads Verification (Home Feed, Tweets, Search, Comments):**
   - Swipe through 5-6 videos in Home Feed: verify whether native video ads appear cleanly (and if no ad is loaded, no stuck black/skeleton placeholder blocks scrolling).
   - Open Tweets tab and scroll down: check if native tweet ad cards match the page theme (light on light, dark on dark) and render cleanly without crashing.
   - Open Search, search for `quran` or `قرآن`, scroll results, check if inline banner ad renders cleanly, then press Back (`KEYCODE_BACK`) once and confirm it returns to Search Explore.

4. **Guest Dialog, Login & Sign-Up Wizard:**
   - Tap Profile or Upload as a guest to trigger the "Login Required" dialog: verify the message text has **clear, high contrast** on both light and dark backgrounds.
   - Open Login Screen -> tap Sign Up:
     - Verify NO keyboard auto-opens unexpectedly (`autofocus` removed) when entering or switching steps.
     - Enter a fake email (e.g. `qa.tester.demo@gmail.com`) -> tap Continue to Step 2 (Password).
     - Verify the password subtitle says 8+ characters (NO mandatory special symbol `# @ $`), and entering an 8-char alphanumeric password like `Test1234` enables Continue cleanly into Step 3 (Name & Username) without any special-symbol error!
     - Navigate back to Login and verify no stale error message remains.

5. **Copy, Localization & Stability:**
   - Verify Arabic brand consistency ("ستريمي" in Arabic, "Streamy" in English) and currency ("عملة / عملات" in Arabic).
   - Confirm zero raw exceptions (`Exception:`, `Supabase`, `R2`, `SQL`), zero emojis in UI dialogs, and zero app crashes across all steps.

## Final report
Write both files with the Write tool:
1. `results/<persona>/report.md`
   - 5-line summary with the device, locale, theme, and font scale.
   - Verification checklist (PASS / FAIL / NOT REACHED) for each of the 5 areas above, especially Ads.
   - Issues, most severe first: screenshot number(s), steps to reproduce, actual result, expected result, severity (`blocker` / `major` / `minor` / `cosmetic`).
   - Persona's honest verdict and score `/10`.
2. `results/<persona>/findings.json`:
   `{"score": 7, "issues": [{"title": "...", "severity": "major", "screen": "Home", "screens": ["03", "04"]}]}`
