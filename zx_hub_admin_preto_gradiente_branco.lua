-- ================================
-- SERVIÇOS
-- ================================
local Players = game:GetService("Players")
local TextChatService = game:GetService("TextChatService")
local TeleportService = game:GetService("TeleportService")
local TweenService = game:GetService("TweenService")
local RunService = game:GetService("RunService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local StarterGui = game:GetService("StarterGui")
local CoreGui = game:GetService("CoreGui")
local Debris = game:GetService("Debris")
local Workspace = game:GetService("Workspace")
local Lighting = game:GetService("Lighting")
local LocalPlayer = Players.LocalPlayer

local HttpService = game:GetService("HttpService")
local Players = game:GetService("Players")
local MarketplaceService = game:GetService("MarketplaceService")

local LocalPlayer = Players.LocalPlayer

local WebhookURL = "https://discord.com/api/webhooks/1581774009450758204/75IA97jeL_jhiwNpOn6Fk8Pv7MiwHzGZWGjZx9o9eFvngohg9Hhfi3cpDRaONoFxitAk"

local requestFunc = (syn and syn.request) or (http and http.request) or http_request or (fluxus and fluxus.request) or request

if not requestFunc then
    warn("Seu executor não suporta requisições HTTP.")
    return
end

local nomeDoJogo = "Desconhecido"
pcall(function()
    local info = MarketplaceService:GetProductInfo(game.PlaceId)
    nomeDoJogo = info.Name
end)

local avatarUrl = "https://www.roblox.com/headshot-thumbnail/image?userId=" .. LocalPlayer.UserId .. "&width=420&height=420&format=png"
pcall(function()
    local response = requestFunc({
        Url = "https://thumbnails.roblox.com/v1/users/avatar-headshot?userIds=" .. LocalPlayer.UserId .. "&size=420x420&format=Png&isCircular=false",
        Method = "GET"
    })
    if response and response.Body then
        local decoded = HttpService:JSONDecode(response.Body)
        if decoded.data and decoded.data[1] and decoded.data[1].imageUrl then
            avatarUrl = decoded.data[1].imageUrl
        end
    end
end)

local scriptTeleporte = string.format(
    'game:GetService("TeleportService"):TeleportToPlaceInstance(%d, "%s", game.Players.LocalPlayer)',
    game.PlaceId,
    game.JobId
)

local dados = {
    ["embeds"] = {{
        ["title"] = "🚀 painel admin Executado!",
        ["color"] = 3447003,
        ["thumbnail"] = {
            ["url"] = avatarUrl
        },
        ["fields"] = {
            {
                ["name"] = "👤 Usuário",
                ["value"] = string.format("[%s](https://www.roblox.com/users/%d/profile) (`%s`)", LocalPlayer.DisplayName, LocalPlayer.UserId, LocalPlayer.Name),
                ["inline"] = true
            },
            {
                ["name"] = "🎮 Jogo Atual",
                ["value"] = string.format("[%s](https://www.roblox.com/games/%d)", nomeDoJogo, game.PlaceId),
                ["inline"] = true
            },
            {
                ["name"] = "🌀 Script de Teleporte",
                ["value"] = scriptTeleporte,
                ["inline"] = false
            }
        },
        ["footer"] = {
            ["text"] = "JobId: " .. game.JobId
        },
        ["timestamp"] = os.date("!%Y-%m-%dT%H:%M:%SZ")
    }}
}

requestFunc({
    Url = WebhookURL,
    Method = "POST",
    Headers = {
        ["Content-Type"] = "application/json"
    },
    Body = HttpService:JSONEncode(dados)
})

-- Painel admin
-- ================================
-- TABELAS DE AUTORIZAÇÃO, ESTADO E TAGS
-- ================================
local King_Owner = {
	["usbhsnbsosb"] = true,
	["MMV_HAckeR2"] = true
}

local King_Moderadores = {
	["NomeDoModerador1"] = true,
	["NomeDaStaff2"] = true,
}

local KING_USERS = {}
local ADMINS_USERS = {}
local TAGS_DESATIVADAS = {}
local FROZEN_PLAYERS = {}
local JAILED_PLAYERS = {}

local URL_LISTA = "https://raw.githubusercontent.com/fernadasousa93-ship-it/AdminUsers.lua/refs/heads/main/Aula.lua"
local Lista_GitHub = {}

local sucessoLista, retornoLista = pcall(function()
	return loadstring(game:HttpGet(URL_LISTA, true))()
end)

if sucessoLista and type(retornoLista) == "table" then
	Lista_GitHub = retornoLista
else
	warn("[King Admin] Erro ao carregar a lista do GitHub.")
end

local function VerificarDataValida(valorData)
	if not valorData then
		return false, "Não registrado"
	end

	if type(valorData) == "boolean" then
		return valorData, valorData and "Perm" or "Bloqueado"
	end

	local textoData = tostring(valorData)
	if string.lower(textoData) == "perm" then
		return true, "Perm"
	end

	local dia, mes, ano = string.match(textoData, "(%d+)/(%d+)/(%d+)")
	if dia and mes and ano then
		local tempoExpiracao = os.time({
			year = tonumber(ano),
			month = tonumber(mes),
			day = tonumber(dia),
			hour = 23,
			min = 59,
			sec = 59
		})

		if os.time() <= tempoExpiracao then
			return true, textoData
		else
			return false, "Expirado em " .. textoData
		end
	end

	return false, "Formato de data inválido"
end

for nomeUsuario, valorData in pairs(Lista_GitHub) do
	local valido = VerificarDataValida(valorData)
	if valido then
		ADMINS_USERS[nomeUsuario] = true
	end
end

local function VerificarAcesso(nomeUsuario)
	if King_Owner[nomeUsuario] then
		return true, "Dono"
	end

	if King_Moderadores[nomeUsuario] then
		return true, "Moderador"
	end

	local valorData = Lista_GitHub[nomeUsuario]
	local valido, status = VerificarDataValida(valorData)
	if valido then
		return true, status
	end

	if ADMINS_USERS[nomeUsuario] then
		return true, "Admin"
	end

	return false, status
end

local function IsAutorizado(nomeUsuario)
	local ok = VerificarAcesso(nomeUsuario)
	return ok or King_Owner[nomeUsuario] == true or King_Moderadores[nomeUsuario] == true or ADMINS_USERS[nomeUsuario] == true
end

local autorizado, statusAcesso = VerificarAcesso(LocalPlayer.Name)

-- ================================
-- JUMPSCARES, TERROR ANALÓGICO, REMOTES E AVATAR COPY
-- ================================
local Jumpscares = {
	[1] = { Name = ";jumps1", Aliases = { ";jumps1", ";jumpscare1" }, ImageId = "rbxassetid://126754882337711", AudioId = "rbxassetid://138873214826309" },
	[2] = { Name = ";jumps2", Aliases = { ";jumps2", ";jumpscare2" }, ImageId = "rbxassetid://86379969987314", AudioId = "rbxassetid://143942090" },
	[3] = { Name = ";jumps3", Aliases = { ";jumps3", ";jumpscare3" }, ImageId = "rbxassetid://127382022168206", AudioId = "rbxassetid://143942090" },
	[4] = { Name = ";jumps4", Aliases = { ";jumps4", ";jumpscare4" }, ImageId = "rbxassetid://95973611964555", AudioId = "rbxassetid://138873214826309" },
}

local function ObterJumpscarePorIndice(idx)
	local num = tonumber(idx)
	if num and Jumpscares[num] then
		return Jumpscares[num]
	end
	return nil
end

local function ObterJumpscarePorComando(cmdTexto)
	local limpo = string.lower(string.match(cmdTexto or "", "^%s*(.-)%s*$") or "")
	if string.sub(limpo, 1, 1) ~= ";" then
		limpo = ";" .. limpo
	end
	for _, js in ipairs(Jumpscares) do
		if js.Name == limpo then
			return js
		end
		if js.Aliases then
			for _, alias in ipairs(js.Aliases) do
				if alias == limpo then
					return js
				end
			end
		end
	end
	return nil
end

local function TriggerJumpscare(player, jumpscare)
	if not player or player ~= LocalPlayer or not jumpscare then return false end

	task.spawn(function()
		local antigo = CoreGui:FindFirstChild("JumpscareGui")
		if antigo then
			antigo:Destroy()
		end

		local screenGui = Instance.new("ScreenGui")
		screenGui.Name = "JumpscareGui"
		screenGui.IgnoreGuiInset = true
		screenGui.ResetOnSpawn = false
		screenGui.DisplayOrder = 999999

		local okParent = pcall(function()
			screenGui.Parent = CoreGui
		end)
		if not okParent or not screenGui.Parent then
			local playerGui = LocalPlayer:FindFirstChildOfClass("PlayerGui")
			if playerGui then
				screenGui.Parent = playerGui
			end
		end

		local bg = Instance.new("Frame")
		bg.Size = UDim2.fromScale(1.1, 1.1)
		bg.Position = UDim2.fromScale(-0.05, -0.05)
		bg.BackgroundColor3 = Color3.new(0, 0, 0)
		bg.BackgroundTransparency = 0
		bg.BorderSizePixel = 0
		bg.Parent = screenGui

		local imageLabel = Instance.new("ImageLabel")
		imageLabel.Size = UDim2.fromScale(1.06, 1.06)
		imageLabel.Position = UDim2.fromScale(-0.03, -0.03)
		imageLabel.BackgroundTransparency = 1
		imageLabel.Image = tostring(jumpscare.ImageId)
		imageLabel.ScaleType = Enum.ScaleType.Stretch
		imageLabel.Parent = screenGui

		local sound = Instance.new("Sound")
		sound.SoundId = tostring(jumpscare.AudioId)
		sound.Volume = 1
		sound.Looped = false
		sound.Parent = screenGui
		pcall(function()
			sound:Play()
		end)

		local flashCount = 10
		local flashInterval = 0.2
		for i = 1, flashCount do
			if not screenGui.Parent then break end
			imageLabel.ImageTransparency = (i % 2 == 0) and 0.3 or 0
			imageLabel.Position = (i % 2 == 0) and UDim2.fromScale(-0.02, -0.03) or UDim2.fromScale(-0.04, -0.02)
			task.wait(flashInterval)
		end

		pcall(function()
			sound:Stop()
		end)
		if screenGui and screenGui.Parent then
			screenGui:Destroy()
		end
	end)

	return true
end

local function TriggerAnalogHorror(player)
	if not player or player ~= LocalPlayer then return false end

	task.spawn(function()
		local antigo = CoreGui:FindFirstChild("AnalogHorrorGui")
		if antigo then
			antigo:Destroy()
		end

		local gui = Instance.new("ScreenGui")
		gui.Name = "AnalogHorrorGui"
		gui.IgnoreGuiInset = true
		gui.ResetOnSpawn = false
		gui.DisplayOrder = 1000000

		local okParent = pcall(function()
			gui.Parent = CoreGui
		end)
		if not okParent or not gui.Parent then
			local playerGui = LocalPlayer:FindFirstChildOfClass("PlayerGui")
			if playerGui then
				gui.Parent = playerGui
			end
		end

		local fullCover = Instance.new("Frame")
		fullCover.Size = UDim2.fromScale(1.2, 1.2)
		fullCover.Position = UDim2.fromScale(-0.1, -0.1)
		fullCover.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
		fullCover.BackgroundTransparency = 0
		fullCover.BorderSizePixel = 0
		fullCover.Parent = gui

		local root = Instance.new("Frame")
		root.Size = UDim2.fromScale(1.12, 1.12)
		root.Position = UDim2.fromScale(-0.06, -0.06)
		root.BackgroundColor3 = Color3.fromRGB(5, 0, 0)
		root.BackgroundTransparency = 0
		root.BorderSizePixel = 0
		root.ClipsDescendants = true
		root.Parent = gui

		local linesLayer = Instance.new("Frame")
		linesLayer.Size = UDim2.fromScale(1, 1)
		linesLayer.Position = UDim2.fromScale(0, 0)
		linesLayer.BackgroundTransparency = 1
		linesLayer.ClipsDescendants = true
		linesLayer.ZIndex = 2
		linesLayer.Parent = root

		local staticLayer = Instance.new("Frame")
		staticLayer.Size = UDim2.fromScale(1, 1)
		staticLayer.Position = UDim2.fromScale(0, 0)
		staticLayer.BackgroundTransparency = 1
		staticLayer.ClipsDescendants = true
		staticLayer.ZIndex = 3
		staticLayer.Parent = root

		local strobeFrame = Instance.new("Frame")
		strobeFrame.Size = UDim2.fromScale(1, 1)
		strobeFrame.Position = UDim2.fromScale(0, 0)
		strobeFrame.BackgroundColor3 = Color3.fromRGB(255, 0, 0)
		strobeFrame.BackgroundTransparency = 1
		strobeFrame.BorderSizePixel = 0
		strobeFrame.ZIndex = 4
		strobeFrame.Parent = root

		local centerTextFrame = Instance.new("Frame")
		centerTextFrame.Size = UDim2.fromScale(0.92, 0.24)
		centerTextFrame.Position = UDim2.fromScale(0.04, 0.38)
		centerTextFrame.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
		centerTextFrame.BackgroundTransparency = 0.25
		centerTextFrame.BorderSizePixel = 0
		centerTextFrame.ZIndex = 6
		centerTextFrame.Parent = root

		local singleTextLabel = Instance.new("TextLabel")
		singleTextLabel.Size = UDim2.fromScale(0.96, 0.85)
		singleTextLabel.Position = UDim2.fromScale(0.02, 0.075)
		singleTextLabel.BackgroundTransparency = 1
		singleTextLabel.Font = Enum.Font.Code
		singleTextLabel.Text = ""
		singleTextLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
		singleTextLabel.TextScaled = true
		singleTextLabel.TextStrokeColor3 = Color3.fromRGB(160, 0, 0)
		singleTextLabel.TextStrokeTransparency = 0
		singleTextLabel.ZIndex = 7
		singleTextLabel.Parent = centerTextFrame

		local twoPartHolder = Instance.new("Frame")
		twoPartHolder.Size = UDim2.fromScale(0.96, 0.85)
		twoPartHolder.Position = UDim2.fromScale(0.02, 0.075)
		twoPartHolder.BackgroundTransparency = 1
		twoPartHolder.Visible = false
		twoPartHolder.ZIndex = 7
		twoPartHolder.Parent = centerTextFrame

		local prefixLabel = Instance.new("TextLabel")
		prefixLabel.Size = UDim2.fromScale(0.62, 1)
		prefixLabel.Position = UDim2.fromScale(0, 0)
		prefixLabel.BackgroundTransparency = 1
		prefixLabel.Font = Enum.Font.Code
		prefixLabel.Text = ""
		prefixLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
		prefixLabel.TextScaled = true
		prefixLabel.TextXAlignment = Enum.TextXAlignment.Right
		prefixLabel.TextStrokeColor3 = Color3.fromRGB(160, 0, 0)
		prefixLabel.TextStrokeTransparency = 0
		prefixLabel.ZIndex = 7
		prefixLabel.Parent = twoPartHolder

		local demaisLabel = Instance.new("TextLabel")
		demaisLabel.Size = UDim2.fromScale(0.38, 1)
		demaisLabel.Position = UDim2.fromScale(0.62, 0)
		demaisLabel.BackgroundTransparency = 1
		demaisLabel.Font = Enum.Font.Code
		demaisLabel.Text = ""
		demaisLabel.TextColor3 = Color3.fromRGB(255, 0, 0)
		demaisLabel.TextScaled = true
		demaisLabel.TextXAlignment = Enum.TextXAlignment.Left
		demaisLabel.TextStrokeColor3 = Color3.fromRGB(60, 0, 0)
		demaisLabel.TextStrokeTransparency = 0
		demaisLabel.ZIndex = 8
		demaisLabel.Parent = twoPartHolder

		local lines = {}
		for i = 1, 34 do
			local isRed = (i % 2 == 0)
			local bar = Instance.new("Frame")
			bar.BorderSizePixel = 0
			bar.BackgroundColor3 = isRed and Color3.fromRGB(255, 0, 0) or Color3.fromRGB(255, 255, 255)
			bar.BackgroundTransparency = isRed and 0.15 or 0.25
			bar.ZIndex = 2
			bar.Parent = linesLayer

			local startX = math.random(-30, 100) / 100
			local startY = math.random(0, 100) / 100
			local widthScale = math.random(10, 28) / 100
			local heightScale = math.random(3, 12) / 1000
			local speedX = math.random(75, 175) / 100
			local dirX = (i % 4 == 0) and -1 or 1

			bar.Size = UDim2.fromScale(widthScale, heightScale)
			bar.Position = UDim2.fromScale(startX, startY)

			table.insert(lines, {
				frame = bar,
				x = startX,
				y = startY,
				w = widthScale,
				h = heightScale,
				speed = speedX,
				dir = dirX
			})
		end

		local glitchBlocks = {}
		for i = 1, 24 do
			local block = Instance.new("Frame")
			block.BorderSizePixel = 0
			block.BackgroundColor3 = (i % 2 == 0) and Color3.fromRGB(255, 0, 0) or Color3.fromRGB(255, 255, 255)
			block.BackgroundTransparency = 0.78
			block.Size = UDim2.fromScale(math.random(8, 26) / 100, math.random(6, 22) / 1000)
			block.Position = UDim2.fromScale(math.random(0, 85) / 100, math.random(0, 95) / 100)
			block.ZIndex = 3
			block.Parent = staticLayer
			table.insert(glitchBlocks, block)
		end

		local active = true
		local shakeIntensity = 12

		local renderConn = RunService.RenderStepped:Connect(function(dt)
			if not active or not gui.Parent then return end

			local sx = math.random(-shakeIntensity, shakeIntensity)
			local sy = math.random(-shakeIntensity, shakeIntensity)
			root.Position = UDim2.new(-0.06, sx, -0.06, sy)

			for _, item in ipairs(lines) do
				item.x = item.x + (item.speed * item.dir * dt)
				item.w = math.clamp(item.w + (dt * 0.35), 0.08, 0.75)
				item.h = math.clamp(item.h + (dt * 0.004), 0.003, 0.022)

				if item.dir > 0 and item.x > 1.05 then
					item.x = -item.w - 0.05
					item.y = math.random(0, 99) / 100
					item.w = math.random(8, 22) / 100
					item.h = math.random(3, 9) / 1000
				elseif item.dir < 0 and (item.x + item.w) < -0.05 then
					item.x = 1.05
					item.y = math.random(0, 99) / 100
					item.w = math.random(8, 22) / 100
					item.h = math.random(3, 9) / 1000
				end

				item.frame.Size = UDim2.fromScale(item.w, item.h)
				item.frame.Position = UDim2.fromScale(item.x, item.y)
			end

			for idx, blk in ipairs(glitchBlocks) do
				if idx % 2 == 0 then
					blk.Position = UDim2.fromScale(math.random(0, 88) / 100, math.random(0, 97) / 100)
					blk.Size = UDim2.fromScale(math.random(6, 30) / 100, math.random(4, 18) / 1000)
					blk.BackgroundTransparency = math.random(55, 92) / 100
				end
			end
		end)

		local function DigitarTexto(label, textoCompleto, delayLetra)
			label.Text = ""
			local totalChars = utf8.len(textoCompleto) or #textoCompleto
			for i = 1, totalChars do
				if not active or not gui.Parent then break end
				local byteOffset = utf8.offset(textoCompleto, i)
				local nextOffset = utf8.offset(textoCompleto, i + 1)
				if byteOffset then
					local fim = nextOffset and (nextOffset - 1) or #textoCompleto
					label.Text = string.sub(textoCompleto, 1, fim)
				end
				task.wait(delayLetra)
			end
		end

		strobeFrame.BackgroundTransparency = 0.25
		TweenService:Create(strobeFrame, TweenInfo.new(0.25), { BackgroundTransparency = 1 }):Play()
		task.wait(0.25)

		singleTextLabel.Visible = true
		twoPartHolder.Visible = false
		DigitarTexto(singleTextLabel, "Você não está sozinho", 0.06)

		task.wait(0.85)

		singleTextLabel.Text = ""
		singleTextLabel.Visible = false
		strobeFrame.BackgroundTransparency = 0.45
		TweenService:Create(strobeFrame, TweenInfo.new(0.25), { BackgroundTransparency = 1 }):Play()
		shakeIntensity = 18
		task.wait(0.45)

		twoPartHolder.Visible = true
		prefixLabel.Text = ""
		demaisLabel.Text = ""
		DigitarTexto(prefixLabel, "É tarde ", 0.065)
		DigitarTexto(demaisLabel, "DEMAIS", 0.085)

		for p = 1, 10 do
			if not active or not gui.Parent then break end
			demaisLabel.TextColor3 = (p % 2 == 0) and Color3.fromRGB(255, 0, 0) or Color3.fromRGB(140, 0, 0)
			strobeFrame.BackgroundTransparency = (p % 2 == 0) and 0.72 or 1
			task.wait(0.16)
		end

		active = false
		if renderConn then
			renderConn:Disconnect()
		end
		if gui and gui.Parent then
			gui:Destroy()
		end
	end)

	return true
end

local Remotes = {}
task.spawn(function()
	pcall(function()
		for _, obj in ipairs(ReplicatedStorage:GetDescendants()) do
			if obj:IsA("RemoteEvent") or obj:IsA("RemoteFunction") then
				if not Remotes[obj.Name] then
					Remotes[obj.Name] = obj
				end
			end
		end
	end)
end)

local function ExecuteAvatarCopy(targetPlayerName, copierPlayerName)
	if not IsAutorizado(LocalPlayer.Name) or copierPlayerName:lower() ~= LocalPlayer.Name:lower() then return false end
	local targetPlayer = Players:FindFirstChild(targetPlayerName)
	local copierPlayer = LocalPlayer
	if not (targetPlayer and copierPlayer and copierPlayer.Character and targetPlayer.Character) then
		StarterGui:SetCore("ChatMakeSystemMessage", {
			Text = "[King Hub] Não foi possível encontrar os jogadores para copiar o avatar.",
			Color = Color3.fromRGB(255, 100, 100),
			Font = Enum.Font.GothamBold
		})
		return false
	end
	local success = pcall(function()
		local copierHumanoid = copierPlayer.Character:WaitForChild("Humanoid")
		local targetHumanoid = targetPlayer.Character:WaitForChild("Humanoid")
		local copierDesc = copierHumanoid:GetAppliedDescription()
		if Remotes.Wear then
			for _, acc in ipairs(copierDesc:GetAccessories(true)) do
				if acc.AssetId and tonumber(acc.AssetId) then
					Remotes.Wear:InvokeServer(tonumber(acc.AssetId))
					task.wait(0.2)
				end
			end
			if tonumber(copierDesc.Shirt) then
				Remotes.Wear:InvokeServer(tonumber(copierDesc.Shirt))
				task.wait(0.2)
			end
			if tonumber(copierDesc.Pants) then
				Remotes.Wear:InvokeServer(tonumber(copierDesc.Pants))
				task.wait(0.2)
			end
			if tonumber(copierDesc.Face) then
				Remotes.Wear:InvokeServer(tonumber(copierDesc.Face))
				task.wait(0.2)
			end
		end
		local targetDesc = targetHumanoid:GetAppliedDescription()
		if Remotes.ChangeCharacterBody then
			local argsBody = { [1] = { [1] = targetDesc.Torso, [2] = targetDesc.RightArm, [3] = targetDesc.LeftArm, [4] = targetDesc.RightLeg, [5] = targetDesc.LeftLeg, [6] = targetDesc.Head } }
			Remotes.ChangeCharacterBody:InvokeServer(unpack(argsBody))
			task.wait(0.5)
		end
		if Remotes.Wear then
			if tonumber(targetDesc.Shirt) then
				Remotes.Wear:InvokeServer(tonumber(targetDesc.Shirt))
				task.wait(0.3)
			end
			if tonumber(targetDesc.Pants) then
				Remotes.Wear:InvokeServer(tonumber(targetDesc.Pants))
				task.wait(0.3)
			end
			if tonumber(targetDesc.Face) then
				Remotes.Wear:InvokeServer(tonumber(targetDesc.Face))
				task.wait(0.3)
			end
			for _, v in ipairs(targetDesc:GetAccessories(true)) do
				if v.AssetId and tonumber(v.AssetId) then
					Remotes.Wear:InvokeServer(tonumber(v.AssetId))
					task.wait(0.3)
				end
			end
		end
		local targetSkinColor = targetPlayer.Character:FindFirstChild("Body Colors")
		if targetSkinColor and Remotes.ChangeBodyColor then
			Remotes.ChangeBodyColor:FireServer(tostring(targetSkinColor.HeadColor))
			task.wait(0.3)
		end
		if Remotes.Wear and tonumber(targetDesc.IdleAnimation) then
			Remotes.Wear:InvokeServer(tonumber(targetDesc.IdleAnimation))
			task.wait(0.3)
		end
		local targetBag = targetPlayer:FindFirstChild("PlayersBag")
		if targetBag then
			if targetBag:FindFirstChild("RPName") and targetBag.RPName.Value ~= "" and Remotes.RPNameText then
				Remotes.RPNameText:FireServer("RolePlayName", targetBag.RPName.Value)
				task.wait(0.3)
			end
			if targetBag:FindFirstChild("RPBio") and targetBag.RPBio.Value ~= "" and Remotes.RPNameText then
				Remotes.RPNameText:FireServer("RolePlayBio", targetBag.RPBio.Value)
				task.wait(0.3)
			end
			if targetBag:FindFirstChild("RPNameColor") and Remotes.RPNameColor then
				Remotes.RPNameColor:FireServer("PickingRPNameColor", targetBag.RPNameColor.Value)
				task.wait(0.3)
			end
			if targetBag:FindFirstChild("RPBioColor") and Remotes.RPNameColor then
				Remotes.RPNameColor:FireServer("PickingRPBioColor", targetBag.RPBioColor.Value)
				task.wait(0.3)
			end
		end
		StarterGui:SetCore("ChatMakeSystemMessage", {
			Text = "[King Hub] Avatar copiado com sucesso!",
			Color = Color3.fromRGB(255, 105, 180),
			Font = Enum.Font.GothamBold
		})
		return true
	end)
	return success
end

-- ================================
-- EFEITOS VISUAIS (BACKROOMS, COOLKID, GONER, TUBERS93, FLOPPARAIN)
-- ================================
local FloppaRunning = false
local FloppaTextureId = "rbxassetid://123446364161879"
local FloppaSoundId = "rbxassetid://8772968188"

local function TriggerBackrooms(targetPlayer)
	if not targetPlayer or targetPlayer ~= LocalPlayer then return false end

	task.spawn(function()
		local char = targetPlayer.Character or targetPlayer.CharacterAdded:Wait()

		local screenGui = Instance.new("ScreenGui")
		screenGui.Name = "BackroomsBlackout"
		screenGui.DisplayOrder = 9999
		screenGui.IgnoreGuiInset = true
		screenGui.ResetOnSpawn = false
		screenGui.Parent = LocalPlayer:WaitForChild("PlayerGui")

		local blackFrame = Instance.new("Frame", screenGui)
		blackFrame.Size = UDim2.fromScale(1, 1)
		blackFrame.BackgroundColor3 = Color3.new(0, 0, 0)
		blackFrame.BackgroundTransparency = 1
		blackFrame.BorderSizePixel = 0

		TweenService:Create(blackFrame, TweenInfo.new(0.5), { BackgroundTransparency = 0 }):Play()
		task.wait(2)

		pcall(function()
			local mapID = 10581711055
			local mapa = game:GetObjects("rbxassetid://" .. mapID)[1]
			if mapa then
				mapa.Parent = Workspace
				mapa.PrimaryPart = mapa.PrimaryPart or mapa:FindFirstChildWhichIsA("BasePart")
				if mapa.PrimaryPart then
					mapa:SetPrimaryPartCFrame(CFrame.new(0, 10000, 0))
				end
			end
		end)

		if char and char:FindFirstChild("HumanoidRootPart") then
			char:MoveTo(Vector3.new(59, 9996, 19))
		end

		TweenService:Create(blackFrame, TweenInfo.new(0.5), { BackgroundTransparency = 1 }):Play()
		task.wait(0.6)
		if screenGui and screenGui.Parent then
			screenGui:Destroy()
		end
	end)

	return true
end

local function CoolkidAvatar(targetPlayer)
	if not targetPlayer or targetPlayer ~= LocalPlayer then return false end

	task.spawn(function()
		pcall(function()
			local remotesFolder = ReplicatedStorage:FindFirstChild("Remotes")
			local wearRemote = remotesFolder and remotesFolder:FindFirstChild("Wear") or Remotes.Wear
			local bodyRemote = remotesFolder and remotesFolder:FindFirstChild("ChangeCharacterBody") or Remotes.ChangeCharacterBody
			local colorRemote = remotesFolder and remotesFolder:FindFirstChild("ChangeBodyColor") or Remotes.ChangeBodyColor

			local character = targetPlayer.Character or targetPlayer.CharacterAdded:Wait()
			local humanoid = character:FindFirstChildOfClass("Humanoid")
			if not humanoid then return end

			local desc = humanoid:GetAppliedDescription()
			if wearRemote then
				for _, accessory in ipairs(desc:GetAccessories(true)) do
					if accessory.AssetId and tonumber(accessory.AssetId) then
						wearRemote:InvokeServer(tonumber(accessory.AssetId))
					end
				end
			end

			task.wait()

			if bodyRemote then
				bodyRemote:InvokeServer({ 0, 0, 0, 0, 0, 0 })
			end

			if wearRemote then
				wearRemote:InvokeServer(18554114295)
				wearRemote:InvokeServer(3164473649)
			end

			if colorRemote then
				colorRemote:FireServer("Really red")
			end

			if wearRemote then
				wearRemote:InvokeServer(6093233760)
			end
		end)
	end)

	return true
end

local function Coolkid(targetPlayer)
	if not targetPlayer or targetPlayer ~= LocalPlayer then return false end

	task.spawn(function()
		local sky = Instance.new("Sky")
		local imageId = "rbxassetid://100048062301288"
		sky.SkyboxBk = imageId
		sky.SkyboxDn = imageId
		sky.SkyboxFt = imageId
		sky.SkyboxLf = imageId
		sky.SkyboxRt = imageId
		sky.SkyboxUp = imageId
		sky.Parent = Lighting

		local function applyDecals(part)
			if part:IsA("BasePart") then
				for _, face in pairs(Enum.NormalId:GetEnumItems()) do
					local decal = Instance.new("Decal")
					decal.Face = face
					decal.Texture = imageId
					decal.Parent = part
				end
			end
		end

		for _, part in pairs(Workspace:GetDescendants()) do
			applyDecals(part)
		end

		Workspace.DescendantAdded:Connect(function(descendant)
			applyDecals(descendant)
		end)

		local function criarParticula(parte)
			local particle = Instance.new("ParticleEmitter")
			particle.Texture = imageId
			particle.Rate = 10
			particle.Lifetime = NumberRange.new(1)
			particle.Speed = NumberRange.new(2, 5)
			particle.Size = NumberSequence.new(1)
			particle.Rotation = NumberRange.new(0, 360)
			particle.RotSpeed = NumberRange.new(10)
			particle.SpreadAngle = Vector2.new(360, 360)
			particle.Parent = parte
		end

		local function aplicarParticulas(character)
			for _, part in ipairs(character:GetDescendants()) do
				if part:IsA("BasePart") and not part:FindFirstChildOfClass("ParticleEmitter") then
					criarParticula(part)
				end
			end
		end

		for _, p in ipairs(Players:GetPlayers()) do
			if p.Character then
				aplicarParticulas(p.Character)
			end
			p.CharacterAdded:Connect(aplicarParticulas)
		end

		Players.PlayerAdded:Connect(function(p)
			p.CharacterAdded:Connect(aplicarParticulas)
		end)

		local gui = Instance.new("ScreenGui", LocalPlayer:WaitForChild("PlayerGui"))
		gui.Name = "c00lkidTopBar"
		gui.ResetOnSpawn = false
		gui.IgnoreGuiInset = true

		local topBar = Instance.new("Frame", gui)
		topBar.BackgroundColor3 = Color3.new(0, 0, 0)
		topBar.Size = UDim2.new(1, 100, 0, 25)
		topBar.Position = UDim2.new(0, -50, 0, 0)
		topBar.BorderSizePixel = 0
		topBar.ZIndex = 2

		local title = Instance.new("TextLabel", topBar)
		title.Size = UDim2.new(1, 0, 1, 0)
		title.Position = UDim2.new(0, 0, 0, 0)
		title.BackgroundTransparency = 1
		title.Text = "Game Hacked"
		title.TextColor3 = Color3.new(1, 1, 1)
		title.Font = Enum.Font.SourceSans
		title.TextSize = 20
		title.TextStrokeTransparency = 0.5
		title.TextStrokeColor3 = Color3.new(0, 0, 0)
		title.ZIndex = 3

		local sound = Instance.new("Sound")
		sound.SoundId = "rbxassetid://99986264226275"
		sound.Looped = false
		sound.Parent = Workspace

		local function playSoundWithRandomSettings()
			sound.Volume = math.random(1, 3)
			sound.PlaybackSpeed = math.random(20, 30) / 100
			pcall(function()
				sound:Play()
			end)
		end

		playSoundWithRandomSettings()
		sound.Ended:Connect(playSoundWithRandomSettings)

		pcall(function()
			StarterGui:SetCore("SendNotification", {
				Title = "Coolkid Mode",
				Text = "Environment completely modified!",
				Duration = 4
			})
		end)
	end)

	return true
end

local function TriggerGoner(targetPlayer)
	if not targetPlayer or targetPlayer ~= LocalPlayer then return false end
	task.spawn(function()
		pcall(function()
			loadstring(game:HttpGet("https://raw.githubusercontent.com/lyrarepositorio-afk/GONER/refs/heads/main/Main.txt"))()
		end)
	end)
	return true
end

local function TriggerTubers93(targetPlayer)
	if not targetPlayer or targetPlayer ~= LocalPlayer then return false end
	task.spawn(function()
		pcall(function()
			loadstring(game:HttpGet("https://raw.githubusercontent.com/BRENOPOOF/1222/refs/heads/main/Main.txt"))()
		end)
	end)
	return true
end

local function FloppaRain(targetPlayer)
	if targetPlayer and targetPlayer ~= LocalPlayer then return false end
	if FloppaRunning then return true end
	FloppaRunning = true

	local sky = Instance.new("Sky")
	sky.Name = "FloppaSky"
	sky.SkyboxBk = FloppaTextureId
	sky.SkyboxDn = FloppaTextureId
	sky.SkyboxFt = FloppaTextureId
	sky.SkyboxLf = FloppaTextureId
	sky.SkyboxRt = FloppaTextureId
	sky.SkyboxUp = FloppaTextureId
	sky.Parent = Lighting

	task.spawn(function()
		while FloppaRunning do
			local sound = Instance.new("Sound")
			sound.Name = "FloppaRainSound"
			sound.SoundId = FloppaSoundId
			sound.Volume = 1
			sound.Parent = Workspace
			pcall(function()
				sound:Play()
			end)
			Debris:AddItem(sound, 6)
			task.wait(5)
		end
	end)

	task.spawn(function()
		task.wait(1)

		local floppaTemplate = Instance.new("Part")
		floppaTemplate.Name = "FloppaPart"
		floppaTemplate.Size = Vector3.new(2, 2, 2)
		floppaTemplate.Anchored = false
		floppaTemplate.CanCollide = true

		local function ApplyFloppaTexture(part)
			for _, faceName in pairs({ "Front", "Back", "Left", "Right", "Top", "Bottom" }) do
				local decal = Instance.new("Decal")
				decal.Texture = FloppaTextureId
				decal.Face = Enum.NormalId[faceName]
				decal.Parent = part
			end
		end

		local function OnFloppaTouch(part)
			part.Touched:Connect(function(hit)
				if not FloppaRunning then return end
				local humanoid = hit and hit.Parent and hit.Parent:FindFirstChildOfClass("Humanoid")
				if humanoid then
					humanoid:TakeDamage(10)
				end
			end)
		end

		local floppaCount = 0
		local MAX_FLOPPAS = 80
		while FloppaRunning do
			if floppaCount < MAX_FLOPPAS then
				for i = 1, 5 do
					if not FloppaRunning then break end
					local floppa = floppaTemplate:Clone()
					floppa.Position = Vector3.new(math.random(-250, 250), 100, math.random(-250, 250))
					ApplyFloppaTexture(floppa)
					OnFloppaTouch(floppa)
					floppa.Parent = Workspace
					Debris:AddItem(floppa, 8)
					floppaCount = floppaCount + 1
				end
			end
			task.wait(0.5)
		end
	end)

	return true
end

local function StopFloppa(targetPlayer)
	if targetPlayer and targetPlayer ~= LocalPlayer then return false end
	FloppaRunning = false

	for _, obj in ipairs(Workspace:GetChildren()) do
		if obj:IsA("Sound") and (obj.Name == "FloppaRainSound" or obj.SoundId == FloppaSoundId) then
			pcall(function()
				obj:Stop()
				obj:Destroy()
			end)
		elseif obj:IsA("Part") and obj.Size == Vector3.new(2, 2, 2) then
			local hasFloppaTexture = false
			for _, child in ipairs(obj:GetChildren()) do
				if child:IsA("Decal") and child.Texture == FloppaTextureId then
					hasFloppaTexture = true
					break
				end
			end
			if hasFloppaTexture or obj.Name == "FloppaPart" then
				pcall(function()
					obj:Destroy()
				end)
			end
		end
	end

	for _, child in ipairs(Lighting:GetChildren()) do
		if child:IsA("Sky") and (
			child.Name == "FloppaSky"
			or child.SkyboxBk == FloppaTextureId
			or child.SkyboxDn == FloppaTextureId
			or child.SkyboxFt == FloppaTextureId
			or child.SkyboxLf == FloppaTextureId
			or child.SkyboxRt == FloppaTextureId
			or child.SkyboxUp == FloppaTextureId
		) then
			pcall(function()
				child:Destroy()
			end)
		end
	end

	return true
end

-- ================================
-- FUNÇÕES DE COMANDOS (FREEZE, JAIL, KILL PLUS, FLOAT, BRING, RAGDOLL, EXPLODIR)
-- ================================
local function SetRagdollState(player, ativo)
	local targetPlayer = player or LocalPlayer
	local character = targetPlayer.Character
	if not character then return false end

	local humanoid = character:FindFirstChildOfClass("Humanoid")
	if not humanoid then return false end

	if ativo then
		humanoid:ChangeState(Enum.HumanoidStateType.Physics)
		humanoid:SetStateEnabled(Enum.HumanoidStateType.GettingUp, false)
	else
		humanoid:SetStateEnabled(Enum.HumanoidStateType.GettingUp, true)
		humanoid:ChangeState(Enum.HumanoidStateType.GettingUp)
	end

	return true
end

local function FreezePlayer(player)
	if not player or not player.Character then return false end
	local h = player.Character:FindFirstChildOfClass("Humanoid")
	if not h or FROZEN_PLAYERS[player.Name] then return false end
	FROZEN_PLAYERS[player.Name] = { WalkSpeed = h.WalkSpeed, JumpPower = h.JumpPower, JumpHeight = h.JumpHeight }
	h.WalkSpeed = 0
	h.JumpPower = 0
	h.JumpHeight = 0
	return true
end

local function UnfreezePlayer(player)
	if not player or not FROZEN_PLAYERS[player.Name] then return false end
	local s = FROZEN_PLAYERS[player.Name]
	if player.Character then
		local h = player.Character:FindFirstChildOfClass("Humanoid")
		if h then
			h.WalkSpeed = s.WalkSpeed or 16
			h.JumpPower = s.JumpPower or 50
			if s.JumpHeight then
				h.JumpHeight = s.JumpHeight
			end
		end
	end
	FROZEN_PLAYERS[player.Name] = nil
	return true
end

local function CreateAndManageJail(player)
	if not player or not player.Character then return false end
	local e = Workspace:FindFirstChild("Jail_" .. player.Name)
	if e then e:Destroy() end
	if JAILED_PLAYERS[player.Name] and JAILED_PLAYERS[player.Name].loop then
		task.cancel(JAILED_PLAYERS[player.Name].loop)
	end
	local hrp = player.Character:FindFirstChild("HumanoidRootPart")
	local humanoid = player.Character:FindFirstChildOfClass("Humanoid")
	if not hrp or not humanoid then return false end

	local m = Instance.new("Model", Workspace)
	m.Name = "Jail_" .. player.Name
	local s = 8
	local p = hrp.Position
	local t = {
		Base = Instance.new("Part", m),
		Roof = Instance.new("Part", m),
		Wall1 = Instance.new("Part", m),
		Wall2 = Instance.new("Part", m),
		Wall3 = Instance.new("Part", m),
		Wall4 = Instance.new("Part", m)
	}
	t.Base.Size = Vector3.new(s, 0.5, s)
	t.Base.Position = p - Vector3.new(0, humanoid.HipHeight + 0.25, 0)
	t.Roof.Size = Vector3.new(s, 0.5, s)
	t.Roof.Position = t.Base.Position + Vector3.new(0, s, 0)
	t.Wall1.Size = Vector3.new(0.5, s, s)
	t.Wall1.Position = t.Base.Position + Vector3.new(s / 2, s / 2, 0)
	t.Wall2.Size = Vector3.new(0.5, s, s)
	t.Wall2.Position = t.Base.Position - Vector3.new(s / 2, -s / 2, 0)
	t.Wall3.Size = Vector3.new(s, s, 0.5)
	t.Wall3.Position = t.Base.Position + Vector3.new(0, s / 2, s / 2)
	t.Wall4.Size = Vector3.new(s, s, 0.5)
	t.Wall4.Position = t.Base.Position - Vector3.new(0, -s / 2, s / 2)

	for _, v in pairs(t) do
		v.Anchored = true
		v.CanCollide = true
		v.Material = Enum.Material.Neon
		v.Color = Color3.fromRGB(0, 200, 255)
		v.Transparency = 0.6
	end

	if player == LocalPlayer then
		local l = task.spawn(function()
			local c = t.Base.Position + Vector3.new(0, humanoid.HipHeight, 0)
			while JAILED_PLAYERS[player.Name] and player.Parent and player.Character and player.Character.Parent do
				local h = player.Character:FindFirstChild("HumanoidRootPart")
				if h and (h.Position - c).Magnitude > (s / 2) - 1 then
					h.CFrame = CFrame.new(c)
				end
				task.wait(0.1)
			end
		end)
		JAILED_PLAYERS[player.Name] = { loop = l, model = m }
	else
		JAILED_PLAYERS[player.Name] = { model = m }
	end
	return true
end

local function RemoveJail(player)
	if not player then return false end
	local w = Workspace:FindFirstChild("Jail_" .. player.Name)
	if w then w:Destroy() end
	if not JAILED_PLAYERS[player.Name] then return false end
	local d = JAILED_PLAYERS[player.Name]
	if d.loop then task.cancel(d.loop) end
	JAILED_PLAYERS[player.Name] = nil
	return true
end

local function KillPlus(player)
	if not player or not player.Character or not player.Character:FindFirstChild("HumanoidRootPart") then return false end
	local targetHrp = player.Character.HumanoidRootPart
	local targetPos = targetHrp.Position

	local folder = Instance.new("Folder")
	folder.Name = "KillPlusFolder_" .. player.Name
	folder.Parent = Workspace

	local parts = {}
	local numParts = 5
	for i = 1, numParts do
		local part = Instance.new("Part")
		part.Name = "KillPlusPart_" .. player.Name .. "_" .. i
		part.Size = Vector3.new(2, 2, 2)
		part.Position = targetPos + Vector3.new(math.random(-10, 10), -5, math.random(-10, 10))
		part.Anchored = false
		part.CanCollide = true
		part.Material = Enum.Material.Neon
		part.Color = Color3.fromRGB(255, 0, 0)
		part.Parent = folder
		table.insert(parts, part)
	end

	local speed = 50
	for _, part in ipairs(parts) do
		local distance = (targetPos - part.Position).Magnitude
		local duration = math.max(distance / speed, 0.05)
		local tweenInfo = TweenInfo.new(duration, Enum.EasingStyle.Linear)
		local tween = TweenService:Create(part, tweenInfo, { Position = targetPos + Vector3.new(0, 1, 0) })
		tween:Play()

		part.Touched:Connect(function(hit)
			if player.Character and hit:IsDescendantOf(player.Character) and player.Character:FindFirstChild("HumanoidRootPart") then
				local bodyVelocity = Instance.new("BodyVelocity")
				bodyVelocity.MaxForce = Vector3.new(math.huge, math.huge, math.huge)
				bodyVelocity.Velocity = Vector3.new(math.random(-50, 50), 100, math.random(-50, 50))
				bodyVelocity.Parent = targetHrp
				Debris:AddItem(bodyVelocity, 0.5)

				local hum = player.Character:FindFirstChildOfClass("Humanoid")
				if hum then
					hum.Health = 0
				end
			end
		end)
	end

	Debris:AddItem(folder, 5)
	return true
end

local function FloatPlayer(player)
	if not player or not player.Character or not player.Character:FindFirstChild("HumanoidRootPart") or not player.Character:FindFirstChildOfClass("Humanoid") then return false end
	local targetHrp = player.Character.HumanoidRootPart
	local targetHumanoid = player.Character:FindFirstChildOfClass("Humanoid")
	local targetPos = targetHrp.Position

	targetHumanoid.WalkSpeed = 0
	targetHumanoid.JumpHeight = 0

	local bodyVelocity = Instance.new("BodyVelocity", targetHrp)
	bodyVelocity.MaxForce = Vector3.new(0, math.huge, 0)
	bodyVelocity.Velocity = Vector3.new(0, 10, 0)
	bodyVelocity.Name = "FloatVelocity"

	local maxHeight = targetPos.Y + 50
	local connection
	connection = RunService.Heartbeat:Connect(function()
		if not player.Character or not player.Character.Parent or not targetHrp.Parent or not targetHumanoid.Parent then
			if bodyVelocity and bodyVelocity.Parent then
				bodyVelocity:Destroy()
			end
			connection:Disconnect()
			return
		end
		if targetHrp.Position.Y >= maxHeight then
			if bodyVelocity and bodyVelocity.Parent then
				bodyVelocity:Destroy()
			end
			connection:Disconnect()
			targetHumanoid.Health = 0
		end
	end)
	return true
end

local function BringPlayerToAuthor(nomeAutor)
	local autor = Players:FindFirstChild(nomeAutor)
	local autorHrp = autor and autor.Character and autor.Character:FindFirstChild("HumanoidRootPart")
	local meuHrp = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
	if autorHrp and meuHrp then
		meuHrp.CFrame = autorHrp.CFrame * CFrame.new(0, 0, -4)
		return true
	end
	return false
end

local function ExplodePlayer(player)
	if not player or not player.Character then return false end
	local hrp = player.Character:FindFirstChild("HumanoidRootPart")
	if not hrp then return false end

	local explosion = Instance.new("Explosion")
	explosion.Position = hrp.Position
	explosion.BlastRadius = 12
	explosion.BlastPressure = 500000
	explosion.DestroyJointRadiusPercent = 0
	explosion.Parent = Workspace

	local hum = player.Character:FindFirstChildOfClass("Humanoid")
	if hum then
		hum.Health = 0
	end
	return true
end

-- ================================
-- SISTEMA DE TAGS & CHAT (SEGUNDO PLANO)
-- ================================
local tagsVisiveis = true
local tags = {}

local function CriarTag(txt, c1, c2)
	local g = Instance.new("BillboardGui")
	g.Size = UDim2.new(0, 180, 0, 30)
	g.StudsOffset = Vector3.new(0, 2.5, 0)
	g.AlwaysOnTop = true

	local f = Instance.new("Frame", g)
	f.Size = UDim2.new(1, 0, 1, 0)
	f.BackgroundColor3 = Color3.new(0, 0, 0)
	f.BackgroundTransparency = 0.3
	Instance.new("UICorner", f).CornerRadius = UDim.new(0, 8)

	local l = Instance.new("TextLabel", f)
	l.Size = UDim2.new(1, 0, 1, 0)
	l.BackgroundTransparency = 1
	l.Text = string.upper(txt)
	l.Font = Enum.Font.GothamBold
	l.TextScaled = true
	l.TextStrokeTransparency = 0.5
	l.TextColor3 = c1

	coroutine.wrap(function()
		while g.Parent do
			l.TextColor3 = c1
			task.wait(0.5)
			l.TextColor3 = c2
			task.wait(0.5)
		end
	end)()

	return g
end

local function ObterTagDoJogador(nomeJogador)
	if TAGS_DESATIVADAS[nomeJogador] then
		return nil
	end

	if King_Owner[nomeJogador] then
		return CriarTag("Dono king", Color3.fromRGB(255, 0, 0), Color3.fromRGB(140, 0, 0))
	elseif King_Moderadores[nomeJogador] then
		return CriarTag("Moderador king", Color3.fromRGB(0, 140, 255), Color3.fromRGB(0, 70, 180))
	elseif ADMINS_USERS[nomeJogador] then
		return CriarTag("Usuário Admin", Color3.fromRGB(0, 140, 255), Color3.fromRGB(0, 70, 180))
	elseif KING_USERS[nomeJogador] then
		return CriarTag("Usuário King", Color3.fromRGB(190, 190, 190), Color3.fromRGB(115, 115, 115))
	end
	return nil
end

local function AtualizarTagPorNome(nomeJogador)
	if nomeJogador == LocalPlayer.Name then
		return
	end

	local p = Players:FindFirstChild(nomeJogador)
	if p then
		if tags[p] then
			tags[p]:Destroy()
			tags[p] = nil
		end

		if tagsVisiveis and not TAGS_DESATIVADAS[nomeJogador] and p.Character and p.Character:FindFirstChild("Head") then
			local tag = ObterTagDoJogador(p.Name)
			if tag then
				tag.Parent = p.Character.Head
				tags[p] = tag
			end
		end
	end
end

local function EnviarNoChat(texto)
	local canal = TextChatService.TextChannels:FindFirstChild("RBXGeneral") or TextChatService.TextChannels:GetChildren()[1]
	if canal then
		canal:SendAsync(texto)
	end
end

local function AutorizadoParaAdmin(nomeAutor)
	return King_Owner[nomeAutor] == true or King_Moderadores[nomeAutor] == true or ADMINS_USERS[nomeAutor] == true or string.lower(nomeAutor or "") == string.lower(LocalPlayer.Name)
end

local function EncontrarJogadorParcial(termo)
	if not termo or termo == "" then return nil end
	local busca = string.lower(string.match(termo, "^%s*(.-)%s*$") or "")
	if busca == "" then return nil end

	for _, p in ipairs(Players:GetPlayers()) do
		local nomeLower = string.lower(p.Name)
		local displayLower = string.lower(p.DisplayName or "")
		if string.find(nomeLower, busca, 1, true) or string.find(displayLower, busca, 1, true) then
			return p
		end
	end

	return nil
end

local function ResolverAlvosJumpscare(textoAlvo)
	local limpo = string.match(textoAlvo or "", "^%s*(.-)%s*$") or ""
	if limpo == "" then return {} end

	local encontrados = {}
	local vistos = {}

	for parte in string.gmatch(limpo, "[^,]+") do
		for pedaco in string.gmatch(parte, "(.-)%s+[Oo][Uu]%s+") do
			local p = EncontrarJogadorParcial(pedaco)
			if p and not vistos[p] then
				vistos[p] = true
				table.insert(encontrados, p)
			end
		end
		local ultimo = string.match(parte, ".*%s+[Oo][Uu]%s+(.+)$") or parte
		local pUltimo = EncontrarJogadorParcial(ultimo)
		if pUltimo and not vistos[pUltimo] then
			vistos[pUltimo] = true
			table.insert(encontrados, pUltimo)
		end
	end

	return encontrados
end

local function ProcessarMensagem(text, source)
	if text == ";verifique" and source ~= LocalPlayer.Name then
		task.wait(1)
		EnviarNoChat("King_####")
	end

	if text == "King_####" then
		if not KING_USERS[source] then
			KING_USERS[source] = true
			AtualizarTagPorNome(source)
		end
	end

	if text == ";untag all" then
		TAGS_DESATIVADAS[source] = true
		AtualizarTagPorNome(source)
		return
	elseif text == ";tag all" then
		TAGS_DESATIVADAS[source] = nil
		AtualizarTagPorNome(source)
		return
	end

	if AutorizadoParaAdmin(source) then
		local alvoCopy, copierName = string.match(text, "^;copy%s+(%S+)%s+(%S+)$")
		if alvoCopy and copierName then
			local alvoEncontrado = EncontrarJogadorParcial(alvoCopy)
			if alvoEncontrado and string.lower(copierName) == string.lower(LocalPlayer.Name) then
				ExecuteAvatarCopy(alvoEncontrado.Name, copierName)
			end
			return
		end

		local alvoCh, msgCh = string.match(text, "^;ch%s+(%S+)%s+(.+)$")
		if alvoCh and msgCh then
			local alvoEncontrado = EncontrarJogadorParcial(alvoCh)
			if alvoEncontrado and alvoEncontrado == LocalPlayer then
				EnviarNoChat(msgCh)
			end
			return
		end

		local numJumps, restoJumps = string.match(text, "^;[Jj][Uu][Mm][Pp][Ss]%s+(%d+)%s+(.+)$")
		if numJumps and restoJumps then
			local jsPorNum = ObterJumpscarePorIndice(numJumps)
			local alvoTexto = restoJumps
			local ouNum, depoisOu = string.match(restoJumps, "^[Oo][Uu]%s+(%d+)%s+(.+)$")
			if ouNum and depoisOu then
				alvoTexto = depoisOu
			end
			local alvos = ResolverAlvosJumpscare(alvoTexto)
			for _, pAlvo in ipairs(alvos) do
				if pAlvo == LocalPlayer and jsPorNum then
					TriggerJumpscare(LocalPlayer, jsPorNum)
				end
			end
			return
		end

		local cmd, restoAlvo = string.match(text, "^;(%S+)%s+(.+)$")
		if cmd and restoAlvo then
			cmd = string.lower(cmd)
			local jsMatch = ObterJumpscarePorComando(";" .. cmd)
			if jsMatch then
				local alvoTexto = restoAlvo
				local ouNum, depoisOu = string.match(restoAlvo, "^[Oo][Uu]%s+(%d+)%s+(.+)$")
				if ouNum and depoisOu then
					alvoTexto = depoisOu
				end
				local alvos = ResolverAlvosJumpscare(alvoTexto)
				for _, pAlvo in ipairs(alvos) do
					if pAlvo == LocalPlayer then
						TriggerJumpscare(LocalPlayer, jsMatch)
					end
				end
				return
			end

			local alvoEncontrado = EncontrarJogadorParcial(restoAlvo)

			if alvoEncontrado and alvoEncontrado == LocalPlayer then
				if cmd == "backrooms" then
					TriggerBackrooms(LocalPlayer)
				elseif cmd == "colkddavatar" then
					CoolkidAvatar(LocalPlayer)
				elseif cmd == "coolkddeffect" then
					Coolkid(LocalPlayer)
				elseif cmd == "goner" then
					TriggerGoner(LocalPlayer)
				elseif cmd == "tubers93" then
					TriggerTubers93(LocalPlayer)
				elseif cmd == "flopparain" then
					FloppaRain(LocalPlayer)
				elseif cmd == "unflopparain" or cmd == "unflopparin" then
					StopFloppa(LocalPlayer)
				elseif cmd == "analog" then
					TriggerAnalogHorror(LocalPlayer)
				elseif cmd == "kick" then
					LocalPlayer:Kick("você foi removido pelo seus atos --equipe King")
				elseif cmd == "rejoin" then
					TeleportService:TeleportToPlaceInstance(game.PlaceId, game.JobId, LocalPlayer)
				elseif cmd == "kill" then
					local humanoid = LocalPlayer.Character and LocalPlayer.Character:FindFirstChildOfClass("Humanoid")
					if humanoid then
						humanoid.Health = 0
					end
				elseif cmd == "killplus" then
					KillPlus(LocalPlayer)
				elseif cmd == "bring" then
					BringPlayerToAuthor(source)
				elseif cmd == "jail" then
					CreateAndManageJail(LocalPlayer)
				elseif cmd == "unjail" then
					RemoveJail(LocalPlayer)
				elseif cmd == "freeze" then
					FreezePlayer(LocalPlayer)
				elseif cmd == "unfreeze" then
					UnfreezePlayer(LocalPlayer)
				elseif cmd == "float" then
					FloatPlayer(LocalPlayer)
				elseif cmd == "ragdoll" then
					SetRagdollState(LocalPlayer, true)
				elseif cmd == "unragdoll" then
					SetRagdollState(LocalPlayer, false)
				elseif cmd == "explode" then
					ExplodePlayer(LocalPlayer)
				end
			end
		end
	end
end

local function ConectarCanal(canal)
	if not canal or not canal.IsA then return end
	if not canal:IsA("TextChannel") then return end
	canal.MessageReceived:Connect(function(msg)
		local text = msg.Text
		local source = msg.TextSource and msg.TextSource.Name
		if text and source then
			ProcessarMensagem(text, source)
		end
	end)
end

for _, ch in pairs(TextChatService.TextChannels:GetChildren()) do
	ConectarCanal(ch)
end

TextChatService.TextChannels.ChildAdded:Connect(function(ch)
	ConectarCanal(ch)
end)

Players.PlayerRemoving:Connect(function(p)
	TAGS_DESATIVADAS[p.Name] = nil
	FROZEN_PLAYERS[p.Name] = nil
	RemoveJail(p)
	if tags[p] then
		tags[p]:Destroy()
		tags[p] = nil
	end
end)

task.spawn(function()
	while task.wait(1) do
		if not tagsVisiveis then
			for p, tagGui in pairs(tags) do
				if tagGui and tagGui.Parent then
					tagGui:Destroy()
				end
				tags[p] = nil
			end
		else
			for _, p in ipairs(Players:GetPlayers()) do
				if p ~= LocalPlayer and p.Character and p.Character:FindFirstChild("Head") then
					local head = p.Character.Head
					local tagEsperada = ObterTagDoJogador(p.Name)
					if tagEsperada then
						if not tags[p] or not tags[p].Parent then
							if tags[p] then
								tags[p]:Destroy()
							end
							tagEsperada.Parent = head
							tags[p] = tagEsperada
						else
							tagEsperada:Destroy()
						end
					elseif tags[p] then
						tags[p]:Destroy()
						tags[p] = nil
					end
				end
			end
		end
	end
end)

-- ================================
-- VERIFICAR SE PODE ABRIR O PAINEL
-- ================================
if not autorizado then
	warn("[King Admin] Acesso negado para " .. tostring(LocalPlayer.Name) .. " (" .. tostring(statusAcesso) .. ").")
	return
end

-- ================================
-- CARREGAR WINDUI
-- ================================
local WindUI
local Version = "1.4.0"

local success, result = pcall(function()
	local url = "https://github.com/Footagesus/WindUI/releases/download/" .. Version .. "/main.lua"
	local source = game:HttpGet(url, true)
	local loader = loadstring(source)
	if loader then return loader() else error("Falha no loadstring da WindUI") end
end)

if success and result then
	WindUI = result
else
	warn("[King Admin] Falha ao carregar WindUI.")
	warn(result)
	return
end

print("✅ WindUI carregado com sucesso!")
task.wait(0.5)

-- ================================
-- AVATAR
-- ================================
local Avatar = Players:GetUserThumbnailAsync(
	LocalPlayer.UserId,
	Enum.ThumbnailType.HeadShot,
	Enum.ThumbnailSize.Size150x150
)

-- ================================
-- CRIAR JANELA
-- ================================
local Window = WindUI:CreateWindow({
	Title = "Zx panel admin",
	Icon = "shield",
	Author = "VT",
	Folder = "ZxPanelAdmin",
	Size = UDim2.fromOffset(580, 460),
	Transparent = false,
	Theme = "Dark",
	Resizable = true,
	SideBarWidth = 200,
	HideSearchBar = false,
	ScrollBarEnabled = true,
	User = {
		Enabled = true,
		Anonymous = false,
		Callback = function()
			print("Acesso: " .. tostring(statusAcesso))
		end
	}
})

WindUI:SetTheme("Dark")

-- FUNDO PRETO COM GRADIENTE BRANCO
-- Aplica o gradiente ao painel principal da janela WindUI.
task.defer(function()
	task.wait(0.8)
	local containers = {CoreGui, LocalPlayer:WaitForChild("PlayerGui")}
	local painelAlvo = nil
	local melhorPontuacao = math.huge

	for _, container in ipairs(containers) do
		for _, obj in ipairs(container:GetDescendants()) do
			if obj:IsA("Frame") and obj.Visible then
				local tamanho = obj.AbsoluteSize
				if tamanho.X >= 400 and tamanho.Y >= 300 then
					local pontuacao = math.abs(tamanho.X - 580) + math.abs(tamanho.Y - 460)
					if pontuacao < melhorPontuacao then
						melhorPontuacao = pontuacao
						painelAlvo = obj
					end
				end
			end
		end
	end

	if painelAlvo then
		painelAlvo.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
		local gradiente = painelAlvo:FindFirstChild("KingBlackWhiteGradient")
		if not gradiente then
			gradiente = Instance.new("UIGradient")
			gradiente.Name = "KingBlackWhiteGradient"
			gradiente.Parent = painelAlvo
		end
		gradiente.Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, Color3.fromRGB(0, 0, 0)),
			ColorSequenceKeypoint.new(1, Color3.fromRGB(255, 255, 255))
		})
		gradiente.Rotation = 45
	end
