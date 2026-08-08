import SwiftUI
import UIKit

struct GeneratingView: View {
    let roundNumber: Int

    var body: some View {
        VStack(spacing: 16) {
            ProgressView()
            Text("Building level \(roundNumber)…")
                .font(.system(size: 14, weight: .medium))
                .foregroundColor(.secondary)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Color(.systemBackground))
    }
}
