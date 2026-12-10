-- SUX UTILY WEB | Delta Executor (Android)
-- Tema Rojo + Burbuja "$" + Gemini + YouTube Search + Reproductor Sound 100% en Roblox

local Players = game:GetService("Players")
local HttpService = game:GetService("HttpService")
local UserInputService = game:GetService("UserInputService")
local SoundService = game:GetService("SoundService")

local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")

-- ==========================================
-- CONFIGURACIÓN DE APIS
-- ==========================================
local GEMINI_API_KEY = "AIzaSyBw-lnUqLshFXH9kvznYSMeYCc7ZV7ELnU"
local YOUTUBE_API_KEY = "AIzaSyCaxrtUzSq2S8xUNIBEcRbh9grMhgZvBNw"
local GEMINI_MODEL = "gemini-2.5-flash"

-- Pistas internas listas para sonar directo en Roblox sin salir del juego
-- Puedes agregar más con formato: { title = "Nombre", artist = "Autor", soundId = "rbxassetid://..." }
local INTERNAL_TRACKS = {
	{ title = "Pista Prueba 1", artist = "SUX Library", soundId = "rbxassetid://1837849285" },
	{ title = "Pista Prueba 2", artist = "SUX Library", soundId = "rbxassetid://1843404009" },
}

-- ==========================================
-- COMPATIBILIDAD HTTP Y PORTAPAPELES
-- ==========================================
local function httpRequest(options)
	local reqFn = (syn and syn.request)
		or (http and http.request)
		or http_request
		or request

	if reqFn then
		local ok, res = pcall(reqFn, options)
		if ok and res then
			return true, res.StatusCode or 200, res.Body or ""
		end
	end

	if options.Method == "GET" then
		local ok, body = pcall(function()
			return HttpService:GetAsync(options.Url, false)
		end)
		if ok then
			return true, 200, body
		end
	elseif options.Method == "POST" then
		local ok, body = pcall(function()
			return HttpService:PostAsync(
				options.Url,
				options.Body or "{}",
				Enum.HttpContentType.ApplicationJson,
				false,
				options.Headers
			)
		end)
		if ok then
			return true, 200, body
		end
	end

	return false, 0, "No se pudo realizar la petición HTTP."
end

local function urlEncode(str)
	str = tostring(str or "")
	str = string.gsub(str, "\n", "\r\n")
	str = string.gsub(str, "([^%w%-%.%_%~ ])", function(c)
		return string.format("%%%02X", string.byte(c))
	end)
	str = string.gsub(str, " ", "+")
	return str
end

local function normalizeSoundId(raw)
	raw = tostring(raw or ""):gsub("^%s+", ""):gsub("%s+$", "")
	if raw == "" then return "" end
	if string.match(raw, "^%d+$") then
		return "rbxassetid://" .. raw
	end
	return raw
end

-- ==========================================
-- LIMPIEZA DE GUI PREVIA
-- ==========================================
local GUI_NAME = "SUX_UTILY_WEB_GUI"
if playerGui:FindFirstChild(GUI_NAME) then
	playerGui[GUI_NAME]:Destroy()
end

-- ==========================================
-- PALETA ROJA
-- ==========================================
local COLORS = {
	BgDark = Color3.fromRGB(18, 8, 10),
	BgCard = Color3.fromRGB(32, 12, 16),
	RedPrimary = Color3.fromRGB(185, 22, 36),
	RedBright = Color3.fromRGB(225, 38, 54),
	RedDark = Color3.fromRGB(115, 10, 20),
	TextMain = Color3.fromRGB(255, 245, 246),
	TextMuted = Color3.fromRGB(215, 175, 180),
	BorderRed = Color3.fromRGB(235, 45, 65),
	InputBg = Color3.fromRGB(24, 10, 13),
}

local function addCorner(inst, radius)
	local c = Instance.new("UICorner")
	c.CornerRadius = UDim.new(0, radius or 8)
	c.Parent = inst
	return c
end

local function addStroke(inst, color, thickness)
	local s = Instance.new("UIStroke")
	s.Color = color or COLORS.BorderRed
	s.Thickness = thickness or 1.2
	s.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	s.Parent = inst
	return s
end