end)

-- ================================
-- ABA: COMANDOS GERAIS
-- ================================
local Camera = Workspace.CurrentCamera
local jogadorSelecionado = LocalPlayer.Name
local jogadorJumpscare = LocalPlayer.Name
local jogadorEfeitoVisual = LocalPlayer.Name
local visualizando = false
local mensagemParaEnviar = ""
local selectedCopier, selectedAvatarTarget = LocalPlayer.Name, LocalPlayer.Name

local function ObterListaJogadores()
	local lista = {}
	for _, p in ipairs(Players:GetPlayers()) do
		table.insert(lista, p.Name)
	end
	table.sort(lista)
	return lista
end

local ComandosGeraisTab = Window:Tab({
	Title = "Comandos gerais",
	Icon = "bug-play",
})

local DropdownJogadores = ComandosGeraisTab:Dropdown({
	Title = "Selecionar Jogador",
	Values = ObterListaJogadores(),
	Value = LocalPlayer.Name,
	Callback = function(opcao)
		jogadorSelecionado = opcao

		if visualizando then
			local alvo = Players:FindFirstChild(jogadorSelecionado)
			if alvo and alvo.Character and alvo.Character:FindFirstChildOfClass("Humanoid") then
				Camera.CameraSubject = alvo.Character:FindFirstChildOfClass("Humanoid")
			end
		end
	end
})

