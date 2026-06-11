//
//  SketchCanvas.swift
//  Coopplans
//
//  Lightweight freehand sketch surface (iOS 14 compatible — no PencilKit / Canvas).
//  Strokes are stored as normalised points so they survive resize, and can be
//  rendered to a UIImage for export.
//

import SwiftUI
import UIKit

/// A single freehand stroke. Points are normalised (0...1) to the canvas size.
struct SketchStroke: Codable, Identifiable, Equatable {
    var id = UUID()
    var points: [CGPoint]
    var width: Double = 3
    var isDimension: Bool = false   // dimension lines drawn in the accent colour
}

struct SketchCanvas: View {
    @Binding var strokes: [SketchStroke]
    var dimensionMode: Bool
    var lineColor: Color
    var dimColor: Color

    @State private var current: [CGPoint] = []

    var body: some View {
        GeometryReader { geo in
            let size = geo.size
            ZStack {
                // committed strokes
                ForEach(strokes) { stroke in
                    strokePath(stroke.points, in: size)
                        .stroke(stroke.isDimension ? dimColor : lineColor,
                                style: StrokeStyle(lineWidth: CGFloat(stroke.width),
                                                   lineCap: .round, lineJoin: .round,
                                                   dash: stroke.isDimension ? [6, 4] : []))
                }
                // in-progress stroke
                if !current.isEmpty {
                    strokePathRaw(current)
                        .stroke(dimensionMode ? dimColor : lineColor,
                                style: StrokeStyle(lineWidth: dimensionMode ? 2.5 : 3,
                                                   lineCap: .round, lineJoin: .round,
                                                   dash: dimensionMode ? [6, 4] : []))
                }
            }
            .contentShape(Rectangle())
            .gesture(
                DragGesture(minimumDistance: 0)
                    .onChanged { value in
                        current.append(value.location)
                    }
                    .onEnded { _ in
                        guard current.count > 1 else { current = []; return }
                        let normalized = current.map {
                            CGPoint(x: $0.x / max(size.width, 1), y: $0.y / max(size.height, 1))
                        }
                        strokes.append(SketchStroke(points: normalized,
                                                    width: dimensionMode ? 2.5 : 3,
                                                    isDimension: dimensionMode))
                        current = []
                    }
            )
        }
    }

    private func strokePath(_ pts: [CGPoint], in size: CGSize) -> Path {
        var path = Path()
        guard let first = pts.first else { return path }
        path.move(to: CGPoint(x: first.x * size.width, y: first.y * size.height))
        for p in pts.dropFirst() {
            path.addLine(to: CGPoint(x: p.x * size.width, y: p.y * size.height))
        }
        return path
    }

    private func strokePathRaw(_ pts: [CGPoint]) -> Path {
        var path = Path()
        guard let first = pts.first else { return path }
        path.move(to: first)
        for p in pts.dropFirst() { path.addLine(to: p) }
        return path
    }
}

// MARK: - Render sketch to image (for export)

enum SketchRenderer {
    static func image(strokes: [SketchStroke], size: CGSize,
                      background: UIColor, line: UIColor, dimension: UIColor) -> UIImage {
        let renderer = UIGraphicsImageRenderer(size: size)
        return renderer.image { ctx in
            background.setFill()
            ctx.fill(CGRect(origin: .zero, size: size))

            // grid
            UIColor(white: 0.5, alpha: 0.12).setStroke()
            let step: CGFloat = 24
            let grid = UIBezierPath()
            var x: CGFloat = 0
            while x <= size.width { grid.move(to: CGPoint(x: x, y: 0)); grid.addLine(to: CGPoint(x: x, y: size.height)); x += step }
            var y: CGFloat = 0
            while y <= size.height { grid.move(to: CGPoint(x: 0, y: y)); grid.addLine(to: CGPoint(x: size.width, y: y)); y += step }
            grid.lineWidth = 0.5
            grid.stroke()

            for stroke in strokes {
                let path = UIBezierPath()
                let pts = stroke.points.map { CGPoint(x: $0.x * size.width, y: $0.y * size.height) }
                guard let first = pts.first else { continue }
                path.move(to: first)
                for p in pts.dropFirst() { path.addLine(to: p) }
                path.lineWidth = CGFloat(stroke.width)
                path.lineCapStyle = .round
                path.lineJoinStyle = .round
                if stroke.isDimension {
                    dimension.setStroke()
                    path.setLineDash([6, 4], count: 2, phase: 0)
                } else {
                    line.setStroke()
                }
                path.stroke()
            }
        }
    }
}
