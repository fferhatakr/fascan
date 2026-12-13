//
//  ContentView.swift
//  fascan
//
//  Created by Ferhat on 2.11.2026.
//

import SwiftUI

struct OnboardingView: View {
    @ScaledMetric var startTextSize:CGFloat = 50.0
    @AppStorage("onboardingDone") var onboardingDone:Bool = false
    var body: some View {
        VStack{
            Image(systemName: "receipt")
            
                .imageScale(.large)
                .bold()
                .padding(.all, 20)
                .background(Color(.secondarySystemBackground),in:RoundedRectangle(cornerRadius: 20))
            
            Text("fascan")
                .font(.title).bold()
                .foregroundStyle(.primary)
                .padding(.horizontal)
            Text("Market fişini tara, paranın nereye gittiğini \ngör.")
                .font(.subheadline)
                .bold()
                .foregroundStyle(.secondary)
                .padding(.horizontal)
                .multilineTextAlignment(.center)
            VStack(alignment:.leading,spacing: 30){
                InfoCard(
                    emojiName: "camera.viewfinder",
                    title: "Fişi Tara",
                    subtitle: "Kamera fişin kenarlarını bulur ve eğikliği düzeltir"
                )
                InfoCard(
                    emojiName: "lock",
                    title: "Telefonunda Okunur",
                    subtitle: "Hesap yok, sunucu yok.Fişlerin bu iPhone'dan hiçbir yere gitmez."
                )
                InfoCard(
                    emojiName: "cellularbars",
                    title: "Harcamanı Gör",
                    subtitle: "Aylık toplamın ve mağazalara göre dağılım tek ekranda."
                )
            }
            .padding(.top,40)

            Spacer()
            Text("Kamera izninin ilk taramanda isteyeceğiz.")
                .font(.subheadline)
                .foregroundStyle(.secondary)
            
            Button {
                onboardingDone = true
            } label: {
                Text("Başla")
                    .tint(Color(.black))
                    .bold()
                    .font(.headline)
                    .frame(maxWidth: .infinity,maxHeight: startTextSize)
                    .background(Color(.systemGreen),in: RoundedRectangle(cornerRadius: 20))
            }
        }.padding()
    }
}

#Preview {
    OnboardingView()
}


struct InfoCard : View {
    var emojiName:String
    var title:String
    var subtitle:String
    @ScaledMetric var emojiSize:CGFloat = 50.0
    
    var body: some View {
        
        
        HStack(alignment: .top){
            Image(systemName: emojiName)
                .frame(width: emojiSize, alignment: .top)
            
                .font(.title3)
                .imageScale(.large)
                .foregroundStyle(.tint)
                .bold()
            
            VStack(alignment:.leading){
                Text(title)
                    .bold()
                Text(subtitle)
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }
        }
        
        
    }
}