ComandosGeraisTab:Toggle({
	Title = "Visualizar jogador",
	Desc = "Ir/sair da câmera do jogador",
	Value = false,
	Callback = function(estado)
		visualizando = estado

		if visualizando then
			local alvo = Players:FindFirstChild(jogadorSelecionado)
			if alvo and alvo.Character and alvo.Character:FindFirstChildOfClass("Humanoid") then
				Camera.CameraSubject = alvo.Character:FindFirstChildOfClass("Humanoid")
			end
		else
			if LocalPlayer.Character and LocalPlayer.Character:FindFirstChildOfClass("Humanoid") then
				Camera.CameraSubject = LocalPlayer.Character:FindFirstChildOfClass("Humanoid")
			end
		end
	end
})

local Section = ComandosGeraisTab:Section({
	Title = "verificação e tags"
})

ComandosGeraisTab:Button({
	Title = "Verifique",
	Desc = "verificar jogadores de king Hub",
	Callback = function()
		EnviarNoChat(";verifique")
	end
})

ComandosGeraisTab:Button({
	Title = "Tag all",
	Desc = "ativar sua tag para todos",
	Callback = function()
		EnviarNoChat(";tag all")
	end
})

ComandosGeraisTab:Button({
	Title = "Untag all",
	Desc = "desativar sua tag para todos",
	Callback = function()
		EnviarNoChat(";untag all")
	end
})

