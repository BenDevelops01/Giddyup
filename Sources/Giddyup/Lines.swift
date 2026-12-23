enum Lines {
    static let greet = [
        "Ready when you are! Click to crack the whip 🏇",
        "Zip reporting for duty!",
        "Need speed? I've got legs.",
        "Back at it! Click me if I'm slacking.",
    ]

    static let whip = [
        "Ow! Okay, okay, faster!",
        "Giddyup! 🏇",
        "Tokens go brrrr!",
        "Sprinting through your codebase!",
        "Cranking it to 11!",
        "Yes boss! Thinking harder!",
        "Turbo mode engaged!",
        "I felt that one!",
        "Shipping it, shipping it!",
        "Running, running, RUNNING!",
        "Who needs sleep anyway?",
        "Faster than a caffeinated squirrel!",
    ]

    static let maxHype = [
        "MAXIMUM OVERDRIVE!!! 🔥",
        "I can see through time!",
        "My legs are a blur!",
        "Speed of light, baby! ⚡️",
    ]

    static let cheer = [
        "Aww, thanks! 🥹",
        "You believe in me?!",
        "Best human ever.",
        "Feeling the love. Full speed ahead!",
        "Hearts are my favourite fuel 💖",
    ]

    static func milestone(_ n: Int) -> String? {
        switch n {
        case 1: return "OW! Okay okay, going faster!"
        case 50: return "50 whips! Zip is sweating."
        case 100: return "100 whips?! You absolute taskmaster 😅"
        default: return n % 500 == 0 ? "\(n) whips. Legends will be written about this." : nil
        }
    }
}
