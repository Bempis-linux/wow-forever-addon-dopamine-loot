# spells.js = the three spell scenes. The ground's cracks and the flames of the circle come from round 2's legion.js
s=open('legion.js').read()
def cut(a,b):
    i=s.index(a); return s[i:s.index(b,i)]
g=cut("    const tongues = seed =>","    const COL =")+cut("    // the ground: uneven cells","    function release()")
open('spells.js','w').write(open('spells.src.js').read().replace('//@GROUND\n',g))
