cd /tmp/t; python3 embed.py; for f in legend elemental legion; do [ -f $f.js ] || echo > $f.js; done
cat page_top.html core.js gl.js art.js artdata.js legend.js elemental.js legion.js > film.html; echo '</script></body></html>' >> film.html