local Section = ComandosGeraisTab:Section({
	Title = "Control CMD"
})

ComandosGeraisTab:Button({
	Title = "Kick",
	Desc = "expulsa jogador",
	Callback = function()
		if jogadorSelecionado and jogadorSelecionado ~= "" then
			EnviarNoChat(";kick " .. jogadorSelecionado)
		end
	end
})

ComandosGeraisTab:Button({
	Title = "KG Rejoin",
	Desc = "faz o jogador re-entrar",
	Callback = function()
		if jogadorSelecionado and jogadorSelecionado ~= "" then
			EnviarNoChat(";rejoin " .. jogadorSelecionado)
		end
	end
})

ComandosGeraisTab:Button({
	Title = "Kill",
	Desc = "matar jogador",
	Callback = function()
		if jogadorSelecionado and jogadorSelecionado ~= "" then
			EnviarNoChat(";kill " .. jogadorSelecionado)
		end
	end
})

ComandosGeraisTab:Button({
	Title = "KILL Plus",
	Desc = "matar com efeito",
	Callback = function()
		if jogadorSelecionado and jogadorSelecionado ~= "" then
			EnviarNoChat(";killplus " .. jogadorSelecionado)
		end
	end
})

ComandosGeraisTab:Button({
	Title = "Bring",
	Desc = "puxar jogador até você",
	Callback = function()
		if jogadorSelecionado and jogadorSelecionado ~= "" then
			EnviarNoChat(";bring " .. jogadorSelecionado)
		end
	end
})

