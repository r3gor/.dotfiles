hs.allowAppleScript(true)
require("hs.ipc")

hs.window.animationDuration = 0

local function centerWindow(win, width, height)
	if not win then
		return
	end

	local screen = win:screen()
	local frame = screen:frame()

	width = width or (frame.w * 0.6)
	height = height or (frame.h * 0.65)

	local x = frame.x + (frame.w - width) / 2
	local y = frame.y + (frame.h - height) / 2

	win:setFrame({
		x = x,
		y = y,
		w = width,
		h = height,
	})
end

function centerFocusedWindow(width, height)
	centerWindow(hs.window.focusedWindow(), width, height)
end

function centerWindowById(id, width, height)
	centerWindow(hs.window.get(id), width, height)
end

function resizeFocusedWindow(width, height)
	hs.timer.doAfter(0.02, function()
		centerFocusedWindow(width, height)
	end)
end

function resizeWindowById(id, width, height)
	hs.timer.doAfter(0.05, function()
		centerWindowById(id, width, height)
	end)
end

-- Ventanas nuevas en modo flotante: si no caben en la pantalla, se achican
-- al 90% y se centran; si caben, solo se corrigen si quedaron fuera del borde.
function fitWindowById(id)
	hs.timer.doAfter(0.05, function()
		local win = hs.window.get(id)
		if not win then
			return
		end

		local frame = win:screen():frame()
		local f = win:frame()

		if f.w > frame.w or f.h > frame.h then
			centerWindow(win, math.min(f.w, frame.w * 0.9), math.min(f.h, frame.h * 0.9))
			return
		end

		f.x = math.max(frame.x, math.min(f.x, frame.x + frame.w - f.w))
		f.y = math.max(frame.y, math.min(f.y, frame.y + frame.h - f.h))
		win:setFrame(f)
	end)
end

-- Centra una ventana por id sin cambiar su tamaño (lo usa el picker minimal).
function centerWindowByIdInPlace(id)
	hs.timer.doAfter(0.05, function()
		local win = hs.window.get(id)
		if not win then
			return
		end
		local f = win:frame()
		centerWindow(win, f.w, f.h)
	end)
end

function debugFocusedWindow()
	local win = hs.window.focusedWindow()
	if not win then
		hs.alert.show("No window")
		return
	end

	hs.alert.show(win:application():name() .. " - " .. win:title())
end

local getAerospaceLayout

function resizeOnlyIfFloating()
	if getAerospaceLayout() ~= "floating" then
		return
	end

	centerFocusedWindow()
end

local moveStep = 40

function moveFocusedWindow(direction)
	local win = hs.window.focusedWindow()
	if not win then
		return
	end

	local f = win:frame()

	if direction == "left" then
		f.x = f.x - moveStep
	elseif direction == "right" then
		f.x = f.x + moveStep
	elseif direction == "up" then
		f.y = f.y - moveStep
	elseif direction == "down" then
		f.y = f.y + moveStep
	end

	win:setFrame(f)
end

function getAerospaceLayout()
	-- Sin AeroSpace (yabai en float) todas las ventanas son flotantes.
	if not hs.application.get("bobko.aerospace") then
		return "floating"
	end
	local output = hs.execute("/opt/homebrew/bin/aerospace list-windows --focused --format '%{window-layout}'", false)

	return output and output:gsub("%s+", "") or ""
end

function smartMove(direction)
	local layout = getAerospaceLayout()

	if layout == "floating" then
		moveFocusedWindow(direction)
	else
		hs.execute("/opt/homebrew/bin/aerospace move " .. direction .. " --boundaries-action stop", false)
	end
end

local resizeStep = 50

function resizeFocusedWindowBy(dw, dh)
	local win = hs.window.focusedWindow()
	if not win then
		return
	end

	local f = win:frame()
	f.w = math.max(100, f.w + dw)
	f.h = math.max(100, f.h + dh)
	win:setFrame(f)
end

function smartResize(dimension, delta)
	local layout = getAerospaceLayout()

	if layout == "floating" then
		if dimension == "width" then
			resizeFocusedWindowBy(delta, 0)
		else
			resizeFocusedWindowBy(0, delta)
		end
	else
		local sign = delta > 0 and "+" or "-"
		hs.execute("/opt/homebrew/bin/aerospace resize " .. dimension .. " " .. sign .. tostring(math.abs(delta)), false)
	end
