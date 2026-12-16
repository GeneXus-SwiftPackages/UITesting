//
//  PureLogic+Tests.swift
//
//  Deterministic unit tests for GXUITest's app-independent logic (no simulator UI / host app needed).
//

import Testing
import Foundation
import UIKit

@testable import GXUITest

@Suite struct PureLogicTests {

	// MARK: - _applyControlNameCasing
	/// GeneXus exposes control identifiers as "first char upper, rest lower".
	@Test func controlNameCasing() {
		#expect(_applyControlNameCasing("") == "")
		#expect(_applyControlNameCasing("a") == "A")
		#expect(_applyControlNameCasing("OriginCountryId") == "Origincountryid")
		#expect(_applyControlNameCasing("OriginCityId") == "Origincityid")
		#expect(_applyControlNameCasing("FlightDesc") == "Flightdesc")
		#expect(_applyControlNameCasing("ABC") == "Abc")
		#expect(_applyControlNameCasing("already") == "Already")
	}

	// MARK: - GXAccessibilityTag.tagString
	@Test func accessibilityTagStrings() {
		#expect(GXAccessibilityTag.root.tagString == ":-gx:Root:-:")
		#expect(GXAccessibilityTag.moreAction.tagString == ":-gx:MoreAction:-:")
		#expect(GXAccessibilityTag.loadingCell.tagString == ":-gx:LoadingCell:-:")
		#expect(GXAccessibilityTag.appBarFloating.tagString == ":-gx:AppBar-Floating:-:")
	}

	// MARK: - _findItemIndex (parses "item(N)" from a context component)
	@Test func findItemIndex() {
		#expect(_findItemIndex(in: "item(1)") == 1)
		#expect(_findItemIndex(in: "item(42)") == 42)
		#expect(_findItemIndex(in: "ITEM(3)") == 3)        // case-insensitive
		#expect(_findItemIndex(in: "Item(0)") == 0)
		#expect(_findItemIndex(in: "Grid1.item(2)") == nil) // must match the whole component
		#expect(_findItemIndex(in: "item()") == nil)
		#expect(_findItemIndex(in: "item(1) ") == nil)
		#expect(_findItemIndex(in: "item(x)") == nil)
		#expect(_findItemIndex(in: "") == nil)
	}

	// MARK: - GXSwipeDirection
	@Test func swipeDirection() {
		#expect(GXSwipeDirection(rawValue: 1) == .up)
		#expect(GXSwipeDirection(rawValue: 2) == .down)
		#expect(GXSwipeDirection(rawValue: 3) == .left)
		#expect(GXSwipeDirection(rawValue: 4) == .right)
		#expect(GXSwipeDirection(rawValue: 0) == nil)
		#expect(GXSwipeDirection(rawValue: 5) == nil)
		#expect(GXSwipeDirection.up.description == "up")
		#expect(GXSwipeDirection.down.description == "down")
		#expect(GXSwipeDirection.left.description == "left")
		#expect(GXSwipeDirection.right.description == "right")
	}

	// MARK: - ElementSearchIdentifier predicates
	@Test func controlNamePredicateMatchesIdentifierOnly() {
		let predicate = ElementSearchIdentifier.controlName("OriginCountryId", root: false).predicate
		#expect(predicate.evaluate(with: ["identifier": "Origincountryid"]))
		#expect(!predicate.evaluate(with: ["identifier": "Origincityid"]))
		#expect(!predicate.evaluate(with: ["label": "Origincountryid"]))
	}

	@Test func controlNameRootPredicateMatchesIdentifierOrRootContainer() {
		let predicate = ElementSearchIdentifier.controlName("Grid1", root: true).predicate
		#expect(predicate.evaluate(with: ["identifier": "Grid1"]))
		#expect(predicate.evaluate(with: ["identifier": "Grid1:-gx:Root:-:"]))
		#expect(!predicate.evaluate(with: ["identifier": "Grid2"]))
	}

