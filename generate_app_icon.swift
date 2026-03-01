#!/usr/bin/env swift

import SwiftUI
import Foundation

// Create the icon view
struct AppIcon: View {
    var body: some View {
        ZStack {
            LinearGradient(
                gradient: Gradient(colors: [
                    Color(red: 0.0, green: 0.47, blue: 1.0),
                    Color(red: 0.0, green: 0.40, blue: 0.92)
                ]),
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )

            VStack(spacing: 0) {
                VStack(spacing: 8) {
                    RoundedRectangle(cornerRadius: 4)
                        .stroke(Color.white, lineWidth: 2.5)
                        .frame(width: 42, height: 28)
                        .overlay(
                            VStack(spacing: 3) {
                                RoundedRectangle(cornerRadius: 1.5)
                                    .fill(Color.white)
                                    .frame(height: 2.5)
                                RoundedRectangle(cornerRadius: 1.5)
                                    .fill(Color.white)
                                    .frame(height: 2.5)
                                RoundedRectangle(cornerRadius: 1.5)
                                    .fill(Color.white)
                                    .frame(height: 2.5)
                            }
                            .padding(5)
                        )

                    RoundedRectangle(cornerRadius: 1)
                        .stroke(Color.white, lineWidth: 2)
                        .frame(width: 32, height: 8)
                        .offset(y: 4)
                }
                .frame(height: 70)

                Spacer()

                VStack(spacing: 0) {
                    ZStack(alignment: .center) {
                        RoundedRectangle(cornerRadius: 3)
                            .stroke(Color.white, lineWidth: 2)
                            .frame(width: 32, height: 22)
                            .offset(y: 1)

                        RoundedRectangle(cornerRadius: 3)
                            .fill(Color.white)
                            .frame(width: 32, height: 22)
                            .offset(y: -1)
                            .opacity(0.9)

                        Group {
                            Capsule()
                                .fill(Color.white)
                                .frame(width: 5, height: 14)
                                .rotationEffect(.degrees(35))
                                .offset(x: -10, y: -8)

                            HStack(spacing: 2) {
                                Capsule()
                                    .fill(Color.white)
                                    .frame(width: 4, height: 16)
                                Capsule()
                                    .fill(Color.white)
                                    .frame(width: 4, height: 16)
                            }
                            .offset(x: 8, y: -10)
                        }

                        Canvas { context in
                            var path = Path()
                            path.move(to: CGPoint(x: 0, y: 0))
                            path.addCurve(
                                to: CGPoint(x: 20, y: -8),
                                control1: CGPoint(x: 5, y: -15),
                                control2: CGPoint(x: 20, y: -15)
                            )
                            var strokeContext = context
                            strokeContext.stroke(path, with: .color(.white), lineWidth: 2)

                            let arrowPath = Path { p in
                                p.move(to: CGPoint(x: 20, y: -8))
                                p.addLine(to: CGPoint(x: 18, y: -4))
                                p.addLine(to: CGPoint(x: 22, y: -6))
                                p.closeSubpath()
                            }
                            strokeContext.fill(arrowPath, with: .color(.white))
                        }
                        .frame(width: 40, height: 30)
                        .offset(x: 15, y: 5)
                    }
                }
                .frame(height: 70)
            }
            .padding(20)
        }
        .frame(width: 1024, height: 1024)
    }
}

// Generate image
let view = AppIcon()
let renderer = ImageRenderer(content: view)
renderer.scale = 1.0

if let image = renderer.nsImage {
    let url = URL(fileURLWithPath: "/tmp/AppIcon_1024.png")
    if let tiffData = image.tiffRepresentation,
       let bitmapImage = NSBitmapImageRep(data: tiffData),
       let pngData = bitmapImage.representation(using: .png, properties: [:]) {
        try pngData.write(to: url)
        print("✅ App icon generated: \(url)")
    }
}
