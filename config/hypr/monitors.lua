-- Monitores (do seu monitors.lua do Omarchy). Identificados por descrição,
-- assim continuam certos mesmo se o conector mudar.
hl.monitor({ output = "desc:AU Optronics 0x61ED", mode = "1920x1080@60.06", position = "1920x108", scale = 1.25, transform = 0 })
hl.monitor({ output = "desc:Dell Inc. DELL P2419H 7ST0F53", mode = "1920x1080@60", position = "0x0", scale = 1, transform = 0 })

-- Qualquer outro monitor que for plugado.
hl.monitor({ output = "", mode = "preferred", position = "auto", scale = 1 })

hl.env("GDK_SCALE", "1")
