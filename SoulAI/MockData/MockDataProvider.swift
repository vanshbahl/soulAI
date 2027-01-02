import Foundation

/// The cast. Ten fictional people, written and drawn for this app.
enum MockDataProvider {
    static func id(_ n: Int) -> UUID { UUID(uuidString: String(format: "%08d-0000-4000-8000-000000000000", n))! }

    static let people: [MatchProfile] = [
        MatchProfile(
            id: id(1), name: "Maya", age: 27, gender: .woman, occupation: "Architect", location: "San Francisco", distanceMiles: 3,
            tagline: "I'll make you look up at buildings",
            interests: ["Architecture", "Coffee", "Film photography", "Museums"], intention: .longTerm,
            soulprint: Soulprint(0.92, 0.7, 0.45, 0.85, 0.66, 0.6),
            portrait: PortraitSpec(skin: 0xE0A878, shade: 0xBD7F52, hair: 0x2A1710, hairStyle: .waves, top: 0xF4452E, topAccent: 0xC9321E, topStyle: .turtleneck, backdrop: 0xFFB7D0, shapeA: 0xFFD054, shapeB: 0xF58FB4, backdropStyle: .sun, gaze: -0.6),
            palette: PosterPalette(ground: 0x0F4A38, lettering: 0xFFB7D0, pop: 0xFFD054),
            prompts: [
                PromptAnswer(question: "A perfect slow Sunday", answer: "Sketchbook, window seat, second flat white, nobody rushing me."),
                PromptAnswer(question: "The hill I'll die on", answer: "Every city needs more benches.")
            ],
            moments: [Moment(scene: .building, caption: "I drew this one from a bus stop"), Moment(scene: .coffee, caption: "My table, if nobody beats me to it")],
            voice: Voice(
                opener: "Hi! Important first question. What building in this city do you secretly love?",
                aboutWork: ["I'm drawing a tiny library right now. Forty square meters and a very bossy skylight.", "Mostly I argue about windows for a living. It's great."],
                dateIdea: "There's a cafe in Hayes Valley with the best morning light. Sunday at 11?",
                banter: ["Bold claim. I'll need to see evidence.", "You're funny. I'm writing that one down."],
                questions: ["Where do you go when you want to think?", "What's the last thing you made with your hands?"]),
            likesYou: true, writesFirst: true, isOnline: true),
        MatchProfile(
            id: id(2), name: "Julian", age: 29, gender: .man, occupation: "Game director", location: "San Francisco", distanceMiles: 2,
            tagline: "Competitive about board games, sorry",
            interests: ["Cinema", "Night drives", "Ramen", "Vinyl"], intention: .thoughtful,
            soulprint: Soulprint(0.8, 0.5, 0.96, 0.25, 0.85, 0.45),
            portrait: PortraitSpec(skin: 0xC98A5B, shade: 0xA2673C, lips: 0xB0473C, hair: 0x2B1710, hairStyle: .quiff, top: 0x2F4BD8, topAccent: 0xF6FAF3, topStyle: .collar, backdrop: 0xFFD054, shapeA: 0xF4452E, shapeB: 0xFFF1C2, backdropStyle: .moon, beard: true, gaze: 0.7),
            palette: PosterPalette(ground: 0x1E2F8F, lettering: 0xFFD054, pop: 0xF4452E),
            prompts: [
                PromptAnswer(question: "My most useless skill", answer: "I can name any film from one frame of its worst scene."),
                PromptAnswer(question: "We'll get along if", answer: "You've ever rewritten the rules mid-game and won.")
            ],
            moments: [Moment(scene: .nightDrive, caption: "1 a.m. and no destination"), Moment(scene: .ramen, caption: "Bowl four of an official ranking")],
            voice: Voice(
                opener: "Quick, no thinking: best movie to watch when you're sick?",
                aboutWork: ["I direct a game about a lighthouse keeper who hates boats. It's a comedy. Probably.", "Today I spent three hours on how a door should feel. Peak career."],
                dateIdea: "Ramen on Thursday, then I lose to you at pinball?",
                banter: ["Objection. Overruled. Okay, sustained, that was good.", "I was going to say something clever but you got there first."],
                questions: ["What's your go-to karaoke song, and who hurt you?", "What's a hobby you were weirdly intense about for one month?"]),
            likesYou: false, writesFirst: false, isOnline: true),
        MatchProfile(
            id: id(3), name: "Amara", age: 30, gender: .woman, occupation: "ER doctor", location: "Oakland", distanceMiles: 9,
            tagline: "Off the clock, I'm the loud one",
            interests: ["Dancing", "Cooking", "Running", "Live music"], intention: .longTerm,
            soulprint: Soulprint(0.6, 0.95, 0.85, 0.35, 0.9, 0.7),
            portrait: PortraitSpec(skin: 0x7A4528, shade: 0x592E17, lips: 0xB93A48, hair: 0x15100E, hairStyle: .afro, top: 0xFFD054, topAccent: 0xF4452E, topStyle: .vneck, backdrop: 0xF4452E, shapeA: 0xFF8FA9, shapeB: 0xC9321E, backdropStyle: .leaves, earrings: true, gaze: 0.3),
            palette: PosterPalette(ground: 0x5A1130, lettering: 0xFFD054, pop: 0xFF8FA9),
            prompts: [
                PromptAnswer(question: "I'll know it's going well when", answer: "You steal food off my plate without asking."),
                PromptAnswer(question: "Ask me about", answer: "The wedding where I delivered a baby and still made the dance floor.")
            ],
            moments: [Moment(scene: .record, caption: "Kitchen disco, most Fridays"), Moment(scene: .hills, caption: "Six miles before anyone calls me")],
            voice: Voice(
                opener: "You seem like someone who dances at weddings. Am I right?",
                aboutWork: ["Long shift today. One kid gave me a sticker, so, worth it.", "The ER is chaos, but it's taught me to be very calm about parking tickets."],
                dateIdea: "I know a place with live salsa on Saturdays. I'll teach you the easy step.",
                banter: ["Ha! Okay, you can stay.", "I just laughed out loud in a very quiet break room."],
                questions: ["Who in your life makes you laugh hardest?", "What meal says home to you?"]),
            likesYou: true, writesFirst: true, isOnline: false),
        MatchProfile(
            id: id(4), name: "Theo", age: 31, gender: .man, occupation: "Cellist", location: "Berkeley", distanceMiles: 11,
            tagline: "Quiet at first. Then not",
            interests: ["Live music", "Books", "Hiking", "Vinyl"], intention: .deepConnection,
            soulprint: Soulprint(0.85, 0.66, 0.35, 0.96, 0.6, 0.8),
            portrait: PortraitSpec(skin: 0xF8D5BB, shade: 0xE0A988, lips: 0xB84A44, hair: 0x5A2A14, hairStyle: .curls, top: 0x0F4A38, topAccent: 0x0A382A, topStyle: .turtleneck, backdrop: 0x9FD3C7, shapeA: 0xFFD054, shapeB: 0x6FB5A6, backdropStyle: .arches, glasses: true, gaze: -0.5),
            palette: PosterPalette(ground: 0x123B4A, lettering: 0xBFE8DD, pop: 0xFFD054),
            prompts: [
                PromptAnswer(question: "We'll get along if", answer: "You can sit through a whole album without talking."),
                PromptAnswer(question: "A perfect slow Sunday", answer: "Used bookshop, long walk, soup.")
            ],
            moments: [Moment(scene: .cello, caption: "She's older than the country"), Moment(scene: .books, caption: "The to-read pile has a to-read pile")],
            voice: Voice(
                opener: "Hello. What are you listening to this week? I'm collecting answers.",
                aboutWork: ["Rehearsing Shostakovich. My neighbors are being very brave.", "I play in a quartet that mostly argues about tempo."],
                dateIdea: "There's a free lunchtime concert on Friday. Forty minutes, then soup?",
                banter: ["That's very good. I'm smiling at my phone like a fool.", "I had to put the bow down for that."],
                questions: ["What sound do you find comforting?", "What's a book you wish you could read again for the first time?"]),
            likesYou: true, writesFirst: false, isOnline: true),
        MatchProfile(
            id: id(5), name: "Elena", age: 26, gender: .woman, occupation: "Ceramicist", location: "Oakland", distanceMiles: 8,
            tagline: "Clay under my nails, always",
            interests: ["Ceramics", "Plants", "Books", "Film photography"], intention: .thoughtful,
            soulprint: Soulprint(0.66, 0.85, 0.5, 0.9, 0.35, 0.72),
            portrait: PortraitSpec(skin: 0xFAD9C1, shade: 0xE5AE8F, lips: 0xCF5242, hair: 0xB4511F, hairStyle: .bun, top: 0xF6FAF3, topAccent: 0x2F4BD8, topStyle: .overalls, backdrop: 0xC9D6FF, shapeA: 0x2F4BD8, shapeB: 0xFF9F6B, backdropStyle: .leaves, earrings: true, gaze: 0),
            palette: PosterPalette(ground: 0xB53A1C, lettering: 0xFFE3C7, pop: 0xC9D6FF),
            prompts: [
                PromptAnswer(question: "The hill I'll die on", answer: "A chipped mug is a better mug."),
                PromptAnswer(question: "Ask me about", answer: "The kiln incident. Both of them.")
            ],
            moments: [Moment(scene: .vase, caption: "Number 41. The first forty are in the garden"), Moment(scene: .plants, caption: "Yes, they have names")],
            voice: Voice(
                opener: "Hi, you have a kind face. What's something small that made today better?",
                aboutWork: ["I threw nine bowls today and kept two. That's a good day.", "My studio smells like rain. It's just the wet clay, but still."],
                dateIdea: "Come by the studio Saturday? You'll make something terrible and love it.",
                banter: ["Ha, you're trouble. The nice kind.", "I'm putting that on a mug."],
                questions: ["What do you collect without meaning to?", "What were you like at ten?"]),
            likesYou: false, writesFirst: false, isOnline: false),
        MatchProfile(
            id: id(6), name: "Kai", age: 28, gender: .nonbinary, occupation: "Marine biologist", location: "Pacifica", distanceMiles: 14,
            tagline: "Will show you tide pools on date one",
            interests: ["Surfing", "Astronomy", "Cycling", "Ramen"], intention: .open,
            soulprint: Soulprint(0.97, 0.6, 0.75, 0.6, 0.45, 0.4),
            portrait: PortraitSpec(skin: 0xEFC39A, shade: 0xCF9466, lips: 0xBF4D45, hair: 0x15100E, hairStyle: .bob, top: 0xF6FAF3, topAccent: 0xF4452E, topStyle: .crew, backdrop: 0x2F9E8F, shapeA: 0xBFE8DD, shapeB: 0xFFD054, backdropStyle: .waves, gaze: 0.8),
            palette: PosterPalette(ground: 0x0B3F57, lettering: 0xBFE8DD, pop: 0xF4452E),
            prompts: [
                PromptAnswer(question: "Ask me about", answer: "Why octopuses would beat us at chess if they lived longer."),
                PromptAnswer(question: "My most useless skill", answer: "I can guess the water temperature to one degree.")
            ],
            moments: [Moment(scene: .wave, caption: "Six a.m., eleven degrees, no regrets"), Moment(scene: .hills, caption: "Good sky if you wait for the fog to go")],
            voice: Voice(
                opener: "Would you rather talk to whales or be fluent in every human language?",
                aboutWork: ["I count sea stars for a living. They don't make it easy.", "We found a nudibranch today that looked like a tiny disco."],
                dateIdea: "Low tide is at 9 on Saturday. Tide pools, then fish tacos?",
                banter: ["That's the best answer I've had, and I ask everyone.", "Okay, you win this round."],
                questions: ["What do you know way too much about?", "Ocean, forest or desert?"]),
            likesYou: true, writesFirst: true, isOnline: true),
        MatchProfile(
            id: id(7), name: "Noor", age: 29, gender: .woman, occupation: "Translator", location: "San Francisco", distanceMiles: 4,
            tagline: "I collect words that don't translate",
            interests: ["Languages", "Museums", "Cinema", "Coffee"], intention: .longTerm,
            soulprint: Soulprint(0.94, 0.8, 0.6, 0.7, 0.72, 0.9),
            portrait: PortraitSpec(skin: 0xDDA678, shade: 0xB97D50, lips: 0xB93A48, hair: 0x2F4BD8, hairStyle: .scarf, top: 0xFFB7D0, topAccent: 0x1E2F8F, topStyle: .crew, backdrop: 0xFFE3C7, shapeA: 0xFF9F6B, shapeB: 0xF4452E, backdropStyle: .arches, gaze: -0.3),
            palette: PosterPalette(ground: 0x1E2F8F, lettering: 0xFFE3C7, pop: 0xFF9F6B),
            prompts: [
                PromptAnswer(question: "I'll know it's going well when", answer: "We've missed the start of the film because we were still talking."),
                PromptAnswer(question: "The hill I'll die on", answer: "Subtitles. Always, even in your own language.")
            ],
            moments: [Moment(scene: .books, caption: "Four dictionaries, one tiny desk"), Moment(scene: .coffee, caption: "Cardamom in it, or why bother")],
            voice: Voice(
                opener: "Hi! Do you have a word you overuse? Mine is 'apparently'.",
                aboutWork: ["I'm translating a novel where nobody finishes a sentence. Send help.", "I spent today looking for one verb. Found it at 5:40."],
                dateIdea: "The late opening at SFMOMA is Thursday. One floor each, then we compare notes?",
                banter: ["Apparently you're charming. Apparently.", "I'd translate that, but it's better as it is."],
                questions: ["What's a place you've been homesick for that isn't home?", "What did your family always say that made no sense to anyone else?"]),
            likesYou: false, writesFirst: false, isOnline: true),
        MatchProfile(
            id: id(8), name: "Mateo", age: 33, gender: .man, occupation: "Chef", location: "San Francisco", distanceMiles: 5,
            tagline: "I'll feed you before I flirt with you",
            interests: ["Cooking", "Cycling", "Live music", "Ramen"], intention: .longTerm,
            soulprint: Soulprint(0.55, 0.97, 0.7, 0.3, 0.88, 0.85),
            portrait: PortraitSpec(skin: 0xB97A4C, shade: 0x935830, lips: 0xA8433A, hair: 0x1A120E, hairStyle: .crop, top: 0xF6FAF3, topAccent: 0xF4452E, topStyle: .collar, backdrop: 0xFF9F6B, shapeA: 0xFFE3C7, shapeB: 0x0F4A38, backdropStyle: .blocks, beard: true, gaze: 0),
            palette: PosterPalette(ground: 0x0F4A38, lettering: 0xFFCBA6, pop: 0xFFD054),
            prompts: [
                PromptAnswer(question: "We'll get along if", answer: "You let me order for the table."),
                PromptAnswer(question: "A perfect slow Sunday", answer: "Market at eight, stock on by ten, friends by six.")
            ],
            moments: [Moment(scene: .ramen, caption: "Staff meal, the real menu"), Moment(scene: .vase, caption: "Flowers from the market, every Sunday")],
            voice: Voice(
                opener: "First things first. What are you eating tonight?",
                aboutWork: ["Service was wild. Someone proposed over the crudo.", "I've made forty liters of stock this week. I am stock now."],
                dateIdea: "Monday's my night off. I cook, you pick the music?",
                banter: ["You had me at garlic.", "Careful, I'll name a dish after you."],
                questions: ["What did you eat as a kid that you still crave?", "Sweet breakfast or salty breakfast?"]),
            likesYou: true, writesFirst: false, isOnline: false),
        MatchProfile(
            id: id(9), name: "Ines", age: 32, gender: .woman, occupation: "Landscape gardener", location: "Mill Valley", distanceMiles: 16,
            tagline: "Early mornings, muddy boots",
            interests: ["Plants", "Hiking", "Astronomy", "Cooking"], intention: .deepConnection,
            soulprint: Soulprint(0.55, 0.75, 0.4, 0.92, 0.62, 0.5),
            portrait: PortraitSpec(skin: 0x9A5F3B, shade: 0x764423, lips: 0xB2453F, hair: 0x3A1D10, hairStyle: .braid, top: 0x2F8F6B, topAccent: 0xFFE3C7, topStyle: .collar, backdrop: 0xFFE08A, shapeA: 0x0F4A38, shapeB: 0xF4452E, backdropStyle: .leaves, gaze: 0.4),
            palette: PosterPalette(ground: 0x24401A, lettering: 0xFFE08A, pop: 0xF4452E),
            prompts: [
                PromptAnswer(question: "I'll know it's going well when", answer: "We've stopped checking the time."),
                PromptAnswer(question: "Ask me about", answer: "The rose I've been fighting since 2021.")
            ],
            moments: [Moment(scene: .plants, caption: "The ones clients gave up on"), Moment(scene: .hills, caption: "Before the trail gets busy")],
            voice: Voice(
                opener: "Morning. What's growing where you live?",
                aboutWork: ["Planted two hundred bulbs today. Ask me in April.", "I moved a tree. It did not want to go."],
                dateIdea: "Saturday, early. I know a trail with nobody on it, and I'll bring breakfast.",
                banter: ["Ha. That one will keep me going until lunch.", "You're quick. I like that."],
                questions: ["What's the last thing you changed your mind about?", "What time of day is most you?"]),
            likesYou: false, writesFirst: false, isOnline: false),
        MatchProfile(
            id: id(10), name: "Sam", age: 27, gender: .man, occupation: "Radio producer", location: "San Francisco", distanceMiles: 1,
            tagline: "Professional eavesdropper",
            interests: ["Vinyl", "Running", "Coffee", "Night drives"], intention: .thoughtful,
            soulprint: Soulprint(0.88, 0.74, 0.88, 0.45, 0.55, 0.62),
            portrait: PortraitSpec(skin: 0x5E3823, shade: 0x41240F, lips: 0x9C3B38, hair: 0x120D0B, hairStyle: .buzz, top: 0xFFB7D0, topAccent: 0xF4452E, topStyle: .crew, backdrop: 0xFFB02E, shapeA: 0xF4452E, shapeB: 0xFFE08A, backdropStyle: .waves, glasses: true, gaze: -0.7),
            palette: PosterPalette(ground: 0x3A1456, lettering: 0xFFCF5C, pop: 0xFFB7D0),
            prompts: [
                PromptAnswer(question: "My most useless skill", answer: "Perfect pitch for elevator dings."),
                PromptAnswer(question: "We'll get along if", answer: "You tell stories with the boring parts left in.")
            ],
            moments: [Moment(scene: .record, caption: "Found for two dollars. Priceless"), Moment(scene: .camera, caption: "I shoot like I edit: too much, then less")],
            voice: Voice(
                opener: "Tell me the best thing you overheard this week.",
                aboutWork: ["Cut a 40-minute interview down to 6 today. The cough stayed in.", "I'm making an episode about people who return lost gloves."],
                dateIdea: "There's a record shop with a bar in the back. Friday?",
                banter: ["That's going in the show. Kidding. Maybe.", "Ten out of ten delivery."],
                questions: ["What's a story your friends make you retell?", "What's the soundtrack of your commute?"]),
            likesYou: true, writesFirst: true, isOnline: true)
    ]

