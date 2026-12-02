-- Hotlap Ghost: register the GE extension; the mod manager loads every "manual" extension right after the
-- modScripts run (GAME/lua/ge/extensions/core/modmanager.lua:719-762, GAME/lua/ge/main.lua:425).
setExtensionUnloadMode("hotlapGhost_main", "manual")
