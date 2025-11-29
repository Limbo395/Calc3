//
//  SolarProfitModels.swift
//  Calc3
//
//  Domain models for solar power plant profit calculation
//

import Foundation

/// Input parameters for solar profit calculation
struct SolarProfitInput: Sendable {
    /// Nominal/contract power capacity (P_c) in MW
    let nominalPowerMW: Double
    
    /// Standard deviation of forecast error before improvement (σ₁) in MW
    let sigma1: Double
    
    /// Standard deviation of forecast error after improvement (σ₂) in MW
    let sigma2: Double
    
    /// Allowed relative forecast error (δ) in percent (defines the "no penalty" window)
    let deltaPercent: Double
    
    /// Electricity tariff (B) in UAH per kWh
    let pricePerKWh: Double
    
    /// Number of hours in the calculation period (default 24)
    let hours: Double
    
    /// Validates that all input parameters are within acceptable ranges
    var isValid: Bool {
        return nominalPowerMW > 0 &&
               sigma1 > 0 &&
               sigma2 > 0 &&
               deltaPercent >= 0 && deltaPercent <= 100 &&
               pricePerKWh > 0 &&
               hours > 0
    }
}

/// Result of calculation for a single scenario (before or after improvement)
struct ScenarioResult: Sendable {
    /// Fraction of energy generated without imbalances (within allowed range)
    let pOk: Double
    
    /// Fraction of energy with imbalances (outside allowed range)
    let pBad: Double
    
    /// Energy without imbalances in MWh
    let wOk: Double
    
    /// Energy with imbalances in MWh
    let wBad: Double
    
    /// Revenue from "correct" energy in UAH
    let revenue: Double
    
    /// Penalty for imbalanced energy in UAH
    let penalty: Double
    
    /// Net financial result (profit/loss) in UAH
    let netProfit: Double
    
    /// Whether the result is profitable
    var isProfitable: Bool {
        return netProfit > 0
    }
}

/// Comparison of results before and after forecast improvement
struct ProfitComparison: Sendable {
    /// Results before system improvement (with σ₁)
    let before: ScenarioResult
    
    /// Results after system improvement (with σ₂)
    let after: ScenarioResult
    
    /// Difference in profit (Π₂ - Π₁) in UAH
    let deltaProfit: Double
    
    /// Percentage change in profit
    let deltaProfitPercent: Double?
    
    /// Whether improvement led to better results
    var isImproved: Bool {
        return deltaProfit > 0
    }
}