local function makeDraggable(dragHandle, targetFrame)
	local dragging = false
	local dragInput = nil
	local dragStart = nil
	local startPos = nil

	dragHandle.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			dragging = true
			dragStart = input.Position
			startPos = targetFrame.Position

			input.Changed:Connect(function()
				if input.UserInputState == Enum.UserInputState.End then
					dragging = false
				end
			end)
		end
	end)

	dragHandle.InputChanged:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
			dragInput = input
		end
	end)

	UserInputService.InputChanged:Connect(function(input)
		if input == dragInput and dragging and dragStart and startPos then
			local delta = input.Position - dragStart
			targetFrame.Position = UDim2.new(
				startPos.X.Scale,
				startPos.X.Offset + delta.X,
				startPos.Y.Scale,
				startPos.Y.Offset + delta.Y
			)
		end
	end)
end

-- ==========================================
-- SCREENGUI Y VENTANA PRINCIPAL
-- ==========================================
local screenGui = Instance.new("ScreenGui")
screenGui.Name = GUI_NAME
screenGui.ResetOnSpawn = false
screenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
screenGui.Parent = playerGui

local playerSound = Instance.new("Sound")
playerSound.Name = "SUX_MusicPlayer"
playerSound.Volume = 0.6
playerSound.Parent = SoundService

local NORMAL_SIZE = UDim2.new(0, 450, 0, 345)
local MAX_SIZE = UDim2.new(0.92, 0, 0.86, 0)
local NORMAL_POS = UDim2.new(0.5, -225, 0.5, -172)
local MAX_POS = UDim2.new(0.04, 0, 0.07, 0)

local mainFrame = Instance.new("Frame")
mainFrame.Name = "MainWindow"
mainFrame.Size = NORMAL_SIZE
mainFrame.Position = NORMAL_POS
mainFrame.BackgroundColor3 = COLORS.BgDark
mainFrame.BorderSizePixel = 0
mainFrame.Active = true
mainFrame.Parent = screenGui
addCorner(mainFrame, 12)
addStroke(mainFrame, COLORS.BorderRed, 1.8)

local sizeConstraint = Instance.new("UISizeConstraint")
sizeConstraint.MinSize = Vector2.new(310, 240)
sizeConstraint.MaxSize = Vector2.new(920, 740)
sizeConstraint.Parent = mainFrame

local topBar = Instance.new("Frame")
topBar.Name = "TopBar"
topBar.Size = UDim2.new(1, 0, 0, 38)
topBar.BackgroundColor3 = COLORS.RedPrimary
topBar.BorderSizePixel = 0
topBar.Parent = mainFrame
addCorner(topBar, 12)

local topBarFix = Instance.new("Frame")
topBarFix.Size = UDim2.new(1, 0, 0, 12)
topBarFix.Position = UDim2.new(0, 0, 1, -12)
topBarFix.BackgroundColor3 = COLORS.RedPrimary
topBarFix.BorderSizePixel = 0
topBarFix.Parent = topBar

local titleLabel = Instance.new("TextLabel")
titleLabel.Size = UDim2.new(1, -115, 1, 0)
titleLabel.Position = UDim2.new(0, 12, 0, 0)
titleLabel.BackgroundTransparency = 1
titleLabel.Text = "SUX UTILY WEB"
titleLabel.TextColor3 = COLORS.TextMain
titleLabel.TextSize = 15
titleLabel.Font = Enum.Font.GothamBlack
titleLabel.TextXAlignment = Enum.TextXAlignment.Left
titleLabel.Parent = topBar

local function createCtrlBtn(text, xOffset, bgColor)
	local btn = Instance.new("TextButton")
	btn.Size = UDim2.new(0, 28, 0, 24)
	btn.Position = UDim2.new(1, xOffset, 0.5, -12)
	btn.BackgroundColor3 = bgColor
	btn.Text = text
	btn.TextColor3 = COLORS.TextMain
	btn.TextSize = 14
	btn.Font = Enum.Font.GothamBold
	btn.BorderSizePixel = 0
	btn.Parent = topBar
	addCorner(btn, 6)
	return btn
end

local btnClose = createCtrlBtn("X", -34, COLORS.RedDark)
local btnMax = createCtrlBtn("❐", -66, COLORS.RedDark)
local btnMin = createCtrlBtn("—", -98, COLORS.RedDark)

makeDraggable(topBar, mainFrame)

