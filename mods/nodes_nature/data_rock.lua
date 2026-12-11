-- Internationalization
local S = nodes_nature.S
local SC = EXILE.SC

--sedimentary rocks can be deconstructed into sediment, but not reformed
--sedimentary rocks are of the weakly consolidated soft variety

-- name, desc, hardness, 'type', sediment, brick pattern, block pattern
nodes_nature.stone_list = {
    {   "sandstone",
        {
            -- TR: raw, unprocessed form in its natural deposit
            -- (displayed with the zoom key)
            stone = SC("nn:stone", "Sandstone"),
            -- TR: used with products made of sandstone
            -- ex: "Sandstone block", "Sandstone brick slab"
            stone_prod = SC("nn:stone_prod", "Sandstone"),
            -- TR: English lower case form, used with products made of sandstone
            -- ex: "Inner sandstone brick stair", "Outer sandstone brick stair"
            stone_prod_lc = SC("nn:stone_prod_lc", "sandstone"),

            -- Note: These tables can be extended if some language(s) really
            -- require(s) a separate context, e.g. if "claystone brick"
            -- traditionally has its very own name in some family of languages
            -- (maybe, because of a religious background, or an early civilization
            -- has adopted the name from a different culture)
        },
        3, "sediment", "nodes_nature:sand", "reg",
    },
    {   "siltstone",
        {
            -- TR: raw, unprocessed form in its natural deposit
            -- (displayed with the zoom key)
            stone = SC("nn:stone", "Siltstone"),
            -- TR: used with products made of siltstone
            -- ex: "Siltstone block", "Siltstone brick slab"
            stone_prod = SC("nn:stone_prod", "Siltstone"),
            -- TR: English lower case form, used with products made of siltstone
            -- ex: "Inner siltstone brick stair", "Outer siltstone brick stair"
            stone_prod_lc = SC("nn:stone_prod_lc", "siltstone"),
        },
        3, "sediment", "nodes_nature:silt",
    },
    {   "claystone",
        {
            -- TR: raw, unprocessed form in its natural deposit
            -- (displayed with the zoom key)
            stone = SC("nn:stone", "Claystone"),
            -- TR: used with products made of claystone
            -- ex: "Claystone block", "Claystone brick slab"
            stone_prod = SC("nn:stone_prod", "Claystone"),
            -- TR: English lower case form, used with products made of claystone
            -- ex: "Inner claystone brick stair", "Outer claystone brick stair"
            stone_prod_lc = SC("nn:stone_prod_lc", "claystone"),
        },
        3, "sediment", "nodes_nature:clay"
    },
    {   "conglomerate",
        {
            -- TR: raw, unprocessed form in its natural deposit
            -- (displayed with the zoom key)
            stone = SC("nn:stone", "Conglomerate"),
            -- TR: used with products made of conglomerate
            -- ex: "Conglomerate block", "Conglomerate brick slab"
            stone_prod = SC("nn:stone_prod", "Conglomerate"),
            -- TR: English lower case form, used with products made of conglomerate
            -- ex: "Inner conglomerate brick stair", "Outer conglomerate brick stair"
            stone_prod_lc = SC("nn:stone_prod_lc", "conglomerate"),
        },
        3, "sediment", "nodes_nature:gravel", "reg", "reg"
    },
}
-- name, desc, hardness, brick pattern, block pattern
nodes_nature.rock_list = {
    {"coquina",
        {
            -- TR: raw, unprocessed form in its natural deposit
            -- (displayed with the zoom key)
            rock = SC("nn:rock", "Coquina"),
            -- TR: used with products made of coquina
            -- ex: "Coquina boulder", "Coquina brick slab"
            rock_prod = SC("nn:rock_prod", "Coquina"),
            -- TR: English lower case form, used with products made of coquina
            -- ex: "Inner coquina brick stair", "Outer coquina block stair"
            rock_prod_lc = SC("nn:rock_prod_lc", "coquina"),
        },
        3},
    {"limestone",
        {
            -- TR: raw, unprocessed form in its natural deposit
            -- (displayed with the zoom key)
            rock = SC("nn:rock", "Limestone"),
            -- TR: used with products made of limestone
            -- ex: "Limestone boulder", "Limestone brick slab"
            rock_prod = SC("nn:rock_prod", "Limestone"),
            -- TR: English lower case form, used with products made of limestone
            -- ex: "Inner limestone brick stair", "Outer limestone block stair"
            rock_prod_lc = SC("nn:rock_prod_lc", "limestone"),
        },
        3},
    {"ironstone",
        {
            -- TR: raw, unprocessed form in its natural deposit, that forms around
            -- groundwater level (not iron ore!), displayed with the zoom key
            rock = SC("nn:rock", "Ironstone"),
            -- TR: used with products made of ironstone
            -- ex: "Ironstone boulder", "Ironstone brick slab"
            rock_prod = SC("nn:rock_prod", "Ironstone"),
            -- TR: English lower case form, used with products made of ironstone
            -- ex: "Inner ironstone brick stair", "Outer ironstone block stair"
            rock_prod_lc = SC("nn:rock_prod_lc", "ironstone"),
        },
        3},
    {"granite",
        {
            -- TR: raw, unprocessed form in its natural deposit
            -- (displayed with the zoom key)
            rock = SC("nn:rock", "Granite"),
            -- TR: used with products made of granite
            -- ex: "Granite boulder", "Granite brick slab"
            rock_prod = SC("nn:rock_prod", "Granite"),
            -- TR: English lower case form, used with products made of granite
            -- ex: "Inner granite brick stair", "Outer granite block stair"
            rock_prod_lc = SC("nn:rock_prod_lc", "granite"),
        },
        1},
    {"basalt",
        {
            -- TR: raw, unprocessed form in its natural deposit, volcanic rock
            -- that often forms hexagonal pillars (displayed with the zoom key)
            rock = SC("nn:rock", "Basalt"),
            -- TR: used with products made of basalt
            -- ex: "Basalt boulder", "Basalt brick slab"
            rock_prod = SC("nn:rock_prod", "Basalt"),
            -- TR: English lower case form, used with products made of basalt
            -- ex: "Inner basalt brick stair", "Outer basalt block stair"
            rock_prod_lc = SC("nn:rock_prod_lc", "basalt"),
        },
        2},
    {"scoria",
        {
            -- TR: raw, unprocessed form in its natural deposit, porous volcanic
            -- slag with higher density than pumice (displayed with the zoom key)
            rock = SC("nn:rock", "Scoria"),
            -- TR: used with products made of scoria
            -- ex: "Scoria boulder", "Scoria brick slab"
            rock_prod = SC("nn:rock_prod", "Scoria"),
            -- TR: English lower case form, used with products made of scoria
            -- ex: "Inner scoria brick stair", "Outer scoria block stair"
            rock_prod_lc = SC("nn:rock_prod_lc", "scoria"),
        },
        3},
    {"gneiss",
        {
            -- TR: raw, unprocessed form in its natural deposit
            -- (displayed with the zoom key)
            rock = SC("nn:rock", "Gneiss"),
            -- TR: used with products made of gneiss
            -- ex: "Gneiss boulder", "Gneiss brick slab"
            rock_prod = SC("nn:rock_prod", "Gneiss"),
            -- TR: English lower case form, used with products made of gneiss
            -- ex: "Inner gneiss brick stair", "Outer gneiss block stair"
            rock_prod_lc = SC("nn:rock_prod_lc", "gneiss"),
        },
        1},
    {"jade",
        {
            -- TR: raw, unprocessed form in its natural deposit
            -- (displayed with the zoom key)
            rock = SC("nn:rock", "Jade"),
            -- TR: used with products made of jade
            -- ex: "Jade boulder", "Jade brick slab"
            rock_prod = SC("nn:rock_prod", "Jade"),
            -- TR: English lower case form, used with products made of jade
            -- ex: "Inner jade brick stair", "Outer jade block stair"
            rock_prod_lc = SC("nn:rock_prod_lc", "jade"),
        },
        1, "nodes_nature_brick_pattern_jade.png", "nodes_nature_block_pattern_jade.png"
    },

}

