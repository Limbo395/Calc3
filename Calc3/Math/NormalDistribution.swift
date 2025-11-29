//
//  NormalDistribution.swift
//  Calc3
//
//  Normal distribution implementation with erf approximation
//

import Foundation

// MARK: - Error Function

/// Error function (erf) approximation using Abramowitz and Stegun formula
/// This provides accurate results for the normal distribution CDF
func erf(_ x: Double) -> Double {
    // Constants for the approximation (Abramowitz and Stegun 7.1.26)
    let a1 =  0.254829592
    let a2 = -0.284496736
    let a3 =  1.421413741
    let a4 = -1.453152027
    let a5 =  1.061405429
    let p  =  0.3275911
    
    // Save the sign of x
    let sign = x < 0 ? -1.0 : 1.0
    let absX = abs(x)
    
    // Prevent overflow for very large values
    if absX > 6.0 {
        return sign
    }
    
    // Formula 7.1.26 approximation
    let t = 1.0 / (1.0 + p * absX)
    let y = 1.0 - (((((a5 * t + a4) * t) + a3) * t + a2) * t + a1) * t * exp(-absX * absX)
    
    return sign * y
}

/// Normal distribution structure for calculating probability density and cumulative distribution
struct NormalDistribution: Sendable {
    let mean: Double
    let standardDeviation: Double
    
    /// Probability density function (PDF)
    /// f(x) = (1 / (σ√(2π))) * exp(-(x - μ)² / (2σ²))
    func pdf(_ x: Double) -> Double {
        guard standardDeviation > 0 else { return 0 }
        
        let coefficient = 1.0 / (standardDeviation * sqrt(2.0 * .pi))
        let exponent = -pow(x - mean, 2) / (2.0 * pow(standardDeviation, 2))
        
        // Prevent underflow for very large exponents
        if exponent < -700 {
            return 0
        }
        
        return coefficient * exp(exponent)
    }
    
    /// Cumulative distribution function (CDF)
    /// Φ(x) = 0.5 * (1 + erf((x - μ) / (σ√2)))
    func cdf(_ x: Double) -> Double {
        guard standardDeviation > 0 else {
            // If sigma is 0, return step function
            return x < mean ? 0 : 1
        }
        
        let z = (x - mean) / (standardDeviation * sqrt(2.0))
        return 0.5 * (1.0 + erf(z))
    }
    
    /// Calculate probability that value falls within range [min, max]
    func probabilityInRange(min: Double, max: Double) -> Double {
        return cdf(max) - cdf(min)
    }
}

