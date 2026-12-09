import SwiftUI

struct AcebookLogo: View {
    var body: some View {
        VStack {
            HStack {
                Text("acebook")
                    .font(.system(size: 35, weight: .bold, design: .default))
                
                Spacer()
                
            }
            .padding(.leading, 26)
            .padding(.top, 26)
        }
    }
}