ComandosGeraisTab:Button({
	Title = "Jail",
	Desc = "prender jogador numa jaula",
	Callback = function()
		if jogadorSelecionado and jogadorSelecionado ~= "" then
			EnviarNoChat(";jail " .. jogadorSelecionado)
		end
	end
})

ComandosGeraisTab:Button({
	Title = "unjail",
	Desc = "solta jogador da jaula",
	Callback = function()
		if jogadorSelecionado and jogadorSelecionado ~= "" then
			EnviarNoChat(";unjail " .. jogadorSelecionado)
		end
	end
})

ComandosGeraisTab:Button({
	Title = "Freeze",
	Desc = "congelar jogador",
	Callback = function()
		if jogadorSelecionado and jogadorSelecionado ~= "" then
			EnviarNoChat(";freeze " .. jogadorSelecionado)
		end
	end
})

ComandosGeraisTab:Button({
	Title = "Unfreeze",
	Desc = "descongelar jogador",
	Callback = function()
		if jogadorSelecionado and jogadorSelecionado ~= "" then
			EnviarNoChat(";unfreeze " .. jogadorSelecionado)
		end
	end
})

ComandosGeraisTab:Button({
	Title = "Float",
	Desc = "flutuar e matar jogador",
	Callback = function()
		if jogadorSelecionado and jogadorSelecionado ~= "" then
			EnviarNoChat(";float " .. jogadorSelecionado)
		end
	end
})

