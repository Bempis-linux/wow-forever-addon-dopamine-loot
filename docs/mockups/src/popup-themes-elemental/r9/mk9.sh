# legion/ is the locked Burning Legion page's code, unchanged, so The Summoning plays exactly as locked. It shares names with
# this kit, so the Echo's own files sit in a block of their own
cd "$(dirname "$0")"; (cat shell_top9.html; cd legion; cat core5.js flat.js legend.js legion.js spells.js storm.js kindle.js sky.js magic.js auras.js; cd ..; echo '{ // The Echo'; cat kit9.js echo2.js snd9.js; echo '}'; cat shell_bot9.html) > ../popup-themes-elemental-r9.html; wc -c ../popup-themes-elemental-r9.html
