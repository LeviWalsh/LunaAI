import SwiftUI
import UIKit

// MARK: - Demo Mode
//
// Demo mode lets you show the full Luna experience on a phone without real
// users: it skips phone verification, offers sample photos during onboarding,
// keeps demo data out of Firestore, and, once onboarding is done, has Luna
// "come back" with mock match intros so you can feel how matching works.
//
// On by default in Debug builds (what Xcode installs on a plugged-in phone),
// off in Release builds. Override with the "LUNA_DEMO_MODE" user default.

enum DemoMode {
    static var isEnabled: Bool {
        if let override = UserDefaults.standard.object(forKey: "LUNA_DEMO_MODE") as? Bool {
            return override
        }
        #if DEBUG
        return true
        #else
        return false
        #endif
    }

    /// Value sent by the "Use sample photos" quick reply.
    static let samplePhotosToken = "__demo_sample_photos__"

    /// Sample photos the demo user can "upload" during onboarding.
    static func sampleUserPhotoNames(forGender gender: String?) -> [String] {
        let g = gender?.lowercased() ?? ""
        if g.contains("woman") || g.contains("female") || g == "w" {
            return ["demo_user_w1", "demo_user_w2", "demo_user_w3"]
        } else if g.contains("man") || g.contains("male") || g == "m" {
            return ["demo_user_m1", "demo_user_m2", "demo_user_m3"]
        }
        return ["demo_user_n1", "demo_user_n2", "demo_user_n3"]
    }

    /// The mock matches to introduce, based on who the user wants to date.
    static func matches(forPreference preference: String?) -> [DemoMatch] {
        let p = preference?.lowercased() ?? ""
        let wantsEveryone = p.contains("every") || p.contains("both") || p.contains("all") || p.contains("any")
        let wantsWomen = p.contains("women") || p.contains("woman") || p.contains("female") || p.contains("girl")
        // "women" contains "men", so check men only when women isn't mentioned.
        let wantsMen = !wantsWomen && (p.contains("men") || p.contains("man") || p.contains("guy") || p.contains("male"))

        if wantsEveryone || (!wantsWomen && !wantsMen) {
            return zip(DemoMatch.women, DemoMatch.men).flatMap { pair in [pair.0, pair.1] }
        }
        return wantsWomen ? DemoMatch.women : DemoMatch.men
    }

    /// Loads a bundled demo photo, or draws a tasteful placeholder if the
    /// photo hasn't been downloaded (see scripts/fetch-demo-photos.sh).
    static func image(named name: String, fallbackInitial: String) -> UIImage {
        if let image = UIImage(named: name) { return image }
        return placeholderImage(initial: fallbackInitial)
    }

    private static func placeholderImage(initial: String) -> UIImage {
        let size = CGSize(width: 600, height: 750)
        let renderer = UIGraphicsImageRenderer(size: size)
        return renderer.image { ctx in
            let colors = [
                UIColor(red: 0.82, green: 0.68, blue: 0.25, alpha: 1).cgColor,
                UIColor(red: 0.30, green: 0.22, blue: 0.10, alpha: 1).cgColor
            ] as CFArray
            if let gradient = CGGradient(colorsSpace: CGColorSpaceCreateDeviceRGB(), colors: colors, locations: [0, 1]) {
                ctx.cgContext.drawLinearGradient(gradient, start: .zero, end: CGPoint(x: size.width, y: size.height), options: [])
            }
            let attrs: [NSAttributedString.Key: Any] = [
                .font: UIFont.systemFont(ofSize: 220, weight: .bold),
                .foregroundColor: UIColor.white.withAlphaComponent(0.9)
            ]
            let text = initial as NSString
            let textSize = text.size(withAttributes: attrs)
            text.draw(at: CGPoint(x: (size.width - textSize.width) / 2, y: (size.height - textSize.height) / 2), withAttributes: attrs)
        }
    }
}

// MARK: - Demo Stage

enum DemoStage: String, Codable {
    /// Onboarding just finished; intros are scheduled.
    case pending
    /// Luna introduced someone and is waiting for "in" / "pass" / questions.
    case awaitingIntroResponse
    /// User passed; Luna asked what didn't click.
    case awaitingPassReason
    /// Luna proposed a date time and place.
    case awaitingDateConfirm
    /// Date is booked; normal chat continues.
    case dateBooked
    /// Ran out of mock matches.
    case outOfMatches
}

// MARK: - Demo Match

struct DemoMatch: Codable, Hashable, Identifiable {
    let id: String
    let name: String
    let age: Int
    let job: String
    let distance: String
    let photoName: String
    let tagline: String
    /// Private notes Luna knows about this person (fed to Claude for the pitch).
    let about: String
    let dateSlot: String
    let altDateSlot: String
    let venue: String
    let fallbackPitch: String

