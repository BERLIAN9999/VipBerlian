-- 👑 KING BERLIAN 👑 - Manual Checkpoint Saver v4
-- Fitur: Simpan titik, salin clipboard, hapus, dan buat script teleport otomatis

local player = game.Players.LocalPlayer
local char = player.Character or player.CharacterAdded:Wait()
local hrp = char:WaitForChild("HumanoidRootPart")
local checkpoints = {}

local gui = Instance.new("ScreenGui")
gui.Name = "KING_CHECKPOINT_GUI"
gui.ResetOnSpawn = false
gui.Parent = player:WaitForChild("PlayerGui")

local frame = Instance.new("Frame")
frame.Parent = gui
frame.Size = UDim2.new(0, 330, 0, 500)
frame.Position = UDim2.new(0.68, 0, 0.2, 0)
frame.BackgroundColor3 = Color3.fromRGB(15, 15, 25)
frame.BorderSizePixel = 0
frame.Active = true
frame.Draggable = true

local vipLabel = Instance.new("TextLabel", frame)
vipLabel.Size = UDim2.new(1, 0, 0, 50)
vipLabel.Position = UDim2.new(0, 0, 0, -55)
vipLabel.BackgroundTransparency = 1
vipLabel.Font = Enum.Font.GothamBlack
vipLabel.Text = "★  V I P  ★"
vipLabel.TextScaled = true
vipLabel.TextColor3 = Color3.fromRGB(255, 215, 0)
vipLabel.TextStrokeTransparency = 0.3
vipLabel.TextStrokeColor3 = Color3.fromRGB(200, 150, 0)
vipLabel.TextYAlignment = Enum.TextYAlignment.Center
vipLabel.TextXAlignment = Enum.TextXAlignment.Center

local title = Instance.new("TextLabel", frame)
title.Size = UDim2.new(1, 0, 0, 45)
title.BackgroundTransparency = 1
title.Font = Enum.Font.GothamBold
title.TextSize = 20
title.Text = "👑 KING BERLIAN 👑"
title.TextColor3 = Color3.fromRGB(0, 255, 255)

local info = Instance.new("TextLabel", frame)
info.Size = UDim2.new(1, 0, 0, 25)
info.Position = UDim2.new(0, 0, 0.09, 0)
info.BackgroundTransparency = 1
info.Font = Enum.Font.Gotham
info.TextSize = 14
info.Text = "🗺️ Simpan titik checkpoint secara manual"
info.TextColor3 = Color3.fromRGB(200, 200, 200)

local function createButton(text, color, yPos)
	local btn = Instance.new("TextButton", frame)
	btn.Size = UDim2.new(0.8, 0, 0, 40)
	btn.Position = UDim2.new(0.1, 0, yPos, 0)
	btn.BackgroundColor3 = color
	btn.TextColor3 = Color3.new(1, 1, 1)
	btn.Font = Enum.Font.GothamBold
	btn.TextSize = 18
	btn.Text = text
	btn.AutoButtonColor = false
	return btn
end

local saveBtn = createButton("💾 SIMPAN TITIK", Color3.fromRGB(0, 170, 255), 0.16)
local copyBtn = createButton("📋 SALIN KOORDINAT", Color3.fromRGB(255, 200, 0), 0.28)
local teleportBtn = createButton("⚡ BUAT SCRIPT TELEPORT", Color3.fromRGB(0, 255, 120), 0.40)
local printBtn = createButton("📜 PRINT HASIL", Color3.fromRGB(100, 180, 255), 0.52)
local clearBtn = createButton("🗑️ HAPUS SEMUA", Color3.fromRGB(255, 70, 70), 0.64)

local scroll = Instance.new("ScrollingFrame", frame)
scroll.Size = UDim2.new(0.9, 0, 0.28, 0)
scroll.Position = UDim2.new(0.05, 0, 0.76, 0)
scroll.CanvasSize = UDim2.new(0, 0, 0, 0)
scroll.ScrollBarThickness = 6
scroll.BackgroundColor3 = Color3.fromRGB(40, 40, 50)
scroll.BorderSizePixel = 0

