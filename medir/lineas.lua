-- VR en MAME: en qué línea de pantalla acaba el trabajo del 68000 en cada fotograma ($D865 a 1 = «listo para el
-- DMA») y en qué línea se hace el DMA ($D865 vuelve a 0), y cuándo cambia el estado ($D8DE). Desde LIN_T0 durante
-- LIN_N fotogramas. Sale lineas.txt: «fotograma línea qué valor».
local out = os.getenv("SVP_OUT")
local t0 = tonumber(os.getenv("LIN_T0") or "1900")
local nt = tonumber(os.getenv("LIN_N") or "40")
local pad = manager.machine.ioport.ports[":ctrl1:mdpad:PAD"]
local START, B = pad.fields["P1 Start"], pad.fields["P1 B"]
local mem = manager.machine.devices[":maincpu"].spaces["program"]
local scr
local f = io.open(out .. "/dispositivos.txt", "w"); f:write("en marcha\n")
for k, s in pairs(manager.machine.screens) do scr = s; f:write("pantalla " .. k .. "\n") end
f:close()
local log = io.open(out .. "/lineas.txt", "w")
local n, activo = 0, false
-- «línea» = líneas (de 262) desde el último fin de fotograma de MAME, por el reloj de la máquina
local ultimo = 0
local function ahora() return manager.machine.time:as_double() end
local function linea()
  return math.floor((ahora() - ultimo) * 59.92 * 262 + 0.5)
end
local t1 = mem:install_write_tap(0xFFD800, 0xFFD8FF, "d8", function(offset, data, mask)
  if not activo then return end
  if offset == 0xFFD864 and (mask & 0xFF00) ~= 0 then
    local v = (data >> 8) & 0xFF
    if v == 0x1A or v == 0x1B or v == 0 then log:write(string.format("%d %d d864 %d\n", n, linea(), v)) end
  end
  if offset == 0xFFD864 and (mask & 0x00FF) ~= 0 then
    log:write(string.format("%d %d d865 %d\n", n, linea(), data & 0xFF))
  elseif offset == 0xFFD8DE then
    log:write(string.format("%d %d d8de %d\n", n, linea(), data))
  end
end)
local t2 = t1
emu.register_frame_done(function()
  n = n + 1
  ultimo = ahora()
  START:set_value((n < 1500 and n % 120 < 6) and 1 or 0)
  B:set_value(n >= 1500 and 1 or 0)
  activo = n >= t0 and n < t0 + nt
  if n >= t0 + nt then log:close(); t1:remove(); t2:remove(); manager.machine:exit() end
end, "lineas")
