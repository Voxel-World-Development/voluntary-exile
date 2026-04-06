ropes = {
  name = 'ropes',
}



ropes.ropeLength =  48
ropes.ropeLadderLength =  12



dofile( core.get_modpath( ropes.name ) .. "/functions.lua" )
dofile( core.get_modpath( ropes.name ) .. "/ropeboxes.lua" )
dofile( core.get_modpath( ropes.name ) .. "/ladder.lua" )
dofile( core.get_modpath( ropes.name ) .. "/crafts.lua" )
