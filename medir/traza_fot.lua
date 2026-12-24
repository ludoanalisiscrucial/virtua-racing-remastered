-- VR en MAME (con -debug -debugger none): pasa los menús con START, acelera con B y, en carrera, traza el 68000 y el
-- SVP en un archivo por fotograma (m68k_NNNN.tr, svp_NNNN.tr) durante SVP_N fotogramas desde SVP_T0.
local out = os.getenv("SVP_OUT")
local t0 = tonumber(os.getenv("SVP_T0") or "1900")
local nt = tonumber(os.getenv("SVP_N") or "8")
local f = io.open(out .. "/dispositivos.txt", "w"); f:write("en marcha\n"); f:close()
local pad = manager.machine.ioport.ports[":ctrl1:mdpad:PAD"]
local START, B = pad.fields["P1 Start"], pad.fields["P1 B"]
local dbg = manager.machine.debugger
local SVP = ":mdslot:rom_svp:svp"
local n = 0
emu.register_frame_done(function()
  n = n + 1
  START:set_value((n < 1500 and n % 120 < 6) and 1 or 0)
  B:set_value(n >= 1500 and 1 or 0)
  if n == t0 then manager.machine.video:snapshot() end
  if n >= t0 and n <= t0 + nt then
    if n > t0 then dbg:command("trace off,:maincpu"); dbg:command("trace off," .. SVP) end
    if n < t0 + nt then
      dbg:command(string.format("trace %s/m68k_%04d.tr,:maincpu,noloop", out, n - t0))
      dbg:command(string.format("trace %s/svp_%04d.tr,%s,noloop", out, n - t0, SVP))
    end
  end
  if n >= t0 + nt + 2 then manager.machine:exit() end
end, "trazafot")
