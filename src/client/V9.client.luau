-- SELVA VIVA V9 cliente V10: so aviso pequeno no topo. Loja fica no lobby fisico/painel.
local Players=game:GetService("Players") local RS=game:GetService("ReplicatedStorage")
local pl=Players.LocalPlayer local remote=RS:WaitForChild("SelvaVivaV9",30)
local gui=Instance.new("ScreenGui") gui.Name="SelvaVivaV9" gui.ResetOnSpawn=false gui.Parent=pl:WaitForChild("PlayerGui")
local aviso=Instance.new("TextLabel") aviso.AnchorPoint=Vector2.new(0.5,0)
aviso.Size=UDim2.fromOffset(320,28) aviso.Position=UDim2.new(0.5,0,0,72)
aviso.BackgroundTransparency=0.25 aviso.BackgroundColor3=Color3.fromRGB(15,40,25)
aviso.TextColor3=Color3.new(1,1,1) aviso.Font=Enum.Font.GothamBold aviso.TextSize=14
aviso.Text="" aviso.Visible=false aviso.Parent=gui
Instance.new("UICorner",aviso).CornerRadius=UDim.new(0,10)
local seq=0
if remote then remote.OnClientEvent:Connect(function(acao,txt)
 seq+=1 local meu=seq aviso.Text=tostring(txt or acao) aviso.Visible=true
 task.delay(2.5,function() if seq==meu then aviso.Visible=false end end)
end) end
