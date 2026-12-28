-- SELVA VIVA V7 lobby
local Players=game:GetService("Players")
local RS=game:GetService("ReplicatedStorage")
local pl=Players.LocalPlayer
local remote=RS:WaitForChild("SelvaVivaV7",30)
local gui=Instance.new("ScreenGui") gui.Name="SelvaVivaLobby" gui.ResetOnSpawn=false gui.Parent=pl:WaitForChild("PlayerGui")
local frame=Instance.new("Frame") frame.Size=UDim2.fromScale(0.72,0.82) frame.Position=UDim2.fromScale(0.14,0.09)
frame.BackgroundColor3=Color3.fromRGB(18,42,28) frame.BackgroundTransparency=0.08 frame.Parent=gui
Instance.new("UICorner",frame).CornerRadius=UDim.new(0,18)
local titulo=Instance.new("TextLabel") titulo.Size=UDim2.fromScale(1,0.12) titulo.BackgroundTransparency=1
titulo.Text="SELVA VIVA" titulo.TextColor3=Color3.fromRGB(255,230,150) titulo.TextScaled=true titulo.Font=Enum.Font.GothamBlack titulo.Parent=frame
local folhas=Instance.new("TextLabel") folhas.Size=UDim2.fromScale(1,0.07) folhas.Position=UDim2.fromScale(0,0.12) folhas.BackgroundTransparency=1
folhas.TextColor3=Color3.new(1,1,1) folhas.TextScaled=true folhas.Font=Enum.Font.GothamBold folhas.Parent=frame
local status=Instance.new("TextLabel") status.Size=UDim2.fromScale(1,0.08) status.Position=UDim2.fromScale(0,0.88) status.BackgroundTransparency=1
status.Text="Modelos mesh novos em producao" status.TextColor3=Color3.fromRGB(200,230,200) status.TextScaled=true status.Parent=frame
local animais={{"Lobo",0},{"Coelho",150},{"Capivara",350},{"Veado",600},{"Raposa",900},{"Arara",1100},{"Onca",1600}}
for i,item in ipairs(animais) do
 local b=Instance.new("TextButton") b.Size=UDim2.fromScale(0.44,0.09)
 b.Position=UDim2.fromScale(i%2==1 and 0.04 or 0.52,0.21+math.floor((i-1)/2)*0.11)
 b.BackgroundColor3=Color3.fromRGB(42,92,52) b.TextColor3=Color3.new(1,1,1) b.TextScaled=true b.Font=Enum.Font.GothamBold
 b.Text=item[1].."  Folhas "..item[2] b.Parent=frame Instance.new("UICorner",b).CornerRadius=UDim.new(0,12)
 b.Activated:Connect(function() if remote then remote:FireServer("Comprar",item[1]) end end)
end
local jogar=Instance.new("TextButton") jogar.Size=UDim2.fromScale(0.5,0.1) jogar.Position=UDim2.fromScale(0.25,0.76)
jogar.BackgroundColor3=Color3.fromRGB(240,180,40) jogar.Text="JOGAR" jogar.TextScaled=true jogar.Font=Enum.Font.GothamBlack jogar.Parent=frame
Instance.new("UICorner",jogar).CornerRadius=UDim.new(0,14)
jogar.Activated:Connect(function() frame.Visible=false end)
local abrir=Instance.new("TextButton") abrir.Size=UDim2.fromScale(0.16,0.07) abrir.Position=UDim2.fromScale(0.02,0.02)
abrir.Text="Lobby" abrir.TextScaled=true abrir.BackgroundColor3=Color3.fromRGB(18,42,28) abrir.TextColor3=Color3.new(1,1,1) abrir.Parent=gui
abrir.Activated:Connect(function() frame.Visible=true end)
task.spawn(function()
 while true do
  local ls=pl:FindFirstChild("leaderstats") local f=ls and ls:FindFirstChild("Folhas")
  folhas.Text="Folhas: "..(f and f.Value or 0).."   Animal: "..tostring(pl:GetAttribute("AnimalAtual") or "Lobo")
  task.wait(0.5)
 end
end)
if remote then remote.OnClientEvent:Connect(function(acao,animal)
 if acao=="SemFolhas" then status.Text="Folhas insuficientes para "..animal
 elseif acao=="Equipado" then status.Text=animal.." equipado"
 elseif acao=="Comprado" then status.Text=animal.." desbloqueado" end
end) end