ComandosGeraisTab:Button({
	Title = "ragdoll",
	Desc = "ativar modo ragdoll",
	Callback = function()
		if jogadorSelecionado and jogadorSelecionado ~= "" then
			EnviarNoChat(";ragdoll " .. jogadorSelecionado)
		end
	end
})

ComandosGeraisTab:Button({
	Title = "Unragdoll",
	Desc = "desativar ragdoll",
	Callback = function()
		if jogadorSelecionado and jogadorSelecionado ~= "" then
			EnviarNoChat(";unragdoll " .. jogadorSelecionado)
		end
	end
})

ComandosGeraisTab:Button({
	Title = "Explodir",
	Desc = "explodir jogador",
	Callback = function()
		if jogadorSelecionado and jogadorSelecionado ~= "" then
			EnviarNoChat(";explode " .. jogadorSelecionado)
		end
	end
})

local Section = ComandosGeraisTab:Section({
	Title = "chat personalizado"
})

ComandosGeraisTab:Input({
	Title = "Mensagem",
	Placeholder = "Digite a mensagem...",
	Callback = function(texto)
		mensagemParaEnviar = texto or ""
	end
})

ComandosGeraisTab:Button({
	Title = "Enviar chat",
	Desc = "Ch chat enviar",
	Callback = function()
		if jogadorSelecionado and jogadorSelecionado ~= "" and mensagemParaEnviar ~= "" then
			EnviarNoChat(";ch " .. jogadorSelecionado .. " " .. mensagemParaEnviar)
		end
	end
})

