local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local CoreGui = game:GetService("CoreGui")

local player = Players.LocalPlayer
local parentGui = CoreGui

local ok = pcall(function()
	local test = Instance.new("Folder")
	test.Parent = CoreGui
	test:Destroy()
end)
if not ok then
	parentGui = player:WaitForChild("PlayerGui")
end

if parentGui:FindFirstChild("KingHubLoadingScreen") then
	parentGui.KingHubLoadingScreen:Destroy()
end

local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "KingHubLoadingScreen"
ScreenGui.IgnoreGuiInset = true
ScreenGui.ResetOnSpawn = false
ScreenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
ScreenGui.Parent = parentGui

-- Fundo cobrindo a tela toda, centralizado e com cor viva
local Background = Instance.new("ImageLabel")
Background.Name = "Background"
Background.AnchorPoint = Vector2.new(0.5, 0.5)
Background.Position = UDim2.fromScale(0.5, 0.5)
Background.Size = UDim2.fromScale(1, 1)
Background.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
Background.BackgroundTransparency = 0
Background.BorderSizePixel = 0
Background.Image = "rbxassetid://"
Background.ImageColor3 = Color3.fromRGB(255, 255, 255)
Background.ImageTransparency = 0
Background.ScaleType = Enum.ScaleType.Crop
Background.Parent = ScreenGui

-- Nome "King Hub" na mesma área do título da foto
local TitleLabel = Instance.new("TextLabel")
TitleLabel.Name = "TitleLabel"
TitleLabel.AnchorPoint = Vector2.new(0.5, 0.5)
TitleLabel.Position = UDim2.fromScale(0.5, 0.415)
TitleLabel.Size = UDim2.new(0.95, 0, 0, 56)
TitleLabel.BackgroundTransparency = 1
TitleLabel.Font = Enum.Font.GothamBold
TitleLabel.Text = "TESTE ZX"
TitleLabel.TextColor3 = Color3.fromRGB(235, 110, 175)
TitleLabel.TextScaled = true
TitleLabel.TextStrokeColor3 = Color3.fromRGB(115, 35, 75)
TitleLabel.TextStrokeTransparency = 0.5
TitleLabel.ZIndex = 2
TitleLabel.Parent = Background

-- Barra vermelha cilíndrica/arredondada encostada na esquerda, igual à foto
local BarFill = Instance.new("Frame")
BarFill.Name = "BarFill"
BarFill.Position = UDim2.new(0, 0, 0.5, 0)
BarFill.AnchorPoint = Vector2.new(0, 0.5)
BarFill.Size = UDim2.new(0, 0, 0, 26)
BarFill.BackgroundColor3 = Color3.fromRGB(205, 15, 45)
BarFill.BorderSizePixel = 0
BarFill.ZIndex = 2
BarFill.Parent = Background

local BarCorner = Instance.new("UICorner")
BarCorner.CornerRadius = UDim.new(1, 0)
BarCorner.Parent = BarFill

-- Porcentagem (ex: 31%)
local PercentLabel = Instance.new("TextLabel")
PercentLabel.Name = "PercentLabel"
PercentLabel.AnchorPoint = Vector2.new(0.5, 0.5)
PercentLabel.Position = UDim2.fromScale(0.5, 0.5)
PercentLabel.Size = UDim2.new(0.4, 0, 0, 26)
PercentLabel.BackgroundTransparency = 1
PercentLabel.Font = Enum.Font.GothamBold
PercentLabel.Text = "0%"
PercentLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
PercentLabel.TextSize = 19
PercentLabel.TextStrokeColor3 = Color3.fromRGB(0, 0, 0)
PercentLabel.TextStrokeTransparency = 0.35
PercentLabel.ZIndex = 3
PercentLabel.Parent = Background

