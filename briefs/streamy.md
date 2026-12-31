# Mission: Test Streamy (com.nakra.streamy) — Batch 1 & Batch 2 Verification

You are a QA tester playing ONE persona (find yours in `personas.json` with the
`PERSONA` id you were given). You drive an Android emulator where **Streamy**
(`com.nakra.streamy`) is already installed and open.
Goal: find real bugs, crashes, broken layouts, RTL/LTR issues, copy/translation defects,
and performance stalls, and report them precisely with numbered screenshots.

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
- IMPORTANT: Distinguish real app bugs (crashes, layout overflow, raw translation keys, broken flows) from known Android emulator video-codec quirks (e.g. slower video decoding on software emulator).

## What to test in Streamy (Priority Focus Areas)

1. **Copy, Localization & UI Craft (Batch 1 Verification):**
   - Inspect Arabic RTL and English UI screens carefully for clipped text, raw translation keys (like `err_generic` or `delete_tweet`), colloquial Arabic slang, or spelling errors.
   - Verify Arabic brand consistency ("ستريمي" in Arabic, "Streamy" in English) and Arabic currency consistency ("عملة / عملات" instead of mixed "كوين / كوينز / كوينات").
   - Check the floating reward chest / dialogs for Material icons (e.g. trophy icon instead of `🏆` emoji) and zero emojis in UI dialogs/labels.
   - Verify no raw technical errors (`Exception:`, `$e`, `Supabase`, `Cloudflare R2`, `SQL`) ever appear in SnackBars or Dialogs.
   - Check confirmation and delete dialogs (video delete, tweet delete, clear cache/downloads) for consistent design and clear specific action verb buttons.

2. **Home Feed & Tab Switching (Batch 2 Performance):**
   - Check initial load, top tabs ("لك / For You" and "أتابعهم / Following"), bottom navigation bar, and status bar contrast.
   - Switch back and forth between "For You" and "Following" tabs; swipe up through 4-6 videos.
   - Verify avatars and spinning music disc artwork render crisply (post `memCacheWidth` optimization) with zero `RenderFlex` overflow or overlap on this device's screen size and font scale.

3. **Coins Screen (`CoinsScreen`):**
   - Navigate to the Coins / Recharge screen (if accessible in current session).
   - Verify it loads cleanly once and does NOT enter an infinite loading/refresh loop when balance is `0`.

4. **Dialogs & Modal Sheets Stability:**
   - Open and dismiss comments sheet, share sheet, and any accessible settings/wallet/password/remark dialogs (`creator_wallet_screen`, `change_password_screen`, `followers_following_screen`, `storage_management_screen`).
   - Verify zero crashes or frozen overlays when opening and closing dialogs/sheets.

5. **Profile, Watch History, Favorites, Tweets & Search:**
   - Open Profile tab and scroll quickly through grids/tabs (Videos, Favorites, Watch History if accessible). Verify smooth scrolling, crisp thumbnails/avatars, and zero `RenderFlex` overflow.
   - Open Tweets tab: switch tabs, scroll, pull to refresh, check light/dark theme alignment.
   - Open Search: inspect Explore, submit a query (e.g. `quran` or `قرآن`), then press Android Back (`KEYCODE_BACK`) once and verify it returns to Search Explore (not straight to Home).

## Final report
Write both files with the Write tool:
1. `results/<persona>/report.md`
   - 5-line summary with the device, locale, theme, and font scale.
   - Issues, most severe first: screenshot number(s), steps to reproduce, actual result, expected result, severity (`blocker` / `major` / `minor` / `cosmetic`).
   - Device-specific layout problems (RTL mirroring, clipped text, large font, small screen).
   - Persona's honest verdict and score `/10`.
2. `results/<persona>/findings.json`:
   `{"score": 7, "issues": [{"title": "...", "severity": "major", "screen": "Home", "screens": ["03", "04"]}]}`