    static func person(_ id: UUID) -> MatchProfile? { people.first { $0.id == id } }

    /// Starting points for the user's own portrait.
    static let userPortraits: [PortraitSpec] = [
        PortraitSpec(skin: 0xEFC39A, shade: 0xCF9466, hair: 0x3B2117, hairStyle: .quiff, top: 0x0F4A38, topAccent: 0xFFB7D0, topStyle: .collar, backdrop: 0xFFB7D0, shapeA: 0xF4452E, shapeB: 0xFFD054, backdropStyle: .sun, gaze: 0.5),
        PortraitSpec(skin: 0xF8D5BB, shade: 0xE0A988, hair: 0xC98A3A, hairStyle: .bob, top: 0x2F4BD8, topAccent: 0xF6FAF3, topStyle: .vneck, backdrop: 0xFFD054, shapeA: 0xFFB7D0, shapeB: 0xF4452E, backdropStyle: .waves, gaze: -0.4),
        PortraitSpec(skin: 0x8D5535, shade: 0x6B3B22, lips: 0xB0403C, hair: 0x15100E, hairStyle: .curls, top: 0xFFD054, topAccent: 0xF4452E, topStyle: .crew, backdrop: 0x9FD3C7, shapeA: 0x0F4A38, shapeB: 0xF4452E, backdropStyle: .leaves, glasses: true),
        PortraitSpec(skin: 0xC98A5B, shade: 0xA2673C, lips: 0xB93A48, hair: 0x1A120E, hairStyle: .waves, top: 0xFFB7D0, topAccent: 0xF4452E, topStyle: .turtleneck, backdrop: 0xC9D6FF, shapeA: 0x2F4BD8, shapeB: 0xFFD054, backdropStyle: .arches, earrings: true, gaze: 0.3),
        PortraitSpec(skin: 0xB97A4C, shade: 0x935830, lips: 0xA8433A, hair: 0x15100E, hairStyle: .crop, top: 0xF4452E, topAccent: 0xFFE3C7, topStyle: .collar, backdrop: 0xFFE3C7, shapeA: 0x0F4A38, shapeB: 0xFF9F6B, backdropStyle: .blocks, beard: true, gaze: -0.5),
        PortraitSpec(skin: 0x6B3F28, shade: 0x4A2815, lips: 0xA03A42, hair: 0x15100E, hairStyle: .bun, top: 0x2F4BD8, topAccent: 0xFFD054, topStyle: .vneck, backdrop: 0xF4452E, shapeA: 0xFFD054, shapeB: 0xFF8FA9, backdropStyle: .moon, earrings: true),
        PortraitSpec(skin: 0xDDA678, shade: 0xB97D50, lips: 0xB93A48, hair: 0x0F4A38, hairStyle: .scarf, top: 0xF4452E, topAccent: 0xFFD054, topStyle: .crew, backdrop: 0xFFB7D0, shapeA: 0xF58FB4, shapeB: 0xFFD054, backdropStyle: .arches, gaze: 0.4),
        PortraitSpec(skin: 0xFAD9C1, shade: 0xE5AE8F, hair: 0x6B2E16, hairStyle: .buzz, top: 0xF6FAF3, topAccent: 0x2F4BD8, topStyle: .crew, backdrop: 0x2F9E8F, shapeA: 0xBFE8DD, shapeB: 0xFFD054, backdropStyle: .waves, beard: true, gaze: 0.5)
    ]
}