end

function smartResizeWidthDec()
	smartResize("width", -resizeStep)
end
function smartResizeWidthInc()
	smartResize("width", resizeStep)
end
function smartResizeHeightDec()
	smartResize("height", -resizeStep)
end
function smartResizeHeightInc()
	smartResize("height", resizeStep)
end

function smartMoveLeft()
	smartMove("left")
end
function smartMoveRight()
	smartMove("right")
end
function smartMoveUp()
	smartMove("up")
end
function smartMoveDown()
	smartMove("down")
end

function centerFocusedWindowInPlace()
	local layout = getAerospaceLayout()
	if layout ~= "floating" then
		return
	end

	local win = hs.window.focusedWindow()
	if not win then
		return
	end

	local f = win:frame()
	centerFocusedWindow(f.w, f.h)
end


-- Centrar + redimensionar (60% x 65%) en cascada: si otra ventana visible ya está
-- en esa posición, desplazar a la derecha y abajo para no taparla por completo.
local cascadeStep = 48

function centerCascadeIfFloating()
	if getAerospaceLayout() ~= "floating" then
		return
	end

	local win = hs.window.focusedWindow()
	if not win then
		return
	end

	local screen = win:screen()
	local sf = screen:frame()
	local w, h = sf.w * 0.6, sf.h * 0.65
	local x = sf.x + (sf.w - w) / 2
	local y = sf.y + (sf.h - h) / 2

	-- Ventanas visibles en esta pantalla (AeroSpace esconde las de otros workspaces
	-- casi fuera de la pantalla, en una esquina: esas se ignoran).
	local others = {}
	for _, o in ipairs(hs.window.visibleWindows()) do
		if o:id() ~= win:id() and o:isStandard() and o:screen() == screen then
			local of = o:frame()
			if of.x >= sf.x - 5 and of.y >= sf.y - 5
				and of.x < sf.x + sf.w - 50 and of.y < sf.y + sf.h - 50 then
				table.insert(others, of)
			end
		end
	end

	local function taken(px, py)
		for _, of in ipairs(others) do
			if math.abs(of.x - px) < cascadeStep / 2 and math.abs(of.y - py) < cascadeStep / 2 then
				return true
			end
		end
		return false
	end

	for _ = 1, 10 do
		if not taken(x, y) then
			break
		end
		local nx, ny = x + cascadeStep, y + cascadeStep
		if nx + w > sf.x + sf.w or ny + h > sf.y + sf.h then
			break
		end
		x, y = nx, ny
	end

	win:setFrame({ x = x, y = y, w = w, h = h })
end

-- Navegación por capas: flotantes vs mosaico (lo llama ~/.dotfiles/bin/aerospace-nav).
local function workspaceWindowsByLayout()
	local out = hs.execute(
		"/opt/homebrew/bin/aerospace list-windows --workspace focused --format '%{window-id}|%{window-layout}'",
		false
	) or ""
	local floating, tiling = {}, {}
	for line in out:gmatch("[^\r\n]+") do
		local id, layout = line:match("^(%d+)|(.*)$")
		if id then
			if layout == "floating" then
				floating[tonumber(id)] = true
			else
				tiling[tonumber(id)] = true
			end
		end
	end
	return floating, tiling
end

local function aerospaceFocusId(id)
	hs.execute("/opt/homebrew/bin/aerospace focus --window-id " .. id, false)
end

-- Enfoca la flotante más cercana en esa dirección; si no hay, da la vuelta.
function focusFloatingDir(dir)
	local win = hs.window.focusedWindow()
	if not win then
		return
	end
	local floating = workspaceWindowsByLayout()
	local cf = win:frame()
	local cx, cy = cf.x + cf.w / 2, cf.y + cf.h / 2
	local best, bestScore, wrap, wrapScore

	for id in pairs(floating) do
		local w = (id ~= win:id()) and hs.window.get(id) or nil
		if w then
			local f = w:frame()
			local x, y = f.x + f.w / 2, f.y + f.h / 2
			local d, perp
			if dir == "left" then
				d, perp = cx - x, math.abs(y - cy)
			elseif dir == "right" then
				d, perp = x - cx, math.abs(y - cy)
			elseif dir == "up" then
				d, perp = cy - y, math.abs(x - cx)
			else
				d, perp = y - cy, math.abs(x - cx)
			end
			if d > 0 then
				local s = d + 2 * perp
				if not bestScore or s < bestScore then
					best, bestScore = id, s
				end
			else
				local s = d + 0.5 * perp -- la más lejana del lado opuesto
				if not wrapScore or s < wrapScore then
					wrap, wrapScore = id, s
				end
			end
		end
	end

	local target = best or wrap
	if target then
		aerospaceFocusId(target)
	end
