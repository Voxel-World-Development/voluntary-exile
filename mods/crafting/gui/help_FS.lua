local S = core.get_translator("crafting")

function crafting.get_help_FS()
    local text_hand = S("In addition of the crafts allowed with bare hands,\nYou will have access to more crafts by using an empty hand on a flat, clear surface.")
    local text_station = S("You will have access to other specific crafts by using a placed tool or crafting station.")
    local fs = {
        "formspec_version[5]",
        "size[11.4,9]",
        -- set focus on exit_button
        -- so that we can close it with "enter" or inv key
        "set_focus[exit_form;true]",
        "button_exit[10.4,0.2;0.8,0.75;exit_form;X]",
        "container[0.9,0.75]",
        "textarea[0,0;9,2;;;" .. text_hand .. "]",
        "image[0.9,1.5;7.56,1.8;crafting_help_basic_crafting.png]",
        "textarea[0,3.95;9,2;;;" .. text_station .. "]",
        "image[0.9,5.10;5,1.74;crafting_help_station_crafting.png]",
        "container_end[]"
    }
    return table.concat(fs,"")
end

function crafting.show_help_FS(player_name)
    local fs = crafting.get_help_FS()
    core.show_formspec(player_name, "crafting_help", fs)
end
