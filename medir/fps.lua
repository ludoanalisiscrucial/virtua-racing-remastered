-- VR en MAME: pasa los menús, corre con B (y gira a ratos con FPS_GIRO) y, desde FPS_T0 durante FPS_N fotogramas,
-- apunta por fotograma el estado de VR ($D8DE), el búfer ($D86C), la imagen en pantalla ($D8E0) y, si existen, las
-- variables del parche de 20 fps ($FF7000: FASE, KF, PEDIDA). Saca capturas cada FPS_FOTO fotogramas.
-- Sale fps.txt: «n d8de d86c d8e0 fase kf pedida».
local out = os.getenv("SVP_OUT")
local t0 = tonumber(os.getenv("FPS_T0") or "1600")
local nt = tonumber(os.getenv("FPS_N") or "600")
local foto = tonumber(os.getenv("FPS_FOTO") or "0")
local f = io.open(out .. "/dispositivos.txt", "w"); f:write("en marcha\n"); f:close()
local pad = manager.machine.ioport.ports[":ctrl1:mdpad:PAD"]
local START, B = pad.fields["P1 Start"], pad.fields["P1 B"]
local IZQ = pad.fields["P1 Left"]
local mem = manager.machine.devices[":maincpu"].spaces["program"]
local log = io.open(out .. "/fps.txt", "w")
local n = 0
-- en el momento del DMA (la interrupción pone $D865 a 0): qué trabajo y qué imagen se enseña → dma.txt
local dma = io.open(out .. "/dma.txt", "w")
local tap = mem:install_write_tap(0xFFD864, 0xFFD865, "dma", function(offset, data, mask)
  if n >= t0 and n < t0 + nt and (mask & 0x00FF) ~= 0 and (data & 0xFF) == 0 then
    dma:write(string.format("%d %d %d %d\n", n, mem:read_u16(0xFFD8E4), mem:read_u16(0xFFD8E0), mem:read_u8(0xFFD86C)))
  end
end)
emu.register_frame_done(function()
  n = n + 1
  START:set_value((n < 1500 and n % 120 < 6) and 1 or 0)
  B:set_value(n >= 1500 and 1 or 0)
  if IZQ then IZQ:set_value((os.getenv("FPS_GIRO") and n >= 1500 and n % 200 < 40) and 1 or 0) end
  if n >= t0 and n < t0 + nt then
    log:write(string.format("%d %d %d %d %d %d %d\n", n, mem:read_u16(0xFFD8DE), mem:read_u8(0xFFD86C),
      mem:read_u16(0xFFD8E0), mem:read_u16(0xFF7000), mem:read_u16(0xFF7002), mem:read_u16(0xFF7004)))
    if foto > 0 and (n - t0) % foto == 0 then manager.machine.video:snapshot() end
  end
  if n >= t0 + nt then log:close(); dma:close(); tap:remove(); manager.machine:exit() end
end, "fps")
