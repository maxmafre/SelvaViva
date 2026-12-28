-- V11 cliente: camera perto do animal
local pl=game:GetService("Players").LocalPlayer
pl.CameraMinZoomDistance=7
pl.CameraMaxZoomDistance=26
local cam=workspace.CurrentCamera
if cam then cam.FieldOfView=70 end
print("SELVA VIVA V11 camera perto")