-- ==========================================
-- BURBUJA ROJA FLOTANTE "$"
-- ==========================================
local bubbleBtn = Instance.new("TextButton")
bubbleBtn.Name = "DollarBubble"
bubbleBtn.Size = UDim2.new(0, 54, 0, 54)
bubbleBtn.Position = UDim2.new(0.05, 0, 0.35, 0)
bubbleBtn.BackgroundColor3 = COLORS.RedBright
bubbleBtn.Text = "$"
bubbleBtn.TextColor3 = COLORS.TextMain
bubbleBtn.TextSize = 26
bubbleBtn.Font = Enum.Font.GothamBlack
bubbleBtn.Visible = false
bubbleBtn.BorderSizePixel = 0
bubbleBtn.ZIndex = 20
bubbleBtn.Parent = screenGui
addCorner(bubbleBtn, 27)
addStroke(bubbleBtn, Color3.fromRGB(255, 130, 140), 2)

do
	local bDragging = false
	local bMoved = false
	local bStart = nil
	local bOrigin = nil

	bubbleBtn.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			bDragging = true
			bMoved = false
			bStart = input.Position
			bOrigin = bubbleBtn.Position

			input.Changed:Connect(function()
				if input.UserInputState == Enum.UserInputState.End then
					bDragging = false
					if not bMoved then
						mainFrame.Visible = true
						bubbleBtn.Visible = false
					end
				end
			end)
		end
	end)

	bubbleBtn.InputChanged:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
			if bDragging and bStart and bOrigin then
				local delta = input.Position - bStart
				if delta.Magnitude > 8 then
					bMoved = true
				end
				bubbleBtn.Position = UDim2.new(
					bOrigin.X.Scale,
					bOrigin.X.Offset + delta.X,
					bOrigin.Y.Scale,
					bOrigin.Y.Offset + delta.Y
				)
			end
		end
	end)
end

-- ==========================================
-- BARRA DE PESTAÑAS
-- ==========================================
local tabBar = Instance.new("Frame")
tabBar.Size = UDim2.new(1, -16, 0, 32)
tabBar.Position = UDim2.new(0, 8, 0, 44)
tabBar.BackgroundColor3 = COLORS.BgCard
tabBar.BorderSizePixel = 0
tabBar.Parent = mainFrame
addCorner(tabBar, 8)

local tabGemini = Instance.new("TextButton")
tabGemini.Size = UDim2.new(0.5, -4, 1, -6)
tabGemini.Position = UDim2.new(0, 3, 0, 3)
tabGemini.BackgroundColor3 = COLORS.RedBright
tabGemini.Text = "GEMINI IA"
tabGemini.TextColor3 = COLORS.TextMain
tabGemini.TextSize = 12
tabGemini.Font = Enum.Font.GothamBold
tabGemini.BorderSizePixel = 0
tabGemini.Parent = tabBar
addCorner(tabGemini, 6)

local tabYouTube = Instance.new("TextButton")
tabYouTube.Size = UDim2.new(0.5, -4, 1, -6)
tabYouTube.Position = UDim2.new(0.5, 1, 0, 3)
tabYouTube.BackgroundColor3 = COLORS.BgCard
tabYouTube.Text = "YOUTUBE / PLAYER"
tabYouTube.TextColor3 = COLORS.TextMuted
tabYouTube.TextSize = 12
tabYouTube.Font = Enum.Font.GothamBold
tabYouTube.BorderSizePixel = 0
tabYouTube.Parent = tabBar
addCorner(tabYouTube, 6)

local contentArea = Instance.new("Frame")
contentArea.Size = UDim2.new(1, -16, 1, -86)
contentArea.Position = UDim2.new(0, 8, 0, 82)
contentArea.BackgroundTransparency = 1
contentArea.Parent = mainFrame

-- ==========================================
-- PESTAÑA 1: GEMINI CHAT
-- ==========================================
local geminiPage = Instance.new("Frame")
geminiPage.Size = UDim2.new(1, 0, 1, 0)
geminiPage.BackgroundTransparency = 1
geminiPage.Visible = true
geminiPage.Parent = contentArea

