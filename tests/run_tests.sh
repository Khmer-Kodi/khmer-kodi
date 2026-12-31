#!/usr/bin/env bash
# Regression tests for plugin.video.KDubbed in a simulated Kodi (no network).
# Usage: bash tests/run_tests.sh          (from the repository root)
# Exit code 0 = all pass. Fixtures are real pages captured from each site.
set -u
cd "$(dirname "$0")/.."
D="$(pwd)/src/plugin.video.KDubbed"
export ENTRY=default.py
export KODI_HOME="$(mktemp -d)"   # fake Kodi home for the font installer
pip install -q fonttools --break-system-packages >/dev/null 2>&1 || true
pip install -q requests beautifulsoup4 pyflakes --break-system-packages >/dev/null 2>&1 || true
find src -name __pycache__ -exec rm -rf {} + 2>/dev/null
python3 -m py_compile $(find "$D" -name '*.py') || { echo "COMPILE FAILED"; exit 1; }
LINT=$(python3 -m pyflakes $(find "$D" -name '*.py') | grep -v "imported but unused\|never used\|redefinition of unused")
find src -name __pycache__ -exec rm -rf {} + 2>/dev/null
[ -n "$LINT" ] && { echo "LINT FAILED:"; echo "$LINT"; exit 1; }
pass=0; fail=0
while IFS='|' read -r a u s; do
  [ -z "$a" ] && continue
  r=$(python3 tests/run.py "$D" "$a" "$u" "$s" 2>&1 | tail -1)
  if [[ $r == OK* ]] && [[ $r != *"ended=0 | items=0 [] | resolved=[]"* ]]; then pass=$((pass+1)); else fail=$((fail+1)); echo "FAIL $a [$s]: ${r:0:200}"; fi
