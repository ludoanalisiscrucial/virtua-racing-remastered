-- VR en MAME: pasa los menús, corre con B y apunta qué trozos de 64 bytes de la RAM del 68000 ($FF0000-$FFFFFF) se
-- escriben alguna vez hasta el fotograma RL_N. Sale ram_libre.txt con los tramos nunca escritos.
local out = os.getenv("SVP_OUT")
local nt = tonumber(os.getenv("RL_N") or "3000")
local f = io.open(out .. "/dispositivos.txt", "w"); f:write("en marcha\n"); f:close()
local pad = manager.machine.ioport.ports[":ctrl1:mdpad:PAD"]
local START, B = pad.fields["P1 Start"], pad.fields["P1 B"]
local mem = manager.machine.devices[":maincpu"].spaces["program"]
-- solo cuentan las escrituras desde RL_T0 (al arrancar el juego borra toda la RAM) y las que no escriben cero
local t0 = tonumber(os.getenv("RL_T0") or "0")
local usado = {}
local n = 0
local tap = mem:install_write_tap(0xFF0000, 0xFFFFFF, "libre", function(offset, data, mask)
  if n >= t0 and (data & mask) ~= 0 then usado[(offset - 0xFF0000) >> 6] = true end
end)
emu.register_frame_done(function()
  n = n + 1
  START:set_value((n < 1500 and n % 120 < 6) and 1 or 0)
  -- acelera con B y gira a ratos para tocar más código (choques, hierba)
  B:set_value(n >= 1500 and 1 or 0)
  if n >= nt then
    local o = io.open(out .. "/ram_libre.txt", "w")
    local i = 0
    while i < 1024 do
      if not usado[i] then
        local j = i
        while j < 1024 and not usado[j] do j = j + 1 end
        o:write(string.format("%06X-%06X %d bytes\n", 0xFF0000 + i * 64, 0xFF0000 + j * 64, (j - i) * 64))
        i = j
      else
        i = i + 1
      end
    end
    o:close(); tap:remove(); manager.machine:exit()
  end
end, "libre")
