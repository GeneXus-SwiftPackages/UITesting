//
//  ImageComparisonInternals+Tests.swift
//
//  Unit tests for the internal pixel-math of the image comparison engine,
//  using programmatically built CIImages (no resource bundle / host app needed).
//

import Testing
import Foundation
import CoreImage
import UIKit

@testable import GXUITest

@Suite struct ImageComparisonInternalsTests {

	private let context = CIContext(options: [.workingColorSpace: NSNull(), .outputColorSpace: NSNull()])

	/// A finite solid-color image (CIImage(color:) is infinite, so it must be cropped).
	private func solid(_ r: CGFloat, _ g: CGFloat, _ b: CGFloat, x: CGFloat = 0, w: CGFloat = 8, h: CGFloat = 8) -> CIImage {
		CIImage(color: CIColor(red: r, green: g, blue: b)).cropped(to: CGRect(x: x, y: 0, width: w, height: h))
	}

	// MARK: - nonOptionalCIImage
	@Test func nonOptionalCIImageFromCIBackedImage() throws {
		let ci = solid(0, 0, 0)
		let result = try UIImage(ciImage: ci).nonOptionalCIImage()
		#expect(result.extent == ci.extent)
	}

	@Test func nonOptionalCIImageThrowsForEmptyImage() {
		#expect(throws: GXUITestError.self) {
			try UIImage().nonOptionalCIImage()
		}
	}

	// MARK: - cie94 (perceptual delta between two images)
	@Test func cie94ReturnsNilForDifferentExtents() throws {
		let a = UIImage(ciImage: solid(0, 0, 0, w: 8, h: 8))
		let b = solid(0, 0, 0, w: 16, h: 16)
		#expect(try a.cie94(fiduciary: b) == nil)
	}

	@Test func cie94IdenticalImagesHaveNoPerceptibleDifference() throws {
		let ci = solid(0.3, 0.6, 0.9)
		let deltaE = try #require(try UIImage(ciImage: ci).cie94(fiduciary: ci))
		#expect(deltaE.averagePixelValue(withContext: context) < 0.01)
	}

	// MARK: - averagePixelValue / maximumPixelValue
	/// Assertions are relational (not absolute values) to stay robust against CoreImage colour management.
	@Test func solidBlackYieldsZero() {
		let black = solid(0, 0, 0)
		#expect(black.averagePixelValue(withContext: context) < 0.001)
		#expect(black.maximumPixelValue(withContext: context) < 0.001)
	}

	@Test func brightImageYieldsPositiveValuesAndMaxNotBelowAverage() {
		let bright = solid(1, 1, 1)
		let average = bright.averagePixelValue(withContext: context)
		let maximum = bright.maximumPixelValue(withContext: context)
		#expect(average > 0)
		#expect(maximum > 0)
		#expect(maximum >= average - 0.001)   // max is never below the average
	}

	@Test func mixedImageAverageBetweenBlackAndMaximum() {
		let brightMaximum = solid(1, 1, 1).maximumPixelValue(withContext: context)
		/// left half black, right half bright
		let mixed = solid(1, 1, 1, x: 4, w: 4, h: 8).composited(over: solid(0, 0, 0, x: 0, w: 4, h: 8))
		let average = mixed.averagePixelValue(withContext: context)
		let maximum = mixed.maximumPixelValue(withContext: context)
		#expect(average > 0)                         // part of the image is bright
		#expect(average < maximum)                   // part of the image is black, dragging the average below the max
		#expect(abs(maximum - brightMaximum) < 0.02) // the bright region sets the max, same colour as the all-bright image
	}
}
