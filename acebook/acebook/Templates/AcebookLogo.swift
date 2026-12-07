import SwiftUI

struct AcebookLogo: View {
    var body: some View {
        VStack {
            HStack {
                Text("acebook")
                    .font(.system(size: 32, weight: .bold, design: .default))
                
                Spacer()
            }
            
            Spacer()
        }
        .padding(.leading, 26)
        .padding(.top, 26)
    }
}
