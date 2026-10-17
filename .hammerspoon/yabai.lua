-- Atajos para yabai. Solo se cargan si AeroSpace no está corriendo (ver init.lua),
-- para no pelear por las mismas teclas mientras convivan.
-- hs.task sin shell y asíncrono: no bloquea Hammerspoon.

local YABAI = "/opt/homebrew/bin/yabai"

local function yabai(...)
	hs.task.new(YABAI, nil, { "-m", ... }):start()
end

local function bind(mods, key, fn)
	hs.hotkey.bind(mods, key, fn)
end

-- Consulta yabai de forma asíncrona y devuelve el JSON decodificado.
local function query(args, cb)
	hs.task.new(YABAI, function(code, out)
		cb(code == 0 and hs.json.decode(out) or nil)
	end, args):start()
end

local function refreshBar()
	hs.task.new("/opt/homebrew/bin/sketchybar", nil, { "--trigger", "yabai_window_change" }):start()
end

-- Ventana actual en tiling (Space bsp y no flotante)? cb(true/false)
local function isTiled(cb)
	query({ "-m", "query", "--spaces", "--space" }, function(space)
		if not (space and space.type == "bsp") then
			return cb(false)
		end
		query({ "-m", "query", "--windows", "--window" }, function(w)
			cb(w ~= nil and not w["is-floating"])
		end)
	end)
end

-- Spaces: 1-9 y 0 = 10
local spaceKeys = { "1", "2", "3", "4", "5", "6", "7", "8", "9", "0" }
for i, key in ipairs(spaceKeys) do
	local n = tostring(i)
	-- Ir al Space
	bind({ "alt" }, key, function()
		yabai("space", "--focus", n)
		hs.task.new("/opt/homebrew/bin/sketchybar", nil, { "--trigger", "yabai_space_change", "FOCUS=" .. n }):start()
	end)
	-- Mover ventana y quedarse en el Space actual
	bind({ "alt", "shift" }, key, function()
		yabai("window", "--space", n)
	end)
	-- Mover ventana y seguirla
	bind({ "alt", "ctrl", "shift" }, key, function()
		hs.task.new(YABAI, function()
			yabai("space", "--focus", n)
		end, { "-m", "window", "--space", n }):start()
	end)
end

-- alt-a: el Space del segundo monitor (el primero que no está en el principal).
-- Mismos modificadores que alt-N: shift mueve la ventana, ctrl-shift la sigue.
local function secondSpace(cb)
	query({ "-m", "query", "--spaces" }, function(spaces)
		for _, sp in ipairs(spaces or {}) do
			if spaces and sp.display ~= 1 then return cb(tostring(sp.index)) end
		end
	end)
end
bind({ "alt" }, "a", function()
	secondSpace(function(n)
		yabai("space", "--focus", n)
		hs.task.new("/opt/homebrew/bin/sketchybar", nil, { "--trigger", "yabai_space_change", "FOCUS=" .. n }):start()
	end)
end)
bind({ "alt", "shift" }, "a", function()
	secondSpace(function(n) yabai("window", "--space", n) end)
end)
bind({ "alt", "ctrl", "shift" }, "a", function()
	secondSpace(function(n)
		hs.task.new(YABAI, function() yabai("space", "--focus", n) end, { "-m", "window", "--space", n }):start()
	end)
end)

-- Foco direccional entre ventanas del Space actual.
-- yabai --focus <dir> solo ve ventanas en tiling; en float no encuentra ninguna,
-- así que se resuelve por geometría: la más cercana en esa dirección (mismo
-- monitor), y si no hay, da la vuelta a la más lejana del lado opuesto.
local function focusDir(dir)
	local win = hs.window.focusedWindow()
	if not win then
		return
	end
	local screen = win:screen()
	local cf = win:frame()
	local cx, cy = cf.x + cf.w / 2, cf.y + cf.h / 2
	local best, bestScore, wrap, wrapScore

	for _, w in ipairs(hs.window.orderedWindows()) do
		if w:id() ~= win:id() and w:isStandard() and w:screen() == screen then
			local f = w:frame()
			local x, y = f.x + f.w / 2, f.y + f.h / 2
			local d, perp
			if dir == "west" then
				d, perp = cx - x, math.abs(y - cy)
			elseif dir == "east" then
				d, perp = x - cx, math.abs(y - cy)
			elseif dir == "north" then
				d, perp = cy - y, math.abs(x - cx)
			else
				d, perp = y - cy, math.abs(x - cx)
			end
			if d > 0 then
				local s = d + 2 * perp
				if not bestScore or s < bestScore then
					best, bestScore = w, s
				end
			else
				local s = d + 0.5 * perp
				if not wrapScore or s < wrapScore then
					wrap, wrapScore = w, s
				end
			end
		end
	end

	local target = best or wrap
	if target then
		target:focus()
	end