local layout = Instance.new("UIListLayout", scroll)
layout.Padding = UDim.new(0, 4)
layout.SortOrder = Enum.SortOrder.LayoutOrder

local function notify(title, text, dur)
	game.StarterGui:SetCore("SendNotification", {Title = title, Text = text, Duration = dur or 3})
end

local function saveCheckpoint()
	local pos = hrp.Position
	local index = #checkpoints + 1
	table.insert(checkpoints, pos)
	local item = Instance.new("TextLabel")
	item.Parent = scroll
	item.Size = UDim2.new(1, -10, 0, 25)
	item.Text = string.format("🏁 Checkpoint %d → (%.0f, %.0f, %.0f)", index, pos.X, pos.Y, pos.Z)
	item.BackgroundColor3 = Color3.fromRGB(60, 60, 70)
	item.TextColor3 = Color3.new(1, 1, 1)
	item.Font = Enum.Font.Gotham
	item.TextSize = 14
	item.BorderSizePixel = 0
	item.TextXAlignment = Enum.TextXAlignment.Left
	scroll.CanvasSize = UDim2.new(0, 0, 0, #checkpoints * 28)
end

local function printCheckpoints()
	print("\n===== HASIL CEKPOIN TERSIMPAN =====")
	for i, v in ipairs(checkpoints) do
		print(string.format("[%d] Vector3.new(%.0f, %.0f, %.0f),", i, v.X, v.Y, v.Z))
	end
	print("===================================\n")
end

local function copyToClipboard()
	if #checkpoints == 0 then
		return notify("⚠️ Gagal", "Belum ada titik yang disimpan!", 2)
	end
	local str = ""
	for i, v in ipairs(checkpoints) do
		str = str .. string.format("[%d] Vector3.new(%.0f, %.0f, %.0f),\n", i, v.X, v.Y, v.Z)
	end
	if setclipboard then
		setclipboard(str)
		notify("✅ Berhasil", "Titik berhasil disalin ke clipboard!")
	else
		notify("❌ Tidak Didukung", "Executor kamu tidak mendukung setclipboard.")
	end
end

local function clearCheckpoints()
	checkpoints = {}
	for _, v in ipairs(scroll:GetChildren()) do
		if v:IsA("TextLabel") then v:Destroy() end
	end
	scroll.CanvasSize = UDim2.new(0, 0, 0, 0)
	notify("🧹 Dihapus", "Semua checkpoint sudah dihapus.")
end

local function generateTeleportScript()
	if #checkpoints == 0 then
		return notify("⚠️ Gagal", "Belum ada titik yang disimpan!", 2)
	end
	local teleportScript = [[
-- 👑 KING BERLIAN 👑 - Script Teleport Otomatis
-- Hasil generate dari Manual Saver

local player = game.Players.LocalPlayer
local char = player.Character or player.CharacterAdded:Wait()
local hrp = char:WaitForChild("HumanoidRootPart")

local points = {
]]
	for i, v in ipairs(checkpoints) do
		teleportScript = teleportScript .. string.format("\tVector3.new(%.0f, %.0f, %.0f),\n", v.X, v.Y, v.Z)
	end
	teleportScript = teleportScript .. [[}

local delayTime = 2

for i, pos in ipairs(points) do
	hrp.CFrame = CFrame.new(pos)
	task.wait(delayTime)
end

player:LoadCharacter()
]]
	if setclipboard then
		setclipboard(teleportScript)
		notify("⚡ Script Dibuat", "Script teleport berhasil disalin ke clipboard!")
	else
		print(teleportScript)
		notify("📜 Script Siap", "Script sudah dicetak di console output.")
	end
end

saveBtn.MouseButton1Click:Connect(saveCheckpoint)
copyBtn.MouseButton1Click:Connect(copyToClipboard)
printBtn.MouseButton1Click:Connect(printCheckpoints)
clearBtn.MouseButton1Click:Connect(clearCheckpoints)
teleportBtn.MouseButton1Click:Connect(generateTeleportScript)
