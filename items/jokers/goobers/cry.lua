SMODS.Joker{
    key = "gbr_cry",
    atlas = "krp_jokers",
    pos = {x=1,y=0},
    soul_pos = {x=2,y=0},
    rarity = "krp_goober",
    get_weight = function(self, weight, args)
        return 0.7
    end,
    loc_txt = {
        name = "Crying {C:krp_purple}Goober",
        text = {
            {
                "Give a {C:green,E:1}Random{C:attention} Tag{}",
                "When {C:krp_purple}Goober{} is sold."
            },
            {
                "{C:inactive,s:0.8}You wouldn't sell him,", 
                "{C:inactive,s:0.8}would you?"
            },
        },
    },
    eternal_compat = false,
    cost = 3,
    discovered = false,
    unlocked = true,
    calculate = function(self, card, context)
        if context.selling_self then
            local tags = {}
            local KRP_picked = nil
            for _, k in ipairs(G.P_CENTER_POOLS.Tag) do
                if k.discovered == true then
                   table.insert(tags, k) 
                end
            end
            if #tags == 0 then
                KRP_picked = G.P_TAGS.tag_double
            else
                KRP_picked = pseudorandom_element(tags, pseudoseed("goober_cry_selling"))
            end
            G.E_MANAGER:add_event(Event({
                func = function()
                    add_tag(Tag(KRP_picked.key))
                    play_sound('generic1', 0.9 + math.random()*0.1, 0.8) -- not copied from diet cola frfr
                    play_sound('holo1', 1.2 + math.random()*0.1, 0.4)
                return true
                end
            }))
            return {
                message = ":(",
                colour = G.C.SECONDARY_SET.Tarot,
            }
        end
    end,
}