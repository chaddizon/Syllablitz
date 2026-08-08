import Foundation

struct AvatarNogginOption: Identifiable {
    let id: String
    let name: String
    let hex: String?
    let requires: String?
}

struct AvatarFaceOption: Identifiable {
    let id: String
    let name: String
    let requires: String?
}

struct AvatarAccessoryOption: Identifiable {
    let id: String
    let name: String
    let requires: String?
}

// Noggin: head shape + color/pattern/ears/mane. Everything about the
// HEAD ITSELF lives here, including the animal head shapes — the
// matching facial features for each animal live separately in
// AvatarFaces, and unlock alongside their Noggin but aren't forced to
// be worn together.
let AvatarNoggins: [AvatarNogginOption] = [
    AvatarNogginOption(id: "red", name: "Red", hex: "#F87171", requires: nil),
    AvatarNogginOption(id: "blue", name: "Blue", hex: "#60A5FA", requires: nil),
    AvatarNogginOption(id: "green", name: "Green", hex: "#34D399", requires: nil),
    AvatarNogginOption(id: "amber", name: "Amber", hex: "#FBBF24", requires: "century"),
    AvatarNogginOption(id: "purple", name: "Purple", hex: "#A78BFA", requires: "double_century"),
    AvatarNogginOption(id: "pink", name: "Pink", hex: "#F472B6", requires: "marathoner"),
    AvatarNogginOption(id: "steel", name: "Steel", hex: "#94A3B8", requires: "hard_ironclad"),
    AvatarNogginOption(id: "wolf", name: "Wolf", hex: nil, requires: "pack_hunter"),
    AvatarNogginOption(id: "lion", name: "Lion", hex: nil, requires: "apex"),
    AvatarNogginOption(id: "penguin", name: "Penguin", hex: nil, requires: "iceberg"),
    AvatarNogginOption(id: "seal", name: "Seal", hex: nil, requires: "streak"),
    AvatarNogginOption(id: "checkerboard", name: "Checkerboard", hex: nil, requires: "checkmate"),
    AvatarNogginOption(id: "gold", name: "24K Gold", hex: nil, requires: "solid_gold"),
    AvatarNogginOption(id: "tiedye", name: "Tie Dye", hex: nil, requires: "aurora_near_perfect"),
    AvatarNogginOption(id: "ember", name: "Ember", hex: nil, requires: "ember_mythic"),
    AvatarNogginOption(id: "starry", name: "Starry Sky", hex: nil, requires: "hard_completionist"),
]

// Face: strictly facial features — eyes, nose (if applicable), mouth.
// Nothing here touches head shape or color. Each animal's matching face
// unlocks alongside its Noggin (same `requires`), but either can be
// mixed with anything.
let AvatarFaces: [AvatarFaceOption] = [
    AvatarFaceOption(id: "chill", name: "Chill", requires: nil),
    AvatarFaceOption(id: "happy", name: "Happy", requires: nil),
    AvatarFaceOption(id: "cool", name: "Cool", requires: "purist"),
    AvatarFaceOption(id: "surprised", name: "Surprised", requires: "perfect_round"),
    AvatarFaceOption(id: "focused", name: "Focused", requires: "hard_hunter"),
    AvatarFaceOption(id: "wolf_face", name: "Wolf Face", requires: "pack_hunter"),
    AvatarFaceOption(id: "lion_face", name: "Lion Face", requires: "apex"),
    AvatarFaceOption(id: "penguin_face", name: "Penguin Face", requires: "iceberg"),
    AvatarFaceOption(id: "seal_face", name: "Seal Face", requires: "streak"),
]

let AvatarAccessories: [AvatarAccessoryOption] = [
    AvatarAccessoryOption(id: "none", name: "None", requires: nil),
    AvatarAccessoryOption(id: "heart_glasses", name: "Heart Glasses", requires: "first_word"),
    AvatarAccessoryOption(id: "aviators", name: "Aviators", requires: "double_century"),
    AvatarAccessoryOption(id: "propeller", name: "Propeller Hat", requires: "regular"),
    AvatarAccessoryOption(id: "round_glasses", name: "Round Shades", requires: "purist"),
    AvatarAccessoryOption(id: "bandana", name: "Bandana", requires: "pack_hunter"),
    AvatarAccessoryOption(id: "crown", name: "Crown", requires: "triple_century"),
]

enum AvatarDefaults {
    static let noggin = "red"
    static let face = "chill"
    static let accessory = "none"
}
