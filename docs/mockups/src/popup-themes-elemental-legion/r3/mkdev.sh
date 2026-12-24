cd /tmp/t; python3 mkl2.py; for f in legend elemental legion; do [ -f $f.js ] || echo > $f.js; done
cat page_top.html core.js flat.js legend.js elemental.js legion.js legion2.js > film.html; echo '</script></body></html>' >> film.html
