-- VR en BizHawk: pasa los menús, acelera y, en carrera, anota cada escritura del 68000 al puerto de control del VDP
-- (registros de DMA y órdenes) con el fotograma.
local out = os.getenv("VR_OUT")
local t0, nt = 1900, 40
local log = io.open(out .. "/vdp.txt", "w")
local n = 0
local function anota(addr, val, flags)
  if n >= t0 and n < t0 + nt then log:write(string.format("%d %06X %08X\n", n, addr or 0, val or 0)) end
end
for i = 1, t0 + nt do
  n = i
  local pad = {}
  if i < 1500 and (i % 120) < 6 then pad["P1 Start"] = true end
  if i >= 1500 then pad["P1 B"] = true end
  joypad.set(pad)
  if i == t0 - 1 then
    event.onmemorywrite(anota, 0xC00004, "vdp4", "M68K BUS")
    event.onmemorywrite(anota, 0xC00006, "vdp6", "M68K BUS")
  end
  if i == t0 then client.screenshot(out .. "/t0.png") end
  emu.frameadvance()
end
log:close()
client.exit()
