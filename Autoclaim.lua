local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local PlaytimeSystem = ReplicatedStorage:WaitForChild("PlaytimeSystem")
local ClaimEvent = PlaytimeSystem:WaitForChild("ClaimRewardEvent")
local RewardConfig = require(PlaytimeSystem:WaitForChild("RewardConfig"))

local gui = script.Parent
local startTime = os.time()
local claimedLocally = {}

local function formatTime(seconds)
	local mins = math.floor(seconds / 60)
	local secs = seconds % 60
	return string.format("%02d:%02d", mins, secs)
end

-- Perbarui teks timer di UI setiap detik
task.spawn(function()
	while true do
		local elapsed = os.time() - startTime
		for slotIndex, data in pairs(RewardConfig) do
			local button = gui:FindFirstChild("Slot_" .. slotIndex, true)
			if button then
				if claimedLocally[slotIndex] then
					button.Text = "DIKLAIM"
				else
					local remaining = data.TimeRequired - elapsed
					button.Text = remaining > 0 and formatTime(remaining) or "MEMPROSES..."
				end
			end
		end
		task.wait(1)
	end
end)

-- Terima sinyal dari Server saat hadiah otomatis masuk
ClaimEvent.OnClientEvent:Connect(function(slotIndex, success)
	if success then
		claimedLocally[slotIndex] = true
		-- Anda bisa menambahkan efek suara atau notifikasi pop-up di sini
	end
end)
