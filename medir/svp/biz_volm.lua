-- baja B_AB veces en el menu de modos y entra; una captura cada 100
local out = os.getenv("VR_OUT"); local ab = tonumber(os.getenv("B_AB"))
for n = 1, tonumber(os.getenv("B_FIN")) do
  local pad = {}
  if n < 640 and (n % 120) < 6 then pad["P1 Start"] = true end
  if n >= 690 and n < 690 + 30 * ab and (n % 30) < 4 then pad["P1 Right"] = true end
  if n >= 780 and n < 2200 and (n % 200) < 6 then pad["P1 Start"] = true; pad["P2 Start"] = true end
  if n >= 2300 then pad["P1 B"] = true; pad["P2 B"] = true end
  joypad.set(pad); emu.frameadvance()
  if n >= 1900 and n % 23 == 0 then local h=io.open(string.format('%s/d%05d.bin',out,n),'wb'); local b=memory.read_bytes_as_array(0x300000,0x20000,'M68K BUS'); local t={}; for i=1,#b,4096 do t[#t+1]=string.char(table.unpack(b,i,math.min(i+4095,#b))) end; h:write(table.concat(t)); h:close() end
end
client.exit()