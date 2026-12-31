-- the game's unpacker, by way of python
Enum = { CompressionMethod = { Zlib = 1 } }
C_EncodingUtil = { DecompressString = function(s)
  local a, b = os.tmpname(), os.tmpname()
  local f = io.open(a, "wb"); f:write(s); f:close()
  assert(os.execute("python3 -c 'import sys,zlib;open(sys.argv[2],\"wb\").write(zlib.decompress(open(sys.argv[1],\"rb\").read()))' " .. a .. " " .. b) == 0)
  f = io.open(b, "rb"); s = f:read("*a"); f:close(); os.remove(a); os.remove(b)
  return s
end }
