
data:extend(
    {
        {
            name = "promethium-quality-enhancement",
            type = "technology",
            enabled = false,
            icons = {
                {
                    icon = "__Terraforgers__/graphics/promethium-quality-reprocessing.png",
                    icon_size = 256,
                }
            },
            effects = {
                {
                    type = "unlock-recipe",
                    recipe = "metallic-promethium-quality-enhancement"
                },
                {
                    type = "unlock-recipe",
                    recipe = "carbonic-promethium-quality-enhancement"
                },
                {
                    type = "unlock-recipe",
                    recipe = "oxide-promethium-quality-enhancement"
                }
            },
            prerequisites = {"promethium-science-pack"},
            research_trigger = {
                type = "scripted",
                icon = "__space-age__/graphics/icons/starmap-shattered-planet.png",
                trigger_description = {"", { "trigger-description.promethium-quality-enhancement" }, "[space-location=shattered-planet]"  },
            },
        }
    }
)