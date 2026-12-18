local function asteroids(name, distances, probabilities)
    local return_distances = {}
    for key, distance in pairs(distances) do
        local spawn_point = {
            distance = distance,
            probability = probabilities[key]/4,
            speed = .01,
        }
        table.insert(return_distances, spawn_point)
    end
    local return_array = {type = "entity", asteroid = name, spawn_points = return_distances}
    return return_array
end

data.raw["space-location"]["shattered-planet"].asteroid_spawn_definitions = {
    {
        type = "entity",
        asteroid = "medium-metallic-asteroid",
        probability = .01,
        speed = .01,
        angle_when_stopped = angle,
    },
    {
        type = "entity",
        asteroid = "big-metallic-asteroid",
        probability = .02,
        speed = .01,
        angle_when_stopped = angle,
    },
    {
        type = "entity",
        asteroid = "medium-carbonic-asteroid",
        probability = .01,
        speed = .01,
        angle_when_stopped = angle,
    },
    {
        type = "entity",
        asteroid = "big-carbonic-asteroid",
        probability = .02,
        speed = .01,
        angle_when_stopped = angle,
    },
    {
        type = "entity",
        asteroid = "medium-oxide-asteroid",
        probability = .01,
        speed = .01,
        angle_when_stopped = angle,
    },
    {
        type = "entity",
        asteroid = "big-oxide-asteroid",
        probability = .02,
        speed = .01,
        angle_when_stopped = angle,
    },
    {
        type = "entity",
        asteroid = "medium-promethium-asteroid",
        probability = .01,
        speed = .01,
        angle_when_stopped = angle,
    },
    {
        type = "entity",
        asteroid = "big-promethium-asteroid",
        probability = .02,
        speed = .01,
        angle_when_stopped = angle,
    }
}
data.raw["space-location"]["shattered-planet"].asteroid_spawn_influence = 0
data.raw["space-connection"]["solar-system-edge-shattered-planet"].redrawn_connections_keep = true
data.raw["space-connection"]["solar-system-edge-shattered-planet"].asteroid_spawn_definitions = {
    asteroids("huge-metallic-asteroid",   {.11, .21, .31, .41, .51, .61, .71, .81, .91, 1}, {.01, .01, .04, .03, .05, .05, .07, .06, .05, .05}),
    asteroids("big-metallic-asteroid",    {.12, .22, .32, .42, .52, .62, .72, .82, .92, 1}, {.01, .02, .03, .02, .04, .06, .08, .08, .06, .06}),
    asteroids("huge-carbonic-asteroid",   {.13, .23, .33, .43, .53, .63, .73, .83, .93, 1}, {.01, .01, .02, .02, .06, .07, .07, .06, .04, .04}),
    asteroids("big-carbonic-asteroid",    {.14, .24, .34, .44, .54, .64, .74, .84, .94, 1}, {.01, .02, .03, .01, .02, .06, .05, .04, .04, .04}),
    asteroids("huge-oxide-asteroid",      {.15, .25, .35, .45, .55, .65, .75, .85, .95, 1}, {.01, .01, .01, .04, .03, .03, .06, .05, .08, .08}),
    asteroids("big-oxide-asteroid",       {.16, .26, .36, .46, .56, .66, .76, .86, .96, 1}, {.01, .03, .02, .02, .04, .04, .04, .03, .06, .06}),
    asteroids("big-promethium-asteroid",  {.1, .2, .3, .4, .5, .6, .7, .8, .9},          {.011, .012, .04, .05, .13, .14, .15, .2, .25}),
    asteroids("huge-promethium-asteroid", {.1, .2, .3, .4, .5, .6, .7, .8, .9, .999},    {.01, .02, .095, .25, .3, .35, .45, .65, .75, .85}),
}

local asteroid_types = {"metallic", "carbonic", "oxide"}
local angle = .9
for _, asteroid in pairs(asteroid_types) do
    data:extend({{
        type = "recipe",
        name = asteroid .. "-promethium-quality-enhancement",
        enabled = false,
        hidden = false,
        energy_required = 5,
        icons = {
            {
                icon = "__space-age__/graphics/icons/" .. asteroid .. "-asteroid-chunk.png",
                shift = {-16, -8}
            },
            {
                icon = "__space-age__/graphics/icons/promethium-asteroid-chunk.png",
                shift = {16, -8}
            },
            {
                icon = "__quality__/graphics/icons/quality-legendary.png",
                shift = {0, 8}
            }
        },
        categories = {"crushing"},
        subgroup = "space-crushing",
        allow_productivity = false,
        ingredients = {
            {type = "item", name = asteroid .. "-asteroid-chunk", amount = 1},
            {type = "item", name = "promethium-asteroid-chunk", amount = 1},
        },
        results = {
            {type="item", name=asteroid .. "-asteroid-chunk", amount = 1, quality_change = 4},
            {type="item", name="promethium-asteroid-chunk", amount = 1, independent_probability = .2, ignored_by_stats = 1}
        },
    }})
end