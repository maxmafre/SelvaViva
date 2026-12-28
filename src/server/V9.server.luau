-- SELVA VIVA V9: eventos, caverna, loja de itens Folhas, cooperacao
local Players=game:GetService("Players") local RS=game:GetService("ReplicatedStorage")
local remote=RS:FindFirstChild("SelvaVivaV9") or Instance.new("RemoteEvent") remote.Name="SelvaVivaV9" remote.Parent=RS
local ITENS={Fruta={preco=30,cura=25},Mel={preco=60,cura=60},PenaVeloz={preco=120,vel=4}}
remote.OnServerEvent:Connect(function(pl,acao,item)
 local info=ITENS[item] if acao~="ComprarItem" or not info then return end
 local ls=pl:FindFirstChild("leaderstats") local f=ls and ls:FindFirstChild("Folhas")
 if not f or f.Value<info.preco then remote:FireClient(pl,"SemFolhas",item) return end
 f.Value-=info.preco local hum=pl.Character and pl.Character:FindFirstChildOfClass("Humanoid")
 if hum then if info.cura then hum.Health=math.min(hum.MaxHealth,hum.Health+info.cura) end if info.vel then hum.WalkSpeed+=info.vel end end
 remote:FireClient(pl,"ItemComprado",item)
end)
task.spawn(function() -- caverna decorativa + cristais
 local mapa=workspace:WaitForChild("SelvaViva_Mapa",60) if not mapa or mapa:FindFirstChild("CavernaV9") then return end
 local pasta=Instance.new("Folder") pasta.Name="CavernaV9" pasta.Parent=mapa
 for i=1,26 do local a=i/26*math.pi local p=Instance.new("Part") p.Anchored=true p.Material=Enum.Material.Slate
  p.Color=Color3.fromRGB(70,72,80) p.Size=Vector3.new(14,26,14)
  p.CFrame=CFrame.new(-420+math.cos(a)*34,18+math.sin(a)*22,420)*CFrame.Angles(0,0,a) p.Parent=pasta end
 for i=1,14 do local c=Instance.new("Part") c.Anchored=true c.Material=Enum.Material.Neon c.Color=Color3.fromRGB(90,220,255)
  c.Size=Vector3.new(1.4,4+i%4,1.4) c.CFrame=CFrame.new(-445+i*4,8,408+(i%3)*8)*CFrame.Angles(0.3,0,0.2) c.Parent=pasta end
 local luz=Instance.new("PointLight") luz.Color=Color3.fromRGB(120,220,255) luz.Range=60 luz.Parent=pasta:FindFirstChildOfClass("Part")
end)
task.spawn(function() -- evento chuva de folhas a cada 10 min: todos ganham
 while true do task.wait(600) for _,pl in ipairs(Players:GetPlayers()) do local ls=pl:FindFirstChild("leaderstats")
  if ls and ls:FindFirstChild("Folhas") then ls.Folhas.Value+=40 remote:FireClient(pl,"Evento","Chuva de Folhas +40") end end end
end)
Players.PlayerAdded:Connect(function(pl) task.delay(5,function() remote:FireClient(pl,"Evento","V9: caverna de cristais a sudoeste, loja no HUD") end) end)
print("SELVA VIVA V9 pronta")