end

for key, dir in pairs({ h = "west", j = "south", k = "north", l = "east" }) do
	bind({ "alt" }, key, function()
		focusDir(dir)
	end)
end

-- Foco entre monitores
for key, dir in pairs({ h = "west", j = "south", k = "north", l = "east" }) do
	bind({ "alt", "ctrl" }, key, function()
		yabai("display", "--focus", dir)
	end)
end

-- Mover / centrar / redimensionar: reutiliza las funciones de init.lua
-- En tiling, alt-shift-hjkl intercambia con la vecina; en float mueve 40px.
for key, m in pairs({
	h = { "west", smartMoveLeft },
	l = { "east", smartMoveRight },
	k = { "north", smartMoveUp },
	j = { "south", smartMoveDown },
}) do
	bind({ "alt", "shift" }, key, function()
		isTiled(function(tiled)
			if tiled then
				yabai("window", "--swap", m[1])
			else
				m[2]()
			end
		end)
	end)
end
bind({ "alt", "shift" }, ".", centerCascadeIfFloating)

local resize = hs.hotkey.modal.new({ "alt" }, "r")
local function badge(on)
	hs.task.new("/opt/homebrew/bin/sketchybar", nil, { "--set", "mode_badge", "drawing=" .. (on and "on" or "off") }):start()
end
function resize:entered() badge(true) end
function resize:exited() badge(false) end
resize:bind({}, "h", smartResizeWidthDec)
resize:bind({}, "j", smartResizeHeightInc)
resize:bind({}, "k", smartResizeHeightDec)
resize:bind({}, "l", smartResizeWidthInc)
resize:bind({ "alt" }, "r", function() resize:exit() end)
resize:bind({}, "return", function() resize:exit() end)
resize:bind({}, "escape", function() resize:exit() end)

-- Lanzadores
bind({ "alt" }, "return", function() hs.task.new("/usr/bin/open", nil, { "-na", "/Applications/Ghostty.app" }):start() end)
bind({ "alt" }, "o", function() hs.application.launchOrFocus("Finder") end)
bind({ "alt" }, "c", function() hs.application.launchOrFocus("Clock") end)
bind({ "alt" }, "m", function() hs.application.launchOrFocus("Obsidian") end)

-- Picker minimal (fzf en Ghostty, ~/.dotfiles/bin/yabai-mini)
-- yabai-open-mini2 = versión con iconos/grupos/pestañas; para volver: yabai-open-mini
local PICKER = "/Users/rogrp/.dotfiles/bin/yabai-open-mini2"
local function picker(mode)
	hs.task.new("/bin/zsh", nil, { PICKER, mode }):start()
end
bind({ "alt" }, "tab", function() picker("all") end)
bind({ "alt" }, ".", function() picker("ws") end)
bind({ "alt" }, "g", function() picker("tabs") end)
bind({ "alt", "shift" }, "g", function() picker("favs") end)

-- Recargar yabai + Hammerspoon
bind({ "alt", "shift" }, "c", function()
	hs.task.new(YABAI, function() hs.reload() end, { "--restart-service" }):start()
end)

-- alt-f: maximizar / restaurar.
-- En tiling usa zoom-fullscreen de yabai; en float guarda el frame y ocupa el
-- monitor (menos sketchybar y márgenes de 8px). sketchybar muestra "• FULL".
local BAR_HEIGHT, GAP = 30, 8
local savedFrames = {}

local function maxFrame(win)
	local sf = win:screen():frame()
	return { x = sf.x + GAP, y = sf.y + GAP, w = sf.w - 2 * GAP, h = sf.h - BAR_HEIGHT - 2 * GAP }
end

local function isMaximized(win)
	local f, m = win:frame(), maxFrame(win)
	return math.abs(f.x - m.x) < 4 and math.abs(f.y - m.y) < 4 and math.abs(f.w - m.w) < 4 and math.abs(f.h - m.h) < 4
end

bind({ "alt" }, "f", function()
	local win = hs.window.focusedWindow()
	if not win then
		return
	end
	isTiled(function(tiled)
		if tiled then
			hs.task.new(YABAI, refreshBar, { "-m", "window", "--toggle", "zoom-fullscreen" }):start()
			return
		end
		local id = win:id()
		if isMaximized(win) then
			local saved = savedFrames[id]
			savedFrames[id] = nil
			if saved then
				win:setFrame(saved)
			else
				centerFocusedWindow()
			end
		else
			savedFrames[id] = win:frame()
			win:setFrame(maxFrame(win))
		end
		refreshBar()
	end)
end)

