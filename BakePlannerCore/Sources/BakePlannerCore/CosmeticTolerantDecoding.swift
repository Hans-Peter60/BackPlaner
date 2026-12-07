//
//  CosmeticTolerantDecoding.swift
//  BakePlannerCore
//
//  A later CremePlanner may add a unit, a product type or a category. A
//  file, a backup or an iCloud record from it must still read here: an
//  unknown value becomes the most cautious known one instead of making the
//  whole recipe – or, through one bad row, the whole list – unreadable.
//  Encoding is unchanged.
//

import Foundation

private func tolerantRawValue(_ decoder: Decoder) throws -> String {
    try decoder.singleValueContainer().decode(String.self)
}

extension CosmeticQuantity.Unit {
    /// Unknown: a piece – no weight, so the recipe page says the weight is unknown.
    public init(from decoder: Decoder) throws { self = Self(rawValue: try tolerantRawValue(decoder)) ?? .piece }
}

extension CosmeticMaterial.Category {
    public init(from decoder: Decoder) throws { self = Self(rawValue: try tolerantRawValue(decoder)) ?? .other }
}

extension CosmeticMaterial.Note.Kind {
    public init(from decoder: Decoder) throws { self = Self(rawValue: try tolerantRawValue(decoder)) ?? .handling }
}

extension CosmeticProductType {
    /// Unknown: an emulsion – the shortest shelf life without preservation.
    public init(from decoder: Decoder) throws { self = Self(rawValue: try tolerantRawValue(decoder)) ?? .emulsion }
}

extension CosmeticBlock.Role {
    public init(from decoder: Decoder) throws { self = Self(rawValue: try tolerantRawValue(decoder)) ?? .base }
}

extension CosmeticPreservation.Storage {
    /// Unknown: the fridge, the safer advice on the label.
    public init(from decoder: Decoder) throws { self = Self(rawValue: try tolerantRawValue(decoder)) ?? .fridge }
}

extension CosmeticStep.Temperature.Direction {
    public init(from decoder: Decoder) throws { self = Self(rawValue: try tolerantRawValue(decoder)) ?? .heatTo }
}
