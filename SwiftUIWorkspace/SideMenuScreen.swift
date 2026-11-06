//
//  PracticeView.swift
//  SwiftUIWorkspace
//
//  Created by Siran Li on 2/25/25.
//

import SwiftUI

struct SideMenuScreen: View {
    @State private var showMenu = false

    var body: some View {
        ZStack(alignment: .leading) {
            // Main Content
            ContentViewP()
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .offset(x: showMenu ? 200 : 0)
                .background(Color.white)

            // Side Menu
            VStack {
                Spacer()
                VStack {
                    Text("Menu Item 1")
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding()
                    Text("Menu Item 2")
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding()
                    Text("Menu Item 3")
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding()
                }
                Spacer()
            }
            .frame(width: 200)
            .background(Color.gray.opacity(0.2))
            .offset(x: showMenu ? 0 : -200)

            // Toggle Button
            Button(action: {
                withAnimation {
                    showMenu.toggle()
                }
            }) {
                Image(systemName: "line.horizontal.3")
                    .font(.system(size: 25))
                    .padding()
            }
            .position(x: 20, y: 40)
        }
        .edgesIgnoringSafeArea(.all)
    }
}

struct ContentViewP: View {
    var body: some View {
        Text("Main Content")
            .font(.largeTitle)
    }
}

struct SideMenu_Previews: PreviewProvider {
    static var previews: some View {
        SideMenuScreen()
    }
}