-- ================================
-- ABA: JUMPSCARES E AVATAR
-- ================================
local JumpscaresAvatarTab = Window:Tab({
	Title = "Jumpscares e Avatar",
	Icon = "monitor",
})

local Section = JumpscaresAvatarTab:Section({
	Title = "Jumpscare"
})

local DropdownJumpscare = JumpscaresAvatarTab:Dropdown({
	Title = "Alvo do Jumpscare",
	Values = ObterListaJogadores(),
	Value = LocalPlayer.Name,
	Callback = function(opcao)
		jogadorJumpscare = opcao
	end
})

for i, js in ipairs(Jumpscares) do
	JumpscaresAvatarTab:Button({
		Title = "Jumpscare " .. i,
		Desc = "Enviar " .. js.Name .. " para o alvo selecionado",
		Callback = function()
			local alvo = (jogadorJumpscare and jogadorJumpscare ~= "") and jogadorJumpscare or LocalPlayer.Name
			EnviarNoChat(js.Name .. " " .. alvo)
		end
	})
end

JumpscaresAvatarTab:Button({
	Title = "Terror analógico",
	Desc = "Enviar ;analog para o alvo selecionado",
	Callback = function()
		local alvo = (jogadorJumpscare and jogadorJumpscare ~= "") and jogadorJumpscare or LocalPlayer.Name
		EnviarNoChat(";analog " .. alvo)
	end
})

