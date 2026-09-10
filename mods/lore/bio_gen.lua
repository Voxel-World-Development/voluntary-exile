----------------------------------------------------------
--BIO GEN
--[[
    Biography.

    Who is the character for this life?
    Displayed on Char_tab.'

    Gives sense of character.

    Each life is a chance to behave different, try new strategies, methods, modes of being.
    The traits suggested are a primer to do things different than your normal patterns.

    "[Outgoing] and [diligent],
    [Bob] had lived a [miserable] life,
    until one day [he][picked a fight with the wrong people].... "
]]

local random = math.random
local S = lore.S
local SC = EXILE.SC
local NS = function(s) return s end
local NSC = function(_c, s) return s end
----------------------------------------------------------
local gender = {
    male   = NS("he"),
    female = NS("she")
}

-- Big Five
-- (Try to make sure these are different from virtues!)
local personality = {
    -- openness
    {
        male = NSC("male","Conventional"),
        female = NSC("female","Conventional")
    },
    {
        male = NSC("male","Unconventional"),
        female = NSC("female","Unconventional")
    },
    {
        male = NSC("male","Practical"),
        female = NSC("female","Practical")
    },
    {
        male = NSC("male","Imaginative"),
        female = NSC("female","Imaginative")
    },
    {
        male = NSC("male","Unadventurous"),
        female = NSC("female","Unadventurous")
    },
    {
        male = NSC("male","Adventurous"),
        female = NSC("female","Adventurous")
    },
    {
        male = NSC("male","Traditional"),
        female = NSC("female","Traditional")
    },
    {
        male = NSC("male","Rebellious"),
        female = NSC("female","Rebellious")
    },
    -- conscientiousness
    {
        male = NSC("male","Organized"),
        female = NSC("female","Organized")
    },
    {
        male = NSC("male","Disorganized"),
        female = NSC("female","Disorganized")
    },
    {
        male = NSC("male","Goal-driven"),
        female = NSC("female","Goal-driven")
    },
    {
        male = NSC("male","Impulsive"),
        female = NSC("female","Impulsive")
    },
    {
        male = NSC("male","Dutiful"),
        female = NSC("female","Dutiful")
    },
    {
        male = NSC("male","Careless"),
        female = NSC("female","Careless")
    },
    {
        male = NSC("male","Precise"),
        female = NSC("female","Precise")
    },
    {
        male = NSC("male","Slapdash"),
        female = NSC("female","Slapdash")
    },
    -- extroversion
    {
        male = NSC("male","Shy"),
        female = NSC("female","Shy")
    },
    {
        male = NSC("male","Gregarious"),
        female = NSC("female","Gregarious")
    },
    {
        male = NSC("male","Quiet"),
        female = NSC("female","Quiet")
    },
    {
        male = NSC("male","Outgoing"),
        female = NSC("female","Outgoing")
    },
    {
        male = NSC("male","Withdrawn"),
        female = NSC("female","Withdrawn")
    },
    {
        male = NSC("male","Sociable"),
        female = NSC("female","Sociable")
    },
    {
        male = NSC("male","Reserved"),
        female = NSC("female","Reserved")
    },
    {
        male = NSC("male","Expressive"),
        female = NSC("female","Expressive")
    },
    -- agreeableness
    {
        male = NSC("male","Pleasant"),
        female = NSC("female","Pleasant")
    },
    {
        male = NSC("male","Argumentative"),
        female = NSC("female","Argumentative")
    },
    {
        male = NSC("male","Good-natured"),
        female = NSC("female","Good-natured")
    },
    {
        male = NSC("male","Critical"),
        female = NSC("female","Critical")
    },
    {
        male = NSC("male","Soft-hearted"),
        female = NSC("female","Soft-hearted")
    },
    {
        male = NSC("male","Suspicious"),
        female = NSC("female","Suspicious")
    },
    {
        male = NSC("male","Conventional"),
        female = NSC("female","Conventional")
    },
    {
        male = NSC("male","Gullible"),
        female = NSC("female","Gullible")
    },
    {
        male = NSC("male","Cynical"),
        female = NSC("female","Cynical")
    },
    -- neuroticism
    {
        male = NSC("male","Calm"),
        female = NSC("female","Calm")
    },
    {
        male = NSC("male","Neurotic"),
        female = NSC("female","Neurotic")
    },
    {
        male = NSC("male","Steady"),
        female = NSC("female","Steady")
    },
    {
        male = NSC("male","Unstable"),
        female = NSC("female","Unstable")
    },
    {
        male = NSC("male","Self-satisfied"),
        female = NSC("female","Self-satisfied")
    },
    {
        male = NSC("male","Moody"),
        female = NSC("female","Moody")
    },
    {
        male = NSC("male","Complacent"),
        female = NSC("female","Complacent")
    },
    {
        male = NSC("male","Paranoid"),
        female = NSC("female","Paranoid")
    }
}
-- Miscellaneous Virtues
local virtue = {
    {
        male = NSC("male", "courageous"),
        female = NSC("female", "courageous"),
    },
    {
        male = NSC("male", "temperate"),
        female = NSC("female", "temperate"),
    },
    {
        male = NSC("male", "charitable"),
        female = NSC("female", "charitable"),
    },
    {
        male = NSC("male", "extravagant"),
        female = NSC("female", "extravagant"),
    },
    {
        male = NSC("male", "magnanimous"),
        female = NSC("female", "magnanimous"),
    },
    {
        male = NSC("male", "patient"),
        female = NSC("female", "patient"),
    },
    {
        male = NSC("male", "honest"),
        female = NSC("female", "honest"),
    },
    {
        male = NSC("male", "witty"),
        female = NSC("female", "witty"),
    },
    {
        male = NSC("male", "friendly"),
        female = NSC("female", "friendly"),
    },
    {
        male = NSC("male", "modest"),
        female = NSC("female", "modest"),
    },
    {
        male = NSC("male", "just"),
        female = NSC("female", "just"),
    },
    {
        male = NSC("male", "ambitious"),
        female = NSC("female", "ambitious"),
    },
    {
        male = NSC("male", "assertive"),
        female = NSC("female", "assertive"),
    },
    {
        male = NSC("male", "benevolent"),
        female = NSC("female", "benevolent"),
    },
    {
        male = NSC("male", "brave"),
        female = NSC("female", "brave"),
    },
    {
        male = NSC("male", "caring"),
        female = NSC("female", "caring"),
    },
    {
        male = NSC("male", "chaste"),
        female = NSC("female", "chaste"),
    },
    {
        male = NSC("male", "cautious"),
        female = NSC("female", "cautious"),
    },
    {
        male = NSC("male", "fastidious"),
        female = NSC("female", "fastidious"),
    },
    {
        male = NSC("male", "committed"),
        female = NSC("female", "committed"),
    },
    {
        male = NSC("male", "compassionate"),
        female = NSC("female", "compassionate"),
    },
    {
        male = NSC("male", "confident"),
        female = NSC("female", "confident"),
    },
    {
        male = NSC("male", "considerate"),
        female = NSC("female", "considerate"),
    },
    {
        male = NSC("male", "contented"),
        female = NSC("female", "contented"),
    },
    {
        male = NSC("male", "cooperative"),
        female = NSC("female", "cooperative"),
    },
    {
        male = NSC("male", "courteous"),
        female = NSC("female", "courteous"),
    },
    {
        male = NSC("male", "creative"),
        female = NSC("female", "creative"),
    },
    {
        male = NSC("male", "curious"),
        female = NSC("female", "curious"),
    },
    {
        male = NSC("male", "defiant"),
        female = NSC("female", "defiant"),
    },
    {
        male = NSC("male", "dependable"),
        female = NSC("female", "dependable"),
    },
    {
        male = NSC("male", "determined"),
        female = NSC("female", "determined"),
    },
    {
        male = NSC("male", "devoted"),
        female = NSC("female", "devoted"),
    },
    {
        male = NSC("male", "diligent"),
        female = NSC("female", "diligent"),
    },
    {
        male = NSC("male", "discerning"),
        female = NSC("female", "discerning"),
    },
    {
        male = NSC("male", "discrete"),
        female = NSC("female", "discrete"),
    },
    {
        male = NSC("male", "disciplined"),
        female = NSC("female", "disciplined"),
    },
    {
        male = NSC("male", "eloquent"),
        female = NSC("female", "eloquent"),
    },
    {
        male = NSC("male", "empathic"),
        female = NSC("female", "empathic"),
    },
    {
        male = NSC("male", "enthusiastic"),
        female = NSC("female", "enthusiastic"),
    },
    {
        male = NSC("male", "faithful"),
        female = NSC("female", "faithful"),
    },
    {
        male = NSC("male", "flexible"),
        female = NSC("female", "flexible"),
    },
    {
        male = NSC("male", "focused"),
        female = NSC("female", "focused"),
    },
    {
        male = NSC("male", "tolerant"),
        female = NSC("female", "tolerant"),
    },
    {
        male = NSC("male", "forgiving"),
        female = NSC("female", "forgiving"),
    },
    {
        male = NSC("male", "strong"),
        female = NSC("female", "strong"),
    },
    {
        male = NSC("male", "frugal"),
        female = NSC("female", "frugal"),
    },
    {
        male = NSC("male", "gentle"),
        female = NSC("female", "gentle"),
    },
    {
        male = NSC("male", "graceful"),
        female = NSC("female", "graceful"),
    },
    {
        male = NSC("male", "grateful"),
        female = NSC("female", "grateful"),
    },
    {
        male = NSC("male", "helpful"),
        female = NSC("female", "helpful"),
    },
    {
        male = NSC("male", "honorable"),
        female = NSC("female", "honorable"),
    },
    {
        male = NSC("male", "hopeful"),
        female = NSC("female", "hopeful"),
    },
    {
        male = NSC("male", "humble"),
        female = NSC("female", "humble"),
    },
    {
        male = NSC("male", "comical"),
        female = NSC("female", "comical"),
    },
    {
        male = NSC("male", "idealistic"),
        female = NSC("female", "idealistic"),
    },
    {
        male = NSC("male", "virtuous"),
        female = NSC("female", "virtuous"),
    },
    {
        male = NSC("male", "impartial"),
        female = NSC("female", "impartial"),
    },
    {
        male = NSC("male", "industrious"),
        female = NSC("female", "industrious"),
    },
    {
        male = NSC("male", "innocent"),
        female = NSC("female", "innocent"),
    },
    {
        male = NSC("male", "joyful"),
        female = NSC("female", "joyful"),
    },
    {
        male = NSC("male", "kind"),
        female = NSC("female", "kind"),
    },
    {
        male = NSC("male", "knowledgeable"),
        female = NSC("female", "knowledgeable"),
    },
    {
        male = NSC("male", "loving"),
        female = NSC("female", "loving"),
    },
    {
        male = NSC("male", "loyal"),
        female = NSC("female", "loyal"),
    },
    {
        male = NSC("male", "noble"),
        female = NSC("female", "noble"),
    },
    {
        male = NSC("male", "dignified"),
        female = NSC("female", "dignified"),
    },
    {
        male = NSC("male", "merciful"),
        female = NSC("female", "merciful"),
    },
    {
        male = NSC("male", "moderate"),
        female = NSC("female", "moderate"),
    },
    {
        male = NSC("male", "peaceful"),
        female = NSC("female", "peaceful"),
    },
    {
        male = NSC("male", "persistent"),
        female = NSC("female", "persistent"),
    },
    {
        male = NSC("male", "prudent"),
        female = NSC("female", "prudent"),
    },
    {
        male = NSC("male", "purposeful"),
        female = NSC("female", "purposeful"),
    },
    {
        male = NSC("male", "reliable"),
        female = NSC("female", "reliable"),
    },
    {
        male = NSC("male", "resolute"),
        female = NSC("female", "resolute"),
    },
    {
        male = NSC("male", "resourceful"),
        female = NSC("female", "resourceful"),
    },
    {
        male = NSC("male", "respectful"),
        female = NSC("female", "respectful"),
    },
    {
        male = NSC("male", "responsible"),
        female = NSC("female", "responsible"),
    },
    {
        male = NSC("male", "reverent"),
        female = NSC("female", "reverent"),
    },
    {
        male = NSC("male", "righteous"),
        female = NSC("female", "righteous"),
    },
    {
        male = NSC("male", "selfless"),
        female = NSC("female", "selfless"),
    },
    {
        male = NSC("male", "sensitive"),
        female = NSC("female", "sensitive"),
    },
    {
        male = NSC("male", "contemplative"),
        female = NSC("female", "contemplative"),
    },
    {
        male = NSC("male", "sincere"),
        female = NSC("female", "sincere"),
    },
    {
        male = NSC("male", "sober"),
        female = NSC("female", "sober"),
    },
    {
        male = NSC("male", "spontaneous"),
        female = NSC("female", "spontaneous"),
    },
    {
        male = NSC("male", "steadfast"),
        female = NSC("female", "steadfast"),
    },
    {
        male = NSC("male", "tactful"),
        female = NSC("female", "tactful"),
    },
    {
        male = NSC("male", "thrifty"),
        female = NSC("female", "thrifty"),
    },
    {
        male = NSC("male", "tough"),
        female = NSC("female", "tough"),
    },
    {
        male = NSC("male", "tranquil"),
        female = NSC("female", "tranquil"),
    },
    {
        male = NSC("male", "trusting"),
        female = NSC("female", "trusting"),
    },
    {
        male = NSC("male", "trustworthy"),
        female = NSC("female", "trustworthy"),
    },
    {
        male = NSC("male", "understanding"),
        female = NSC("female", "understanding"),
    },
    {
        male = NSC("male", "vigorous"),
        female = NSC("female", "vigorous"),
    },
    {
        male = NSC("male", "wise"),
        female = NSC("female", "wise"),
    },
    {
        male = NSC("male", "zealous"),
        female = NSC("female", "zealous"),
    },
}
-- State of former life:
-- (Ought to contrast with the world of Exile.)
local life = {
    -- Favorable
    NS("a good"),
    NS("a happy"),
    NS("a pleasant"),
    NS("an enjoyable"),
    -- Drab
    NS("a boring"),
    NS("an uneventful"),
    NS("a mediocre"),
    NS("a dull"),
    NS("a humdrum"),
    -- Easy
    NS("a comfortable"),
    NS("a satisfied"),
    NS("a soft"),
    NS("an easy"),
    -- Nominal
    NS("a normal"),
    NS("an average"),
    NS("an unremarkable"),
    -- Diminutive
    NS("a restricted"),
    NS("a narrow-horizoned"),
    NS("a homely"),
    NS("a constricted"),
    -- Grievous
    NS("a frustrated"),
    NS("an empty"),
    NS("an unfulfilling"),
    NS("a sorrowful"),
    NS("a mournful"),
    NS("a long-suffering"),
    -- Toiling
    NS("an overburdened"),
    NS("a hardworking"),
    NS("a slave-like"),
    -- Social
    NS("a family centred"),
    NS("a communal"),
    NS("a self-centred"),
    NS("a selfless"),
    NS("a solitary"),
    NS("a low-born"),
    NS("an aristocratic"),
    -- Moral
    NS("a well respected"),
    NS("an upstanding"),
    NS("a patriotic"),
    NS("an honorable"),
    -- Wasted
    NS("a dissipated"),
    NS("a dissolute"),
    NS("a slothful"),
    NS("an indulgent"),
    NS("a misspent"),
    -- Aberrant
    NS("an eccentric"),
    NS("an oddball"),
    NS("a strange")
}
-- What went wrong:
local woe = {
    -- Bad Business
    NS("made a bad bargain"),
    NS("made a deal with the wrong people"),
    NS("sold out and got swindled"),
    NS("was made an offer too good to be true"),
    NS("saw a fantastic opportunity"),
    NS("took a gamble"),
    NS("found a new way to make a living"),
    -- Emotion
    NS("lost all hope"),
    NS("fell into despair"),
    NS("discovered a great passion"),
    NS("found a source of great joy"),
    NS("was provoked to anger"),
    NS("lashed out"),
    NS("snapped"),
    NS("couldn't take it anymore"),
    NS("decided love was dead"),
    NS("felt like the world didn't care"),
    NS("was disgusted by life"),
    NS("became obsessed"),
    -- Fight the Power
    NS("stood up for the truth"),
    NS("spoke truth to power"),
    NS("took a stand"),
    NS("picked a fight with the wrong people"),
    NS("raged against the machine"),
    NS("fought for justice"),
    NS("put everything toward the cause"),
    NS("rose up against the oppressor"),
    -- Wrong Type of Person/Corruption
    NS("was persecuted by the intolerant"),
    NS("refused to conform"),
    NS("refused to hide anymore"),
    NS("chose to live differently"),
    NS("saw things others did not see"),
    -- Life Change
    NS("decided not live that way anymore"),
    NS("thought life needed shaking up"),
    NS("made a few minor changes"),
    NS("had an epiphany"),
    NS("took up a new hobby"),
    -- Crime
    NS("got in too deep"),
    NS("chose the wrong path"),
    NS("thought no one would notice"),
    NS("got caught"),
    NS("got snitched on"),
    NS("bungled a sure thing"),
    -- Poverty
    NS("fell on hard times"),
    NS("did what needed to be done"),
    NS("did what it took to feed the family"),
    -- Politics
    NS("picked the losing side"),
    NS("took a chance to grab power"),
    NS("ended up on the wrong side of history"),
    NS("offended a powerful man"),
    NS("offended a powerful woman"),
    NS("provoked the jealousy a rival"),
    -- Random Acts
    NS("was just passing by, when"),
    NS("had an accident"),
    NS("was mistaken for someone else"),
    NS("was imprisoned on false charges"),
    NS("got caught up in someone else's mess"),
    NS("witnessed what was supposed to be a secret"),
    -- One Stupid Mistake
    NS("made one bad decision"),
    NS("said one wrong thing"),
    NS("gave in to temptation"),
    NS("had a momentary lapse of judgement"),
    NS("started something too big"),
    NS("lost control"),
    NS("followed bad advice"),
    NS("had too much to drink"),
    NS("learned the truth too late"),
    NS("committed a simple indiscretion"),
    NS("had a great idea"),
    NS("misjudged the situation entirely"),
    -- Romance/Family
    NS("fell in love"),
    NS("had an affair"),
    NS("gave up everything for love"),
    NS("had a son"),
    NS("had a daughter"),
    NS("discovered a long-lost relative"),
    NS("got mixed up in a love triangle"),
    -- Weird
    NS("got involved with a travelling magician"),
    NS("met a man with two heads"),
    NS("found a bird that could predict the future"),
    NS("ate some odd beans"),
    NS("tried to learn the flute"),
    NS("was given a secret map"),
    NS("discovered a secret chamber"),
    NS("saw a ghost"),
    NS("received a vision from the other side"),
    NS("had a dream that explained everything"),
    NS("built a perpetual-motion machine"),
    NS("learned the meaning of life")
}
lore.generate_bio = function(player)
    local text

    local meta = player:get_meta()
    local gend = player_api.get_gender(player)

    local persona   = personality[random(#personality)][gend]
    local virt      = virtue[random(#virtue)][gend]
    local your_name = meta:get_string("char_name")
    local lif       = life[random(#life)]
    local your_woe  = woe[random(#woe)]

    text =
        -- "\n "..persona.." and "..virt..","..
        -- "\n "..your_name.." had lived "..lif.." life,"..
        -- "\n until one day "..gender[gend].." "..your_woe.."...."
        S("\n @1 and @2,"..
          "\n @3 had lived @4 life,"..
          "\n until one day @5 @6....",
          SC(gend, persona), SC(gend, virt), your_name, S(lif), S(gender[gend]), S(your_woe))
    meta:set_string("bio", text)
    return text
end
