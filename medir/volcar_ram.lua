-- VR en MAME: pasa los menús con START, acelera con B y, desde VOL_T0 durante VOL_N fotogramas, vuelca cada fotograma
-- la RAM del 68000 que interesa (coche del jugador $9000-$90FF, primer rival $9100-$91FF y variables $D800-$D9FF)
-- a ram.txt: una línea por fotograma, «n zona hex».
local out = os.getenv("SVP_OUT")
local t0 = tonumber(os.getenv("VOL_T0") or "1500")
local nt = tonumber(os.getenv("VOL_N") or "400")
local f = io.open(out .. "/dispositivos.txt", "w"); f:write("en marcha\n"); f:close()
local pad = manager.machine.ioport.ports[":ctrl1:mdpad:PAD"]
local START, B = pad.fields["P1 Start"], pad.fields["P1 B"]
local mem = manager.machine.devices[":maincpu"].spaces["program"]
local ram = io.open(out .. "/ram.txt", "w")
local ZONAS = { {0xFF9000, 0x100}, {0xFF9100, 0x100}, {0xFFD800, 0x200} }
-- VOL_ZONAS="30EC00:1400,..." añade zonas (dirección:bytes, en hex)
for d, l in string.gmatch(os.getenv("VOL_ZONAS") or "", "(%x+):(%x+)") do
  ZONAS[#ZONAS + 1] = {tonumber(d, 16), tonumber(l, 16)}
end
local n = 0
emu.register_frame_done(function()
  n = n + 1
  START:set_value((n < 1500 and n % 120 < 6) and 1 or 0)
  B:set_value(n >= 1500 and 1 or 0)
  if n >= t0 and n < t0 + nt then
    for _, z in ipairs(ZONAS) do
      local t = {}
      for a = z[1], z[1] + z[2] - 1, 2 do t[#t + 1] = string.format("%04X", mem:read_u16(a)) end
      ram:write(string.format("%d %06X %s\n", n, z[1], table.concat(t, "")))
    end
  end
  if n >= t0 + nt then ram:close(); manager.machine:exit() end
end, "volcar")
