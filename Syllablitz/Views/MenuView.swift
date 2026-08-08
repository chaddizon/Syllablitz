import SwiftUI
import UIKit

struct MenuView: View {
    @Binding var mode: GameMode
    @Binding var joinCode: String
    @ObservedObject var profile: ProfileStore
    @ObservedObject var purchases: PurchaseManager

    let joinError: String?
    let onStart: () -> Void
    let onJoin: () -> Void
    let onCustomize: () -> Void

    var body: some View {
        VStack(spacing: 0) {
            Spacer(minLength: 24)

            VStack(spacing: 6) {
                Text("Syllablitz")
                    .font(.system(size: 42, weight: .bold))
                Text("Build as many words as you can using all the syllables to earn points and extra time. The longer the word, the more points and more added time!")
                    .font(.system(size: 15))
                    .foregroundColor(.secondary)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 40)
            }

            Spacer(minLength: 28)

            // The avatar is the visual centerpiece of this screen, second
            // only to the title — large, centered, with the name field
            // anchored right beneath it.
            VStack(spacing: 14) {
                AvatarView(config: profile.avatar, size: 132)

                VStack(spacing: 6) {
                    Text("YOUR NAME")
                        .font(.system(size: 11, weight: .semibold))
                        .foregroundColor(.secondary)
                    TextField("Anonymous", text: Binding(
                        get: { profile.playerName },
                        set: { profile.playerName = String($0.prefix(16)) }
                    ))
                    .textFieldStyle(.roundedBorder)
                    .multilineTextAlignment(.center)
                    .frame(maxWidth: 220)
                }
            }

            Spacer(minLength: 28)

            VStack(spacing: 12) {
                Picker("Mode", selection: $mode) {
                    ForEach(GameMode.allCases, id: \.self) { m in
                        Text(m.label).tag(m)
                    }
                }
                .pickerStyle(.segmented)

                HStack(spacing: 10) {
                    Button(action: onStart) {
                        Text("Play")
                            .font(.system(size: 17, weight: .semibold))
                            .foregroundColor(.black)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 16)
                            .background(RoundedRectangle(cornerRadius: 14, style: .continuous).fill(Color.teal.opacity(0.8)))
                    }
                    Button(action: onCustomize) {
                        Text("Customize")
                            .font(.system(size: 14, weight: .semibold))
                            .foregroundColor(.primary)
                            .padding(.horizontal, 16)
                            .padding(.vertical, 16)
                            .background(RoundedRectangle(cornerRadius: 14, style: .continuous).fill(Color(.secondarySystemBackground)))
                    }
                }

                HStack {
                    Rectangle().fill(Color(.separator)).frame(height: 1)
                    Text("OR PLAY A FRIEND'S")
                        .font(.system(size: 11, weight: .medium))
                        .foregroundColor(.secondary)
                        .fixedSize()
                    Rectangle().fill(Color(.separator)).frame(height: 1)
                }

                HStack(spacing: 8) {
                    TextField("Level code", text: $joinCode)
                        .textFieldStyle(.roundedBorder)
                        .autocapitalization(.allCharacters)
                    Button(action: onJoin) {
                        Text("Go")
                            .font(.system(size: 15, weight: .semibold))
                            .foregroundColor(.black)
                            .padding(.horizontal, 18)
                            .padding(.vertical, 10)
                            .background(RoundedRectangle(cornerRadius: 12, style: .continuous).fill(Color.teal.opacity(0.8)))
                    }
                    .disabled(joinCode.trimmingCharacters(in: .whitespaces).isEmpty)
                }
                if let joinError {
                    Text(joinError)
                        .font(.system(size: 12))
                        .foregroundColor(.red)
                }

                RemoveAdsPrompt(purchases: purchases)
                    .padding(.top, 4)
            }
            .padding(.horizontal, 32)
            .padding(.bottom, 32)
        }
        .frame(maxWidth: 480)
        .frame(maxWidth: .infinity)
        .padding(.top, 40)
    }
}
