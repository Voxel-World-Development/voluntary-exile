--appearance.lua
--
--Generates a new appearance when a player joins or respawns

--Random tables
--TODO: Set up peoples and polities for character origin, use those instead
local HC = {"black", "gray", "brown", "red", "blonde"}
local SC = {"tan", "pale", "red", "yellow", "brown", "black"}
--unnatural colors
local USC= {"greenmen","bluemen","graymen","redmen"}
local EC = {"blue","brown","gray","green","hazel","violet"}

-- generates a base_texture for the player and save it
local function NewBody(player)
    player_api.set_gender(player, "random")
    player_api.set_base_textures(player)
    local base_texture = player_api.load_base_texture_table(player)
    local SColor
    if math.random() > 0.09 then
        SColor = SC[math.random(1,#SC)]
    else
        SColor = USC[math.random(1,#USC)]
    end
    local HColor = HC[math.random(1,#HC)]
    local EColor = EC[math.random(1,#EC)]
    base_texture["skin"].color = SColor
    base_texture["hair"].color = HColor
    base_texture["eye"] = "player_"..EColor.."_eye.png"
    player_api.save_base_texture(player, base_texture)
    player_api.add_hand_in_inv_slot(player)
end

-- register a new base_texture for player
core.register_on_newplayer(function(player)
        NewBody(player)
end)

core.register_on_respawnplayer(function(player)
        local meta = player:get_meta()
        if meta:get("playtime_suspended") then
            -- no new body during tutorial, but re-add the hand item
            player_api.add_hand_in_inv_slot(player)
            return
        end
        NewBody(player)
        -- get new textures
        player_api.set_texture(player)
end)

-- Update appearance when the player joins
core.register_on_joinplayer(function(player)
    -- make sure, existing players get the new hand item, too
    player_api.add_hand_in_inv_slot(player)
end)
