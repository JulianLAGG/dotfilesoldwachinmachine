-- HVE Overlay — generado automáticamente
-- Cargar desde hyprland.lua:
--   pcall(function() dofile(os.getenv("HOME") .. "/.cache/noctalia/HVE/overlay.lua") end)

-- Reset: desactivar todas las animaciones para evitar conflictos entre presets
hl.animation({ leaf = "windowsIn", enabled = false })
hl.animation({ leaf = "windowsOut", enabled = false })
hl.animation({ leaf = "windowsMove", enabled = false })
hl.animation({ leaf = "fade", enabled = false })
hl.animation({ leaf = "fadeIn", enabled = false })
hl.animation({ leaf = "fadeOut", enabled = false })
hl.animation({ leaf = "fadeLayersIn", enabled = false })
hl.animation({ leaf = "fadeLayersOut", enabled = false })
hl.animation({ leaf = "layers", enabled = false })
hl.animation({ leaf = "layersIn", enabled = false })
hl.animation({ leaf = "layersOut", enabled = false })
hl.animation({ leaf = "workspaces", enabled = false })
hl.animation({ leaf = "specialWorkspace", enabled = false })
hl.animation({ leaf = "borderangle", enabled = false })
hl.animation({ leaf = "border", enabled = false })
hl.animation({ leaf = "global", enabled = false })


-- [MODULE: ANIMATIONS]
-- HVE Overlay — generado automáticamente
-- Cargar desde hyprland.lua con: dofile(os.getenv('HOME') .. '/.cache/noctalia/HVE/overlay.lua')

-- [ANIMATION: 16_dinamico.conf]
-- ------------------------------------------------------
-- ▄▀█ █▄░█ █ █▀▄▀█ ▄▀█ ▀█▀ █ █▀█ █▄░█
-- █▀█ █░▀█ █ █░▀░█ █▀█ ░█░ █ █▄█ █░▀█
-- 
-- ------------------------------------------------------
-- Optimized by NVL: Differentiated from "Inertia".
-- Focus on the variable rhythm and "breathing" of the windows.
-- ------------------------------------------------------
hl.curve("pulse", { type = "bezier", points = { {0.1, 0.9}, {0.1, 1.05} } })
hl.curve("quick", { type = "bezier", points = { {0.2, 1}, {0.2, 1} } })
hl.animation({ leaf = "windowsIn", enabled = true, speed = 6, bezier = "pulse", style = "slide" })
hl.animation({ leaf = "windowsOut", enabled = true, speed = 4, bezier = "quick", style = "slide" })
hl.animation({ leaf = "windowsMove", enabled = true, speed = 5, bezier = "pulse", style = "slide" })
hl.animation({ leaf = "fade", enabled = true, speed = 5, bezier = "pulse" })
hl.animation({ leaf = "layers", enabled = true, speed = 5, bezier = "pulse", style = "popin" })
hl.animation({ leaf = "workspaces", enabled = true, speed = 6, bezier = "pulse", style = "slidefade 40%" })