	@Test func visibleTextPredicateMatchesLabelValueTitleOrPlaceholder() {
		let predicate = ElementSearchIdentifier.visibleText("Insert").predicate
		#expect(predicate.evaluate(with: ["label": "Insert"]))
		#expect(predicate.evaluate(with: ["value": "Insert"]))
		#expect(predicate.evaluate(with: ["title": "Insert"]))
		/// placeholder matches only when the element has no value
		#expect(predicate.evaluate(with: ["placeholderValue": "Insert"]))
		#expect(!predicate.evaluate(with: ["placeholderValue": "Insert", "value": "typed"]))
		#expect(!predicate.evaluate(with: ["label": "Other"]))
	}

	@Test func targetReturnsControlNameAndVisibleText() {
		let identifiers = ElementSearchIdentifier.target("Australia")
		#expect(identifiers.count == 2)
		#expect(identifiers[0].predicate.evaluate(with: ["identifier": "Australia"]))
		#expect(identifiers[1].predicate.evaluate(with: ["label": "Australia"]))
	}

	// MARK: - GXUITestingHelpers.gxData (parses the window's "gx.data" JSON)
	@Test func gxDataExtractsGxDataObject() {
		let json = #"{"gx.data":{"safeAreaInsets":{"top":62,"left":0,"bottom":34,"right":0},"statusBarFrame":{"x":0,"y":0,"width":402,"height":54}},"other":1}"#
		let result = GXUITestingHelpers.gxData(from: json)
		#expect(result != nil)
		#expect((result?["safeAreaInsets"] as? [String: Any]) != nil)
		#expect((result?["statusBarFrame"] as? [String: Any]) != nil)
	}

	@Test func gxDataReturnsNilForInvalidOrMissing() {
		#expect(GXUITestingHelpers.gxData(from: nil) == nil)
		#expect(GXUITestingHelpers.gxData(from: 123) == nil)                 // non-String value
		#expect(GXUITestingHelpers.gxData(from: "not json") == nil)          // not JSON
		#expect(GXUITestingHelpers.gxData(from: #"{"other":1}"#) == nil)     // JSON without "gx.data"
		#expect(GXUITestingHelpers.gxData(from: #"[1,2,3]"#) == nil)          // JSON array, not object
	}

	// MARK: - GXUITestError
	@Test func errorLocalizedDescription() {
		#expect(GXUITestError.runtimeError("boom").localizedDescription == "boom")
		#expect(GXUITestError.runtimeError("").localizedDescription == "")
	}

	// MARK: - Geometry helpers
	@Test func cgSizeScaled() {
		let doubled = CGSize(width: 10, height: 20).scaled(by: 2)
		#expect(doubled.width == 20 && doubled.height == 40)
		let halved = CGSize(width: 10, height: 20).scaled(by: 0.5)
		#expect(halved.width == 5 && halved.height == 10)
	}

	@Test func edgeInsetsScaled() {
		let scaled = UIEdgeInsets(top: 1, left: 2, bottom: 3, right: 4).scaled(by: 10)
		#expect(scaled.top == 10 && scaled.left == 20 && scaled.bottom == 30 && scaled.right == 40)
	}

	// MARK: - Orientation helpers
	@Test func interfaceToDeviceOrientation() {
		#expect(UIInterfaceOrientation.portrait.toUIDeviceOrientation() == .portrait)
		#expect(UIInterfaceOrientation.portraitUpsideDown.toUIDeviceOrientation() == .portraitUpsideDown)
		#expect(UIInterfaceOrientation.landscapeLeft.toUIDeviceOrientation() == .landscapeLeft)
		#expect(UIInterfaceOrientation.landscapeRight.toUIDeviceOrientation() == .landscapeRight)
	}

	@Test func imageOrientationIsLandscape() {
		#expect(UIImage.Orientation.left.isLandscape)
		#expect(UIImage.Orientation.right.isLandscape)
		#expect(UIImage.Orientation.leftMirrored.isLandscape)
		#expect(UIImage.Orientation.rightMirrored.isLandscape)
		#expect(!UIImage.Orientation.up.isLandscape)
		#expect(!UIImage.Orientation.down.isLandscape)
		#expect(!UIImage.Orientation.upMirrored.isLandscape)
		#expect(!UIImage.Orientation.downMirrored.isLandscape)
	}
}
