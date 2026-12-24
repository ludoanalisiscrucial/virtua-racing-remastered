-- VR en MAME: pasa los menús con START, acelera con B y, en carrera, traza el SVP durante SVP_N fotogramas con una
-- marca «FRAME» al acabar cada uno. Fotos para comprobar que corre.
local out = os.getenv("SVP_OUT")
local t0 = tonumber(os.getenv("SVP_T0") or "1900")
local nt = tonumber(os.getenv("SVP_N") or "16")
local f = io.open(out .. "/dispositivos.txt", "w"); f:write("en marcha\n"); f:close()
local pad = manager.machine.ioport.ports[":ctrl1:mdpad:PAD"]
local START, B = pad.fields["P1 Start"], pad.fields["P1 B"]
local dbg = manager.machine.debugger
local n = 0
emu.register_frame_done(function()
  n = n + 1
  START:set_value((n < 1500 and n % 120 < 6) and 1 or 0)
  B:set_value(n >= 1500 and 1 or 0)
  if n % 300 == 0 or n == t0 then manager.machine.video:snapshot() end
  if n == t0 then
    dbg:command("focus :mdslot:rom_svp:svp")
    dbg:command("trace " .. out .. "/svp.tr,:mdslot:rom_svp:svp,noloop")
  elseif n > t0 and n <= t0 + nt then
    dbg:command('tracelog "FRAME\\n"')
  end
  if n == t0 + nt then dbg:command("trace off,:mdslot:rom_svp:svp") end
  if n >= t0 + nt + 2 then manager.machine:exit() end
end, "traza")
