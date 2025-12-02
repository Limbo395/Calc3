//
//  SolarProfitCalculator.swift
//  Calc3
//
//  Calculator service for solar power plant profit calculations
//

import Foundation

/// Calculator for solar power plant profit with forecast improvement analysis
final class SolarProfitCalculator {
    
    /// Main calculation method
    /// - Parameter input: Input parameters for calculation
    /// - Returns: Comparison of results before and after improvement
    func calculate(input: SolarProfitInput) -> ProfitComparison {
        // Calculate delta P (allowed power deviation)
        let deltaP = input.nominalPowerMW * input.deltaPercent / 100.0
        
        // Calculate min and max allowed power
        let pMin = input.nominalPowerMW - deltaP
        let pMax = input.nominalPowerMW + deltaP
        
        // Calculate scenario before improvement (with sigma1)
        let beforeResult = calculateScenario(
            nominalPower: input.nominalPowerMW,
            sigma: input.sigma1,
            pMin: pMin,
            pMax: pMax,
            hours: input.hours,
            pricePerKWh: input.pricePerKWh
        )
        
        // Calculate scenario after improvement (with sigma2)
        let afterResult = calculateScenario(
            nominalPower: input.nominalPowerMW,
            sigma: input.sigma2,
            pMin: pMin,
            pMax: pMax,
            hours: input.hours,
            pricePerKWh: input.pricePerKWh
        )
        
        // Calculate profit difference
        let deltaProfit = afterResult.netProfit - beforeResult.netProfit
        
        // Calculate percentage change (if before profit is not zero)
        var deltaProfitPercent: Double? = nil
        if abs(beforeResult.netProfit) > 0.001 {
            deltaProfitPercent = (deltaProfit / abs(beforeResult.netProfit)) * 100.0
        }
        
        return ProfitComparison(
            before: beforeResult,
            after: afterResult,
            deltaProfit: deltaProfit,
            deltaProfitPercent: deltaProfitPercent
        )
    }
    
    /// Calculate results for a single scenario
    private func calculateScenario(
        nominalPower: Double,
        sigma: Double,
        pMin: Double,
        pMax: Double,
        hours: Double,
        pricePerKWh: Double
    ) -> ScenarioResult {
        // Create normal distribution with mean = nominalPower and given sigma
        let distribution = NormalDistribution(mean: nominalPower, standardDeviation: sigma)
        
        // Calculate probability of power being within allowed range (no imbalance)
        let pOk = distribution.probabilityInRange(min: pMin, max: pMax)
        
        // Probability of imbalance (outside allowed range)
        let pBad = 1.0 - pOk
        
        // Calculate energy values
        // Energy without imbalances: W_ok = P_c * T * p_ok (MWh)
        let wOk = nominalPower * hours * pOk
        
        // Energy with imbalances: W_bad = P_c * T * p_bad (MWh)
        let wBad = nominalPower * hours * pBad
        
        // Convert price from UAH/kWh to UAH/MWh
        let pricePerMWh = pricePerKWh * 1000.0
        
        // Calculate financial results
        // Revenue from "correct" energy
        let revenue = wOk * pricePerMWh
        
        // Penalty for imbalanced energy (same rate as tariff per specification)
        let penalty = wBad * pricePerMWh
        
        // Net financial result
        let netProfit = revenue - penalty
        
        return ScenarioResult(
            pOk: pOk,
            pBad: pBad,
            wOk: wOk,
            wBad: wBad,
            revenue: revenue,
            penalty: penalty,
            netProfit: netProfit
        )
    }
}