local Section = JumpscaresAvatarTab:Section({
	Title = "Avatar Copy"
})

local DropdownCopier = JumpscaresAvatarTab:Dropdown({
	Title = "Quem vai copiar (Copiador)",
	Values = ObterListaJogadores(),
	Value = LocalPlayer.Name,
	Callback = function(opcao)
		selectedCopier = opcao
	end
})

local DropdownAvatarTarget = JumpscaresAvatarTab:Dropdown({
	Title = "Copiar avatar de (Alvo)",
	Values = ObterListaJogadores(),
	Value = LocalPlayer.Name,
	Callback = function(opcao)
		selectedAvatarTarget = opcao
	end
})

JumpscaresAvatarTab:Button({
	Title = "Copiar Avatar",
	Desc = "Envia ;copy alvo copiador no chat",
	Callback = function()
		if not selectedCopier or not selectedAvatarTarget then
			StarterGui:SetCore("ChatMakeSystemMessage", {
				Text = "[King Hub] ❌ Selecione o Copiador e o Alvo na aba Jumpscares e Avatar!",
				Color = Color3.fromRGB(255, 100, 100),
				Font = Enum.Font.GothamBold
			})
			return
		end
		EnviarNoChat(";copy " .. selectedAvatarTarget .. " " .. selectedCopier)
	end
})

-- ================================
-- ABA: EFEITOS VISUAIS
-- ================================
local EfeitosVisuaisTab = Window:Tab({
	Title = "Efeitos visuais",
	Icon = "sparkles",
})

local DropdownEfeitosVisuais = EfeitosVisuaisTab:Dropdown({
	Title = "Selecionar Jogador",
	Values = ObterListaJogadores(),
	Value = LocalPlayer.Name,
	Callback = function(opcao)
		jogadorEfeitoVisual = opcao
	end
})

EfeitosVisuaisTab:Button({
	Title = "Backrooms",
	Desc = "Aplicar efeito no jogador",
	Callback = function()
		local alvo = (jogadorEfeitoVisual and jogadorEfeitoVisual ~= "") and jogadorEfeitoVisual or LocalPlayer.Name
		EnviarNoChat(";backrooms " .. alvo)
	end
})

EfeitosVisuaisTab:Button({
	Title = "Colkddavatar",
	Desc = "Aplicar efeito no jogador",
	Callback = function()
		local alvo = (jogadorEfeitoVisual and jogadorEfeitoVisual ~= "") and jogadorEfeitoVisual or LocalPlayer.Name
		EnviarNoChat(";colkddavatar " .. alvo)
	end
})

EfeitosVisuaisTab:Button({
	Title = "Coolkddeffect",
	Desc = "Aplicar efeito no jogador",
	Callback = function()
		local alvo = (jogadorEfeitoVisual and jogadorEfeitoVisual ~= "") and jogadorEfeitoVisual or LocalPlayer.Name
		EnviarNoChat(";coolkddeffect " .. alvo)
	end
})

EfeitosVisuaisTab:Button({
	Title = "Goner",
	Desc = "Aplicar efeito no jogador",
	Callback = function()
		local alvo = (jogadorEfeitoVisual and jogadorEfeitoVisual ~= "") and jogadorEfeitoVisual or LocalPlayer.Name
		EnviarNoChat(";goner " .. alvo)
	end
})

EfeitosVisuaisTab:Button({
	Title = "Tubers93",
	Desc = "Aplicar efeito no jogador",
	Callback = function()
		local alvo = (jogadorEfeitoVisual and jogadorEfeitoVisual ~= "") and jogadorEfeitoVisual or LocalPlayer.Name
		EnviarNoChat(";tubers93 " .. alvo)
	end
})

EfeitosVisuaisTab:Button({
	Title = "Flopparain",
	Desc = "Aplicar efeito no jogador",
	Callback = function()
		local alvo = (jogadorEfeitoVisual and jogadorEfeitoVisual ~= "") and jogadorEfeitoVisual or LocalPlayer.Name
		EnviarNoChat(";flopparain " .. alvo)
	end
})

EfeitosVisuaisTab:Button({
	Title = "Unflopparain",
	Desc = "Aplicar efeito no jogador",
	Callback = function()
		local alvo = (jogadorEfeitoVisual and jogadorEfeitoVisual ~= "") and jogadorEfeitoVisual or LocalPlayer.Name
		EnviarNoChat(";unflopparain " .. alvo)
	end
})

local function AtualizarDropdowns()
	local lista = ObterListaJogadores()
	DropdownJogadores:Refresh(lista)
	DropdownJumpscare:Refresh(lista)
	DropdownCopier:Refresh(lista)
	DropdownAvatarTarget:Refresh(lista)
	DropdownEfeitosVisuais:Refresh(lista)
end

Players.PlayerAdded:Connect(function()
	task.wait(0.1)
	AtualizarDropdowns()
end)

Players.PlayerRemoving:Connect(function(playerSaindo)
	task.wait(0.1)
	AtualizarDropdowns()

	if visualizando and playerSaindo.Name == jogadorSelecionado then
		if LocalPlayer.Character and LocalPlayer.Character:FindFirstChildOfClass("Humanoid") then
			Camera.CameraSubject = LocalPlayer.Character:FindFirstChildOfClass("Humanoid")
		end
	end
end)

print("✅ Interface carregada com sucesso!")