local chatScroll = Instance.new("ScrollingFrame")
chatScroll.Size = UDim2.new(1, 0, 1, -42)
chatScroll.Position = UDim2.new(0, 0, 0, 0)
chatScroll.BackgroundColor3 = COLORS.BgCard
chatScroll.BorderSizePixel = 0
chatScroll.ScrollBarThickness = 4
chatScroll.ScrollBarImageColor3 = COLORS.RedBright
chatScroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
chatScroll.CanvasSize = UDim2.new(0, 0, 0, 0)
chatScroll.Parent = geminiPage
addCorner(chatScroll, 8)
addStroke(chatScroll, COLORS.RedDark, 1)

local chatLayout = Instance.new("UIListLayout")
chatLayout.Padding = UDim.new(0, 6)
chatLayout.SortOrder = Enum.SortOrder.LayoutOrder
chatLayout.Parent = chatScroll

local chatPad = Instance.new("UIPadding")
chatPad.PaddingTop = UDim.new(0, 6)
chatPad.PaddingBottom = UDim.new(0, 6)
chatPad.PaddingLeft = UDim.new(0, 6)
chatPad.PaddingRight = UDim.new(0, 6)
chatPad.Parent = chatScroll

local msgOrder = 0
local function appendChatMessage(sender, text)
	msgOrder += 1
	local isUser = (sender == "Tú")
	local bubble = Instance.new("Frame")
	bubble.Size = UDim2.new(1, 0, 0, 0)
	bubble.AutomaticSize = Enum.AutomaticSize.Y
	bubble.BackgroundColor3 = isUser and COLORS.RedDark or COLORS.InputBg
	bubble.BorderSizePixel = 0
	bubble.LayoutOrder = msgOrder
	bubble.Parent = chatScroll
	addCorner(bubble, 7)

	local lbl = Instance.new("TextLabel")
	lbl.Size = UDim2.new(1, -12, 0, 0)
	lbl.Position = UDim2.new(0, 6, 0, 4)
	lbl.AutomaticSize = Enum.AutomaticSize.Y
	lbl.BackgroundTransparency = 1
	lbl.Text = string.format("[%s]: %s", sender, tostring(text))
	lbl.TextColor3 = COLORS.TextMain
	lbl.TextSize = 12
	lbl.Font = Enum.Font.Gotham
	lbl.TextWrapped = true
	lbl.TextXAlignment = Enum.TextXAlignment.Left
	lbl.Parent = bubble

	local padB = Instance.new("UIPadding")
	padB.PaddingBottom = UDim.new(0, 6)
	padB.Parent = bubble

	task.defer(function()
		chatScroll.CanvasPosition = Vector2.new(0, math.max(0, chatScroll.AbsoluteCanvasSize.Y - chatScroll.AbsoluteWindowSize.Y))
	end)
end

appendChatMessage("SUX AI", "Listo Juan, escribe tu pregunta y hablo con Gemini.")

local geminiInput = Instance.new("TextBox")
geminiInput.Size = UDim2.new(1, -76, 0, 34)
geminiInput.Position = UDim2.new(0, 0, 1, -34)
geminiInput.BackgroundColor3 = COLORS.InputBg
geminiInput.PlaceholderText = "Pregunta algo a Gemini..."
geminiInput.PlaceholderColor3 = COLORS.TextMuted
geminiInput.Text = ""
geminiInput.TextColor3 = COLORS.TextMain
geminiInput.TextSize = 12
geminiInput.Font = Enum.Font.Gotham
geminiInput.ClearTextOnFocus = false
geminiInput.BorderSizePixel = 0
geminiInput.Parent = geminiPage
addCorner(geminiInput, 7)
addStroke(geminiInput, COLORS.RedPrimary, 1)

local geminiSend = Instance.new("TextButton")
geminiSend.Size = UDim2.new(0, 70, 0, 34)
geminiSend.Position = UDim2.new(1, -70, 1, -34)
geminiSend.BackgroundColor3 = COLORS.RedBright
geminiSend.Text = "ENVIAR"
geminiSend.TextColor3 = COLORS.TextMain
geminiSend.TextSize = 12
geminiSend.Font = Enum.Font.GothamBold
geminiSend.BorderSizePixel = 0
geminiSend.Parent = geminiPage
addCorner(geminiSend, 7)