    var image: UIImage {
        DemoMode.image(named: photoName, fallbackInitial: String(name.prefix(1)))
    }

    static let women: [DemoMatch] = [
        DemoMatch(
            id: "maya",
            name: "Maya", age: 28, job: "Product designer", distance: "2 miles away",
            photoName: "demo_match_w1",
            tagline: "Hosts a monthly supper club. Will out-recommend you on books.",
            about: "Product designer at a health startup. Hosts a monthly supper club for friends, training for her first half marathon, reads constantly (currently on a Murakami kick), close with her younger sister, looking for something real with someone curious and kind who can make her laugh.",
            dateSlot: "Thursday at 8pm", altDateSlot: "Saturday at 7:30pm",
            venue: "a candlelit wine bar I love downtown",
            fallbackPitch: "She's warm, wildly curious, and hosts the best dinner parties. I genuinely think you two would have a lot to talk about."
        ),
        DemoMatch(
            id: "sofia",
            name: "Sofia", age: 30, job: "ER nurse", distance: "4 miles away",
            photoName: "demo_match_w2",
            tagline: "Salsa on Sundays. Unbeatable at karaoke.",
            about: "ER nurse, so she's calm in chaos and has incredible stories. Takes salsa classes on Sundays, loves dive bars and karaoke, very close with her big family, wants someone steady and fun who's ready for a real relationship.",
            dateSlot: "Friday at 8pm", altDateSlot: "Sunday at 6pm",
            venue: "a cozy little spot with live music",
            fallbackPitch: "She's the kind of person who makes everyone around her feel taken care of, and she's SO fun. I have a really good feeling about this one."
        ),
        DemoMatch(
            id: "jess",
            name: "Jess", age: 27, job: "History teacher", distance: "3 miles away",
            photoName: "demo_match_w3",
            tagline: "Improv on Tuesdays. Rescue pup named Pickles.",
            about: "High school history teacher, does improv on Tuesday nights, has a rescue dog named Pickles, loves weekend hikes and finding hole-in-the-wall dumpling spots. Looking for someone adventurous who doesn't take themselves too seriously.",
            dateSlot: "Wednesday at 7:30pm", altDateSlot: "Saturday at 2pm",
            venue: "a dumpling spot with a great back patio",
            fallbackPitch: "She's hilarious, adventurous, and her dog Pickles is a celebrity. You two would have the best time."
        )
    ]

    static let men: [DemoMatch] = [
        DemoMatch(
            id: "daniel",
            name: "Daniel", age: 30, job: "Architect", distance: "2 miles away",
            photoName: "demo_match_m1",
            tagline: "Cooks a big Sunday dinner. Jazz on vinyl.",
            about: "Architect who designs community libraries. Cooks a big Sunday dinner for friends every week, plays pickup basketball, collects jazz records, recently got back from a solo trip to Japan. Looking for a real partner, someone thoughtful with a good laugh.",
            dateSlot: "Thursday at 8pm", altDateSlot: "Saturday at 7:30pm",
            venue: "a candlelit wine bar I love downtown",
            fallbackPitch: "He's thoughtful, a little nerdy in the best way, and cooks for everyone he loves. I really think you two would click."
        ),
        DemoMatch(
            id: "marcus",
            name: "Marcus", age: 29, job: "Climate startup founder", distance: "3 miles away",
            photoName: "demo_match_m2",
            tagline: "Runs at sunrise. Terrible at karaoke, goes anyway.",
            about: "Co-founded a climate tech startup. Runs at sunrise, loves to travel, terrible at karaoke but always goes, huge family guy. Driven but knows how to switch off. Looking for someone ambitious and warm to build a life with.",
            dateSlot: "Friday at 8pm", altDateSlot: "Sunday at 6pm",
            venue: "a cozy little spot with live music",
            fallbackPitch: "He's driven but SO down to earth, and he'll make you laugh within five minutes. I have a really good feeling about this."
        ),
        DemoMatch(
            id: "theo",
            name: "Theo", age: 31, job: "Pediatric resident", distance: "4 miles away",
            photoName: "demo_match_m3",
            tagline: "Board game nights. Golden retriever named Biscuit.",
            about: "Pediatric resident, plays guitar badly but enthusiastically, hosts board game nights, has a golden retriever named Biscuit, loves Saturday morning farmers markets. Gentle, funny, looking for something long-term.",
            dateSlot: "Wednesday at 7:30pm", altDateSlot: "Saturday at 2pm",
            venue: "a dumpling spot with a great back patio",
            fallbackPitch: "He's the sweetest, funniest guy, and kids and dogs adore him (always a good sign). You two would have the best time."
        )
    ]
}