nodes_nature.sed_list = {
    {"sand", S("Sand"), 3, "sand"},
    {"silt", S("Silt"), 3, "silt" },
    {"clay", S("Clay"), 2, "clay"},
    {"gravel", S("Gravel"), 3, "gravel"},
    {"loam", S("Loam"), 3, "loam"},
    {"red_ochre", S("Red Ochre"), 2, "clay"},


}


nodes_nature.soil_list = {
    --Forest & Woodland
    {"rich_forest_soil", S("Rich Forest Soil"), 3, "loam", "loam"},
    {"rich_woodland_soil", S("Rich Woodland Soil"), 3, "loam", "loam"},
    {"forest_soil", S("Forest Soil"), 3, "silt", "silt"},
    {"woodland_soil", S("Woodland Soil"), 3, "silt", "silt"},
    {"open_woodland_soil", S("Open Woodland Soil"), 2, "clay", "clay"},
    {"upland_forest_soil", S("Upland Forest Soil"), 2, "clay", "clay"},
    {"upland_woodland_soil", S("Upland Woodland Soil"), 2, "clay", "clay"},

    --Wetlands
    {"marshland_soil", S("Marshland Soil"), 3, "silt", "silt"},
    {"swamp_forest_soil", S("Swamp Forest Soil"), 3, "silt", "silt"},

    --Shrubland & Grassland
    {"coastal_shrubland_soil", S("Coastal Shrubland Soil"), 3, "silt", "silt"},
    {"coastal_grassland_soil", S("Coastal Grassland Soil"), 2, "clay", "clay"},
    {"grassland_soil", S("Grassland Soil"), 2, "clay", "clay"},
    {"shrubland_soil", S("Shrubland Soil"), 2, "clay", "clay"},

    --Barrenland & Duneland
    {"barrenland_soil", S("Barren Grassland Soil"), 3, "gravel", "gravel"},
    {"duneland_soil", S("Duneland Soil"), 3, "sand", "sand"},

    -- Highland
    {"highland_soil", S("Highland Soil"), 2, "gravel", "gravel"},

    --Legacy
    {"grassland_barren_soil", S("Barren Grassland Soil"), 3, "gravel", "gravel"},
    {"woodland_dry_soil", S("Dry Woodland Soil"), 3, "silt", "silt"},

}


nodes_nature.agri_soil_list = {
    {"clay_agricultural_soil", S("Clay Agricultural Soil"),
     2, "nodes_nature:clay", "clay"},
    {"silt_agricultural_soil", S("Silty Agricultural Soil"),
     3, "nodes_nature:silt", "silt"},
    {"sand_agricultural_soil", S("Sandy Agricultural Soil"),
     3, "nodes_nature:sand", "sand"},
    {"gravel_agricultural_soil", S("Stony Agricultural Soil"),
     3, "nodes_nature:gravel", "gravel"},
    {"loam_agricultural_soil", S("Loamy Agricultural Soil"),
     3, "nodes_nature:loam", "loam"},
}
