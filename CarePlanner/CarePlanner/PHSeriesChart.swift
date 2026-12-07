//
//  PHSeriesChart.swift
//  CarePlanner
//
//  The measured pH of a recipe's batches as dots on a line, the target
//  range as a band behind them: drawn with plain shapes (no Swift Charts),
//  the same way the Android app draws it, so both look alike.
//

import BakePlannerCore
import SwiftUI

struct PHSeriesChart: View {
    let series: CosmeticPHSeries.Series

    var body: some View {
        GeometryReader { geometry in
            let plot = CGRect(x: 36, y: 8, width: max(1, geometry.size.width - 44), height: max(1, geometry.size.height - 30))
            let span = max(0.5, series.axis.upperBound - series.axis.lowerBound)
            let count = series.points.count
            ZStack(alignment: .topLeading) {
                if let target = series.target {
                    Rectangle()
                        .fill(Theme.good.opacity(0.15))
                        .frame(width: plot.width, height: max(2, y(target.lowerBound, plot, span) - y(target.upperBound, plot, span)))
                        .offset(x: plot.minX, y: y(target.upperBound, plot, span))
                }
                // Axis labels at both ends of the range.
                ForEach([series.axis.lowerBound, series.axis.upperBound], id: \.self) { value in
                    Text(CareFormat.number(value))
                        .font(.caption2).foregroundStyle(Theme.subtitle)
                        .frame(width: 30, alignment: .trailing)
                        .offset(x: 0, y: y(value, plot, span) - 7)
                }
                if series.points.count > 1 {
                    Path { path in
                        for (index, point) in series.points.enumerated() {
                            let location = CGPoint(x: x(index, count, plot), y: y(point.ph, plot, span))
                            if index == 0 { path.move(to: location) } else { path.addLine(to: location) }
                        }
                    }
                    .stroke(Theme.accentText.opacity(0.6), lineWidth: 1.5)
                }
                ForEach(Array(series.points.enumerated()), id: \.element.batchID) { index, point in
                    let px = x(index, count, plot)
                    let py = y(point.ph, plot, span)
                    Circle()
                        .fill(Theme.accentText)
                        .frame(width: 9, height: 9)
                        .offset(x: px - 4.5, y: py - 4.5)
                    Text(CareFormat.number(point.ph))
                        .font(.caption2.monospacedDigit()).foregroundStyle(Theme.cardTitle)
                        .frame(width: 40)
                        .offset(x: px - 20, y: py - 22)
                    Text(point.madeAt.formatted(.dateTime.day().month(.defaultDigits)))
                        .font(.caption2).foregroundStyle(Theme.subtitle)
                        .frame(width: 44)
                        .offset(x: px - 22, y: plot.maxY + 6)
                }
            }
        }
        .accessibilityLabel(Text("pH-Verlauf: \(series.points.map { CareFormat.number($0.ph) }.formatted(.list(type: .and)))"))
    }

    private func y(_ ph: Double, _ plot: CGRect, _ span: Double) -> CGFloat {
        plot.maxY - CGFloat((ph - series.axis.lowerBound) / span) * plot.height
    }

    private func x(_ index: Int, _ count: Int, _ plot: CGRect) -> CGFloat {
        count == 1 ? plot.midX : plot.minX + plot.width * CGFloat(index) / CGFloat(count - 1)
    }
}
