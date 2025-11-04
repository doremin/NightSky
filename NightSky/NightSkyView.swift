//
//  GlitterView.swift
//  NightSky
//
//  Created by doremin on 11/4/25.
//

import UIKit

final class NightSkyView: UIView {

    // MARK: - Style
    struct Style {
        var starDensity: CGFloat = 0.05
        var showsShootingStar = true
        var gradientTop = UIColor(white: 0.0, alpha: 1)
        var gradientBottom = UIColor(white: 0.1, alpha: 1)
    }

    var style = Style() {
        didSet {
            applyGradientStyle()
            applyEmitterStyle()
        }
    }

    // MARK: - Layers
    private let gradient = CAGradientLayer()
    private let smallStars = CAEmitterLayer()
    private let mediumStars = CAEmitterLayer()
    private let shootingStars = CAEmitterLayer()

    // MARK: - Initializer
    override init(frame: CGRect) {
        super.init(frame: frame)
        initialSetup()
        defineHierarchy()
        setupEmitters()
        applyEmitterStyle()
        applyGradientStyle()
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    // MARK: - Setup
    private func initialSetup() {
        isUserInteractionEnabled = false
    }

    // MARK: - Emitter Configuration (centralized)
    private func setupEmitters() {
        [smallStars, mediumStars, shootingStars].forEach { emitter in
            emitter.emitterShape = .rectangle
            layer.addSublayer(emitter)
        }

        smallStars.emitterCells = [makeStarCell(size: 0.7, alpha: 0.6, velocity: 0.0)]
        mediumStars.emitterCells = [makeStarCell(size: 1.0, alpha: 0.4, velocity: 0.0)]
        shootingStars.emitterCells = [makeShootingStarCell(angle: -.pi / 4)]
    }

    private func applyEmitterStyle() {
        let baseBirthRate: Float = 220
        let density = max(0, min(1, style.starDensity))
        let birth = Float(density) * baseBirthRate
        smallStars.birthRate = birth
        mediumStars.birthRate = birth * 0.5
        shootingStars.birthRate = style.showsShootingStar ? 0.3 : 0
    }

    private func updateEmitterLayout(in bounds: CGRect) {
        [smallStars, mediumStars].forEach { e in
            e.emitterPosition = CGPoint(x: bounds.midX, y: bounds.midY)
            e.emitterSize = bounds.size
            
        }

        shootingStars.emitterPosition = CGPoint(x: bounds.maxX - 100, y: bounds.minY)
        shootingStars.emitterSize = CGSize(width: 100, height: 200)
    }

    private func defineHierarchy() {
        layer.addSublayer(gradient)
    }

    private func applyGradientStyle() {
        gradient.colors = [style.gradientTop.cgColor, style.gradientBottom.cgColor]
        gradient.startPoint = CGPoint(x: 0.5, y: 0.0)
        gradient.endPoint   = CGPoint(x: 0.5, y: 1.0)
    }

    // MARK: - Layout
    override func layoutSubviews() {
        super.layoutSubviews()
        gradient.frame = bounds
        updateEmitterLayout(in: bounds)
    }

    // MARK: - Factories
    private func makeStarCell(size: CGFloat, alpha: CGFloat, velocity: CGFloat) -> CAEmitterCell {
        let cell = CAEmitterCell()
        cell.contents = starDotImage().cgImage
        cell.scale = size / 4
        cell.scaleRange = 0.05
        cell.alphaSpeed = -0.05
        cell.alphaRange = 0.2
        cell.color = UIColor.white.withAlphaComponent(alpha).cgColor
        cell.lifetime = 40
        cell.lifetimeRange = 30
        cell.birthRate = 0.3
        cell.velocity = velocity
        cell.velocityRange = 2
        cell.emissionLongitude = 0
        cell.emissionRange = .pi * 2
        cell.yAcceleration = 1
        return cell
    }

    private func makeShootingStarCell(angle: CGFloat = -.pi / 4) -> CAEmitterCell {
        let cell = CAEmitterCell()
        cell.contents = starTrailImage(angle: angle).cgImage
        cell.scale = 0.8
        cell.alphaSpeed = -0.6
        cell.alphaRange = 0.6
        cell.lifetime = 5.0
        cell.birthRate = 1
        cell.velocity = -100
        cell.velocityRange = 40
        cell.emissionLongitude = angle
        cell.emissionLatitude = 0
        cell.emissionRange = .pi / 24
        cell.yAcceleration = 90
        cell.xAcceleration = -50
        cell.color = UIColor(white: 1, alpha: 0.9).cgColor
        return cell
    }

    // MARK: - Utilities (contents images)
    private func starDotImage(scale: CGFloat = 2) -> UIImage {
        let size: CGFloat = 3 * scale
        let rect = CGRect(x: 0, y: 0, width: size, height: size)
        let renderer = UIGraphicsImageRenderer(size: rect.size)
        return renderer.image { ctx in
            let c = ctx.cgContext
            c.setFillColor(UIColor(white: 1, alpha: 1).cgColor)
            c.addEllipse(in: rect.insetBy(dx: 0.5 * scale, dy: 0.5 * scale))
            c.fillPath()
        }
    }

    private func starTrailImage(angle: CGFloat, scale: CGFloat = 1) -> UIImage {
        let length = 40 * scale
        let thickness = 0.3 * scale
        let side = sqrt(length * length + thickness * thickness) + 2 // 회전 시 클리핑 방지 마진
        let size = CGSize(width: side, height: side)

        let renderer = UIGraphicsImageRenderer(size: size)
        return renderer.image { ctx in
            let c = ctx.cgContext
            // 원점이 (0,0)인 것을 중앙으로 이동 후 회전
            c.translateBy(x: size.width / 2, y: size.height / 2)
            c.rotate(by: angle)
            c.translateBy(x: -length / 2, y: -thickness / 2)

            let colors = [UIColor.white.withAlphaComponent(0.0).cgColor,
                          UIColor.white.withAlphaComponent(0.9).cgColor,
                          UIColor.white.withAlphaComponent(0.0).cgColor]
            let locs: [CGFloat] = [0, 0.35, 1]
            let space = CGColorSpaceCreateDeviceRGB()
            let grad = CGGradient(colorsSpace: space, colors: colors as CFArray, locations: locs)!
            let start = CGPoint(x: 0, y: thickness / 2)
            let end = CGPoint(x: length, y: thickness / 2)

            // 굵기 영역만큼 잘라내기
            c.saveGState()
            c.addRect(CGRect(x: 0, y: 0, width: length, height: thickness))
            c.clip()
            c.drawLinearGradient(grad, start: start, end: end, options: [])
            c.restoreGState()
        }
    }
}

#Preview {
    NightSkyView()
}