local busyGemini = false
local function askGemini()
	if busyGemini then return end
	local prompt = geminiInput.Text
	if prompt == "" or string.match(prompt, "^%s*$") then return end

	busyGemini = true
	geminiInput.Text = ""
	appendChatMessage("Tú", prompt)
	appendChatMessage("SUX AI", "Pensando...")

	task.spawn(function()
		local url = string.format(
			"https://generativelanguage.googleapis.com/v1beta/models/%s:generateContent?key=%s",
			GEMINI_MODEL,
			GEMINI_API_KEY
		)
		local payload = HttpService:JSONEncode({
			contents = {
				{
					parts = {
						{ text = prompt }
					}
				}
			}
		})

		local ok, status, body = httpRequest({
			Url = url,
			Method = "POST",
			Headers = { ["Content-Type"] = "application/json" },
			Body = payload,
		})

		local replyText = "Error de conexión."
		if ok and status == 200 then
			local decodedOk, data = pcall(function()
				return HttpService:JSONDecode(body)
			end)
			if decodedOk and data and data.candidates and data.candidates[1]
				and data.candidates[1].content and data.candidates[1].content.parts
				and data.candidates[1].content.parts[1] and data.candidates[1].content.parts[1].text then
				replyText = data.candidates[1].content.parts[1].text
			else
				replyText = "Respuesta vacía o formato inesperado."
			end
		elseif status == 403 then
			replyText = "Error HTTP (403): verifica que Generative Language API esté habilitada en el proyecto de esa API Key."
		else
			replyText = string.format("Error HTTP (%s): revisa tu API Key o conexión.", tostring(status))
		end

		local lastChild = nil
		for _, child in ipairs(chatScroll:GetChildren()) do
			if child:IsA("Frame") then
				lastChild = child
			end
		end
		if lastChild then
			local lbl = lastChild:FindFirstChildOfClass("TextLabel")
			if lbl then
				lbl.Text = "[SUX AI]: " .. replyText
			end
		end

		busyGemini = false
	end)
end

geminiSend.MouseButton1Click:Connect(askGemini)
geminiInput.FocusLost:Connect(function(enterPressed)
	if enterPressed then
		askGemini()
	end
end)

-- ==========================================
-- PESTAÑA 2: YOUTUBE BUSCADOR + PLAYER EN ROBLOX
-- ==========================================
local ytPage = Instance.new("Frame")
ytPage.Size = UDim2.new(1, 0, 1, 0)
ytPage.BackgroundTransparency = 1
ytPage.Visible = false
ytPage.Parent = contentArea

local ytSearchBox = Instance.new("TextBox")
ytSearchBox.Size = UDim2.new(1, -86, 0, 30)
ytSearchBox.Position = UDim2.new(0, 0, 0, 0)
ytSearchBox.BackgroundColor3 = COLORS.InputBg
ytSearchBox.PlaceholderText = "Buscar en YouTube o filtrar pistas..."
ytSearchBox.PlaceholderColor3 = COLORS.TextMuted
ytSearchBox.Text = ""
ytSearchBox.TextColor3 = COLORS.TextMain
ytSearchBox.TextSize = 11
ytSearchBox.Font = Enum.Font.Gotham
ytSearchBox.ClearTextOnFocus = false
ytSearchBox.BorderSizePixel = 0
ytSearchBox.Parent = ytPage
addCorner(ytSearchBox, 7)
addStroke(ytSearchBox, COLORS.RedPrimary, 1)

local ytSearchBtn = Instance.new("TextButton")
ytSearchBtn.Size = UDim2.new(0, 80, 0, 30)
ytSearchBtn.Position = UDim2.new(1, -80, 0, 0)
ytSearchBtn.BackgroundColor3 = COLORS.RedBright
ytSearchBtn.Text = "BUSCAR"
ytSearchBtn.TextColor3 = COLORS.TextMain
ytSearchBtn.TextSize = 11
ytSearchBtn.Font = Enum.Font.GothamBold
ytSearchBtn.BorderSizePixel = 0
ytSearchBtn.Parent = ytPage
addCorner(ytSearchBtn, 7)

-- Barra del reproductor Sound dentro de Roblox
local playerBar = Instance.new("Frame")
playerBar.Size = UDim2.new(1, 0, 0, 54)
playerBar.Position = UDim2.new(0, 0, 1, -54)
playerBar.BackgroundColor3 = COLORS.BgCard
playerBar.BorderSizePixel = 0
playerBar.Parent = ytPage
addCorner(playerBar, 8)
addStroke(playerBar, COLORS.RedPrimary, 1)

