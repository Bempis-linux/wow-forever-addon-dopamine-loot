cd /tmp/t; for f in legend elemental legion; do [ -f $f.js ] || echo > $f.js; done
cat page_top.html core.js flat.js legend.js elemental.js legion.js > film.html; echo '</script></body></html>' >> film.html
