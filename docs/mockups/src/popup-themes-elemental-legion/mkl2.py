# legion2.js = the two new versions. Round 2's BL5 stays byte for byte; the parts they share are lifted from it.
s=open('legion.js').read()
def cut(a,b):
    i=s.index(a); return s[i:s.index(b,i)]
crown=cut("    const DK = [[","    // the flames of the ring")
ground=cut("    const tongues = seed =>","    const COL =")+cut("    // the ground: uneven cells","    function release()")
demon=cut("    function demon(t,","    return { get done()")
demon=demon.replace("const ink = '#04070a'","if (!st.eyesOnly) { const ink = '#04070a'",1).replace("      ctx.restore();\n      if (open <= .01)","      }\n      ctx.restore();\n      if (open <= .01)",1); assert demon.count('eyesOnly')==1 and '      }\n      ctx.restore()' in demon
t=open('legion2.src.js').read()
open('legion2.js','w').write(t.replace('//@CROWN\n',crown).replace('//@GROUND\n',ground).replace('//@DEMON\n',demon))