local nowPlayingLbl = Instance.new("TextLabel")
nowPlayingLbl.Size = UDim2.new(1, -12, 0, 18)
nowPlayingLbl.Position = UDim2.new(0, 6, 0, 4)
nowPlayingLbl.BackgroundTransparency = 1
nowPlayingLbl.Text = "Player listo en Roblox (sin salir del juego)"
nowPlayingLbl.TextColor3 = COLORS.TextMuted
nowPlayingLbl.TextSize = 10
nowPlayingLbl.Font = Enum.Font.GothamBold
nowPlayingLbl.TextTruncate = Enum.TextTruncate.AtEnd
nowPlayingLbl.TextXAlignment = Enum.TextXAlignment.Left
nowPlayingLbl.Parent = playerBar

local btnPlayPause = Instance.new("TextButton")
btnPlayPause.Size = UDim2.new(0, 74, 0, 24)
btnPlayPause.Position = UDim2.new(0, 6, 0, 25)
btnPlayPause.BackgroundColor3 = COLORS.RedBright
btnPlayPause.Text = "PLAY"
btnPlayPause.TextColor3 = COLORS.TextMain
btnPlayPause.TextSize = 10
btnPlayPause.Font = Enum.Font.GothamBold
btnPlayPause.BorderSizePixel = 0
btnPlayPause.Parent = playerBar
addCorner(btnPlayPause, 6)

local btnStop = Instance.new("TextButton")
btnStop.Size = UDim2.new(0, 64, 0, 24)
btnStop.Position = UDim2.new(0, 86, 0, 25)
btnStop.BackgroundColor3 = COLORS.RedDark
btnStop.Text = "STOP"
btnStop.TextColor3 = COLORS.TextMain
btnStop.TextSize = 10
btnStop.Font = Enum.Font.GothamBold
btnStop.BorderSizePixel = 0
btnStop.Parent = playerBar
addCorner(btnStop, 6)

local btnVolDown = Instance.new("TextButton")
btnVolDown.Size = UDim2.new(0, 28, 0, 24)
btnVolDown.Position = UDim2.new(1, -98, 0, 25)
btnVolDown.BackgroundColor3 = COLORS.InputBg
btnVolDown.Text = "-"
btnVolDown.TextColor3 = COLORS.TextMain
btnVolDown.TextSize = 13
btnVolDown.Font = Enum.Font.GothamBold
btnVolDown.BorderSizePixel = 0
btnVolDown.Parent = playerBar
addCorner(btnVolDown, 6)

local volLbl = Instance.new("TextLabel")
volLbl.Size = UDim2.new(0, 34, 0, 24)
volLbl.Position = UDim2.new(1, -68, 0, 25)
volLbl.BackgroundTransparency = 1
volLbl.Text = "60%"
volLbl.TextColor3 = COLORS.TextMain
volLbl.TextSize = 10
volLbl.Font = Enum.Font.GothamBold
volLbl.Parent = playerBar

local btnVolUp = Instance.new("TextButton")
btnVolUp.Size = UDim2.new(0, 28, 0, 24)
btnVolUp.Position = UDim2.new(1, -32, 0, 25)
btnVolUp.BackgroundColor3 = COLORS.InputBg
btnVolUp.Text = "+"
btnVolUp.TextColor3 = COLORS.TextMain
btnVolUp.TextSize = 13
btnVolUp.Font = Enum.Font.GothamBold
btnVolUp.BorderSizePixel = 0
btnVolUp.Parent = playerBar
addCorner(btnVolUp, 6)

local function playInRoblox(title, soundId)
	local cleanId = normalizeSoundId(soundId)
	if cleanId == "" then
		nowPlayingLbl.Text = "Sin audio válido para sonar dentro de Roblox"
		return
	end
	playerSound:Stop()
	playerSound.SoundId = cleanId
	playerSound:Play()
	btnPlayPause.Text = "PAUSAR"
	nowPlayingLbl.Text = "Sonando en Roblox: " .. tostring(title)
end

local function updateVolume(delta)
	playerSound.Volume = math.clamp(playerSound.Volume + delta, 0, 1)
	volLbl.Text = tostring(math.floor(playerSound.Volume * 100 + 0.5)) .. "%"
