//
//  SolarProfitViewModel.swift
//  Calc3
//
//  ViewModel for solar profit calculator UI
//

import Foundation
import SwiftUI
internal import Combine

/// ViewModel managing the solar profit calculator state and calculations
final class SolarProfitViewModel: ObservableObject {
    
    // MARK: - Input Fields (as strings for TextField binding)
    
    /// Nominal power capacity in MW
    @Published var nominalPowerText: String = ""
    
    /// Standard deviation before improvement (σ₁) in MW
    @Published var sigma1Text: String = ""
    
    /// Standard deviation after improvement (σ₂) in MW
    @Published var sigma2Text: String = ""
    
    /// Allowed error percentage (δ)
    @Published var deltaPercentText: String = ""
    
    /// Electricity price in UAH/kWh
    @Published var pricePerKWhText: String = ""
    
    /// Number of hours in period
    @Published var hoursText: String = "24"
    
    // MARK: - Output State
    
    /// Calculation results (nil if not calculated or invalid input)
    @Published var result: ProfitComparison?
    
    /// Error message for invalid input
    @Published var errorMessage: String?
    
    /// Whether calculation has been performed
    @Published var hasCalculated: Bool = false
    
    // MARK: - Private
    
    private let calculator = SolarProfitCalculator()
    
    // MARK: - Public Methods
    
    /// Parse input fields and perform calculation
    func calculate() {
        errorMessage = nil
        result = nil
        
        // Parse all input values
        guard let nominalPower = parseDouble(nominalPowerText),
              let sigma1 = parseDouble(sigma1Text),
              let sigma2 = parseDouble(sigma2Text),
              let deltaPercent = parseDouble(deltaPercentText),
              let pricePerKWh = parseDouble(pricePerKWhText),
              let hours = parseDouble(hoursText) else {
            errorMessage = "Заповніть усі поля коректно"
            hasCalculated = true
            return
        }
        
        // Create input model
        let input = SolarProfitInput(
            nominalPowerMW: nominalPower,
            sigma1: sigma1,
            sigma2: sigma2,
            deltaPercent: deltaPercent,
            pricePerKWh: pricePerKWh,
            hours: hours
        )
        
        // Validate input
        guard input.isValid else {
            errorMessage = generateValidationError(input: input)
            hasCalculated = true
            return
        }
        
        // Perform calculation
        result = calculator.calculate(input: input)
        hasCalculated = true
    }
    
    /// Clear all inputs and results
    func clearAll() {
        nominalPowerText = ""
        sigma1Text = ""
        sigma2Text = ""
        deltaPercentText = ""
        pricePerKWhText = ""
        hoursText = "24"
        result = nil
        errorMessage = nil
        hasCalculated = false
    }
    
    /// Apply example values for Variant 6
    func applyVariant6Example() {
        nominalPowerText = "5"
        sigma1Text = "1"
        sigma2Text = "0.25"
        deltaPercentText = "10"
        pricePerKWhText = "7"
        hoursText = "24"
    }
    
    // MARK: - Private Methods
    
    /// Parse string to Double, handling comma as decimal separator
    private func parseDouble(_ text: String) -> Double? {
        let normalized = text.replacingOccurrences(of: ",", with: ".")
        return Double(normalized)
    }
    
    /// Generate specific validation error message
    private func generateValidationError(input: SolarProfitInput) -> String {
        var errors: [String] = []
        
        if input.nominalPowerMW <= 0 {
            errors.append("Номінальна потужність має бути > 0")
        }
        if input.sigma1 <= 0 {
            errors.append("σ₁ має бути > 0")
        }
        if input.sigma2 <= 0 {
            errors.append("σ₂ має бути > 0")
        }
        if input.deltaPercent < 0 || input.deltaPercent > 100 {
            errors.append("δ має бути в діапазоні 0-100%")
        }
        if input.pricePerKWh <= 0 {
            errors.append("Тариф має бути > 0")
        }
        if input.hours <= 0 {
            errors.append("Кількість годин має бути > 0")
        }
        
        return errors.isEmpty ? "Невірні дані" : errors.joined(separator: "; ")
    }
}

// MARK: - Formatting Helpers

extension SolarProfitViewModel {
    
    /// Format percentage with 1 decimal place
    func formatPercent(_ value: Double) -> String {
        return String(format: "%.1f", value * 100)
    }
    
    /// Format energy value in MWh with 2 decimal places
    func formatEnergy(_ value: Double) -> String {
        return String(format: "%.2f", value)
    }
    
    /// Format currency value in UAH with 2 decimal places
    func formatCurrency(_ value: Double) -> String {
        let formatter = NumberFormatter()
        formatter.numberStyle = .decimal
        formatter.minimumFractionDigits = 2
        formatter.maximumFractionDigits = 2
        formatter.groupingSeparator = " "
        return formatter.string(from: NSNumber(value: value)) ?? String(format: "%.2f", value)
    }
    
    /// Format large currency value in thousands UAH
    func formatCurrencyThousands(_ value: Double) -> String {
        let thousands = value / 1000.0
        let formatter = NumberFormatter()
        formatter.numberStyle = .decimal
        formatter.minimumFractionDigits = 2
        formatter.maximumFractionDigits = 2
        formatter.groupingSeparator = " "
        return formatter.string(from: NSNumber(value: thousands)) ?? String(format: "%.2f", thousands)
    }
}