end

-- Picker de pestañas: id de la ventana de Chrome cuyo título actual empieza con `title`.
function chromeWindowIdForTitle(title)
	local app = hs.application.get("com.google.Chrome")
	if not app or not title or title == "" then
		return nil
	end
	for _, w in ipairs(app:allWindows()) do
		local t = w:title() or ""
		if t:sub(1, #title) == title then
			return w:id()
		end
	end
	return nil
end

-- Preview en vivo del picker: trae la ventana al frente SIN enfocarla y deja el picker encima.
function previewWindow(id, pickerId)
	local w = hs.window.get(id)
	if w then
		w:raise()
	end
	local p = pickerId and pickerId ~= 0 and hs.window.get(pickerId) or nil
	if p then
		p:raise()
	end
end

-- Salta a la otra capa: de flotante a mosaico o al revés (la más al frente).
function focusOtherLayer()
	local win = hs.window.focusedWindow()
	local floating, tiling = workspaceWindowsByLayout()
	local toFloating = not (win and floating[win:id()])
	local target = toFloating and floating or tiling

	for _, w in ipairs(hs.window.orderedWindows()) do
		if target[w:id()] then
			aerospaceFocusId(w:id())
			return
		end
	end
	for id in pairs(target) do
		aerospaceFocusId(id)
		return
	end
	hs.alert.show(toFloating and "Sin ventanas flotantes" or "Sin ventanas en mosaico", 0.8)
end

-- Atajos de yabai solo cuando AeroSpace no corre (prueba de migración).
if not hs.application.get("bobko.aerospace") then
	require("yabai")
end

hs.hotkey.bind({"cmd", "shift"}, "t", function()
  local path = "/tmp/ocr-screenshot-" .. os.time() .. ".png"

  hs.task.new("/usr/sbin/screencapture", function(exitCode)
    if exitCode == 0 then
      hs.execute('open -a "Preview" "' .. path .. '"')
    else
    end
  end, {"-i", path}):start()
end)

hs.hotkey.bind({"cmd", "shift"}, "s", function()
  hs.task.new("/usr/sbin/screencapture", nil, {"-i", "-c"}):start()
end)

-- local wf = hs.window.filter
-- wf.default:subscribe(wf.windowFocused, function(win)
--   if not win or not win:isStandard() then return end

--   local f = win:frame()

--   hs.mouse.setAbsolutePosition({
--     x = f.x + f.w / 2,
--     y = f.y + f.h / 2
--   })
-- end)
--
-- local function aerospaceWindowPicker()
--   local handle = io.popen("/opt/homebrew/bin/aerospace list-windows --all --format '%{window-id}|%{workspace}|%{app-name}|%{window-title}'")
--   local result = handle:read("*a")
--   handle:close()
--
--   local choices = {}
--
--   for line in result:gmatch("[^\r\n]+") do
--     local id, workspace, app, title = line:match("([^|]+)|([^|]+)|([^|]+)|(.+)")
--     if id and app and title then
--       table.insert(choices, {
--         text = app .. " — " .. title,
--         subText = "Workspace " .. workspace,
--         windowId = id
--       })
--     end
--   end
--
--   local chooser = hs.chooser.new(function(choice)
--     if choice then
--       hs.execute("/opt/homebrew/bin/aerospace focus --window-id " .. choice.windowId, true)
--     end
--   end)
--
--   chooser:choices(choices)
--   chooser:placeholderText("Focus window")
--   chooser:show()
-- end
--
-- hs.hotkey.bind({"alt"}, "W", aerospaceWindowPicker)
