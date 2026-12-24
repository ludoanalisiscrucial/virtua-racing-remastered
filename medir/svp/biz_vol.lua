-- piloto automatico: sigue el rumbo de la pista ($901E) con el del coche ($903A). Captura cada imagen nueva desde B_DESDE
local out = os.getenv("VR_OUT"); local D = "M68K BUS"; local fin = tonumber(os.getenv("B_FIN"))
local f0 = tonumber(os.getenv("B_DESDE") or "99999"); local K = tonumber(os.getenv("B_K") or "1")
local d1, d2 = tonumber(os.getenv("B_D1") or "0"), tonumber(os.getenv("B_D2") or "0")
local cam = os.getenv("B_CAM"); local sg = tonumber(os.getenv("B_SG") or "1")
local f = io.open(out .. "/piloto.txt", "w"); local ant = nil
local function s16(a) return memory.read_s16_be(a, D) end
for n = 1, fin do
  local pad = {}
  if n < 800 and (n % 120) < 6 then pad["P1 Start"] = true end
  if (n >= 1200 and n < 1206) or (n >= 1600 and n < 1606) then pad["P1 Start"] = true end
  for _, d in ipairs({d1, d2}) do if d > 0 and n >= d and n < d + 4 then pad["P1 Right"] = true end end
  if n >= 1900 then
    if cam and n < 1906 then pad["P1 " .. cam] = true end
    local e = (s16(0xFF901E) - s16(0xFF903A) + 0x8000) % 0x10000 - 0x8000
    e = e * sg
    if e > 0x180 then pad["P1 Left"] = true elseif e < -0x180 then pad["P1 Right"] = true end
    if math.abs(e) < 0x1800 or s16(0xFF9004) < 120 then pad["P1 B"] = true end
  end
  joypad.set(pad); emu.frameadvance()
  local v = memory.read_u16_be(0xFFD8E0, D)
  if n >= 1900 then
    f:write(string.format("%d %d %d %d %d %d %d %d %04X %04X\n", n, s16(0xFF901E), s16(0xFF903A), s16(0xFF9004), memory.read_u16_be(0xFF9020, D), v, s16(0xFF903C), s16(0xFF9098), memory.read_u16_be(0x30EC48, D), memory.read_u16_be(0x30EC4A, D)))
  end
  if n >= f0 and n % K == 0 then
    local b = memory.read_bytes_as_array(0x300000, 0x20000, D); local t = {}
    for i = 1, #b, 4096 do t[#t+1] = string.char(table.unpack(b, i, math.min(i + 4095, #b))) end
    local h = io.open(string.format("%s/d%05d.bin", out, n), "wb"); h:write(table.concat(t)); h:close()
  end
  ant = v
end
f:close(); client.exit()
