-- Auto Claim Playtime Reward
-- Mengklaim hadiah playtime secara berkala lewat remote FreeGift.

if not game:IsLoaded() then
    game.Loaded:Wait()
end

local ReplicatedStorage = game:GetService("ReplicatedStorage")

-- ===== PENGATURAN =====
local JUMLAH_HADIAH = 12  -- jumlah hadiah playtime di game (sesuaikan)
local JEDA_KLAIM    = 1   -- detik, jeda antar tiap klaim
local JEDA_ULANG    = 60  -- detik, jeda sebelum mengecek ulang semua hadiah
-- ======================

-- Token sesi: menjalankan script lagi akan menggantikan sesi lama
local sesi = {}
_G.AutoClaimSesi = sesi

-- Cari remote dengan aman (tidak error kalau path-nya berubah)
local ok, FreeGift = pcall(function()
    return ReplicatedStorage:WaitForChild("Remotes", 10)
        :WaitForChild("Misc", 10)
        :WaitForChild("FreeGift", 10)
end)

if not ok or not FreeGift then
    warn("[AutoClaim] Remote FreeGift tidak ditemukan. Cek lagi path-nya.")
    return
end

task.spawn(function()
    print("[AutoClaim] Aktif.")
    while _G.AutoClaimSesi == sesi do
        for nomor = 1, JUMLAH_HADIAH do
            if _G.AutoClaimSesi ~= sesi then break end
            pcall(function()
                FreeGift:FireServer(nomor)
            end)
            task.wait(JEDA_KLAIM)
        end
        task.wait(JEDA_ULANG)
    end
    print("[AutoClaim] Berhenti.")
end)

-- Untuk menghentikan, jalankan:  _G.AutoClaimSesi = nil