end

btnVolDown.MouseButton1Click:Connect(function()
	updateVolume(-0.1)
end)

btnVolUp.MouseButton1Click:Connect(function()
	updateVolume(0.1)
end)

btnPlayPause.MouseButton1Click:Connect(function()
	if playerSound.SoundId == "" then
		if #INTERNAL_TRACKS > 0 then
			playInRoblox(INTERNAL_TRACKS[1].title, INTERNAL_TRACKS[1].soundId)
		end
		return
	end
	if playerSound.IsPlaying then
		playerSound:Pause()
		btnPlayPause.Text = "PLAY"
	else
		playerSound:Resume()
		btnPlayPause.Text = "PAUSAR"
	end
end)

btnStop.MouseButton1Click:Connect(function()
	playerSound:Stop()
	btnPlayPause.Text = "PLAY"
	nowPlayingLbl.Text = "Detenido en Roblox"
end)

local ytResults = Instance.new("ScrollingFrame")
ytResults.Size = UDim2.new(1, 0, 1, -92)
ytResults.Position = UDim2.new(0, 0, 0, 34)
ytResults.BackgroundColor3 = COLORS.BgCard
ytResults.BorderSizePixel = 0
ytResults.ScrollBarThickness = 4
ytResults.ScrollBarImageColor3 = COLORS.RedBright
ytResults.AutomaticCanvasSize = Enum.AutomaticSize.Y
ytResults.CanvasSize = UDim2.new(0, 0, 0, 0)
ytResults.Parent = ytPage
addCorner(ytResults, 8)
addStroke(ytResults, COLORS.RedDark, 1)

local ytLayout = Instance.new("UIListLayout")
ytLayout.Padding = UDim.new(0, 6)
ytLayout.SortOrder = Enum.SortOrder.LayoutOrder
ytLayout.Parent = ytResults

local ytPad = Instance.new("UIPadding")
ytPad.PaddingTop = UDim.new(0, 6)
ytPad.PaddingBottom = UDim.new(0, 6)
ytPad.PaddingLeft = UDim.new(0, 6)
ytPad.PaddingRight = UDim.new(0, 6)
ytPad.Parent = ytResults

local function clearYtResults()
	for _, child in ipairs(ytResults:GetChildren()) do
		if child:IsA("Frame") then
			child:Destroy()
		end
	end
end

local function addTrackCard(idx, title, subtitle, soundId)
	local card = Instance.new("Frame")
	card.Size = UDim2.new(1, 0, 0, 56)
	card.BackgroundColor3 = COLORS.InputBg
	card.BorderSizePixel = 0
	card.LayoutOrder = idx
	card.Parent = ytResults
	addCorner(card, 7)
	addStroke(card, COLORS.RedDark, 1)

	local tLbl = Instance.new("TextLabel")
	tLbl.Size = UDim2.new(1, -86, 0, 28)
	tLbl.Position = UDim2.new(0, 8, 0, 3)
	tLbl.BackgroundTransparency = 1
	tLbl.Text = title
	tLbl.TextColor3 = COLORS.TextMain
	tLbl.TextSize = 11
	tLbl.Font = Enum.Font.GothamBold
	tLbl.TextWrapped = true
	tLbl.TextXAlignment = Enum.TextXAlignment.Left
	tLbl.Parent = card

	local cLbl = Instance.new("TextLabel")
	cLbl.Size = UDim2.new(1, -86, 0, 18)
	cLbl.Position = UDim2.new(0, 8, 0, 33)
	cLbl.BackgroundTransparency = 1
	cLbl.Text = subtitle
	cLbl.TextColor3 = COLORS.TextMuted
	cLbl.TextSize = 10
	cLbl.Font = Enum.Font.Gotham
	cLbl.TextTruncate = Enum.TextTruncate.AtEnd
	cLbl.TextXAlignment = Enum.TextXAlignment.Left
	cLbl.Parent = card

	local playBtn = Instance.new("TextButton")
	playBtn.Size = UDim2.new(0, 72, 0, 28)
	playBtn.Position = UDim2.new(1, -78, 0.5, -14)
	playBtn.BackgroundColor3 = soundId and COLORS.RedPrimary or COLORS.RedDark
	playBtn.Text = soundId and "PLAY" or "YT INFO"
	playBtn.TextColor3 = COLORS.TextMain
	playBtn.TextSize = 10
	playBtn.Font = Enum.Font.GothamBold
	playBtn.BorderSizePixel = 0
	playBtn.Parent = card
	addCorner(playBtn, 6)

	playBtn.MouseButton1Click:Connect(function()
		if soundId then
			playInRoblox(title, soundId)
		else
			nowPlayingLbl.Text = "YouTube no reproduce directo en Roblox sin salir (usa pistas internas)"
		end
	end)
