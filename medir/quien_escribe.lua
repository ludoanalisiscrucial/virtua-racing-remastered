-- VR en MAME: pasa los menús, acelera con B y, desde QE_T0 durante QE_N fotogramas, apunta qué instrucción del 68000
-- escribe en la zona QE_ZONA (por defecto la de traspaso al SVP, $30EC00-$30FFFF). Sale escritura.txt:
-- «fotograma estado($D8DE) pc dirección».
local out = os.getenv("SVP_OUT")
local t0 = tonumber(os.getenv("QE_T0") or "1900")
local nt = tonumber(os.getenv("QE_N") or "8")
local ini = tonumber(os.getenv("QE_INI") or "30EC00", 16)
local fin = tonumber(os.getenv("QE_FIN") or "30FFFF", 16)
local f = io.open(out .. "/dispositivos.txt", "w"); f:write("en marcha\n"); f:close()
local pad = manager.machine.ioport.ports[":ctrl1:mdpad:PAD"]
local START, B = pad.fields["P1 Start"], pad.fields["P1 B"]
local cpu = manager.machine.devices[":maincpu"]
local mem = cpu.spaces["program"]
local log = io.open(out .. "/escritura.txt", "w")
local n, activo = 0, false
local tap = mem:install_write_tap(ini, fin, "quien", function(offset, data, mask)
  if activo then
    log:write(string.format("%d %d %06X %06X\n", n, mem:read_u16(0xFFD8DE), cpu.state["CURPC"].value, offset))
  end
end)
emu.register_frame_done(function()
  n = n + 1
  START:set_value((n < 1500 and n % 120 < 6) and 1 or 0)
  B:set_value(n >= 1500 and 1 or 0)
  activo = n >= t0 and n < t0 + nt
  if n >= t0 + nt then log:close(); tap:remove(); manager.machine:exit() end
end, "quien")