done <<'CASES'
home||none
search||neterror
search||v4listing
search||kan_listing
khmer_livetv||neterror
khmer_livetv||urlmap
play_livetv|https://live.kh.malimarcdn.com/live/tvk2.stream/playlist.m3u8|none
play_livetv|https://live.kh.malimarcdn.com/live/tvk2.stream/playlist.m3u8|isa_on
play_livetv|http://live.happywatch99.com/livehd10/x.sdp/playlist.m3u8|none
index_vip|https://phumikhmer.vip/|neterror
index_sunday|https://www.sundaydrama.com/|neterror
index_idrama|https://www.idramahd.com/|neterror
index_phumik|https://www.phumikhmer1.club/|neterror
index_phumik|https://www.phumikhmer1.club/|phumik_listing
index_phumik|https://www.phumikhmer1.club/search?updated-max=2026-04-12T09:45:00%2B07:00&max-results=24&start=24&by-date=false|phumik_listing
index_khmeravenue|https://www.khmeravenue.com/album/|neterror
index_merlkon|https://www.khmerdrama.com/album/|neterror
episode_craft4u|https://www.craft4u.top/myshow-01/|craft
episode_players|https://example.com/show/|playerlist
episode_players|https://example.com/show/|constvideos
play_direct|https://x.com/a.m3u8|none
menu_video4u||none
index_video4u|https://video4khmer.cam/?Category=Khmer-Drama&Menu=27&Khmer-Drama|v4listing
episode_video4khmer|https://video4khmer.cam/?Category=Movie&id=898|v4eps
episode_video4khmer|https://video4khmer.cam/?Category=Movie&id=5482|v4single
episode_video4khmer|https://video4khmer.cam/?Category=Movie&id=5573|v4const
episode_video4khmer|https://video4khmer.cam/?Category=Movie&id=5600|v4json
index_ckch7|x|none
menu_khmeravenue_net||none
index_khmeravenue_net|https://www.khmeravenue.net/|kan_listing
episode_khmeravenue_net|https://www.khmeravenue.net/?video=play&id=5180|kan_eps
index_khmeravenue_net|https://www.khmeravenue.net/|neterror
episode_khmeravenue_net|https://www.khmeravenue.net/?video=play&id=1|neterror
menu_thekomsan||none
index_thekomsan|https://www.thekomsan.com/feeds/posts/default?alt=json&max-results=24&start-index=1|urlmap
episode_thekomsan|https://www.thekomsan.com/x.html|tk_eps_rumble
episode_thekomsan|https://www.thekomsan.com/y.html|tk_eps_okru
index_thekomsan|https://www.thekomsan.com/feeds/posts/default?alt=json&max-results=24&start-index=1|neterror
menu_moviekhmer||none
index_moviekhmer|https://movie-khmer.com/chinese-drama/|mk_listing
episode_moviekhmer|https://movie-khmer.com/veasna-moyura/|mk_eps
index_moviekhmer|https://movie-khmer.com/|neterror
menu_khmerkomsan||none
index_khmerkomsan|https://www.khmerkomsan.net/category.php?cat=chinese-drama|kk_listing
episode_khmerkomsan|https://www.khmerkomsan.net/watch.php?vid=58d0b382a|kk_eps
index_khmerkomsan|https://www.khmerkomsan.net/|neterror
episode_khmerkomsan|https://www.khmerkomsan.net/watch.php?vid=96bb31600|kk_youtube
episode_thekomsan|https://www.thekomsan.com/2026/10/fong-sai-yuk.html|kk_youtube
episode_thekomsan|https://www.thekomsan.com/2026/08/tevta-lbeng-li-ming-khmer-dubbed-full.html|tk_gdrive
video_hosting|https://rumble.com/embed/v7d4mwk|urlmap
video_hosting|https://tinyurl.com/8883scjb|urlmap
menu_youtube|youtube|none
youtube_channel|UCAbHU5C61UNjwPV8MF5b2Bg|none
youtube_channel|UCd6StwIVjo8Zu4M4JAAFiSQ|none
youtube_channel|UCd6StwIVjo8Zu4M4JAAFiSQ|no_youtube
youtube_channel|UCm1syRy-B1uAkeecQS_2I3w|none
youtube_channel|UCHwYHdX37UUt6d9e1wAp9Bw|none
youtube_channel|UCp49cPgy5z2eTvE-kxtchrg|none
youtube_channel|UC8b-bkP65mcy4wMFEw3eirw|none
youtube_channel|UCBs6AxeDIx8Wszd1vyZPOwQ|none
youtube_channel|UC907FcRL5pZOOB9wC4iBY9Q|none
youtube_channel|UC8tChlFiWfT5sJ0egXYvZew|none
youtube_channel|UCgRs-wjr54W4IjhRRQ99Arw|none
youtube_channel|UC7cyr5kbcN7jvG7No6lZ-wQ|none
youtube_channel|UCGB9NdhFPeFhH9SxtcTOHXw|none
menu_youtube|youtube|no_youtube
yt_playlists|UCAbHU5C61UNjwPV8MF5b2Bg|yt
yt_playlists|cont:PLAYLISTS_PAGE2_TOKEN|yt
yt_playlist|PLcrjVfrZRCdY|yt
yt_playlist|UULONG|yt
yt_playlist|cont:PLAYLIST_PAGE2_TOKEN|yt
yt_videos|UCAbHU5C61UNjwPV8MF5b2Bg|yt
yt_videos|cont:VIDEOS_PAGE2_TOKEN|yt
yt_videos|UCAbHU5C61UNjwPV8MF5b2Bg|neterror
CASES
# video4khmer.cam episode list as `const episodes=[{title, url}]` (2026-12): all 12 episodes must be listed; video.phumikhmer2.com needs the site's signed links since 12-13, so they go to v4_signed
r=$(VERBOSE=1 python3 tests/run.py "$D" episode_video4khmer "https://video4khmer.cam/?Category=Movie&id=5573" v4const 2>&1 | tr '\n' ' ')
if [[ $r == *"items=12 "* ]] && [[ $r == *"Episode 12 | v4_signed | https://video.phumikhmer2.com/videos/HD1/Chinese/Unrivaled-Countenance-End/Unrivaled-12E.mp4"* ]]; then pass=$((pass+1)); else fail=$((fail+1)); echo "FAIL v4const episodes: ${r: -300}"; fi
# const episodes as strict JSON with escaped slashes (2026-12-13); the site skips numbers, so labels must follow the title's number
r=$(VERBOSE=1 python3 tests/run.py "$D" episode_video4khmer "https://video4khmer.cam/?Category=Movie&id=5600" v4json 2>&1 | tr '\n' ' ')
if [[ $r == *"items=5 "* ]] && [[ $r == *"Episode 05 | v4_signed | https://video.phumikhmer2.com/videos/HD1/Korean/Mother%E2%80%99s-Garden/Mother-05.mp4"* ]] && [[ $r == *"Episode 40 | v4_signed"* ]]; then pass=$((pass+1)); else fail=$((fail+1)); echo "FAIL v4json episodes: ${r: -300}"; fi
# v4_signed: explains that Video4Khmer only plays on its own site, and resolves as failed (no playback attempt)
r=$(python3 tests/run.py "$D" v4_signed "https://video.phumikhmer2.com/videos/HD1/Korean/x/Mother-05.mp4" none 2>&1 | tail -1)
if [[ $r == OK* ]] && [[ $r == *"only plays its videos on its own website"* ]] && [[ $r == *"resolved=['']"* ]]; then pass=$((pass+1)); else fail=$((fail+1)); echo "FAIL v4_signed: $r"; fi
# Video4Khmer is hidden since 1.8.31 (paid membership only): not in the main menu, and search doesn't query it
r=$(VERBOSE=1 python3 tests/run.py "$D" "" "" none 2>&1)
if [[ $r == OK* || $r == *$'\nOK'* ]] && ! grep -qi "video4" <<<"$r"; then pass=$((pass+1)); else fail=$((fail+1)); echo "FAIL v4 hidden (menu)"; fi
r=$(VERBOSE=1 python3 tests/run.py "$D" search "" v4listing 2>&1)
if grep -q "KHMER KOMSAN" <<<"$r" && ! grep -q -- "----- VIDEO4KHMER -----" <<<"$r"; then pass=$((pass+1)); else fail=$((fail+1)); echo "FAIL v4 hidden (search)"; fi
yt=$(python3 tests/check_youtube.py 2>&1); echo "$yt" | grep '^FAIL'; if echo "$yt" | grep -q 'YT_FAIL=0'; then pass=$((pass+1)); else fail=$((fail+1)); echo "FAIL check_youtube.py"; fi
echo "PASS=$pass FAIL=$fail"
[ "$fail" -eq 0 ]