-- alt-shift-space: alterna la ventana actual entre tiling y flotante. Al salir
-- de tiling queda como una flotante recién nacida: 60% x 65% centrada.
bind({ "alt", "shift" }, "space", function()
	hs.task.new(YABAI, function()
		query({ "-m", "query", "--windows", "--window" }, function(w)
			if w and w["is-floating"] then
				hs.task.new(YABAI, refreshBar, { "-m", "window", "--grid", "40:20:4:7:12:26" }):start()
			else
				refreshBar()
			end
		end)
	end, { "-m", "window", "--toggle", "float" }):start()
end)

-- Todo el Space a tiling / a float (explícitos) y modo de la siguiente ventana.
-- Los Spaces están siempre en bsp (yabairc); "flotante" es por ventana.
local CASCADE_STEP = 48
local NEW_SIZE_GRID = "40:20:4:7:12:26"

-- 60% x 65% en cascada desde el centro (como alt-shift-.), de la más atrás a la
-- más al frente, bajando a la derecha; si no caben, vuelve a empezar.
local function cascadeSpace()
	local focused = hs.window.focusedWindow()
	local screen = focused and focused:screen() or hs.screen.mainScreen()
	local sf = screen:frame()
	local w, h = sf.w * 0.6, sf.h * 0.65
	local x0, y0 = sf.x + (sf.w - w) / 2, sf.y + (sf.h - h) / 2

	local wins = {}
	for _, win in ipairs(hs.window.orderedWindows()) do
		if win:isStandard() and win:screen() == screen then
			table.insert(wins, 1, win) -- orderedWindows va del frente hacia atrás
		end
	end

	local fits = math.max(1, math.floor(math.min(sf.x + sf.w - w - x0, sf.y + sf.h - h - y0) / CASCADE_STEP) + 1)
	for i, win in ipairs(wins) do
		local k = (i - 1) % fits
		win:setFrame({ x = x0 + k * CASCADE_STEP, y = y0 + k * CASCADE_STEP, w = w, h = h })
	end
	if focused then
		focused:focus()
	end
end

-- Alterna "is-floating" de las ventanas visibles del Space que estén en el
-- estado contrario al pedido; cb() al terminar todas.
local function setSpaceFloating(floating, cb)
	query({ "-m", "query", "--windows", "--space" }, function(wins)
		local pending = {}
		for _, w in ipairs(wins or {}) do
			if w.subrole == "AXStandardWindow" and w["is-visible"] and w["is-floating"] ~= floating then
				table.insert(pending, tostring(w.id))
			end
		end
		local function step(i)
			if i > #pending then
				return cb()
			end
			hs.task.new(YABAI, function()
				step(i + 1)
			end, { "-m", "window", pending[i], "--toggle", "float" }):start()
		end
		step(1)
	end)
end

-- alt-shift-t: todo el Space a tiling.
bind({ "alt", "shift" }, "t", function()
	setSpaceFloating(false, function()
		refreshBar()
		hs.alert.show("Space: tiling", 0.6)
	end)
end)

-- alt-shift-f: todo el Space a float, en cascada.
bind({ "alt", "shift" }, "f", function()
	setSpaceFloating(true, function()
		cascadeSpace()
		refreshBar()
		hs.alert.show("Space: float", 0.6)
	end)
end)

-- alt-t: modo de la SIGUIENTE ventana (FLOAT <-> TILE). No toca las existentes:
-- quita o vuelve a poner las reglas new_float/new_size de yabairc.
local function modeChanged(mode)
	hs.task.new("/opt/homebrew/bin/sketchybar", nil, { "--trigger", "yabai_mode_change" }):start()
	hs.alert.show("Nuevas ventanas: " .. mode, 0.6)
end

bind({ "alt" }, "t", function()
	query({ "-m", "rule", "--list" }, function(rules)
		local floatMode = false
		for _, r in ipairs(rules or {}) do
			if r.label == "new_float" then
				floatMode = true
			end
		end
		if floatMode then
			hs.task.new(YABAI, function()
				hs.task.new(YABAI, function()
					modeChanged("TILE")
				end, { "-m", "rule", "--remove", "new_size" }):start()
			end, { "-m", "rule", "--remove", "new_float" }):start()
		else
			hs.task.new(YABAI, function()
				hs.task.new(YABAI, function()
					modeChanged("FLOAT")
				end, {
					"-m", "rule", "--add", "label=new_size",
					"app!=^(Calculator|Clock|System Information|Archive Utility|superwhisper)$",
					"title!=^AeroSpace (Mini|Picker)",
					"subrole=^AXStandardWindow$",
					"grid=" .. NEW_SIZE_GRID,
				}):start()
			end, { "-m", "rule", "--add", "label=new_float", "subrole=^AXStandardWindow$", "manage=off" }):start()
		end
	end)
end)

hs.alert.show("yabai keys", 0.6)