end

local function showInternalTracks()
	clearYtResults()
	for i, tr in ipairs(INTERNAL_TRACKS) do
		addTrackCard(i, tr.title, tr.artist .. " • En Roblox", tr.soundId)
	end
end

showInternalTracks()

local busyYt = false
local function searchYouTube()
	if busyYt then return end
	local query = ytSearchBox.Text
	if query == "" or string.match(query, "^%s*$") then
		showInternalTracks()
		return
	end

	busyYt = true
	clearYtResults()
	addTrackCard(1, "Buscando en YouTube...", query, nil)

	task.spawn(function()
		local url = string.format(
			"https://www.googleapis.com/youtube/v3/search?part=snippet&type=video&maxResults=6&q=%s&key=%s",
			urlEncode(query),
			YOUTUBE_API_KEY
		)

		local ok, status, body = httpRequest({
			Url = url,
			Method = "GET",
		})

		clearYtResults()
		local order = 0
		for _, tr in ipairs(INTERNAL_TRACKS) do
			if string.find(string.lower(tr.title .. " " .. tr.artist), string.lower(query), 1, true) then
				order += 1
				addTrackCard(order, tr.title, tr.artist .. " • Reproduce en Roblox", tr.soundId)
			end
		end

		if ok and status == 200 then
			local decodedOk, data = pcall(function()
				return HttpService:JSONDecode(body)
			end)
			if decodedOk and data and data.items and #data.items > 0 then
				for _, item in ipairs(data.items) do
					order += 1
					local snippet = item.snippet or {}
					local title = snippet.title or "Sin título"
					local channel = snippet.channelTitle or "YouTube"
					addTrackCard(order, title, channel .. " • Solo info YouTube", nil)
				end
			elseif order == 0 then
				addTrackCard(1, "Sin resultados", "Intenta con otra palabra", nil)
			end
		else
			if order == 0 then
				addTrackCard(1, "Error YouTube API (" .. tostring(status) .. ")", "Revisa tu clave o conexión", nil)
			end
		end

		busyYt = false
	end)
end

ytSearchBtn.MouseButton1Click:Connect(searchYouTube)
ytSearchBox.FocusLost:Connect(function(enterPressed)
	if enterPressed then
		searchYouTube()
	end
end)

-- ==========================================
-- CAMBIO DE PESTAÑAS Y CONTROLES DE VENTANA
-- ==========================================
local function setTab(isGemini)
	geminiPage.Visible = isGemini
	ytPage.Visible = not isGemini

	tabGemini.BackgroundColor3 = isGemini and COLORS.RedBright or COLORS.BgCard
	tabGemini.TextColor3 = isGemini and COLORS.TextMain or COLORS.TextMuted

	tabYouTube.BackgroundColor3 = (not isGemini) and COLORS.RedBright or COLORS.BgCard
	tabYouTube.TextColor3 = (not isGemini) and COLORS.TextMain or COLORS.TextMuted
end

tabGemini.MouseButton1Click:Connect(function()
	setTab(true)
end)

tabYouTube.MouseButton1Click:Connect(function()
	setTab(false)
end)

btnMin.MouseButton1Click:Connect(function()
	mainFrame.Visible = false
	bubbleBtn.Visible = true
end)

local isMaximized = false
btnMax.MouseButton1Click:Connect(function()
	isMaximized = not isMaximized
	if isMaximized then
		mainFrame.Size = MAX_SIZE
		mainFrame.Position = MAX_POS
	else
		mainFrame.Size = NORMAL_SIZE
		mainFrame.Position = NORMAL_POS
	end
end)

btnClose.MouseButton1Click:Connect(function()
	playerSound:Stop()
	screenGui:Destroy()
end)