-- Apenas 1 linha de dica embaixo (sem outra linha embaixo)
local TipLabel = Instance.new("TextLabel")
TipLabel.Name = "TipLabel"
TipLabel.AnchorPoint = Vector2.new(0.5, 0)
TipLabel.Position = UDim2.fromScale(0.5, 0.548)
TipLabel.Size = UDim2.new(0.92, 0, 0, 26)
TipLabel.BackgroundTransparency = 1
TipLabel.Font = Enum.Font.GothamMedium
TipLabel.Text = "Dica: Use o botão de minimizar para esconder o hub."
TipLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
TipLabel.TextSize = 16
TipLabel.TextTruncate = Enum.TextTruncate.AtEnd
TipLabel.TextStrokeColor3 = Color3.fromRGB(0, 0, 0)
TipLabel.TextStrokeTransparency = 0.35
TipLabel.ZIndex = 2
TipLabel.Parent = Background

local dicas = {
	"Dica: Use o botão de minimizar para esconder o hub.",
	"Dica: Entre no Discord do King Hub para novos updates.",
	"Dica: Na aba Credits você copia o TikTok @gagadev4.",
	"Dica: Espere chegar em 100% para abrir o menu."
}

local etapas = {31, 64, 88, 100}
local atual = 0
local dicaIndex = 1

for _, alvo in ipairs(etapas) do
	TipLabel.Text = dicas[dicaIndex]
	dicaIndex = (dicaIndex % #dicas) + 1

	while atual < alvo do
		atual += 1
		PercentLabel.Text = atual .. "%"
		TweenService:Create(
			BarFill,
			TweenInfo.new(0.05, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
			{ Size = UDim2.new(atual / 100, 0, 0, 26) }
		):Play()
		task.wait(0.04)
	end

	task.wait(0.35)
end

task.wait(0.35)
ScreenGui:Destroy()

-- Bloco de envio externo de dados removido.

-- Carrega a Redzlib e monta o Hub SOMENTE após a tela fechar
local redzlib =loadstring(game:HttpGet("https://raw.githubusercontent.com/fernadasousa93-ship-it/SemNada/refs/heads/main/remake_preto_branco.lua"))()

local Window = redzlib:MakeWindow({
	Title = "Zx Hub v4.3 Brookhaven 🏘️RP",
	SubTitle = "by Vt",
	SaveFolder = "testando | redz lib v5.lua"
})

Window:AddMinimizeButton({
	Button = {
		Image = "rbxassetid://",
		BackgroundTransparency = 0,
		Size = UDim2.fromOffset(36, 36), -- Aumente ou diminua esses valores (ex: 40, 40)
	},
	Corner = { CornerRadius = UDim.new(35, 1) },
})


local TabTeste = Window:MakeTab({"Teste", "flask"})

TabTeste:AddSection({"Demonstração de componentes"})

TabTeste:AddParagraph({"Informação", "Esta aba contém exemplos dos componentes disponíveis no hub."})

TabTeste:AddButton({"Botão", function()
    print("Botão pressionado!")
end})

TabTeste:AddToggle({
    Name = "Toggle",
    Default = false,
    Callback = function(value)
        print("Toggle:", value)
    end
})

TabTeste:AddSlider({
    Name = "Slider",
    Min = 0,
    Max = 100,
    Default = 50,
    Increment = 1,
    ValueName = "Valor",
    Callback = function(value)
        print("Slider:", value)
    end
})

TabTeste:AddDropdown({
    Name = "Dropdown",
    Default = "Opção 1",
    Options = {"Opção 1", "Opção 2", "Opção 3"},
    Callback = function(value)
        print("Dropdown:", value)
    end
})

TabTeste:AddTextBox({
    Name = "Caixa de texto",
    Default = "",
    PlaceholderText = "Digite alguma coisa...",
    ClearText = false,
    Callback = function(value)
        print("Texto:", value)
    end
})

TabTeste:AddSection({"Outros componentes"})

TabTeste:AddKeybind({
    Name = "Tecla de ativação",
    Default = Enum.KeyCode.RightControl,
    Callback = function(key)
        print("Tecla selecionada:", key.Name)
    end
})
