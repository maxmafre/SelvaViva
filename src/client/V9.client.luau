-- SELVA VIVA V9 HUD loja/eventos
local Players=game:GetService("Players") local RS=game:GetService("ReplicatedStorage")
local pl=Players.LocalPlayer local remote=RS:WaitForChild("SelvaVivaV9",30)
local gui=Instance.new("ScreenGui") gui.Name="SelvaVivaV9" gui.ResetOnSpawn=false gui.Parent=pl:WaitForChild("PlayerGui")
local aviso=Instance.new("TextLabel") aviso.Size=UDim2.fromScale(0.6,0.06) aviso.Position=UDim2.fromScale(0.2,0.03)
aviso.BackgroundTransparency=0.35 aviso.BackgroundColor3=Color3.fromRGB(15,40,25) aviso.TextColor3=Color3.new(1,1,1)
aviso.TextScaled=true aviso.Text="Selva Viva V9" aviso.Parent=gui
local itens={{"Fruta 30","Fruta"},{"Mel 60","Mel"},{"Pena Veloz 120","PenaVeloz"}}
for i,it in ipairs(itens) do local b=Instance.new("TextButton") b.Size=UDim2.fromScale(0.16,0.055)
 b.Position=UDim2.fromScale(0.02,0.72+(i-1)*0.065) b.Text=it[1] b.TextScaled=true
 b.BackgroundColor3=Color3.fromRGB(24,70,40) b.TextColor3=Color3.new(1,1,1) b.Parent=gui
 b.Activated:Connect(function() if remote then remote:FireServer("ComprarItem",it[2]) end end) end
if remote then remote.OnClientEvent:Connect(function(acao,txt) aviso.Text=tostring(txt or acao) end) end
